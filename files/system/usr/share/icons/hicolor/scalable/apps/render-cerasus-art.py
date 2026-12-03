#!/usr/bin/python3
"""Render the Cerasus cherry mark and everything that uses it.

Cerasus owns exactly one piece of art: the braille cherry in
/usr/share/cerasus/ascii.txt. The terminal card shows it as text, and this
script draws the same shape as real dots into the PNGs the desktop needs, so
the launcher, the boot splash, the login fallback and the fastfetch card are
the same mark instead of four drawings that drift apart.

The braille block is parsed cell by cell (each character is a 2x4 dot grid),
then the dots are drawn as discs. That keeps the result in step with the text:
change a line of ascii.txt and every PNG follows on the next run.

The palette is black and white on purpose. The mark is a white cherry on a
near-black disc, and the app icons that do not have a glyph of their own use the
same badge.

Run with no arguments to regenerate the mark, the pixmaps, the splash
watermark and the login dialog widgets; pass --frames to also redraw the splash
animation, which is slow and rarely changes.
"""

from __future__ import annotations

import math
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
SYSTEM = HERE.parents[5]
REPO = HERE.parents[7]
ART = SYSTEM / "usr" / "share" / "cerasus" / "ascii.txt"

ICON_ROOT = SYSTEM / "usr" / "share" / "icons" / "hicolor"
PIXMAPS = SYSTEM / "usr" / "share" / "pixmaps"
PLYMOUTH = SYSTEM / "usr" / "share" / "plymouth" / "themes"

SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
DISC = (26, 29, 33)
INK = (255, 255, 255)
MARK_MARGIN = 0.12

# Wide slots that desktop files and GDM still ask for by their old name. Each
# one is the same badge on a transparent canvas of the size the slot wants.
PIXMAP_SIZES = {
    "fedora-gdm-logo.png": (175, 85),
    "fedora-logo-icon.png": (512, 512),
    "fedora_logo_med.png": (300, 125),
    "fedora-logo.png": (500, 204),
    "fedora-logo-small.png": (150, 61),
    "fedora-logo-sprite.png": (500, 204),
    "cerasus.png": (512, 512),
}

# GNOME Control Centre loads this one, not fedora_logo_med, when the desktop is
# dark: "white" in Fedora's naming means the logo drawn for a dark background.
# A badge would put its near-black disc on the panel, so this slot is the bare
# white mark.
WHITE_PIXMAP_SIZES = {
    "fedora_whitelogo_med.png": (300, 125),
}

# Braille cell: bit -> (column, row) inside the 2x4 cell.
DOTS = {
    0x01: (0, 0), 0x02: (0, 1), 0x04: (0, 2), 0x40: (0, 3),
    0x08: (1, 0), 0x10: (1, 1), 0x20: (1, 2), 0x80: (1, 3),
}

SPLASH_GLOW = "#6f9bff"
SPLASH_CYAN = "#7fd6d6"
SPLASH_PERIWINKLE = "#b7c8ff"


# Image helpers
#
# A PNG is written directly instead of through ImageMagick: the shape is a dot
# grid, so the pixels are already known, and this keeps the build free of a
# font that may or may not carry the braille block.


def write_png(path: Path, size: int, rows: list[bytearray]) -> None:
    def chunk(tag: bytes, data: bytes) -> bytes:
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    raw = b"".join(b"\x00" + bytes(row) for row in rows)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


def blank(size: int) -> list[bytearray]:
    return [bytearray(size * 4) for _ in range(size)]


def parse_braille(text: str) -> list[list[int]]:
    lines = [line for line in text.splitlines() if line.strip()]
    if not lines:
        raise SystemExit(f"{ART} is empty")

    columns = max(len(line) for line in lines)
    grid = [[0] * (2 * columns) for _ in range(4 * len(lines))]
    for row, line in enumerate(lines):
        for column, character in enumerate(line):
            code = ord(character) - 0x2800
            if not 0 <= code <= 0xFF:
                continue
            for bit, (x, y) in DOTS.items():
                if code & bit:
                    grid[row * 4 + y][column * 2 + x] = 1

    # Crop the margins so the mark is centred whatever padding the art has.
    filled = [index for index, row in enumerate(grid) if any(row)]
    if not filled:
        raise SystemExit(f"{ART} has no dots in it")
    first, last = filled[0], filled[-1]
    occupied = [x for row in grid[first:last + 1] for x, dot in enumerate(row) if dot]
    left, right = min(occupied), max(occupied)
    return [row[left:right + 1] for row in grid[first:last + 1]]


def draw_mark(size: int, grid: list[list[int]], margin: float) -> list[bytearray]:
    """The cherry as a white, antialiased RGBA mark on a transparent canvas."""
    rows, columns = len(grid), len(grid[0])
    usable = size * (1 - 2 * margin)
    pitch = usable / max(rows, columns)
    radius = max(0.62, pitch * 0.46)

    supersample = 4
    big = size * supersample
    alpha = bytearray(big * big)

    offset_x = (size - columns * pitch) / 2
    offset_y = (size - rows * pitch) / 2
    scaled_radius = radius * supersample

    for row, line in enumerate(grid):
        for column, dot in enumerate(line):
            if not dot:
                continue
            centre_x = (offset_x + (column + 0.5) * pitch) * supersample
            centre_y = (offset_y + (row + 0.5) * pitch) * supersample
            reach = int(math.ceil(scaled_radius))
            for y in range(
                max(0, int(centre_y) - reach), min(big, int(centre_y) + reach + 1)
            ):
                dy = y + 0.5 - centre_y
                if dy * dy > scaled_radius * scaled_radius:
                    continue
                half = math.sqrt(scaled_radius * scaled_radius - dy * dy)
                start = max(0, int(centre_x - half))
                end = min(big, int(math.ceil(centre_x + half)))
                row_offset = y * big
                for x in range(start, end):
                    alpha[row_offset + x] = 255

    image = blank(size)
    area = supersample * supersample
    for y in range(size):
        out = image[y]
        for x in range(size):
            total = 0
            for dy in range(supersample):
                base = (y * supersample + dy) * big + x * supersample
                total += sum(alpha[base:base + supersample])
            value = total // area
            if value:
                out[x * 4:x * 4 + 4] = bytes((INK[0], INK[1], INK[2], value))
    return image


def draw_badge(size: int, grid: list[list[int]]) -> list[bytearray]:
    """The mark on a near-black disc: the launcher and splash icon."""
    image = blank(size)
    radius = size / 2
    for y in range(size):
        dy = y + 0.5 - radius
        if abs(dy) > radius:
            continue
        half = math.sqrt(radius * radius - dy * dy)
        row = image[y]
        start = max(0, int(radius - half))
        end = min(size, int(math.ceil(radius + half)))
        for x in range(start, end):
            row[x * 4:x * 4 + 4] = bytes((*DISC, 255))

    mark = draw_mark(size, grid, MARK_MARGIN)
    for y in range(size):
        out, over = image[y], mark[y]
        for x in range(size):
            index = x * 4
            alpha = over[index + 3]
            if not alpha:
                continue
            cover = alpha / 255
            for channel in range(3):
                out[index + channel] = round(
                    over[index + channel] * cover + out[index + channel] * (1 - cover)
                )
            out[index + 3] = 255
    return image


def paste(canvas: list[bytearray], image: list[bytearray], width: int,
          left: int, top: int) -> None:
    size = len(image)
    for y in range(size):
        target_y = top + y
        if not 0 <= target_y < len(canvas):
            continue
        source, target = image[y], canvas[target_y]
        for x in range(size):
            target_x = left + x
            if not 0 <= target_x < width:
                continue
            index = x * 4
            alpha = source[index + 3]
            if not alpha:
                continue
            cover = alpha / 255
            seat = target_x * 4
            for channel in range(3):
                target[seat + channel] = round(
                    source[index + channel] * cover
                    + target[seat + channel] * (1 - cover)
                )
            target[seat + 3] = max(target[seat + 3], alpha)


def write_canvas(path: Path, width: int, height: int,
                 canvas: list[bytearray]) -> None:
    """write_png is square only, so the wide slots keep their own size."""

    def chunk(tag: bytes, data: bytes) -> bytes:
        return (
            struct.pack(">I", len(data)) + tag + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    raw = b"".join(b"\x00" + bytes(row) for row in canvas)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


def write_pixmap(path: Path, width: int, height: int) -> None:
    """A square badge on a transparent canvas of the slot's own shape."""
    side = max(16, int(min(width, height) * 0.96))
    scaled = draw_badge(side, ART_GRID)
    canvas = [
        bytearray(width * 4) for _ in range(height)
    ]
    paste(canvas, scaled, width, (width - side) // 2, (height - side) // 2)
    write_canvas(path, width, height, canvas)


def write_white_pixmap(path: Path, width: int, height: int) -> None:
    """The mark alone, white on transparency, for dark backgrounds."""
    side = max(16, int(min(width, height) * 0.96))
    scaled = draw_mark(side, ART_GRID, MARK_MARGIN)
    canvas = [
        bytearray(width * 4) for _ in range(height)
    ]
    paste(canvas, scaled, width, (width - side) // 2, (height - side) // 2)
    write_canvas(path, width, height, canvas)


# Splash and dialog art
#
# These use ImageMagick because they need circles, arcs and a stroked ring,
# which is what it is already in the image for.


def run(*arguments: str) -> subprocess.CompletedProcess[bytes]:
    return subprocess.run(["convert", *arguments], capture_output=True, check=False)


def backup_to_spinner(theme: Path) -> None:
    """Keep a readable copy of the splash in the spinner fallback theme."""
    target = PLYMOUTH / "spinner"
    target.mkdir(parents=True, exist_ok=True)
    for asset in sorted(theme.glob("*.png")):
        shutil.copy2(asset, target / asset.name)

    text = (theme / "cerasus.plymouth").read_text(encoding="utf-8")
    text = text.replace(
        "ImageDir=/usr/share/plymouth/themes/cerasus",
        "ImageDir=/usr/share/plymouth/themes/spinner",
    )
    text = text.replace("Name=Cerasus\n", "Name=Cerasus (backup)\n")
    text = text.replace(
        "Description=A cold grey splash", "Description=Backup copy of the Cerasus splash"
    )
    (target / "spinner.plymouth").write_text(text, encoding="utf-8")


def _cos(degrees: float) -> float:
    return math.cos(math.radians(degrees))


def _sin(degrees: float) -> float:
    return math.sin(math.radians(degrees))


def _dot_ring_frame(offset: float, frame_size: int, dot_ring: float, target: Path) -> bool:
    """One frame of the material dot ring, turned by `offset` degrees."""
    drawing = []
    for dot in range(12):
        angle = offset + dot * 30
        heat = dot / 11
        if heat < 0.34:
            colour = SPLASH_GLOW
        elif heat < 0.67:
            colour = SPLASH_CYAN
        else:
            colour = SPLASH_PERIWINKLE
        radius = 4 + heat * 8
        drawing += [
            "-fill", colour,
            "-stroke", "none",
            "-draw",
            "circle {},{} {},{}".format(
                int(frame_size / 2 + dot_ring * _cos(angle)),
                int(frame_size / 2 + dot_ring * _sin(angle)),
                int(frame_size / 2 + dot_ring * _cos(angle) + radius),
                int(frame_size / 2 + dot_ring * _sin(angle)),
            ),
        ]
    result = run(
        "-size", f"{frame_size}x{frame_size}", "xc:none",
        "-stroke", "#ffffff", "-strokewidth", "1", "-fill", "none",
        "-draw", f"circle {int(frame_size/2)},{int(frame_size/2)} "
                 f"{int(frame_size/2+dot_ring+16)},{int(frame_size/2)}",
        *drawing,
        str(target),
    )
    if result.returncode != 0:
        print(f"failed: {target}: {result.stderr.decode().strip()}", file=sys.stderr)
    return result.returncode == 0


def _ring_svg(sweep: float, size: int, radius: float) -> str:
    centre = size / 2
    start = -90.0
    end = start + sweep
    large = 1 if sweep > 180 else 0
    x1 = centre + radius * _cos(start)
    y1 = centre + radius * _sin(start)
    x2 = centre + radius * _cos(end)
    y2 = centre + radius * _sin(end)
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" '
        f'viewBox="0 0 {size} {size}">'
        f'<path d="M {x1:.2f} {y1:.2f} A {radius} {radius} 0 {large} 1 {x2:.2f} {y2:.2f}" '
        f'fill="none" stroke="{SPLASH_GLOW}" stroke-width="9" stroke-linecap="round"/>'
        f'<path d="M {x1:.2f} {y1:.2f} A {radius} {radius} 0 {large} 1 {x2:.2f} {y2:.2f}" '
        'fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round" opacity="0.55"/>'
        "</svg>"
    )


def render_frames(work: Path, theme: Path) -> int:
    frame_size = 160
    dot_ring = frame_size / 2 - 16
    failures = 0

    for index in range(48):
        offset = index / 48 * 360
        if not _dot_ring_frame(offset, frame_size, dot_ring,
                               theme / f"animation-{index + 1:04d}.png"):
            failures += 1

    for index in range(30):
        offset = index / 30 * 360
        if not _dot_ring_frame(offset, frame_size, dot_ring,
                               theme / f"throbber-{index + 1:04d}.png"):
            failures += 1

    for index in range(60):
        sweep = 360 * (index + 1) / 60
        arc = work / "arc.svg"
        arc.write_text(_ring_svg(sweep, frame_size, dot_ring + 16), encoding="utf-8")
        result = run(
            "-background", "none", "-density", "192",
            str(arc), "-resize", f"{frame_size}x{frame_size}",
            str(theme / f"progress-{index + 1:04d}.png"),
        )
        if result.returncode != 0:
            print(f"failed: progress frame {index + 1}", file=sys.stderr)
            failures += 1
    return failures


def render_site(badge: list[bytearray], work: Path) -> int:
    """The favicon and the social card, both from the same mark."""
    failures = 0
    images = REPO / "website" / "assets" / "img"

    write_png(images / "favicon.png", 64, draw_badge(64, ART_GRID))

    badge_png = work / "og-badge.png"
    write_png(badge_png, 360, badge)

    text_png = work / "og-text.png"
    text = run(
        "-size", "760x630", "xc:none",
        "-font", "DejaVu-Sans", "-fill", "#ffffff", "-pointsize", "112",
        "-gravity", "northwest", "-annotate", "+0+205", "Cerasus",
        "-fill", "#a1a7ad", "-pointsize", "30",
        "-annotate", "+6+345", "GNOME \u00b7 immutable \u00b7 black and white",
        str(text_png),
    )
    if text.returncode != 0:
        # A build image without DejaVu keeps the mark and drops the wordmark
        # rather than shipping the old card.
        result = run(
            "-size", "1200x630", "xc:#14181b",
            str(badge_png), "-geometry", "+80+135", "-composite",
            "-quality", "90", str(images / "og.jpg"),
        )
        return failures + (result.returncode != 0)

    result = run(
        "-size", "1200x630", "xc:#14181b",
        str(badge_png), "-geometry", "+80+135", "-composite",
        str(text_png), "-geometry", "+480+0", "-composite",
        "-quality", "90", str(images / "og.jpg"),
    )
    failures += result.returncode != 0
    return failures


def render_dialog_assets(theme: Path) -> int:
    """The password/prompt widgets, white on the splash's own grey."""
    failures = 0

    result = run(
        "-size", "40x40", "xc:none",
        "-stroke", "#ffffff", "-strokewidth", "3.5", "-fill", "none",
        "-draw", "roundrectangle 12,4 28,24 9,9",
        "-stroke", "none", "-fill", "#ffffff",
        "-draw", "roundrectangle 9,17 31,37 5,5",
        str(theme / "lock.png"),
    )
    failures += result.returncode != 0

    result = run(
        "-size", "320x36", "xc:none",
        "-fill", "#2c3035e6", "-stroke", "#565c66", "-strokewidth", "1",
        "-draw", "roundrectangle 0.5,0.5 319.5,35.5 9,9",
        str(theme / "entry.png"),
    )
    failures += result.returncode != 0

    result = run(
        "-size", "12x12", "xc:none",
        "-fill", "#ffffff", "-stroke", "none",
        "-draw", "circle 6,6 6,11",
        str(theme / "bullet.png"),
    )
    failures += result.returncode != 0

    keys = []
    for row in range(3):
        for column in range(5):
            x = 5.0 + column * 5.4
            y = 12.0 + row * 6.0
            keys.append(f"roundrectangle {x:.1f},{y:.1f} {x + 4:.1f},{y + 4:.1f} 1.5,1.5")
    result = run(
        "-size", "36x36", "xc:none",
        "-fill", "#ffffff", "-stroke", "none",
        "-draw", " ".join(keys),
        str(theme / "keyboard.png"),
    )
    failures += result.returncode != 0

    result = run(
        "-size", "24x28", "xc:none",
        "-fill", "#ffffff", "-stroke", "none",
        "-draw", "polygon 12,4 21,15 15,15 15,21 9,21 9,15 3,15",
        "-draw", "roundrectangle 6,23 18,26 1.5,1.5",
        str(theme / "capslock.png"),
    )
    failures += result.returncode != 0

    return failures


def main() -> int:
    if not ART.is_file():
        raise SystemExit(f"error: {ART} is missing")
    grid = parse_braille(ART.read_text(encoding="utf-8"))
    global ART_GRID
    ART_GRID = grid

    failures = 0

    for size in SIZES:
        write_png(
            ICON_ROOT / f"{size}x{size}" / "apps" / "cerasus.png",
            size,
            draw_badge(size, grid),
        )

    for name, (width, height) in PIXMAP_SIZES.items():
        write_pixmap(PIXMAPS / name, width, height)

    for name, (width, height) in WHITE_PIXMAP_SIZES.items():
        write_white_pixmap(PIXMAPS / name, width, height)

    write_png(REPO / "branding" / "cerasus.png", 1024, draw_badge(1024, grid))
    write_png(REPO / "website" / "assets" / "img" / "cerasus.png", 512,
              draw_badge(512, grid))

    with tempfile.TemporaryDirectory() as directory:
        failures += render_site(draw_badge(360, grid), Path(directory))

    theme = PLYMOUTH / "cerasus"
    theme.mkdir(parents=True, exist_ok=True)
    write_png(theme / "watermark.png", 192, draw_mark(192, grid, MARK_MARGIN))

    failures += render_dialog_assets(theme)

    if "--frames" in sys.argv[1:]:
        with tempfile.TemporaryDirectory() as directory:
            failures += render_frames(Path(directory), theme)

    backup_to_spinner(theme)
    print(f"Rendered the Cerasus mark from {ART} ({failures} failure(s))")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
