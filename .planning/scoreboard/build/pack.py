"""Cuts Codex's three see-through sheets into the scoreboard's pieces, gives each its soft shadow and packs them: the board
as two tiles, the long strips on one picture, everything small on another. Writes where each piece is for the game
(src/client/ScoreboardLayout.luau). Run from the repo root:  python .planning/scoreboard/build/pack.py"""
import json, os
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = "assets/ui/scoreboard/ready"
os.makedirs(OUT, exist_ok=True)


def pieces(name, want):
    """The sheet's pieces, top row first, each cropped to itself alone."""
    im = np.array(Image.open(f"{HERE}/sheet-{name}.png").convert("RGBA"))
    solid, _ = ndimage.label(im[..., 3] > 128)
    found = []
    for i, box in enumerate(ndimage.find_objects(solid), 1):
        mine = solid[box] == i
        if mine.sum() < 8000: continue
        mine = ndimage.binary_dilation(np.pad(mine, 2), iterations=2) # its soft edge too
        top, left = max(0, box[0].start - 2), max(0, box[1].start - 2)
        mine = mine[2 - (box[0].start - top):, 2 - (box[1].start - left):]
        cut = im[top:top + mine.shape[0], left:left + mine.shape[1]].copy()
        mine = mine[:cut.shape[0], :cut.shape[1]]
        cut[..., 3] = np.where(mine, cut[..., 3], 0)
        ys, xs = np.where(cut[..., 3] > 8)
        cut = cut[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        found.append((box[0].start + box[0].stop, box[1].start, Image.fromarray(cut)))
    assert len(found) == sum(want), (name, len(found))
    found.sort(key=lambda f: f[0])
    out, at = [], 0
    for n in want:
        out += [f[2] for f in sorted(found[at:at + n], key=lambda f: f[1])]
        at += n
    return out


def size(im, w, h):
    """Resized with the colour weighted by how solid it is, so a see-through pixel's colour never bleeds in."""
    a = np.array(im).astype("float32")
    a[..., :3] *= a[..., 3:] / 255
    c = [np.array(Image.fromarray(a[..., k]).resize((w, h), Image.LANCZOS)) for k in range(4)]
    al = np.clip(c[3], 0, 255)
    return Image.fromarray(np.dstack([np.clip(c[k] / np.maximum(al, 1) * 255, 0, 255) for k in range(3)] + [al]).round().astype("uint8"), "RGBA")


def shaded(im, pad, dx, dy, blur, dark):
    box = Image.new("RGBA", (im.width + 2 * pad, im.height + 2 * pad))
    shape = Image.new("L", box.size)
    shape.paste(im.getchannel("A"), (pad + dx, pad + dy))
    shape = shape.filter(ImageFilter.GaussianBlur(blur)).point(lambda v: round(v * dark))
    box.putalpha(shape)
    box.paste((30, 18, 8), (0, 0, *box.size)); box.putalpha(shape)
    box.alpha_composite(im, (pad, pad))
    return box


def widen(im, w):
    """Wider by stretching only the plain middle: the ends, with their pins and tears, keep their shape."""
    end = round(im.width * 0.15)
    out = Image.new("RGBA", (w, im.height))
    out.paste(im.crop((0, 0, end, im.height)), (0, 0))
    out.paste(size(im.crop((end, 0, im.width - end, im.height)), w - 2 * end, im.height), (end, 0))
    out.paste(im.crop((im.width - end, 0, im.width, im.height)), (w - end, 0))
    return out


def bleed(im):
    a = np.array(im)
    near = ndimage.distance_transform_edt(a[..., 3] == 0, return_distances=False, return_indices=True)
    a[..., :3] = a[near[0], near[1], :3]
    return Image.fromarray(a)


layout = {}
board = shaded(size(pieces("board", [1])[0], 1718, 944), 24, 5, 9, 8, 0.5)
half = board.width // 2
for k in (0, 1):
    tile = bleed(board.crop((k * half, 0, (k + 1) * half, board.height)))
    tile.save(f"{OUT}/board-{k + 1}.png")
    layout[f"board{k + 1}"] = dict(sheet=f"board{k + 1}", x=0, y=0, w=tile.width, h=tile.height, pad=24)

rows = pieces("rows", [1] * 6)
bits = pieces("bits", [2, 4, 2, 4])
title, foot, green, yellow, red, blue, under, grey, tag_red, tag_purple, tag_gold, tag_grey = bits
SHEETS = {
    "strips": [(f"row{i + 1}", r, 980) for i, r in enumerate(rows[:5])] + [("rowMine", rows[5], 980), ("under", under, 900)],
    "bits": [("title", widen(title, round(title.height * 810 / 130)), 900), ("buttonGreen", green, 290), ("buttonYellow", yellow, 290), ("buttonRed", red, 290), ("buttonBlue", blue, 290),
             ("buttonGrey", grey, 290), ("foot", foot, 390), ("tagRed", tag_red, 180), ("tagPurple", tag_purple, 180), ("tagGold", tag_gold, 180), ("tagGrey", tag_grey, 180)],
}
PAD = 12
for sheet, items in SHEETS.items():
    page, x, y, tall = Image.new("RGBA", (1024, 1024)), 2, 2, 0
    for name, im, w in items:
        piece = shaded(size(im, w, round(im.height * w / im.width)), PAD, 2, 4, 4, 0.42)
        if x + piece.width > 1022: x, y, tall = 2, y + tall + 4, 0
        assert y + piece.height <= 1024, (sheet, name)
        page.paste(piece, (x, y))
        layout[name] = dict(sheet=sheet, x=x, y=y, w=piece.width, h=piece.height, pad=PAD)
        print(name, piece.width - 2 * PAD, "x", piece.height - 2 * PAD, round((piece.width - 2 * PAD) / (piece.height - 2 * PAD), 2))
        x += piece.width + 4; tall = max(tall, piece.height)
    bleed(page.crop((0, 0, 1024, (y + tall + 5) // 4 * 4))).save(f"{OUT}/{sheet}.png")
with open("src/client/ScoreboardLayout.luau", "w", newline="\n") as f:
    f.write("-- Where each scoreboard piece is on its picture (pixels; pad: the shadow's room round the paper). Made by\n-- .planning/scoreboard/build/pack.py; do not edit.\n"
            'return game:GetService("HttpService"):JSONDecode([==[' + json.dumps(layout, separators=(",", ":")) + "]==])\n")
