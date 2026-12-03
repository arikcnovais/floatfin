#!/usr/bin/python3
"""Draw the Cerasus app icons in Surpa's hand.

Surpa is Paper with Surfn's shapes, and an icon in that set is the object
itself, not a badge: the calculator is a calculator, the envelope is an
envelope, and the artwork runs almost to the edge of its 512 canvas with a
generous corner radius. Everything is filled flat - no gradients - and the only
depth is a tight, low-opacity shadow under the whole drawing, enough to lift the
object off a flat dock without turning into a lighting effect.

The palette is Paper's, sampled from the theme's own SVG files: a cool off-white
body (#eef2f2), a slate ink (#324d5b), a warm grey metal for screens and tracks,
and a small set of flat accents - blue #0aa6e0, red #e1564c, yellow #f9de69,
green #8ec63f. Each icon uses the ink plus at most two accents, which is what
keeps a set of 13 looking like a set.

The cherry mark (pixmaps, boot splash, the generic Cerasus icon) stays black
and white and is rendered by render-cerasus-art.py instead: a logo is not an
app icon.

The drawings are emitted as SVG so librsvg can anti-alias them properly, then
rasterised to each PNG the theme needs with the shadow composited behind.
"""

from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ICON_ROOT = HERE.parents[1]
SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
SIZE = 512

# Every fill, stroke and detail is one of these, straight from Paper's SVGs.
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

# The one shadow in the set: a blurred copy of the whole silhouette, nudged down
# and kept faint, so the flat colour stays flat.
SHADOW = "#1a2228"
SHADOW_ALPHA = "0.22"
SHADOW_BLUR = "0x6"
SHADOW_OFFSET = "+0+6"

# The same drawing is installed under both names an app can carry: the Flatpak
# application ID that the store exports, and the plain name a Fedora RPM uses
# in its desktop entry.
ALIASES = {
    "thunderbird": "org.mozilla.Thunderbird",
    "bazaar": "io.github.kolunmi.Bazaar",
}


def glyph_calculator() -> list[tuple[str, str]]:
    drawing = [
        ("body", "rect 58 40 396 428 56"),
        ("metal", "rect 104 92 304 98 18"),
        ("white", "rect 120 108 272 66 10"),
    ]
    for row, y in enumerate((244, 330, 416)):
        for column, x in enumerate((146, 236, 326, 416)):
            colour = "red" if column == 3 else "ink"
            drawing.append((colour, f"rect {x-32} {y-32} 64 64 16"))
    return drawing


def glyph_clocks() -> list[tuple[str, str]]:
    drawing = [
        # The two bells sit behind the bezel, as they do in Surpa's clocks.
        ("blue", "circle 132 156 74"),
        ("blue", "circle 380 156 74"),
        ("blue", "circle 256 292 190"),
        ("white", "circle 256 292 156"),
        ("ink", "line 256 292 256 184 30"),
        ("ink", "line 256 292 336 330 30"),
        ("blue", "circle 256 292 22"),
    ]
    return drawing


def glyph_notes() -> list[tuple[str, str]]:
    drawing = [
        ("yellow", "rect 84 46 344 420 36"),
        ("ink", "rect 84 46 344 58 26"),
        ("red", "line 146 132 146 424 10"),
    ]
    for y, right in ((150, 392), (206, 392), (262, 348), (318, 392), (374, 300)):
        drawing.append(("white" if y == 150 else "metal", f"rect 180 {y} {right - 180} 20 10"))
    return drawing


def glyph_bazaar() -> list[tuple[str, str]]:
    return [
        ("ink", "stroke M 178 208 C 178 110 334 110 334 208 26"),
        ("body", "rect 96 172 320 292 44"),
        ("blue", "rect 96 172 320 68 44"),
        ("white", "rect 232 274 48 66 10"),
        ("white", "poly 256 388 194 316 318 316"),
    ]


def glyph_refine() -> list[tuple[str, str]]:
    drawing = []
    for y, knob, colour in ((148, 330, "blue"), (256, 206, "white"), (364, 300, "white")):
        drawing.append(("body", f"rect 78 {y-16} 356 32 16"))
        drawing.append(("ink", f"circle {knob} {y} 40"))
        drawing.append((colour, f"circle {knob} {y} 26"))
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
    # The quick-settings panel: four tiles, two switched on. That is the thing
    # the app is, and it keeps the icon apart from Refine's slider stack.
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


def glyph_goverlay() -> list[tuple[str, str]]:
    return [
        ("body2", "rect 68 128 236 172 34"),
        ("white", "rect 192 200 252 208 38"),
        ("blue", "stroke M 234 358 288 302 336 332 400 248 22"),
        ("metal", "rect 234 376 176 16 8"),
    ]


def glyph_lutris() -> list[tuple[str, str]]:
    return [
        ("body", "rect 72 162 368 204 102"),
        ("ink", "rect 148 246 80 26 12"),
        ("ink", "rect 175 219 26 80 12"),
        ("red", "circle 348 240 32"),
        ("blue", "circle 400 302 26"),
        ("metal", "circle 286 302 26"),
    ]


def glyph_thunderbird() -> list[tuple[str, str]]:
    return [
        ("white", "rect 76 146 360 262 36"),
        ("blue", "stroke M 92 176 256 306 420 176 26"),
    ]


GLYPHS = {
    "io.github.cerasus.Calculator": glyph_calculator,
    "io.github.cerasus.Clocks": glyph_clocks,
    "io.github.cerasus.Notes": glyph_notes,
    "io.github.kolunmi.Bazaar": glyph_bazaar,
    "page.tesk.Refine": glyph_refine,
    "io.github.cerasus.Material": glyph_material,
    "io.github.cerasus.ControlCentre": glyph_control_centre,
    "io.github.cerasus.News": glyph_news,
    "io.github.cerasus.Tour": glyph_tour,
    "io.github.cerasus.WebApps": glyph_webapps,
    "io.github.benjamimgois.goverlay": glyph_goverlay,
    "net.lutris.Lutris": glyph_lutris,
    "org.mozilla.Thunderbird": glyph_thunderbird,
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
            f'stroke="{FLAT[role]}" stroke-width="{width:g}" stroke-linecap="round"/>'
        )
    if kind == "stroke":
        path, _, width_text = rest.rpartition(" ")
        return (
            f'<path d="{path}" fill="none" stroke="{FLAT[role]}" '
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
    return (
        '<?xml version="1.0" encoding="UTF-8"?>'
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
        f'viewBox="0 0 {SIZE} {SIZE}">{body}</svg>'
    )


def render_master(name: str, shapes: list[tuple[str, str]], work: Path) -> Path:
    source = work / f"{name}.svg"
    source.write_text(markup(shapes), encoding="utf-8")
    master = work / f"{name}.png"
    result = subprocess.run(
        ["magick", "-background", "none", str(source), "-resize", f"{SIZE}x{SIZE}", str(master)],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not render {name}: {result.stderr.decode()}")

    # A blurred copy of the silhouette, tinted and nudged down, goes behind it.
    shadow = work / f"{name}-shadow.png"
    result = subprocess.run(
        [
            "magick", str(master),
            "-fill", SHADOW, "-colorize", "100",
            "-channel", "A", "-blur", SHADOW_BLUR,
            "-evaluate", "multiply", SHADOW_ALPHA, "+channel",
            str(shadow),
        ],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not shade {name}: {result.stderr.decode()}")

    shaded = work / f"{name}-shaded.png"
    result = subprocess.run(
        [
            "magick", "-size", f"{SIZE}x{SIZE}", "xc:none",
            "(", str(shadow), "-geometry", SHADOW_OFFSET, ")",
            "-compose", "over", "-composite",
            str(master), "-compose", "over", "-composite",
            str(shaded),
        ],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not assemble {name}: {result.stderr.decode()}")
    return shaded


def main() -> int:
    failures = 0
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory)
        targets = dict(GLYPHS)
        for alias, canonical in ALIASES.items():
            if canonical in GLYPHS:
                targets[alias] = GLYPHS[canonical]
        for name, glyph in targets.items():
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
