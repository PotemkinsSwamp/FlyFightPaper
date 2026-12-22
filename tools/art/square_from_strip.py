"""A little square of torn paper cut from a strip's plain middle (Alan 2026-11-09: the note's X is a small square red box).

    python tools/art/square_from_strip.py assets/ui/mainmenu/source/strip-red.png assets/ui/mainmenu/source/box-red.png

The strip's torn top and bottom edges stay; its two cut sides get torn edges copied from the strip's own top edge,
turned on their side, so the square is torn all round with no new painting. Taken between the tacks; the strip's soft
shadow is left out (it would end in a straight cut at the sides).
"""
import sys
from PIL import Image

src = Image.open(sys.argv[1]).convert("RGBA")
mid = src.width // 2
solid = [y for y in range(src.height) if src.getpixel((mid, y))[3] > 128]
top, bottom = solid[0], solid[-1] + 1  # the paper itself at the middle
band = top + 24  # the borrowed torn edge: the see-through margin above the paper plus a little paper
side = bottom - top
x0 = mid - side // 2 - top
square = src.crop((x0, 0, x0 + side + 2 * top, src.height))
for x in range(square.width):  # no shadow below the paper's torn bottom edge
    col = [square.getpixel((x, y))[3] for y in range(square.height)]
    last = max((y for y, a in enumerate(col) if a > 128), default=-1)
    for y in range(last + 1, square.height):
        r, g, b, _ = square.getpixel((x, y))
        square.putpixel((x, y), (r, g, b, 0))


def torn_side(from_x, turn):
    """The strip's top edge from from_x, turned on its side (90: torn edge on the left, -90: on the right)."""
    return src.crop((from_x, 0, from_x + src.height, band)).rotate(turn, expand=True)


# Edges borrowed from between the tacks (clear of them and their shadows).
for edge_x, turn, at in ((mid - 270, 90, 0), (mid + 50, -90, square.width - band)):
    piece = torn_side(edge_x, turn)
    for x in range(band):
        for y in range(src.height):
            r, g, b, a = piece.getpixel((x, y))
            keep = square.getpixel((at + x, y))[3]
            square.putpixel((at + x, y), (r, g, b, min(a, keep)))

square = square.crop(square.getchannel("A").getbbox())
square.save(sys.argv[2])
print(sys.argv[2], square.size)
