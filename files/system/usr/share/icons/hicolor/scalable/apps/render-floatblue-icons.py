#!/usr/bin/python3
"""Draw the Floatblue app icons: the Floatblue mark, plus the app's object.

Every icon in the suite is one picture: a rounded square in Floatblue's blue,
the object that says what the app does, and the real Floatblue logo as a badge
in the bottom-right corner. The object is drawn flat, in Flat Remix's palette,
so an icon reads as part of the desktop theme; the badge is the same PNG the
launcher, the pixmaps and the website use, so the mark is never redrawn.

Only Floatblue's own apps are drawn here. Third-party applications ship their
own icons with their packages and Flatpaks, and those are left alone: an image
that overwrites Bazaar's or Thunderbird's icon would be a fork of someone
else's artwork.

The drawings are emitted as SVG, rasterised, given one tight shadow, and then
the logo is composited on top before every PNG size is written.
"""

from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ICON_ROOT = HERE.parents[1]
REPO = HERE.parents[7]
LOGO = REPO / "files" / "art" / "floatblue-logo.png"
SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
SIZE = 512

# Paper's palette, sampled from the Flat Remix theme's own SVGs.
FLAT = {
    "body": "#eef2f2",
    "body2": "#dde3e3",
    "metal": "#9ba4ad",
    "ink": "#324d5b",
    "white": "#ffffff",
    "blue": "#0aa6e0",
    "red": "#e1564c",
    "yellow": "#f9de69",
    "green": "#8ec63f",
}

# The tile, and the mark's badge.
TILE_TOP = "#3d8bff"
TILE_BOTTOM = "#1c63d6"
BADGE_CENTRE = 380
BADGE_RADIUS = 74
BADGE_SIZE = 124

SHADOW = "#1a2228"
SHADOW_ALPHA = "0.22"
SHADOW_BLUR = "0x6"
SHADOW_OFFSET = "+0+6"


def glyph_calculator() -> list[tuple[str, str]]:
    drawing = [
        ("body", "rect 58 40 396 428 56"),
        ("metal", "rect 104 92 304 98 18"),
        ("white", "rect 120 108 272 66 10"),
    ]
    for row, y in enumerate((244, 330, 416)):
        for column, x in enumerate((146, 236, 326, 416)):
            colour = "red" if column == 3 else "ink"
            drawing.append((colour, f"rect {x - 32} {y - 32} 64 64 16"))
    return drawing


def glyph_clocks() -> list[tuple[str, str]]:
    return [
        # The bells sit behind the bezel, as they do in Flat Remix's clocks.
        ("blue", "circle 132 156 74"),
        ("blue", "circle 380 156 74"),
        ("blue", "circle 256 292 190"),
        ("white", "circle 256 292 156"),
        ("ink", "line 256 292 256 184 30"),
        ("ink", "line 256 292 336 330 30"),
        ("blue", "circle 256 292 22"),
    ]


def glyph_notes() -> list[tuple[str, str]]:
    drawing = [
        ("yellow", "rect 84 46 344 420 36"),
        ("ink", "rect 84 46 344 58 26"),
        ("red", "line 146 132 146 424 10"),
    ]
    for y, right in ((150, 392), (206, 392), (262, 348), (318, 392), (374, 300)):
        drawing.append(("white" if y == 150 else "metal", f"rect 180 {y} {right - 180} 20 10"))
    return drawing


def glyph_material() -> list[tuple[str, str]]:
    return [
        ("white", "rect 72 96 368 320 48"),
        ("blue", "circle 172 210 44"),
        ("red", "circle 256 210 44"),
        ("yellow", "circle 340 210 44"),
        ("metal", "rect 124 300 264 32 16"),
        ("metal", "rect 124 356 176 32 16"),
    ]


def glyph_control_centre() -> list[tuple[str, str]]:
    # The quick-settings panel: four tiles, two switched on.
    drawing = [("white", "rect 66 96 380 320 44")]
    for x, y, on in ((102, 132, True), (268, 132, False), (102, 284, False), (268, 284, True)):
        drawing.append(("blue" if on else "body2", f"rect {x} {y} 142 112 28"))
        drawing.append(("white" if on else "metal", f"circle {x + 71} {y + 56} 26"))
    return drawing


def glyph_news() -> list[tuple[str, str]]:
    return [
        ("white", "rect 66 76 380 360 28"),
        ("ink", "rect 104 112 304 44 12"),
        ("blue", "rect 104 190 168 152 14"),
        ("red", "rect 296 190 112 28 8"),
        ("metal", "rect 296 238 112 22 8"),
        ("metal", "rect 296 282 84 22 8"),
        ("metal", "rect 296 326 112 16 8"),
        ("metal", "rect 104 372 304 18 8"),
        ("metal", "rect 104 406 220 18 8"),
    ]


def glyph_tour() -> list[tuple[str, str]]:
    return [
        ("white", "circle 256 256 214"),
        ("red", "poly 256 106 322 256 256 230"),
        ("metal", "poly 256 406 190 256 256 282"),
        ("ink", "circle 256 256 22"),
    ]


def glyph_webapps() -> list[tuple[str, str]]:
    return [
        ("white", "rect 62 88 388 336 34"),
        ("blue", "rect 62 88 388 78 34"),
        ("white", "circle 116 127 14"),
        ("white", "circle 158 127 14"),
        ("white", "circle 200 127 14"),
        ("metal", "circle 256 292 106"),
        ("white", "circle 256 292 74"),
        ("metal", "stroke M 256 186 C 316 226 316 358 256 398 16"),
        ("metal", "stroke M 256 186 C 196 226 196 358 256 398 16"),
        ("metal", "line 152 292 360 292 18"),
    ]


GLYPHS = {
    "io.github.floatblue.Calculator": glyph_calculator,
    "io.github.floatblue.Clocks": glyph_clocks,
    "io.github.floatblue.Notes": glyph_notes,
    "io.github.floatblue.Material": glyph_material,
    "io.github.floatblue.ControlCentre": glyph_control_centre,
    "io.github.floatblue.News": glyph_news,
    "io.github.floatblue.Tour": glyph_tour,
    "io.github.floatblue.WebApps": glyph_webapps,
}


def element(role: str, spec: str) -> str:
    kind, _, rest = spec.partition(" ")
    fill = FLAT[role]
    if kind == "rect":
        x, y, w, h, radius = (float(value) for value in rest.split())
        return (
            f'<rect x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" '
            f'rx="{radius:g}" fill="{fill}"/>'
        )
    if kind == "circle":
        cx, cy, r = (float(value) for value in rest.split())
        return f'<circle cx="{cx:g}" cy="{cy:g}" r="{r:g}" fill="{fill}"/>'
    if kind == "line":
        parts = rest.split()
        x1, y1, x2, y2 = (float(value) for value in parts[:4])
        width = float(parts[4]) if len(parts) > 4 else 26.0
        return (
            f'<line x1="{x1:g}" y1="{y1:g}" x2="{x2:g}" y2="{y2:g}" '
            f'stroke="{fill}" stroke-width="{width:g}" stroke-linecap="round"/>'
        )
    if kind == "stroke":
        path, _, width_text = rest.rpartition(" ")
        return (
            f'<path d="{path}" fill="none" stroke="{fill}" '
            f'stroke-width="{float(width_text):g}" stroke-linecap="round" '
            f'stroke-linejoin="round"/>'
        )
    if kind == "poly":
        return f'<polygon points="{rest}" fill="{fill}"/>'
    if kind == "path":
        return f'<path d="{rest}" fill="{fill}"/>'
    raise SystemExit(f"unknown shape: {spec}")


def markup(shapes: list[tuple[str, str]]) -> str:
    body = "".join(element(role, spec) for role, spec in shapes)
    tile = (
        f'<defs><linearGradient id="tile" x1="0" y1="0" x2="0" y2="1">'
        f'<stop offset="0" stop-color="{TILE_TOP}"/>'
        f'<stop offset="1" stop-color="{TILE_BOTTOM}"/></linearGradient></defs>'
        f'<rect x="0" y="0" width="{SIZE}" height="{SIZE}" rx="112" fill="url(#tile)"/>'
    )
    # The object sits a little high and left of centre so the badge has room.
    object_group = f'<g transform="translate(38 26) scale(0.86)">{body}</g>'
    badge = (
        f'<circle cx="{BADGE_CENTRE}" cy="{BADGE_CENTRE}" r="{BADGE_RADIUS}" '
        f'fill="#ffffff"/>'
    )
    return (
        '<?xml version="1.0" encoding="UTF-8"?>'
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
        f'viewBox="0 0 {SIZE} {SIZE}">{tile}{object_group}{badge}</svg>'
    )


def render_master(name: str, shapes: list[tuple[str, str]], work: Path) -> Path:
    source = work / f"{name}.svg"
    source.write_text(markup(shapes), encoding="utf-8")
    artwork = work / f"{name}-art.png"
    result = subprocess.run(
        ["magick", "-background", "none", str(source), "-resize", f"{SIZE}x{SIZE}", str(artwork)],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not render {name}: {result.stderr.decode()}")

    logo = work / f"{name}-logo.png"
    offset = BADGE_CENTRE - BADGE_SIZE // 2
    result = subprocess.run(
        ["magick", str(artwork),
         "(", str(LOGO), "-resize", f"{BADGE_SIZE}x{BADGE_SIZE}", ")",
         "-geometry", f"+{offset}+{offset}", "-compose", "over", "-composite",
         str(logo)],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not place the mark on {name}: {result.stderr.decode()}")

    # One tight shadow under the tile, so it lifts off a flat dock.
    shadow = work / f"{name}-shadow.png"
    subprocess.run(
        ["magick", str(logo), "-fill", SHADOW, "-colorize", "100",
         "-channel", "A", "-blur", SHADOW_BLUR,
         "-evaluate", "multiply", SHADOW_ALPHA, "+channel", str(shadow)],
        capture_output=True, check=False,
    )
    shaded = work / f"{name}.png"
    result = subprocess.run(
        ["magick", "-size", f"{SIZE}x{SIZE}", "xc:none",
         "(", str(shadow), "-geometry", SHADOW_OFFSET, ")",
         "-compose", "over", "-composite",
         str(logo), "-compose", "over", "-composite", str(shaded)],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not assemble {name}: {result.stderr.decode()}")
    return shaded


def main() -> int:
    failures = 0
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory)
        for name, glyph in GLYPHS.items():
            master = render_master(name, glyph(), work)
            for size in SIZES:
                target = ICON_ROOT / f"{size}x{size}" / "apps" / f"{name}.png"
                target.parent.mkdir(parents=True, exist_ok=True)
                result = subprocess.run(
                    ["magick", str(master), "-filter", "Lanczos", "-resize", f"{size}x{size}", str(target)],
                    capture_output=True, check=False,
                )
                if result.returncode != 0:
                    print(f"failed: {target}: {result.stderr.decode().strip()}", file=sys.stderr)
                    failures += 1
    print("failures:", failures)
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
