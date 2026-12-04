#!/usr/bin/python3
"""Render everything Floatblue needs from its one logo.

Floatblue owns exactly one piece of art: ``files/art/floatblue-logo.png``, the
blue roundel with the twin mark. This script copies it to every slot that wants
a brand mark -- the pixmaps GDM and GNOME look up, the launcher icon, the
website, the social card -- and derives the terminal card from the same file.

Nothing here redraws or restyles the logo, and nothing is derived from it with a
threshold or a mask: every slot, including the ones that used to want a white
silhouette for a dark background, gets the roundel as it is. A derived white
mask was what put a torn, transparent logo on GNOME's About panel.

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
    # The white slot: GNOME's About panel and the dark-background consumers ask
    # for this name, and they get the roundel too, not a thresholded mask.
    "fedora_whitelogo_med.png": (300, 125),
    # What gnome-control-center resolves for the logo on its About page.
    "distributor-logo.png": (512, 512),
}
# The icon-theme slot the same About page falls back to.
DISTRIBUTOR_ICON = "distributor-logo"

def run(*arguments: str, stdout: bool = False) -> bytes:
    result = subprocess.run([str(IMAGE), *arguments], capture_output=True, check=False)
    if result.returncode != 0:
        raise SystemExit(result.stderr.decode().strip() or "ImageMagick failed")
    return result.stdout


def mark(path: Path, size: int) -> None:
    """The logo itself, scaled to the slot."""
    path.parent.mkdir(parents=True, exist_ok=True)
    run(str(SOURCE), "-resize", f"{size}x{size}", str(path))


def pixmap(path: Path, width: int, height: int) -> None:
    """The logo centred in a transparent canvas of the slot's own shape."""
    side = max(16, round(min(width, height) * 0.96))
    temporary = path.with_suffix(".mark.png")
    mark(temporary, side)
    run("-size", f"{width}x{height}", "xc:none", str(temporary),
        "-gravity", "center", "-compose", "over", "-composite", str(path))
    temporary.unlink(missing_ok=True)


def ansi_art(columns: int = 26, rows: int = 12) -> str:
    """The logo as coloured half blocks, drawn on the terminal's own background.

    The mark is transparent around the roundel, so a pixel that is transparent
    becomes no escape sequence at all and the terminal's background shows
    through: the card is the blue artwork, not a dark rectangle. A cell uses
    the upper half block with the top pixel as the foreground and the bottom
    pixel as the background, which is how a 24-bit colour terminal doubles its
    vertical resolution.
    """
    width, height = columns, rows * 2
    data = run(str(SOURCE), "-resize", f"{width}x{height}!", "-depth", "8",
               "rgba:-", stdout=True)
    lines = []
    for row in range(rows):
        parts = []
        coloured = False
        for column in range(width):
            top = (row * 2 * width + column) * 4
            bottom = ((row * 2 + 1) * width + column) * 4
            top_rgb, top_alpha = data[top:top + 3], data[top + 3]
            bottom_rgb, bottom_alpha = data[bottom:bottom + 3], data[bottom + 3]
            top_on, bottom_on = top_alpha > 32, bottom_alpha > 32
            if top_on and bottom_on:
                parts.append("\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm\u2580"
                             % (*top_rgb, *bottom_rgb))
            elif top_on:
                parts.append("\x1b[39m\x1b[38;2;%d;%d;%dm\u2580" % (*top_rgb,))
            elif bottom_on:
                parts.append("\x1b[39m\x1b[38;2;%d;%d;%dm\u2584" % (*bottom_rgb,))
            else:
                parts.append(" ")
                continue
            coloured = True
        line = "".join(parts).rstrip()
        lines.append(line + "\x1b[0m" if coloured else line)
    return "\n".join(lines) + "\n"


def main() -> int:
    if not SOURCE.is_file():
        raise SystemExit(f"error: {SOURCE} is missing")

    for size in SIZES:
        mark(ICON_ROOT / f"{size}x{size}" / "apps" / "floatblue.png", size)

    # The About panel asks the icon theme for this name before the pixmap.
    for size in SIZES:
        mark(ICON_ROOT / f"{size}x{size}" / "apps" / f"{DISTRIBUTOR_ICON}.png", size)

    for name, (width, height) in PIXMAP_SIZES.items():
        pixmap(PIXMAPS / name, width, height)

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
    (SHARE / "logo.ansi").write_text(ansi_art(), encoding="utf-8")

    print(f"Rendered the Floatblue mark from {SOURCE.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
