#!/usr/bin/python3
"""Render everything Floatblue needs from its one logo.

Floatblue owns exactly one piece of art: ``files/art/floatblue-logo.png``, the
blue roundel with the twin mark. This script copies it to every slot that wants
a brand mark -- the pixmaps GDM and GNOME look up, the launcher icon, the
website, the social card -- and derives the terminal card from the same file.

Nothing here redraws or restyles the logo: the only thing derived from it is the
white shape of the mark, which is what the terminal card and the pixmap slots on
a dark background need.

App icons are not drawn here. Each Floatblue app keeps the Flat Remix style icon
that shows what it does (a notebook, a calculator, a clock), drawn by
render-floatblue-icons.py; this script only renders the distribution mark.
"""

from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
SYSTEM = HERE.parents[5]
REPO = HERE.parents[7]

SOURCE = REPO / "files" / "art" / "floatblue-logo.png"
ICON_ROOT = SYSTEM / "usr" / "share" / "icons" / "hicolor"
PIXMAPS = SYSTEM / "usr" / "share" / "pixmaps"
SHARE = SYSTEM / "usr" / "share" / "floatblue"
IMAGE = Path(shutil.which("magick") or shutil.which("convert") or "magick")

SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
# The wide slots Fedora, GDM and the About dialogs still ask for by name. The
# logo keeps its aspect ratio and is centred in each one.
PIXMAP_SIZES = {
    "floatblue.png": (512, 512),
    "fedora-gdm-logo.png": (175, 85),
    "fedora-logo-icon.png": (512, 512),
    "fedora_logo_med.png": (300, 125),
    "fedora-logo.png": (500, 204),
    "fedora-logo-small.png": (150, 61),
    "fedora-logo-sprite.png": (500, 204),
}
WHITE_PIXMAP_SIZES = {"fedora_whitelogo_med.png": (300, 125)}

# Braille cell: bit -> (column, row) inside the 2x4 cell.
DOTS = {
    0x01: (0, 0), 0x02: (0, 1), 0x04: (0, 2), 0x40: (0, 3),
    0x08: (1, 0), 0x10: (1, 1), 0x20: (1, 2), 0x80: (1, 3),
}


def run(*arguments: str, stdout: bool = False) -> bytes:
    result = subprocess.run([str(IMAGE), *arguments], capture_output=True, check=False)
    if result.returncode != 0:
        raise SystemExit(result.stderr.decode().strip() or "ImageMagick failed")
    return result.stdout


def mask_arguments(width: int, height: int) -> list[str]:
    """The white mark as a black-and-white image, at the size asked for.

    The mark sits in the middle of the roundel and the roundel's rim is bright
    enough to survive a plain threshold, so the outer 16% is cropped first.
    """
    return [
        str(SOURCE), "-resize", f"{width * 2}x{height * 2}!", "-gravity",
        "center", "-crop", "84%x84%+0+0", "+repage", "-resize",
        f"{width}x{height}!", "-colorspace", "gray", "-threshold", "92%",
        "-morphology", "Open", "Diamond:1",
    ]


def mark(path: Path, size: int, white: bool = False) -> None:
    """The logo itself, or just the white mark inside it.

    The mark is the only part of the picture whose red channel is bright: the
    roundel behind it is blue. Separating that channel isolates the shape
    without redrawing anything.
    """
    path.parent.mkdir(parents=True, exist_ok=True)
    if white:
        run(*mask_arguments(size, size), "-transparent", "black", str(path))
    else:
        run(str(SOURCE), "-resize", f"{size}x{size}", str(path))


def pixmap(path: Path, width: int, height: int, white: bool = False) -> None:
    """The logo centred in a transparent canvas of the slot's own shape."""
    side = max(16, round(min(width, height) * 0.96))
    temporary = path.with_suffix(".mark.png")
    mark(temporary, side, white=white)
    run("-size", f"{width}x{height}", "xc:none", str(temporary),
        "-gravity", "center", "-compose", "over", "-composite", str(path))
    temporary.unlink(missing_ok=True)


def braille_art(columns: int = 26, rows: int = 11) -> str:
    """The white mark as braille dots: 2x4 pixels per character."""
    width, height = columns * 2, rows * 4
    data = run(*mask_arguments(width, height), "-depth", "8", "gray:-",
               stdout=True)
    lines = []
    for row in range(rows):
        line = []
        for column in range(columns):
            code = 0
            for bit, (x, y) in DOTS.items():
                if data[(row * 4 + y) * width + column * 2 + x] > 96:
                    code |= bit
            line.append(chr(0x2800 + code))
        lines.append("".join(line).rstrip())
    return "\n".join(lines) + "\n"


def ansi_art(columns: int = 26, rows: int = 12) -> str:
    """The logo as coloured half blocks: the card is the real artwork."""
    width, height = columns, rows * 2
    data = run(str(SOURCE), "-resize", f"{width}x{height}!", "-background",
               "#0b1220", "-alpha", "remove", "-alpha", "off", "-depth", "8",
               "rgb:-", stdout=True)
    lines = []
    for row in range(rows):
        parts = []
        for column in range(width):
            top = (row * 2 * width + column) * 3
            bottom = ((row * 2 + 1) * width + column) * 3
            parts.append(
                "\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm\u2580"
                % (*data[top:top + 3], *data[bottom:bottom + 3])
            )
        lines.append("".join(parts) + "\x1b[0m")
    return "\n".join(lines) + "\n"


def main() -> int:
    if not SOURCE.is_file():
        raise SystemExit(f"error: {SOURCE} is missing")

    for size in SIZES:
        mark(ICON_ROOT / f"{size}x{size}" / "apps" / "floatblue.png", size)

    for name, (width, height) in PIXMAP_SIZES.items():
        pixmap(PIXMAPS / name, width, height)

    for name, (width, height) in WHITE_PIXMAP_SIZES.items():
        pixmap(PIXMAPS / name, width, height, white=True)

    mark(REPO / "branding" / "floatblue.png", 1024)
    mark(REPO / "website" / "assets" / "img" / "floatblue.png", 512)
    mark(REPO / "website" / "assets" / "img" / "favicon.png", 64)

    # Social card: the logo, the name and the one-line description.
    card = REPO / "website" / "assets" / "img" / "og.jpg"
    badge = card.with_suffix(".logo.png")
    mark(badge, 360)
    run("-size", "1200x630", "xc:#0b1220", str(badge),
        "-geometry", "+80+135", "-composite",
        "-font", "DejaVu-Sans", "-fill", "#ffffff", "-pointsize", "112",
        "-gravity", "northwest", "-annotate", "+510+235", "Floatblue",
        "-fill", "#8fb4ff", "-pointsize", "30",
        "-annotate", "+516+360", "security-first Fedora  -  GNOME",
        "-quality", "90", str(card))
    badge.unlink(missing_ok=True)

    SHARE.mkdir(parents=True, exist_ok=True)
    (SHARE / "ascii.txt").write_text(braille_art(), encoding="utf-8")
    (SHARE / "logo.ansi").write_text(ansi_art(), encoding="utf-8")

    print(f"Rendered the Floatblue mark from {SOURCE.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
