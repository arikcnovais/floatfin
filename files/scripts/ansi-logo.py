#!/usr/bin/env python3
"""Render an image as ANSI half-block art, for terminals and build hosts without
chafa.

Each character cell shows two pixels: the upper half block with the top pixel as
the foreground colour and the bottom pixel as the background. Transparent pixels
become blank cells, so the art sits on any terminal theme.

    ansi-logo.py logo.png -w 30 > logo.ansi
"""

from __future__ import annotations

import argparse
import sys

try:
    from PIL import Image
except ImportError:  # pragma: no cover - the build script checks first
    sys.exit("Pillow is not installed")

RESET = "\x1b[0m"


def colour(r: int, g: int, b: int, background: bool) -> str:
    return f"\x1b[{48 if background else 38};2;{r};{g};{b}m"


def cell(top: tuple[int, int, int, int], bottom: tuple[int, int, int, int]) -> str:
    top_opaque = top[3] >= 128
    bottom_opaque = bottom[3] >= 128

    # Every cell that prints a block sets both colours it needs, so the
    # previous cell's background never bleeds through.
    if not top_opaque and not bottom_opaque:
        return ""
    if top_opaque and not bottom_opaque:
        return colour(*top[:3], False) + "\x1b[49m▀"
    if bottom_opaque and not top_opaque:
        return colour(*bottom[:3], False) + "\x1b[49m▄"
    return colour(*top[:3], False) + colour(*bottom[:3], True) + "▀"


def render(path: str, columns: int) -> str:
    image = Image.open(path).convert("RGBA")
    if image.width == 0 or image.height == 0:
        raise SystemExit("empty image")

    # Half blocks are twice as tall as they are wide, so one character cell is
    # 1 pixel wide and 2 pixels tall.
    height = image.height * columns // image.width
    height = max(2, height + height % 2)

    fitted = image.copy()
    fitted.thumbnail((columns, height), Image.LANCZOS)

    canvas = Image.new("RGBA", (columns, height), (0, 0, 0, 0))
    canvas.paste(
        fitted, ((columns - fitted.width) // 2, (height - fitted.height) // 2)
    )

    lines: list[str] = []
    for y in range(0, height, 2):
        parts: list[str] = []
        for x in range(columns):
            parts.append(cell(canvas.getpixel((x, y)), canvas.getpixel((x, y + 1))))
        lines.append("".join(parts).rstrip() + RESET)
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image")
    parser.add_argument("-w", "--width", type=int, default=30, help="columns")
    parser.add_argument("-o", "--output", help="write here instead of stdout")
    arguments = parser.parse_args()

    if arguments.width < 4:
        parser.error("--width must be at least 4")

    art = render(arguments.image, arguments.width)
    if arguments.output:
        with open(arguments.output, "w", encoding="utf-8") as handle:
            handle.write(art)
    else:
        sys.stdout.write(art)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
