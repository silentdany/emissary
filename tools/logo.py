#!/usr/bin/env python3
"""Draws our logo, Emissary/Art/Logo.tga: a banner whose E climbs like a reputation.

The same drawing as src/app/icon.svg on the website, on a dark ground: the icon
of the list of add-ons and of the button on the minimap, which cuts it round.

    python3 tools/logo.py                          the logo of the add-on
    python3 tools/logo.py docs/curseforge/logo.png the square one CurseForge asks for
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

STORE = sys.argv[1] if len(sys.argv) > 1 else None
SIZE, FINE = (400, 4) if STORE else (64, 16)  # pixels of the image, and how much finer it is drawn
SHARE = 0.84 if STORE else 0.74  # of the image taken by the banner: its corners stay inside the round button
GOLD = ((0, "#ffeaa6"), (0.5, "#f3ba3c"), (1, "#a9651b"))
CLOTH = ((0, "#74439a"), (1, "#32184b"))
GROUND = ((0, "#3a2415"), (1, "#140b07"))
BANNER = [(9, 9), (55, 9), (55, 60), (32, 51.5), (9, 60)]
ROD = [(4, 2.5), (60, 2.5), (63, 7), (60, 11.5), (4, 11.5), (1, 7)]
LETTER = [(18, 16.5), (36, 16.5), (32, 23.5), (26, 23.5), (26, 28), (42, 28), (38, 35), (26, 35), (26, 39.5), (48, 39.5), (44, 46.5), (18, 46.5)]

side = SIZE * FINE


def rgb(color):
    return [int(color[i:i + 2], 16) for i in (1, 3, 5)]


def shade(stops, top, bottom):
    """A sheet of the whole image, its colours going from top to bottom."""
    column = Image.new("RGB", (1, side))
    for y in range(side):
        at = min(1, max(0, (y - top) / (bottom - top)))
        (a, first), (b, last) = next(pair for pair in zip(stops, stops[1:]) if at <= pair[1][0])
        part = (at - a) / (b - a)
        column.putpixel((0, y), tuple(round(p + (q - p) * part) for p, q in zip(rgb(first), rgb(last))))
    return column.resize((side, side))


def place(points):
    scale = side * SHARE / 64
    return [(side / 2 + (x - 32) * scale, side / 2 + (y - 32) * scale) for x, y in points]


def paint(image, sheet, points, line=0):
    mask = Image.new("L", (side, side))
    pen, shape = ImageDraw.Draw(mask), place(points)
    if line:
        width = round(line * side * SHARE / 64)
        pen.line(shape + shape[:2], fill=255, width=width, joint="curve")
    else:
        pen.polygon(shape, fill=255)
    image.paste(sheet, (0, 0), mask)


top, bottom = place([(0, 2)])[0][1], place([(0, 62)])[0][1]
gold = shade(GOLD, top, bottom)
image = shade(GROUND, 0, side)
paint(image, shade(CLOTH, *(place([(0, y)])[0][1] for y in (9, 60))), BANNER)
paint(image, gold, BANNER, 3.5)
paint(image, gold, ROD)
paint(image, gold, LETTER)
image = image.resize((SIZE, SIZE), Image.LANCZOS)
if STORE:
    image.save(STORE, optimize=True)
else:
    image.convert("RGBA").save(Path(__file__).parent.parent / "Emissary/Art/Logo.tga")  # not compressed: what the game reads best
