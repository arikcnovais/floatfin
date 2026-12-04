#!/usr/bin/python3
"""Compose the Floatblue app icons: Flat Remix's artwork, plus the Floatblue mark.

Every icon in the suite is two pictures and nothing else: the Flat Remix icon
that says what the app does, sitting a little low and to the right of centre,
and the real Floatblue logo, whole and uncropped, in the top-left corner. Both
are files that already exist -- the Flat Remix theme's own art, and
files/art/floatblue-logo.png -- so nothing is redrawn here: an app icon cannot
drift away from the theme it sits in, and the badge is the same mark the
launcher, the pixmaps and the website use.

The Flat Remix objects are vendored at 512 in usr/share/floatblue/icons/objects,
rasterised once from the theme's own SVGs, so this script needs no SVG renderer
in the image and every build gets the same pixels.

Only Floatblue's own apps are drawn here. Third-party applications ship their
own icons with their packages and Flatpaks, and those are left alone: an image
that overwrote Bazaar's or Thunderbird's icon would be a fork of someone else's
artwork.
"""

from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ICON_ROOT = HERE.parents[1]
SYSTEM = HERE.parents[5]
REPO = HERE.parents[7]
LOGO = REPO / "files" / "art" / "floatblue-logo.png"
OBJECTS = SYSTEM / "usr" / "share" / "floatblue" / "icons" / "objects"

SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
SIZE = 512

# The mark: whole, in the top-left corner, at 208 of the 512 pixels.
MARK_SIZE = 208
MARK_X = 4
MARK_Y = 4

# The Flat Remix object: nudged right and down from the centre, which leaves the
# corner to the mark and keeps the object the first thing the eye lands on.
OBJECT_SIZE = 332
OBJECT_X = 118
OBJECT_Y = 118

MARK_SHADOW = "#1a2228"
MARK_SHADOW_ALPHA = "0.22"
MARK_SHADOW_BLUR = "0x6"
MARK_SHADOW_OFFSET = "+0+5"

# app id -> the file in usr/share/floatblue/icons/objects, named after the app.
APPS = (
    "io.github.floatblue.Calculator",
    "io.github.floatblue.Clocks",
    "io.github.floatblue.ControlCentre",
    "io.github.floatblue.Material",
    "io.github.floatblue.News",
    "io.github.floatblue.Notes",
    "io.github.floatblue.Tour",
    "io.github.floatblue.WebApps",
)


def magick(*arguments: str) -> None:
    result = subprocess.run(["magick", *arguments], capture_output=True, check=False)
    if result.returncode != 0:
        raise SystemExit(result.stderr.decode().strip() or "ImageMagick failed")


def compose(name: str, work: Path) -> Path:
    """The object, the mark and one tight shadow under the mark."""
    object_art = work / f"{name}-object.png"
    magick(str(OBJECTS / f"{name}.png"), "-resize", f"{OBJECT_SIZE}x{OBJECT_SIZE}",
           str(object_art))

    mark = work / f"{name}-mark.png"
    magick(str(LOGO), "-resize", f"{MARK_SIZE}x{MARK_SIZE}", str(mark))

    shadow = work / f"{name}-shadow.png"
    magick(str(mark), "-fill", MARK_SHADOW, "-colorize", "100",
           "-channel", "A", "-blur", MARK_SHADOW_BLUR,
           "-evaluate", "multiply", MARK_SHADOW_ALPHA, "+channel", str(shadow))

    composed = work / f"{name}.png"
    magick("-size", f"{SIZE}x{SIZE}", "xc:none",
           "(", str(shadow), ")", "-geometry", MARK_SHADOW_OFFSET,
           "-compose", "over", "-composite",
           "(", str(object_art), ")", "-geometry", f"+{OBJECT_X}+{OBJECT_Y}",
           "-compose", "over", "-composite",
           "(", str(mark), ")", "-geometry", f"+{MARK_X}+{MARK_Y}",
           "-compose", "over", "-composite",
           str(composed))
    return composed


def main() -> int:
    if not LOGO.is_file():
        raise SystemExit(f"error: {LOGO} is missing")

    failures = 0
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory)
        for app in APPS:
            name = app.removeprefix("io.github.floatblue.")
            if not (OBJECTS / f"{name}.png").is_file():
                raise SystemExit(
                    f"error: the Flat Remix object for {app} is missing from {OBJECTS}"
                )
            master = compose(name, work)
            for size in SIZES:
                target = ICON_ROOT / f"{size}x{size}" / "apps" / f"{app}.png"
                target.parent.mkdir(parents=True, exist_ok=True)
                result = subprocess.run(
                    ["magick", str(master), "-filter", "Lanczos",
                     "-resize", f"{size}x{size}", str(target)],
                    capture_output=True, check=False,
                )
                if result.returncode != 0:
                    print(f"failed: {target}: {result.stderr.decode().strip()}",
                          file=sys.stderr)
                    failures += 1
    print("failures:", failures)
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
