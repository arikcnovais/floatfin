#!/usr/bin/python3
"""Render the Floatfin dog badge and everything that uses it.

The dog is the only piece of art the project actually owns, so the boot
splash, the pixmaps that stand in for the Fedora logo and the app icons that
do not have a glyph of their own all show the same badge: a near-black disc,
the dog as a white silhouette with its face still readable, and one accent
colour per app so the app grid is not a wall of green.

Run with no arguments to regenerate every PNG; pass --source-only to stop
after the intermediate silhouette.

The silhouette is built from branding/floatfin.png by flood-filling the white
background away at a low fuzz value: the muzzle is almost white too, so a
loose fuzz eats the face.
"""

from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
SYSTEM = HERE.parents[5]
REPO = HERE.parents[7]
BRANDING = REPO / "branding" / "floatfin.png"

ICON_ROOT = SYSTEM / "usr" / "share" / "icons" / "hicolor"
PIXMAPS = SYSTEM / "usr" / "share" / "pixmaps"
PLYMOUTH = SYSTEM / "usr" / "share" / "plymouth" / "themes"

SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
SIZE = 512
DISC = "#23252a"
DOG_ON_DISC = 0.96

# The boot screen is blue, not green. Green is the mark the app grid and the
# wide logo slots use; the splash takes the blue this project already uses for
# the Fedora logo slot, brightened until it reads on a near-black screen. The
# apps keep their own accents either way.
SPLASH_DEEP = "#3d5891"
SPLASH_GLOW = "#6f9bff"
SPLASH_CYAN = "#7fd6d6"
SPLASH_PERIWINKLE = "#b7c8ff"

# The dog badge is only the generic Floatfin mark now: pixmaps, boot splash
# and the icon the dialogs fall back to. Apps have their own glyph icons.
ACCENTS = {
    "floatfin": "#4d7040",
}

# Wide logo slots that desktop files and GDM still ask for by their old name.
# Each one gets its own tint instead of seven identical green badges; the dog
# stays the mark, the colour tells them apart.
PIXMAP_SIZES = {
    "fedora-gdm-logo.png": (175, 85, "#4d7040"),
    "fedora-logo-icon.png": (512, 512, "#6a4f9c"),
    "fedora_logo_med.png": (300, 125, "#2a6a6d"),
    "fedora-logo.png": (500, 204, "#3d5891"),
    "fedora-logo-small.png": (150, 61, "#7a6428"),
    "fedora-logo-sprite.png": (500, 204, "#6b3550"),
    "floatfin.png": (435, 519, "#4d7040"),
}


def run(*arguments: str) -> subprocess.CompletedProcess[bytes]:
    return subprocess.run(["convert", *arguments], capture_output=True, check=False)


def build_silhouette(work: Path) -> Path:
    """Cut the white page away, then lift the fur to white over a dark disc."""
    cleared = work / "dog-cleared.png"
    result = run(
        str(BRANDING),
        "-alpha", "set",
        "-bordercolor", "white", "-border", "1",
        "-fuzz", "3%", "-fill", "none",
        "-draw", "color 0,0 floodfill",
        "-shave", "1x1",
        "-trim", "+repage",
        str(cleared),
    )
    if result.returncode != 0:
        raise SystemExit(f"could not cut the dog out: {result.stderr.decode()}")

    white = work / "dog-white.png"
    # Desaturate nearly to grey, then pull the mid greys up to white so the
    # face survives as a silhouette instead of turning into a flat blob.
    result = run(
        str(cleared),
        "-modulate", "100,30,100",
        "-level", "0%,48%",
        str(white),
    )
    if result.returncode != 0:
        raise SystemExit(f"could not brighten the dog: {result.stderr.decode()}")
    return white


def _tone(accent: str, ratio: float = 0.82) -> str:
    """Mix the accent into the disc colour: a flat Material container tint."""
    def channels(value: str) -> tuple[int, int, int]:
        value = value.lstrip("#")
        return tuple(int(value[index:index + 2], 16) for index in (0, 2, 4))  # type: ignore[return-value]

    base = channels(DISC)
    tint = channels(accent)
    return "#" + "".join(
        f"{round(base[i] + (tint[i] - base[i]) * ratio):02x}" for i in range(3)
    )


def circle_mask(work: Path) -> Path:
    """A hard-edged circle used to recut anything that spills out of the badge."""
    mask = work / "mask.png"
    result = run(
        "-size", f"{SIZE}x{SIZE}", "xc:none",
        "-fill", "white", "-draw", f"circle {int(SIZE/2)},{int(SIZE/2)} {int(SIZE/2)},{SIZE}",
        str(mask),
    )
    if result.returncode != 0:
        raise SystemExit(f"could not draw the mask: {result.stderr.decode()}")
    return mask


def build_disc(work: Path, accent: str) -> Path:
    disc = work / f"disc-{accent.lstrip('#')}.png"
    result = run(
        "-size", f"{SIZE}x{SIZE}", "xc:none",
        "-fill", _tone(accent), "-stroke", "none",
        "-draw", f"circle {int(SIZE/2)},{int(SIZE/2)} {int(SIZE/2)},{SIZE}",
        str(disc),
    )
    if result.returncode != 0:
        raise SystemExit(f"could not draw the disc: {result.stderr.decode()}")
    return disc


def badge(dog: Path, accent: str, work: Path) -> Path:
    """Flat circle plus the dog, clipped so the outside can never show."""
    disc = build_disc(work, accent)
    mask = circle_mask(work)
    dog_px = int(SIZE * DOG_ON_DISC)
    clipped = work / f"dog-clipped-{accent.lstrip('#')}.png"
    result = run(
        str(dog), "-resize", f"{dog_px}x{dog_px}",
        # Bottom-anchored: the portrait is wider than it is tall, so centring
        # it leaves a dead strip under the chin.
        "-background", "none", "-gravity", "south",
        "-extent", f"{SIZE}x{SIZE}",
        # DstIn keeps the dog's own transparency and only drops what falls
        # outside the circle; a plain opacity copy would paint the empty
        # corners of the image black inside the badge.
        str(mask), "-compose", "DstIn", "-composite",
        str(clipped),
    )
    if result.returncode != 0:
        raise SystemExit(f"could not clip the dog: {result.stderr.decode()}")

    out = work / f"badge-{accent.lstrip('#')}.png"
    result = run(
        str(disc), "-gravity", "south", str(clipped), "-composite", str(out)
    )
    if result.returncode != 0:
        raise SystemExit(f"could not composite the badge: {result.stderr.decode()}")
    return out


def render_badge_sizes(badge_png: Path, name: str) -> int:
    failures = 0
    for size in SIZES:
        target = ICON_ROOT / f"{size}x{size}" / "apps" / f"{name}.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        result = run(str(badge_png), "-resize", f"{size}x{size}", str(target))
        if result.returncode != 0:
            print(f"failed: {target}: {result.stderr.decode().strip()}", file=sys.stderr)
            failures += 1
    return failures


def render_pixmaps(dog: Path, work: Path) -> int:
    failures = 0
    badges: dict[str, Path] = {}
    for name, (width, height, accent) in PIXMAP_SIZES.items():
        target = PIXMAPS / name
        if accent not in badges:
            badges[accent] = badge(dog, accent, work)
        side = max(16, int(min(width, height) * 0.96))
        sized = work / f"pixmap-{name}-{side}.png"
        run(str(badges[accent]), "-resize", f"{side}x{side}", str(sized))
        result = run(
            "-size", f"{width}x{height}", "xc:none",
            "-gravity", "center",
            "(", str(sized), ")",
            "-composite",
            str(target),
        )
        if result.returncode != 0:
            print(f"failed: {target}: {result.stderr.decode().strip()}", file=sys.stderr)
            failures += 1
    return failures


def backup_to_spinner(theme: Path) -> None:
    """Keep a readable copy of the splash in the spinner theme.

    If the floatfin theme directory is ever damaged, selecting `spinner`
    (the shipped fallback) still shows the same art instead of a black screen.
    Every asset is copied, not just the frames: the spinner fallback is only
    useful if it is also complete enough for the plugin to load it.
    """
    import shutil

    target = PLYMOUTH / "spinner"
    target.mkdir(parents=True, exist_ok=True)
    for asset in sorted(theme.glob("*.png")):
        shutil.copy2(asset, target / asset.name)

    text = (theme / "floatfin.plymouth").read_text(encoding="utf-8")
    text = text.replace(
        "ImageDir=/usr/share/plymouth/themes/floatfin",
        "ImageDir=/usr/share/plymouth/themes/spinner",
    )
    text = text.replace("Name=Floatfin\n", "Name=Floatfin (backup)\n")
    text = text.replace(
        "Description=A dark splash", "Description=Backup copy of the Floatfin splash"
    )
    (target / "spinner.plymouth").write_text(text, encoding="utf-8")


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
        "-draw", f"circle {int(frame_size/2)},{int(frame_size/2)} {int(frame_size/2+dot_ring+16)},{int(frame_size/2)}",
        *drawing,
        str(target),
    )
    if result.returncode != 0:
        print(f"failed: {target}: {result.stderr.decode().strip()}", file=sys.stderr)
    return result.returncode == 0


def render_dialog_assets(theme: Path) -> int:
    """The password/prompt widgets, in our own palette.

    The two-step plugin loads lock.png before it shows anything at all and
    ply_entry_load() insists on entry.png and bullet.png, so a theme without
    them is thrown away and plymouth shows its text splash instead: the grey
    screen with three dots. Fedora's spinner theme ships the same set (plus
    keyboard.png and capslock.png, which the plugin treats as optional), which
    is why this theme now does too.
    """
    failures = 0

    # Body over the shackle, so the round outline is hidden where it meets it.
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


def render_plymouth(badge_png: Path, work: Path) -> int:
    """Boot splash art: watermark, a material ring of dots and a progress ring."""
    theme = PLYMOUTH / "floatfin"
    theme.mkdir(parents=True, exist_ok=True)

    watermark = theme / "watermark.png"
    result = run(str(badge_png), "-resize", "192x192", str(watermark))
    if result.returncode != 0:
        return 1

    # The spinner is a ring of dots with a comet tail, in the Floatfin palette
    # rather than one flat colour.
    frame_size = 160
    dot_ring = frame_size / 2 - 16
    frames = 48
    for index in range(frames):
        offset = index / frames * 360
        if not _dot_ring_frame(
            offset, frame_size, dot_ring, theme / f"animation-{index + 1:04d}.png"
        ):
            return 1

    # The boot spinner is the same ring turning on its own. It has to exist as
    # throbber-*: two-step runs the throbber for the whole boot, while the
    # progress ring only advances when the boot actually reports a percentage.
    throbber_frames = 30
    for index in range(throbber_frames):
        offset = index / throbber_frames * 360
        if not _dot_ring_frame(
            offset, frame_size, dot_ring, theme / f"throbber-{index + 1:04d}.png"
        ):
            return 1

    # Updates and upgrades get a ring that fills, so a long install shows how
    # far along it is instead of a spinner that never changes.
    steps = 60
    for index in range(steps):
        sweep = 360 * (index + 1) / steps
        arc = work / "arc.svg"
        arc.write_text(_ring_svg(sweep, frame_size, dot_ring + 16), encoding="utf-8")
        result = run(
            "-background", "none", "-density", "192",
            str(arc), "-resize", f"{frame_size}x{frame_size}",
            str(theme / f"progress-{index + 1:04d}.png"),
        )
        if result.returncode != 0:
            print(f"failed: progress frame {index}", file=sys.stderr)
            return 1
    return 0


def _cos(degrees: float) -> float:
    import math

    return math.cos(math.radians(degrees))


def _sin(degrees: float) -> float:
    import math

    return math.sin(math.radians(degrees))


def _ring_svg(sweep: float, size: int, radius: float) -> str:
    """A ring arc from the top, clockwise, as an SVG path."""
    import math

    centre = size / 2
    start = -90.0
    end = start + sweep
    large = 1 if sweep > 180 else 0
    x1 = centre + radius * math.cos(math.radians(start))
    y1 = centre + radius * math.sin(math.radians(start))
    x2 = centre + radius * math.cos(math.radians(end))
    y2 = centre + radius * math.sin(math.radians(end))
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" '
        f'viewBox="0 0 {size} {size}">'
        f'<path d="M {x1:.2f} {y1:.2f} A {radius} {radius} 0 {large} 1 {x2:.2f} {y2:.2f}" '
        f'fill="none" stroke="{SPLASH_GLOW}" stroke-width="9" stroke-linecap="round"/>'
        f'<path d="M {x1:.2f} {y1:.2f} A {radius} {radius} 0 {large} 1 {x2:.2f} {y2:.2f}" '
        'fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round" opacity="0.55"/>'
        "</svg>"
    )


def main() -> int:
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory)
        dog = build_silhouette(work)
        if "--source-only" in sys.argv[1:]:
            target = HERE / "dog-white.png"
            target.write_bytes(dog.read_bytes())
            print(target)
            return 0

        failures = 0
        for name, accent in ACCENTS.items():
            failures += render_badge_sizes(badge(dog, accent, work), name)

        failures += render_pixmaps(dog, work)

        # Same badge for the splash watermark and for the theme watermark the
        # old spinner theme already overrode.
        # The splash badge is blue while the app mark stays green: the boot
        # screen should look like the distribution, not like its icon.
        splash = badge(dog, SPLASH_DEEP, work)
        failures += render_plymouth(splash, work)
        failures += render_dialog_assets(PLYMOUTH / "floatfin")
        backup_to_spinner(PLYMOUTH / "floatfin")

        print("failures:", failures)
        return 1 if failures else 0

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
