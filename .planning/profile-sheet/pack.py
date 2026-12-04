# Cuts the quick profile card's pieces from Codex's four sheets (sheet-a..d.png, each piece found by its own
# see-through background) and packs them for the game: profile-card.png (the blue card alone) and
# profile-pieces-1/2.png, with their places in ProfileCardLayout.txt (piece = sheet x y w h).
# Codex left a faint fog (alpha 1-9) round the pieces: cleared.
import numpy as np
from PIL import Image
from scipy import ndimage

def islands(path, min_area=4000):
    a = np.array(Image.open(path).convert("RGBA"))
    a[a[:, :, 3] < 10] = 0
    lab, _ = ndimage.label(a[:, :, 3] > 0)
    out = []
    for i, s in enumerate(ndimage.find_objects(lab)):
        h, w = s[0].stop - s[0].start, s[1].stop - s[1].start
        if h * w < min_area:
            continue
        piece = a[s].copy()
        piece[lab[s] != i + 1] = 0  # only this island
        out.append(((s[0].start, s[1].start), Image.fromarray(piece)))
    return out

def by_rows(found, row_gap=120):
    found.sort(key=lambda f: f[0][0])
    rows, row = [], []
    for f in found:
        if row and f[0][0] - row[0][0][0] > row_gap:
            rows.append(sorted(row, key=lambda g: g[0][1])); row = []
        row.append(f)
    rows.append(sorted(row, key=lambda g: g[0][1]))
    return [p for r in rows for _, p in r]

names = {
    "a": ["card", "levelPanel", "profileStrip"],
    "b": ["photoFrame", "sky", "clip", "namePlate", "rankPlate"],
    "c": ["barEmpty", "barFill", "stat1", "stat2", "stat3", "stat4"],
    "d": ["iconPaper", "iconDowned", "iconStar", "iconFlag"],
}
# Each piece's width in the game pictures: 2x its width in the concept (measured on id-crop-3x.png), so it stays sharp.
WIDTH = {"card": 760, "levelPanel": 690, "profileStrip": 530, "photoFrame": 266, "sky": 236, "clip": 84,
    "namePlate": 370, "rankPlate": 356, "barEmpty": 640, "barFill": 626, "stat1": 340, "stat2": 340, "stat3": 340,
    "stat4": 340, "iconPaper": 116, "iconDowned": 124, "iconStar": 116, "iconFlag": 100}
pieces = {}
for k, want in names.items():
    found = by_rows(islands(f"sheet-{k}.png"))
    assert len(found) == len(want), (k, len(found))
    for name, p in zip(want, found):
        p = p.resize((WIDTH[name], round(p.height * WIDTH[name] / p.width)), Image.LANCZOS)
        pieces[name] = p
        p.save(f"piece-{name}.png")
# The photo frame's window: a separate island inside? (its see-through middle is part of the frame's island's hole)

# The card redrawn with the concept's uneven torn edge (Alan 2026-12-04: the first had an even pinking-shears wave).
new_card = max(islands("sheet-card2.png"), key=lambda f: f[1].width * f[1].height)[1]
pieces["card"] = new_card.resize((WIDTH["card"], round(new_card.height * WIDTH["card"] / new_card.width)), Image.LANCZOS)

# "My profile": the concept's light blue (lighter than the drawing).
sp = np.array(pieces["profileStrip"]).astype(float); sp[:, :, :3] = sp[:, :, :3] * 0.72 + 255 * 0.28
pieces["profileStrip"] = Image.fromarray(sp.round().astype(np.uint8))
# The paper clip as two layers (preview.py cuts them: piece-clipBack/Front.png, Alan's line down the bend's middle).
import os
if os.path.exists("piece-clipFront.png"):
    pieces.pop("clip")
    pieces["clipBack"], pieces["clipFront"] = Image.open("piece-clipBack.png").convert("RGBA"), Image.open("piece-clipFront.png").convert("RGBA")

# Not used (Alan 2026-12-04): names are cut-outs (no plates); the star and paper stack are the game's own pictures.
for unused in ("namePlate", "rankPlate", "iconStar", "iconPaper"):
    pieces.pop(unused, None)

# The level panel reads as its own white sheet (reviewer: ours was pale blue and see-through): toward white, 85% solid.
lp = np.array(pieces["levelPanel"]).astype(float)
lp[:, :, :3] = lp[:, :, :3] * 0.45 + 255 * 0.55
lp[:, :, 3] = np.minimum(lp[:, :, 3], 255) * np.where(lp[:, :, 3] > 0, 1, 0)
lp[:, :, 3] = np.where(lp[:, :, 3] > 0, np.maximum(lp[:, :, 3] * 0.85, 0), 0)
pieces["levelPanel"] = Image.fromarray(lp.round().astype(np.uint8))

# The bar's black outline as its own layer, so the green crayon goes between the cream inside and the outline and
# never shows over the line (Alan 2026-12-04). Outline = the dark crayon pixels of the empty bar.
from PIL import ImageFilter
bar = np.array(pieces["barEmpty"]).astype(float)
lum = bar[:, :, :3] @ [0.299, 0.587, 0.114]
line = bar.copy()
line[:, :, 3] *= np.clip((170 - lum) / 70, 0, 1)
pieces["barOutline"] = Image.fromarray(line.round().astype(np.uint8))

# Layers cast soft shadows (Alan: it must look layered, not drawn on): each paper piece gets a soft shadow baked in,
# three blurs of its own shape stacked, down and right, on SHADOW px of room all round (ProfileCardLayout's pad).
SHADOW = 18
def shadowed(img, strength=0.5, drop=(2, 4)):
    w, h = img.size
    canvas = Image.new("RGBA", (w + SHADOW * 2, h + SHADOW * 2))
    a = Image.new("L", canvas.size, 0)
    a.paste(img.getchannel("A"), (SHADOW + drop[0], SHADOW + drop[1]))
    soft = np.zeros(a.size[::-1])
    for radius, part in ((1.5, 0.5), (4, 0.35), (10, 0.15)):  # (tight and light: a sheet lying on another)
        soft += np.array(a.filter(ImageFilter.GaussianBlur(radius))).astype(float) * part
    shade = np.zeros((*soft.shape, 4), np.uint8)
    shade[:, :, :3] = (40, 28, 18)
    shade[:, :, 3] = np.clip(soft * strength, 0, 255).astype(np.uint8)
    canvas = Image.fromarray(shade)
    canvas.alpha_composite(img, (SHADOW, SHADOW))
    return canvas
for n in ["card", "levelPanel", "profileStrip", "photoFrame", "barEmpty",
          "stat1", "stat2", "stat3", "stat4"]:
    pieces[n] = shadowed(pieces[n], 0.6 if n == "card" else 0.5)
    pieces[n].save(f"piece-{n}.png")
pieces["barOutline"].save("piece-barOutline.png")

# Pack: the card alone; the rest on 1024 sheets, tallest first, in shelves, 6 px apart.
SIZE, GAP = 1024, 6
layout = {"card": ("card", 0, 0, *pieces["card"].size)}
Image.Image.save(pieces["card"], "profile-card.png")
rest = sorted((n for n in pieces if n != "card"), key=lambda n: -pieces[n].size[1])
sheets, cur, x, y, shelf = [], Image.new("RGBA", (SIZE, SIZE)), 0, 0, 0
for n in rest:
    w, h = pieces[n].size
    if w > SIZE:
        raise SystemExit(f"{n} wider than a sheet")
    if x + w > SIZE:
        x, y, shelf = 0, y + shelf + GAP, 0
    if y + h > SIZE:
        sheets.append(cur); cur, x, y, shelf = Image.new("RGBA", (SIZE, SIZE)), 0, 0, 0
    cur.alpha_composite(pieces[n], (x, y))
    layout[n] = (f"pieces{len(sheets) + 1}", x, y, w, h)
    x, shelf = x + w + GAP, max(shelf, h)
sheets.append(cur)
for i, s in enumerate(sheets):
    s.save(f"profile-pieces-{i + 1}.png")
with open("ProfileCardLayout.txt", "w") as f:
    f.write(f"# shadow room round the shadowed pieces: {SHADOW}" + chr(10))
    for n, v in layout.items():
        f.write(" ".join(map(str, (n, *v))) + "\n")
print(len(sheets), "piece sheets")
for n, v in layout.items():
    print(n, v)
