"""Pack the Gift Calendar pieces into upload sheets (after cut.py).

    python .planning/daily-gift/build/pack.py

Each piece is shrunk to the size it is drawn at on the 1920 x 1080 screen (SIZES: a width or a height in screen
pixels), then packed into 1024 sheets with 6 px of clear space round it. The paper goes up as two tiles under Roblox's
1024 limit, drawn 1:1 with its top-left corner at PAPER_AT. Writes assets/ui/dailygift/ready/gift-*.png and
src/client/GiftCalendarLayout.luau (piece -> sheet and spot; the screen places them, src/client/DailyGiftScreen.luau).
"""
from pathlib import Path
import json

import rectpack
from PIL import Image, ImageEnhance

ROOT = Path(__file__).resolve().parents[3]
SRC = Path(__file__).parent / "pieces"
OUT = ROOT / "assets/ui/dailygift/ready"
OUT.mkdir(parents=True, exist_ok=True)
PAD, SIZE = 6, 1024
PAPER_AT = (124, 70)
RES = 1.5  # pieces are packed 1.5x their 1080p size, so they stay sharp on big screens (Alan 2026-12-02: "sharpness")


def crisp(im, contrast=1.12, sharp=1.6):
    """More contrast and a sharper edge, as the concept has; the see-through edge is kept."""
    alpha = im.getchannel("A")
    rgb = ImageEnhance.Sharpness(ImageEnhance.Color(ImageEnhance.Contrast(im.convert("RGB")).enhance(contrast)).enhance(1.06)).enhance(sharp)
    out = rgb.convert("RGBA")
    out.putalpha(alpha)
    return out
# ("w", n) or ("h", n): the piece's width or height on screen.
SIZES = {
    "paperstop": ("h", 141), "xpstop": ("h", 141), "stop2x": ("h", 141),
    "chest-paper": ("h", 104), "chest-sticker": ("h", 104), "chest-ribbon": ("h", 104),
    "scratch1": ("w", 127), "scratch2": ("w", 127), "scratch3": ("w", 127), "crayon": ("h", 96), "today": ("w", 96),
    "tape": ("w", 58), "claim": ("h", 92),
    # hand-torn plates, torn on every side (Alan 2026-12-02: no flat "index tab" edges), drawn at their own shape
    "torn1": ("h", 46), "torn2": ("h", 46), "torn3": ("h", 46), "torn4": ("h", 66), "torn5": ("h", 66), "torn6": ("h", 76),
    "torn7": ("h", 88), "torn8": ("h", 128), "torn9": ("h", 58), "torn10": ("h", 120), "chest": ("w", 325), "star": ("w", 126),
    "sticker": ("w", 53), "title": ("w", 470), "claimword": ("w", 200),
    **{f"ray{i}": ("scale", 0.5) for i in range(1, 11)},
}

layout = {"tiles": [], "pieces": {}}
paper = Image.open(Path(__file__).parent / "sheets/sheet-paper.png").convert("RGBA")
half = (paper.width + 1) // 2
for i in range(2):
    tile = crisp(paper.crop((i * half, 0, min(paper.width, (i + 1) * half), paper.height)), 1.08, 1.3)
    tile.save(OUT / f"gift-tile-{i + 1}.png")
    layout["tiles"].append({"x": PAPER_AT[0] + i * half, "y": PAPER_AT[1], "w": tile.width, "h": tile.height})

images = {}
for name, (kind, n) in SIZES.items():
    path = SRC / f"{name}.png"
    if not path.exists():
        print("missing", name)
        continue
    im = Image.open(path).convert("RGBA")
    f = (n if kind == "scale" else n / (im.width if kind == "w" else im.height)) * RES
    if name == "tape":  # white tape, tinted per week in the game
        grey = im.convert("L").point(lambda v: min(255, int(v * 1.35)))
        im = Image.merge("RGBA", (grey, grey, grey, im.getchannel("A")))
    images[name] = crisp(im.resize((max(1, round(im.width * f)), max(1, round(im.height * f))), Image.LANCZOS))

packer = rectpack.newPacker(rotation=False)
for name, im in images.items():
    packer.add_rect(im.width + 2 * PAD, im.height + 2 * PAD, rid=name)
for _ in range(4):
    packer.add_bin(SIZE, SIZE)
packer.pack()
sheets = {}
for b, x, y, w, h, name in packer.rect_list():
    sheets.setdefault(b, Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0)))
    im = images[name]
    sheets[b].alpha_composite(im, (x + PAD, y + PAD))
    # pw, ph: its size on the sheet; w, h: its size on the 1080p screen
    layout["pieces"][name] = {"sheet": b + 1, "rx": x + PAD, "ry": y + PAD, "pw": im.width, "ph": im.height,
                              "w": round(im.width / RES), "h": round(im.height / RES)}
assert len(layout["pieces"]) == len(images), "some pieces did not fit"
for b, sheet in sheets.items():
    sheet.save(OUT / f"gift-{b + 1}.png")
print(len(images), "pieces on", len(sheets), "sheets")

lua = ROOT / "src/client/GiftCalendarLayout.luau"
lua.write_text(
    "-- Where each Gift Calendar piece is on its upload sheet, and where the paper's two tiles sit (sheet pixels,\n"
    "-- 1920 x 1080). Made by .planning/daily-gift/build/pack.py; do not edit by hand.\n"
    'return game:GetService("HttpService"):JSONDecode([==[' + json.dumps(layout, separators=(",", ":")) + "]==])\n",
    encoding="utf-8",
)
