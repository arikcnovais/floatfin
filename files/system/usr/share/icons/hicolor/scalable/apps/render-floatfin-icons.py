#!/usr/bin/python3
"""Draw the Floatfin app icons.

These are flat Material circles with one accent colour per app, but the glyphs
inside are drawn as small physical objects: an off-white calculator body, a
clock face, a bound notebook, a shopping bag. Each glyph gets a soft drop
shadow and a lighter top edge, which is the semi-skeuomorphic part; there are
no gradients, so the icon still sits flat next to Material icons.

The dog badge (pixmaps, boot splash, the generic Floatfin icon) is rendered by
render-floatfin-art.py instead.

ImageMagick does the compositing because the drop shadow needs a blur the SVG
renderer on this image does not support.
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
RIM = 4

BODY = "#f3ecdf"        # the physical object
BODY_TOP = "#fffaf0"    # its lit edge
INK = "#20222a"         # markings on the object
SHADOW = "#0d0e11"

# tone: flat tinted disc, accent: the app's colour, second: a supporting hue.
STYLES = {
    "io.github.floatfin.Calculator": dict(tone="#4a3a14", accent="#f2c76e", second="#8fd3c9"),
    "io.github.floatfin.Clocks": dict(tone="#123c3e", accent="#7fd6d6", second="#f2c76e"),
    "io.github.floatfin.Notes": dict(tone="#1d2f52", accent="#9fb8f7", second="#f2c76e"),
    "io.github.kolunmi.Bazaar": dict(tone="#33235a", accent="#c9a7ff", second="#7fd6d6"),
    "page.tesk.Refine": dict(tone="#23402a", accent="#a9d18e", second="#c9a7ff"),
    "io.github.floatfin.Material": dict(tone="#2b2140", accent="#c3a9ec", second="#a9d18e"),
    "io.github.floatfin.ControlCentre": dict(tone="#40261a", accent="#f0a878", second="#7fd6d6"),
    "io.github.floatfin.News": dict(tone="#421f30", accent="#f298b4", second="#f2c76e"),
    "io.github.floatfin.Tour": dict(tone="#232244", accent="#aab0f5", second="#a9d18e"),
    "io.github.floatfin.WebApps": dict(tone="#10382f", accent="#83d0bd", second="#c9a7ff"),
    "io.github.benjamimgois.goverlay": dict(tone="#12303f", accent="#8ec5e8", second="#a9d18e"),
    "net.lutris.Lutris": dict(tone="#3d2a12", accent="#e8c07a", second="#7fd6d6"),
    "org.mozilla.Thunderbird": dict(tone="#16324f", accent="#7fb2f0", second="#f2c76e"),
}

# The same drawing is installed under both names an app can carry: the Flatpak
# application ID that the store exports, and the plain name a Fedora RPM uses
# in its desktop entry. Both resolve through the icon theme, so the dock and
# the app grid look the same whichever way the app was installed.
ALIASES = {
    "thunderbird": "org.mozilla.Thunderbird",
    "bazaar": "io.github.kolunmi.Bazaar",
}


def glyph_calculator() -> list[tuple[str, str]]:
    drawing = [
        ("body", "roundrectangle 118,88 394,430 42,42"),
        ("ink", "roundrectangle 148,124 364,196 18,18"),
        ("accent", "roundrectangle 158,134 354,186 12,12"),
    ]
    for row, y in enumerate((228, 300, 372)):
        for column, x in enumerate((168, 256, 344)):
            colour = "second" if (row, column) == (2, 1) else "ink"
            drawing.append((colour, f"circle {x},{y} {x+27},{y}"))
    return drawing


def glyph_clocks() -> list[tuple[str, str]]:
    drawing = [("body", "circle 256,256 256,96")]
    for angle in range(0, 360, 30):
        import math

        x1 = 256 + 132 * math.sin(math.radians(angle))
        y1 = 256 - 132 * math.cos(math.radians(angle))
        x2 = 256 + 112 * math.sin(math.radians(angle))
        y2 = 256 - 112 * math.cos(math.radians(angle))
        drawing.append(("ink", f"line {x1:.0f},{y1:.0f} {x2:.0f},{y2:.0f}"))
    drawing += [
        ("ink", "line 256,256 256,166"),
        ("ink", "line 256,256 328,296"),
        ("accent", "line 256,256 256,286"),
        ("accent", "circle 256,256 268,256"),
    ]
    return drawing


def glyph_notes() -> list[tuple[str, str]]:
    drawing = [
        ("body", "roundrectangle 124,74 388,438 26,26"),
        ("ink", "roundrectangle 124,74 156,438 0,0"),
    ]
    for y in (140, 206, 272, 338):
        colour = "accent" if y == 206 else "ink"
        drawing.append((colour, f"roundrectangle 182,{y} 350,{y+16} 8,8"))
    drawing.append(("accent", "circle 216,395 228,395"))
    return drawing


def glyph_bazaar() -> list[tuple[str, str]]:
    return [
        ("body", "roundrectangle 136,190 376,428 34,34"),
        ("accent", "roundrectangle 136,190 376,240 34,34"),
        ("second", "path 'M 196,214 C 196,132 316,132 316,214'"),
        ("second", "circle 256,330 292,330"),
    ]


def glyph_thunderbird() -> list[tuple[str, str]]:
    # An envelope with the bird sitting on it: the two things the app is, in a
    # shape that still reads as mail at 16 px.
    return [
        ("body", "roundrectangle 92,214 420,430 30,30"),
        ("ink", "path 'M 92,238 L 256,346 L 420,238'"),
        ("accent", "pathf 'M 256,150 C 320,150 366,196 366,254 C 366,300 330,318 296,318 L 216,318 C 182,318 146,300 146,254 C 146,196 192,150 256,150 Z'"),
        ("accent", "pathf 'M 300,238 L 372,286 L 300,300 Z'"),
        ("second", "pathf 'M 232,262 L 268,262 L 250,300 Z'"),
        ("ink", "circle 214,228 226,228"),
        ("ink", "circle 290,228 302,228"),
    ]


def glyph_refine() -> list[tuple[str, str]]:
    drawing = []
    for y, knob in ((150, 316), (256, 196), (362, 276)):
        drawing.append(("body", f"roundrectangle 112,{y-14} 400,{y+14} 14,14"))
        drawing.append(("accent", f"circle {knob},{y} {knob+34},{y}"))
        drawing.append(("ink", f"circle {knob},{y} {knob+13},{y}"))
    return drawing


def glyph_material() -> list[tuple[str, str]]:
    return [
        ("body", "roundrectangle 110,140 402,404 34,34"),
        ("accent", "circle 190,214 232,214"),
        ("second", "circle 256,214 298,214"),
        ("accent", "circle 322,214 364,214"),
        ("ink", "roundrectangle 150,286 362,318 16,16"),
        ("ink", "roundrectangle 150,348 288,376 14,14"),
    ]


def glyph_control_centre() -> list[tuple[str, str]]:
    drawing = []
    for y, knob, colour in ((150, 320, "accent"), (256, 208, "second"), (362, 300, "accent")):
        drawing.append(("body", f"roundrectangle 112,{y-26} 400,{y+26} 26,26"))
        drawing.append(("ink", f"circle 112,{y} 164,{y}"))
        drawing.append(("ink", f"circle 348,{y} 400,{y}"))
        drawing.append((colour, f"circle {knob},{y} {knob+30},{y}"))
    return drawing


def glyph_news() -> list[tuple[str, str]]:
    return [
        ("body", "roundrectangle 118,118 394,404 24,24"),
        ("accent", "roundrectangle 118,118 394,166 24,24"),
        ("ink", "roundrectangle 154,196 246,196 0,0"),
        ("ink", "roundrectangle 154,196 246,290 10,10"),
        ("ink", "roundrectangle 154,316 358,338 11,11"),
        ("ink", "roundrectangle 154,356 316,378 11,11"),
        ("second", "roundrectangle 274,196 358,290 10,10"),
    ]


def glyph_tour() -> list[tuple[str, str]]:
    return [
        ("body", "circle 256,256 256,104"),
        ("ink", "circle 256,256 272,256"),
        ("accent", "pathf 'M 256,140 L 300,300 L 256,272 L 212,300 Z'"),
        ("second", "circle 256,256 268,256"),
    ]


def glyph_webapps() -> list[tuple[str, str]]:
    return [
        ("body", "roundrectangle 106,130 406,394 30,30"),
        ("accent", "roundrectangle 106,130 406,186 30,30"),
        ("ink", "circle 138,158 152,158"),
        ("ink", "circle 172,158 186,158"),
        ("ink", "circle 206,158 220,158"),
        ("second", "circle 256,292 256,206"),
        ("ink", "line 196,292 316,292"),
        ("ink", "path 'M 256,206 C 300,238 300,346 256,378'"),
        ("ink", "path 'M 256,206 C 212,238 212,346 256,378'"),
    ]


def glyph_goverlay() -> list[tuple[str, str]]:
    return [
        ("body", "roundrectangle 96,150 306,306 26,26"),
        ("accent", "roundrectangle 186,216 396,372 26,26"),
        ("ink", "roundrectangle 214,256 366,282 12,12"),
        ("ink", "roundrectangle 214,306 330,332 12,12"),
    ]


def glyph_lutris() -> list[tuple[str, str]]:
    return [
        ("body", "pathf 'M 154,196 L 358,196 A 62,62 0 0 1 418,268 L 406,320 A 44,44 0 0 1 330,340 L 312,320 L 200,320 L 182,340 A 44,44 0 0 1 106,320 L 94,268 A 62,62 0 0 1 154,196 Z'"),
        ("ink", "circle 186,268 204,268"),
        ("accent", "circle 256,222 274,222"),
        ("second", "circle 330,252 346,252"),
        ("ink", "roundrectangle 284,286 348,304 9,9"),
    ]


GLYPHS = {
    "io.github.floatfin.Calculator": glyph_calculator,
    "io.github.floatfin.Clocks": glyph_clocks,
    "io.github.floatfin.Notes": glyph_notes,
    "io.github.kolunmi.Bazaar": glyph_bazaar,
    "page.tesk.Refine": glyph_refine,
    "io.github.floatfin.Material": glyph_material,
    "io.github.floatfin.ControlCentre": glyph_control_centre,
    "io.github.floatfin.News": glyph_news,
    "io.github.floatfin.Tour": glyph_tour,
    "io.github.floatfin.WebApps": glyph_webapps,
    "io.github.benjamimgois.goverlay": glyph_goverlay,
    "net.lutris.Lutris": glyph_lutris,
    "org.mozilla.Thunderbird": glyph_thunderbird,
}


def colors_for(style: dict[str, str]) -> dict[str, str]:
    return {
        "body": BODY,
        "top": BODY_TOP,
        "ink": INK,
        "accent": style["accent"],
        "second": style["second"],
    }


def draw_layer(path: Path, shapes: list[tuple[str, str]], palette: dict[str, str], *, flat: str | None = None) -> None:
    arguments = ["-size", f"{SIZE}x{SIZE}", "xc:none", "-stroke", "none"]
    for role, shape in shapes:
        colour = flat or palette[role]
        arguments += ["-fill", colour]
        if shape.startswith("line "):
            arguments += ["-stroke", colour, "-strokewidth", "26", "-draw", shape, "-stroke", "none"]
        elif shape.startswith("pathf "):
            arguments += ["-draw", "path " + shape[6:]]
        elif shape.startswith("path "):
            arguments += ["-stroke", colour, "-strokewidth", "30", "-draw", shape, "-stroke", "none"]
        else:
            arguments += ["-draw", shape]
    arguments.append(str(path))
    result = subprocess.run(["convert", *arguments], capture_output=True, check=False)
    if result.returncode != 0:
        raise SystemExit(f"could not draw {path.name}: {result.stderr.decode()}")


def build(name: str, shapes: list[tuple[str, str]], style: dict[str, str], work: Path) -> Path:
    palette = colors_for(style)
    glyph = work / "glyph.png"
    draw_layer(glyph, shapes, palette)

    # Blur the glyph's own alpha into a soft shadow: enough depth to read as
    # an object, not enough to become a gradient.
    shadow = work / "shadow.png"
    result = subprocess.run(
        [
            "convert", str(glyph),
            "-fill", SHADOW, "-colorize", "100",
            "-channel", "A", "-blur", "0x12", "-evaluate", "multiply", "0.55",
            "-channel", "RGBA",
            str(shadow),
        ],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not blur the shadow: {result.stderr.decode()}")

    disc = work / "disc.png"
    result = subprocess.run(
        [
            "convert", "-size", f"{SIZE}x{SIZE}", "xc:none",
            "-fill", style["tone"], "-stroke", "none",
            "-draw", f"circle {SIZE//2},{SIZE//2} {SIZE//2},{SIZE}",
            str(disc),
        ],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not draw the disc: {result.stderr.decode()}")

    badge = work / "badge.png"
    result = subprocess.run(
        [
            "convert", str(disc),
            "(", str(shadow), "-geometry", "+0+16", ")", "-compose", "over", "-composite",
            "(", str(glyph), ")", "-compose", "over", "-composite",
            str(badge),
        ],
        capture_output=True, check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"could not assemble {name}: {result.stderr.decode()}")
    return badge


def clip_to_circle(source: Path, work: Path) -> Path:
    mask = work / "mask.png"
    subprocess.run(
        [
            "convert", "-size", f"{SIZE}x{SIZE}", "xc:none",
            "-fill", "white", "-draw", f"circle {SIZE//2},{SIZE//2} {SIZE//2},{SIZE}",
            str(mask),
        ],
        check=False,
    )
    out = work / "clipped.png"
    subprocess.run(
        ["convert", str(source), "-background", "none", "-gravity", "center",
         "-extent", f"{SIZE}x{SIZE}", str(mask), "-compose", "DstIn", "-composite", str(out)],
        check=False,
    )
    return out


def main() -> int:
    failures = 0
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory)
        targets = dict(GLYPHS)
        for alias, canonical in ALIASES.items():
            if canonical in GLYPHS:
                targets[alias] = GLYPHS[canonical]
        for name, glyph in targets.items():
            style_name = ALIASES.get(name, name)
            if style_name not in STYLES:
                print(f"missing style: {style_name}", file=sys.stderr)
                failures += 1
                continue
            icon = clip_to_circle(build(name, glyph(), STYLES[style_name], work), work)
            for size in SIZES:
                target = ICON_ROOT / f"{size}x{size}" / "apps" / f"{name}.png"
                target.parent.mkdir(parents=True, exist_ok=True)
                result = subprocess.run(
                    ["convert", str(icon), "-resize", f"{size}x{size}", str(target)],
                    capture_output=True, check=False,
                )
                if result.returncode != 0:
                    print(f"failed: {target}: {result.stderr.decode().strip()}", file=sys.stderr)
                    failures += 1
    print("failures:", failures)
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
