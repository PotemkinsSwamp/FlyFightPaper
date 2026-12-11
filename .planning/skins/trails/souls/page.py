"""Lay a round's views beside the same crops of the sheet. Run: python page.py ROUND_FOLDER"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).parent
ROUND = Path(sys.argv[1])
BG = (19, 55, 61)
CELL = 560
sheet = Image.open(HERE / "soul-choices.png").convert("RGB")
font = ImageFont.truetype("arial.ttf", 22)


def crop(cx, cy):                                    # 2 head-widths square (430 sheet pixels), like the cameras
    return sheet.crop((cx - 215, cy - 215, cx + 215, cy + 215)).resize((CELL, CELL), Image.LANCZOS)


def view(name, size=CELL, look="view"):
    im = Image.open(ROUND / f"{look}-{name}.png").convert("RGBA").resize((size, size), Image.LANCZOS)
    out = Image.new("RGB", im.size, BG)
    out.paste(im, mask=im.split()[3])
    return out


rows = [[("picture: front", crop(1362, 222)), ("model: front", view("front")), ("model: back", view("back")),
         ("model: front, unshaded (how a glowing part draws)", view("front", look="flat"))],
        [("picture: side", crop(1362, 676)), ("model: side", view("side")), ("model: three-quarter", view("quarter")),
         ("model: from behind and above", view("behind"))]]
page = Image.new("RGB", (CELL * 4, CELL * 2 + 150), BG)
draw = ImageDraw.Draw(page)
for r, row in enumerate(rows):
    for c, (label, im) in enumerate(row):
        page.paste(im, (c * CELL, r * CELL))
        draw.text((c * CELL + 12, r * CELL + 10), label, fill=(235, 255, 240), font=font)
draw.text((12, CELL * 2 + 8), "at game size:", fill=(235, 255, 240), font=font)
x = 190
for size in (120, 80, 56, 40):
    for name in ("front", "quarter", "side", "behind"):
        page.paste(view(name, size, "flat"), (x, CELL * 2 + 15 + (120 - size) // 2))
        x += size + 14
    x += 40
page.save(ROUND / "check.jpg", quality=92)
print(ROUND / "check.jpg", page.size)
