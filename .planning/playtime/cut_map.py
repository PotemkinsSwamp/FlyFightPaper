"""The Treasure Map's pieces, from Codex's clean piece sheets (Alan 2026-11-28: "have codex make the same assets but
on a sheet you could easily cut them from"), each put at the place and size the approved concept draws it.

    python .planning/playtime/cut_map.py      (then path_map.py, pack_map.py)

Sheets (assets/ui/playtime/sheets/, see-through backgrounds): sheet-landmarks, sheet-stops (+ sheet-stops-first for
the blank small label), sheet-words; the chest is
assets/ui/playtime/concept/chest-closed.png. The concept (assets/ui/playtime/concept/map-empty.png, pixel-identical to
map-c.png outside row 3) gives every position and size, and its own blue paper and dashed trail stay as drawn: only
the places where items sat are filled from Codex's blank sheet.
Writes .planning/playtime/pieces/*.png + pieces.json (sheet pixels, 1920 x 1080).
"""
from pathlib import Path
import json
import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SHEETS = ROOT / "assets/ui/playtime/sheets"
OUT = ROOT / ".planning/playtime/pieces"
OUT.mkdir(exist_ok=True)
for old in OUT.glob("*.png"):
    old.unlink()
E = cv2.imread(str(ROOT / "assets/ui/playtime/concept/map-empty.png"))
C = cv2.imread(str(ROOT / ".planning/playtime/map-c.png"))
H, W = E.shape[:2]
hsv = cv2.cvtColor(E, cv2.COLOR_BGR2HSV)
lab = cv2.cvtColor(E, cv2.COLOR_BGR2LAB).astype(np.float32)
L, A, B = lab[..., 0] * 100 / 255, lab[..., 1] - 128, lab[..., 2] - 128

# ---- 1. Where the concept draws things -------------------------------------------------------------------------
# The sheet: everything that is not cork, the biggest such area, without what touches its left edge (crayons, globe).
cork = (hsv[..., 0] <= 25) & (hsv[..., 1] > 100) & (hsv[..., 2] < 235)
n, labels, stats, _ = cv2.connectedComponentsWithStats(cv2.morphologyEx((~cork).astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)))
sheet = (labels == 1 + int(np.argmax([stats[i][4] if stats[i][2] > 1200 else 0 for i in range(1, n)]))).astype(np.uint8)
sheet = cv2.morphologyEx(sheet, cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8))
cnts, _ = cv2.findContours(sheet, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
sheet = np.zeros_like(sheet)
cv2.drawContours(sheet, [max(cnts, key=cv2.contourArea)], -1, 1, -1)
sheet[:, :165] = 0
sheet = cv2.morphologyEx(sheet, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
n, labels, stats, _ = cv2.connectedComponentsWithStats(sheet)
sheet = (labels == 1 + int(np.argmax(stats[1:, 4]))).astype(np.uint8)
inner = cv2.erode(sheet, np.ones((25, 25), np.uint8))
# Items: on the sheet and not its pale blue paper (the paper, its shadows and the dashed trail are blue, weak colour).
paperish = (B < -5) & (np.hypot(A, B) < 30) & (L > 38)
item = cv2.morphologyEx(((inner == 1) & ~paperish).astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
n, comp, cstats, _ = cv2.connectedComponentsWithStats(cv2.dilate(item, np.ones((7, 7), np.uint8)))

def box_of(mask):
    ys, xs = np.where(mask)
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1

def item_at(x, y):  # the drawn item under a point, without stray specks
    m = ((comp == comp[y, x]) & (item > 0)).astype(np.uint8)
    nn, ll, ss, _ = cv2.connectedComponentsWithStats(m)
    return np.isin(ll, [i for i in range(1, nn) if ss[i][4] >= 200])

# Each stop: a point on it, and the boxes of its words (found by their dark ink) in walking order.
STOPS = {
    1: ((515, 880), [(430, 860, 175, 42)]), 2: ((737, 880), [(637, 860, 199, 36)]), 3: ((960, 880), [(874, 860, 177, 41)]),
    4: ((1200, 905), [(1137, 851, 126, 34), (1085, 889, 250, 41)]), 5: ((1465, 880), [(1378, 860, 180, 44)]),
    6: ((1530, 600), [(1432, 580, 198, 35)]), 7: ((1270, 600), [(1189, 576, 167, 41)]),
    8: ((965, 640), [(931, 578, 69, 36), (875, 617, 188, 41)]), 9: ((690, 600), [(606, 577, 174, 39)]),
    10: ((430, 600), [(336, 578, 193, 36)]), 11: ((420, 360), [(338, 340, 172, 39)]),
    12: ((655, 400), [(599, 340, 114, 34), (557, 374, 208, 36)]), 13: ((895, 360), [(814, 342, 170, 41)]),
    14: ((1105, 360), [(1012, 340, 186, 36)]), 15: ((1315, 360), [(1234, 339, 168, 41)]), 16: ((1548, 368), [(1514, 342, 79, 43)]),
}
PICTURE = {4: "lighthouse", 8: "island", 12: "bridge", 16: "cross"}
CLOCK = {2, 6, 10, 14}

CREAM = (hsv[..., 0] >= 8) & (hsv[..., 0] <= 26) & (hsv[..., 1] < 110) & (hsv[..., 2] > 215)
CREAM = cv2.morphologyEx(CREAM.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((1, 61), np.uint8)) > 0  # across the words

def label_box(mask, texts):
    """The label inside a stop's shape: the rows round its words where the shape is as wide as at the words."""
    ty0 = min(t[1] for t in texts)
    ty1 = max(t[1] + t[3] for t in texts)
    def extent(y):
        xs = np.where(mask[y] & CREAM[y])[0]
        return (int(xs.min()), int(xs.max()) + 1) if len(xs) else (0, 0)
    mid = [extent(y) for y in range(ty0, ty1)]
    x0, x1 = int(np.median([m[0] for m in mid])), int(np.median([m[1] for m in mid]))
    def cream(y, x):  # the label's own paper (not water, not the blue sheet)
        hh, ss, vv = hsv[y, x]
        return 8 <= hh <= 26 and ss < 110 and vv > 215
    top = ty0
    while top > 0 and abs(extent(top - 1)[0] - x0) <= 14 and abs(extent(top - 1)[1] - x1) <= 14             and cream(top - 1, x0 + 12) and cream(top - 1, x1 - 12):
        top -= 1
    bottom = ty1
    while bottom < H - 1 and extent(bottom)[1] - extent(bottom)[0] > 0.5 * (x1 - x0):
        bottom += 1
    return x0, top, x1, bottom

# ---- 2. Codex's sprites -------------------------------------------------------------------------------------------
def sprite(sheet_name, box):
    im = cv2.imread(str(SHEETS / f"{sheet_name}.png"), cv2.IMREAD_UNCHANGED)
    x0, y0, x1, y1 = box
    im = im[y0:y1, x0:x1].copy()
    im[im[..., 3] < 24] = 0  # faint traces in the margins
    a = (im[..., 3] > 0).astype(np.uint8)
    nn, ll, ss, _ = cv2.connectedComponentsWithStats(cv2.dilate(a, np.ones((31, 31), np.uint8)))
    keep = np.isin(ll, [i for i in range(1, nn) if ss[i][4] > 0.02 * a.size])  # drop specks
    im[~keep] = 0
    bx0, by0, bx1, by1 = box_of(im[..., 3] > 0)
    return im[by0:by1, bx0:bx1]

SPR = {
    "bridge": sprite("sheet-landmarks", (20, 20, 750, 440)), "island": sprite("sheet-landmarks", (760, 20, 1516, 450)),
    "lighthouse": sprite("sheet-landmarks", (60, 440, 720, 1014)), "cross": sprite("sheet-landmarks", (760, 460, 1516, 1014)),
    "paper": sprite("sheet-stops", (40, 120, 530, 620)), "clock": sprite("sheet-stops", (550, 120, 1040, 620)),
    "start": sprite("sheet-stops", (1040, 220, 1516, 820)), "label2": sprite("sheet-stops", (510, 650, 1040, 900)),
    "label1": sprite("sheet-stops-first", (30, 660, 530, 900)),
    "title": sprite("sheet-words", (40, 40, 1120, 350)), "close": sprite("sheet-words", (1130, 40, 1500, 350)),
    "footer": sprite("sheet-words", (40, 370, 1500, 540)), "star": sprite("sheet-words", (80, 560, 500, 960)),
    "tick": sprite("sheet-words", (540, 560, 930, 960)), "plane": sprite("sheet-words", (940, 550, 1500, 980)),
    "chest": sprite("../concept/chest-closed", (0, 0, 1024, 1024)),
}

def sized(im, w, h):
    return cv2.resize(im, (max(1, round(w)), max(1, round(h))), interpolation=cv2.INTER_AREA)

def sized3(im, w, h):
    """A label at a new shape: its torn ends keep their own shape, only the plain middle stretches."""
    s = h / im.shape[0]
    im = sized(im, im.shape[1] * s, h)
    end = min(int(h * 0.6), im.shape[1] // 3, int(w) // 3)
    mid = sized(im[:, end:im.shape[1] - end], w - 2 * end, h)
    return np.concatenate([im[:, :end], mid, im[:, im.shape[1] - end:]], 1)

def over(canvas, im, x, y):  # "over", canvas and im RGBA float
    x, y = int(round(x)), int(round(y))
    h, w = im.shape[:2]
    sl = (slice(y, y + h), slice(x, x + w))
    a = im[..., 3:] / 255
    b = canvas[sl][..., 3:] / 255
    out_a = a + b * (1 - a)
    canvas[sl][..., :3] = (im[..., :3] * a + canvas[sl][..., :3] * b * (1 - a)) / np.maximum(out_a, 1e-6)
    canvas[sl][..., 3:] = out_a * 255

pieces = {}
SHADOW = (70, 55, 40)  # BGR; the concept's cut paper casts a soft shadow down and a little right on the blue

def save(name, layers, z, shadow=True):
    """layers: (sprite at its final size, x, y) from the bottom up, sheet pixels."""
    pad = 14
    x0 = min(int(x) for _, x, _ in layers) - pad
    y0 = min(int(y) for _, _, y in layers) - pad
    x1 = max(int(x) + im.shape[1] for im, x, _ in layers) + pad
    y1 = max(int(y) + im.shape[0] for im, _, y in layers) + pad
    canvas = np.zeros((y1 - y0, x1 - x0, 4), np.float32)
    for im, x, y in layers:
        over(canvas, im.astype(np.float32), x - x0, y - y0)
    if shadow:
        a = canvas[..., 3] / 255
        sh = cv2.GaussianBlur(np.roll(np.roll(a, 4, 0), 2, 1), (0, 0), 3.5) * 0.30
        under = np.zeros_like(canvas)
        under[..., :3], under[..., 3] = SHADOW, sh * 255
        over(under, canvas, 0, 0)
        canvas = under
    out = np.clip(canvas, 0, 255).astype(np.uint8)
    bx0, by0, bx1, by1 = box_of(out[..., 3] > 6)
    cv2.imwrite(str(OUT / f"{name}.png"), out[by0:by1, bx0:bx1])
    pieces[name] = {"x": x0 + bx0, "y": y0 + by0, "w": bx1 - bx0, "h": by1 - by0, "z": z}

def fit_box(im, box):  # the sprite stretched onto the concept's box (their shapes differ by a few percent)
    x0, y0, x1, y1 = box
    return sized(im, x1 - x0, y1 - y0), x0, y0

def fit_width(im, x0, x1, top):  # same width and top as the concept's; the bottom is hidden under a label there
    s = (x1 - x0) / im.shape[1]
    return sized(im, x1 - x0, im.shape[0] * s), x0, top

words, report = {}, []
CIRCLE, CIRCLE_SEEN = {"paper": 142, "clock": 151}, {"paper": [], "clock": []}  # widths measured on rows 1 and 2 (printed below)
for box_n, (point, texts) in STOPS.items():
    mask = item_at(*point)
    lx0, ly0, lx1, ly1 = label_box(mask, texts)
    name = f"stop{box_n:02d}"
    if len(texts) > 1:  # two lines need room (Alan 2026-11-28: the words poked out): a little more paper, downwards
        ly0, ly1 = ly0 - 2, ly1 + 10
    label = sized3(SPR["label2" if len(texts) > 1 else "label1"], lx1 - lx0, ly1 - ly0), lx0, ly0
    above = mask.copy()
    # the picture above the label: clear of the label's rounded top corners, except where the picture's water is
    # wider than the label (bridge, island) and runs on behind its top
    above[ly0 + 12 if box_n in (8, 12) else ly0 - 10:] = False
    if box_n == 16:  # the red X: its whole shape shows round the chest and the label
        red = ((hsv[..., 0] < 9) | (hsv[..., 0] > 170)) & (hsv[..., 1] > 110) & mask
        red = cv2.morphologyEx(red.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
        picture = fit_box(SPR["cross"], box_of(red))
    else:
        px0, py0, px1, _ = box_of(above)
        kind = PICTURE.get(box_n, "clock" if box_n in CLOCK else "paper")
        if box_n in (1, 2, 3, 5):
            # Row 3's circles have pale smudges beside them (where the layer's teal line was painted out): take the
            # width of the same circle on the other rows, centred on this circle's clean top.
            tx0, _, tx1, _ = box_of(above[:py0 + 30])
            half = CIRCLE[kind] / 2
            px0, px1 = round((tx0 + tx1) / 2 - half), round((tx0 + tx1) / 2 + half)
        elif kind in CIRCLE_SEEN:
            CIRCLE_SEEN[kind].append(px1 - px0)
        if box_n in PICTURE:
            # a landmark: down to the bottom of its blue water, as the concept draws it
            water = (hsv[..., 0] >= 95) & (hsv[..., 0] <= 115) & (hsv[..., 1] > 110) & mask
            water[:py0 + 40] = False
            water = cv2.morphologyEx(water.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
            picture = fit_box(SPR[kind], (px0, py0, px1, box_of(water)[3]))
        else:
            picture = fit_width(SPR[kind], px0, px1, py0)
    save(name, [picture, label], z=2)  # the label lies over the bottom of its picture, as in the concept
    # The words sit in the middle of their label with even room round them (Alan 2026-11-28), as wide as the concept
    # letters them where that fits: centre x, centre y, ink height, ink width, biggest letter size.
    # (The ink boxes were found with a 7 x 25 smear: 24 px too wide, 6 too tall.)
    lines = len(texts)
    step = min(40, (ly1 - ly0 - 14) / lines)
    words[name] = [[(lx0 + lx1) / 2, (ly0 + ly1) / 2 + (i - (lines - 1) / 2) * step, t[3] - 6,
                    min(t[2] - 24, lx1 - lx0 - 44), round((ly1 - ly0 - 14) / (lines * 1.15))] for i, t in enumerate(texts)]
    report.append((name, "label", (lx0, ly0, lx1 - lx0, ly1 - ly0), "picture", (picture[1], picture[2], picture[0].shape[1], picture[0].shape[0])))

save("title", [fit_box(SPR["title"], box_of(item_at(500, 130)))], z=2, shadow=False)
save("close", [fit_box(SPR["close"], box_of(item_at(1690, 130)))], z=2)
save("start", [fit_box(SPR["start"], box_of(item_at(320, 860)))], z=2)
foot = np.zeros((H, W), bool)
foot[955:1035, 500:1400] = item[955:1035, 500:1400] > 0
# The footer's words and its two green lines each go to their own place (Codex spaced them differently).
def parts_across(im):  # the green line, the dark words, the green line
    h = cv2.cvtColor(im[..., :3], cv2.COLOR_BGR2HSV)
    green = ((h[..., 0] >= 35) & (h[..., 0] <= 85) & (h[..., 1] > 80) & (im[..., 3] > 100)).sum(0) > 2
    xs = np.where(green)[0]
    mid = im.shape[1] // 2
    cut1, cut2 = xs[xs < mid].max() + 4, xs[xs > mid].min() - 4
    out = []
    for part in (im[:, :cut1], im[:, cut1:cut2], im[:, cut2:]):
        x0, y0, x1, y1 = box_of(part[..., 3] > 24)
        out.append(part[y0:y1, x0:x1])
    return out
left, text, right = parts_across(SPR["footer"])
fm = foot.astype(np.uint8)
nn, ll, ss, _ = cv2.connectedComponentsWithStats(cv2.dilate(fm, np.ones((9, 25), np.uint8)))
boxes = sorted(box_of((ll == i) & foot) for i in range(1, nn) if ss[i][4] > 300)
save("footer", [fit_box(left, boxes[0]), fit_box(text, (boxes[1][0], min(b[1] for b in boxes[1:-1]), boxes[-2][2], max(b[3] for b in boxes[1:-1]))),
                fit_box(right, boxes[-1])], z=2, shadow=False)

# The chest, the star, the tick and the plane: their boxes from the concept (map-c shows the last three on row 3).
Chsv = cv2.cvtColor(C, cv2.COLOR_BGR2HSV)
def c_box(box, keep):
    x0, y0, x1, y1 = box
    m = np.zeros((H, W), np.uint8)
    m[y0:y1, x0:x1] = keep(Chsv[y0:y1, x0:x1]).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    nn, ll, ss, _ = cv2.connectedComponentsWithStats(m)
    return box_of(ll == 1 + int(np.argmax(ss[1:, 4])))
red16 = ((hsv[..., 0] < 9) | (hsv[..., 0] > 170)) & (hsv[..., 1] > 110)
chest = np.zeros((H, W), np.uint8)
chest[190:340, 1470:1660] = ((item[190:340, 1470:1660] > 0) & ~red16[190:340, 1470:1660])
chest = cv2.morphologyEx(chest, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
nn, ll, ss, _ = cv2.connectedComponentsWithStats(chest)
save("chest", [fit_box(SPR["chest"], box_of(ll == 1 + int(np.argmax(ss[1:, 4]))))], z=4)
grow = lambda b, g: (b[0] - g, b[1] - g, b[2] + g, b[3] + g)  # the stickers' white edge is paler than the mask finds
save("star", [fit_box(SPR["star"], grow(c_box((440, 795, 515, 865), lambda h: (h[..., 0] >= 10) & (h[..., 0] <= 38) & (h[..., 1] > 90)), 3))], z=5)
save("tick", [fit_box(SPR["tick"], grow(c_box((530, 775, 595, 840), lambda h: (h[..., 0] >= 35) & (h[..., 0] <= 85) & (h[..., 1] > 80)), 3))], z=5)
save("plane", [fit_box(SPR["plane"], c_box((1575, 700, 1700, 810), lambda h: (h[..., 1] < 45) & (h[..., 2] > 120)))], z=5)

# ---- 3. The blue sheet is made in path_map.py (it needs the trail's line); it gets these masks ---------------------
np.savez_compressed(OUT / "masks.npz", sheet=sheet, inner=inner, item=item)
json.dump(pieces, open(OUT / "pieces.json", "w"), indent=1)
json.dump(words, open(OUT / "words.json", "w"), indent=1)
for r in report:
    print(*r)
print("circle widths, rows 1-2:", {k: float(np.median(v)) for k, v in CIRCLE_SEEN.items()})
print(len(pieces), "pieces")
