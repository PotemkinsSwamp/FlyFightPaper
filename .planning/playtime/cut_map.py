"""Cut the approved Treasure Map concept into its 2D pieces (Alan's concept-to-screen rule, 2026-11-25).

    python .planning/playtime/cut_map.py

Source: assets/ui/playtime/concept/map-empty.png (Codex's layer of map-c.png: pixel-identical except row 3, which has
no stars, ticks, plane or teal line) and map-c.png for the star, tick and plane. Every piece keeps its concept position
(sheet pixels, 1920 x 1080). Writes .planning/playtime/pieces/*.png + pieces.json and a contact sheet.
"""
from pathlib import Path
import json
import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / ".planning/playtime/pieces"
OUT.mkdir(exist_ok=True)
E = cv2.imread(str(ROOT / "assets/ui/playtime/concept/map-empty.png"))
C = cv2.imread(str(ROOT / ".planning/playtime/map-c.png"))
H, W = E.shape[:2]

lab = cv2.cvtColor(E, cv2.COLOR_BGR2LAB).astype(np.float32)
L, A, B = lab[..., 0] * 100 / 255, lab[..., 1] - 128, lab[..., 2] - 128
chroma = np.hypot(A, B)
hsv = cv2.cvtColor(E, cv2.COLOR_BGR2HSV)

# Sheet pixels: the pale blue paper, its shadows and the dashed path (blue, weak colour). Everything else is a drawn item.
paperish = (B < -5) & (chroma < 30) & (L > 38)
# the torn white edge of the sheet and the cork board are not items either; restrict to the sheet's inside
cork = (hsv[..., 0] <= 25) & (hsv[..., 1] > 100) & (hsv[..., 2] < 235)
notcork = (~cork).astype(np.uint8)
n, labels, stats, _ = cv2.connectedComponentsWithStats(cv2.morphologyEx(notcork, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)))
sheet_id = 1 + int(np.argmax([stats[i][4] if 120 < stats[i][0] < 400 or stats[i][2] > 1200 else 0 for i in range(1, n)]))
sheet = (labels == sheet_id).astype(np.uint8)
sheet = cv2.morphologyEx(sheet, cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8))
cnts, _ = cv2.findContours(sheet, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
sheet = np.zeros_like(sheet)
cv2.drawContours(sheet, [max(cnts, key=cv2.contourArea)], -1, 1, -1)
sheet[:, :165] = 0  # crayons and globe touch the sheet's left edge
inner = cv2.erode(sheet, np.ones((25, 25), np.uint8))  # keep the torn edge out of the item search

item = (inner == 1) & ~paperish
item = cv2.morphologyEx(item.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))

# Text lines on the labels (found by their dark ink): erased so the game writes them in Kalam.
TEXT = [(338, 340, 172, 39), (599, 340, 114, 34), (557, 374, 208, 36), (814, 342, 170, 41), (1012, 340, 186, 36),
        (1234, 339, 168, 41), (1514, 342, 79, 43), (336, 578, 193, 36), (606, 577, 174, 39), (931, 578, 69, 36),
        (875, 617, 188, 41), (1189, 576, 167, 41), (1432, 580, 198, 35), (430, 860, 175, 42), (637, 860, 199, 36),
        (874, 860, 177, 41), (1137, 851, 126, 34), (1085, 889, 250, 41), (1378, 860, 180, 44)]
# "Start" is fixed wording: it stays drawn, like the titles (Alan 2026-11-28: titles as pictures).

def fill_holes(mask):
    m = mask.astype(np.uint8)
    cnts, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    out = np.zeros_like(m)
    cv2.drawContours(out, cnts, -1, 1, -1)
    return out

pieces = {}

def save(name, img_bgr, mask, x0, y0, x1, y1, z=0):
    crop = img_bgr[y0:y1, x0:x1].copy()
    a = (mask[y0:y1, x0:x1] > 0).astype(np.float32)
    a = cv2.GaussianBlur(a, (3, 3), 0.7)
    rgba = np.dstack([crop, (a * 255).astype(np.uint8)])
    ys, xs = np.where(rgba[..., 3] > 8)
    bx0, by0, bx1, by1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
    cv2.imwrite(str(OUT / f"{name}.png"), rgba[by0:by1, bx0:bx1])
    pieces[name] = {"x": int(x0 + bx0), "y": int(y0 + by0), "w": int(bx1 - bx0), "h": int(by1 - by0), "z": z}

# 1. Items: one component per stop (round icon + its label), the landmarks, title, close button, flag, chest + X.
grown = cv2.dilate(item, np.ones((7, 7), np.uint8))
n, labels, stats, cents = cv2.connectedComponentsWithStats(grown)
comps = []
for i in range(1, n):
    x, y, w, h, area = stats[i]
    if area < 1500:
        continue
    comps.append((i, x, y, w, h))

# text erase on a copy of the concept
clean = E.copy()
ink = np.zeros((H, W), np.uint8)
for (x, y, w, h) in TEXT:
    box = (slice(y - 6, y + h + 6), slice(x - 8, x + w + 8))
    dark = (hsv[box][..., 2] < 120).astype(np.uint8)
    ink[box] = cv2.dilate(dark, np.ones((5, 5), np.uint8))
clean = cv2.inpaint(clean, ink, 6, cv2.INPAINT_TELEA)
smooth = cv2.GaussianBlur(clean, (0, 0), 2.5)
clean = np.where(ink[..., None] > 0, smooth, clean)
# keep the paper's grain where the ink was: add the fine texture of nearby paper back
grain = E.astype(np.float32) - cv2.GaussianBlur(E, (0, 0), 3).astype(np.float32)
rng = np.random.default_rng(7)
def paper_noise(patch):  # fresh grain with the same strength as a clean patch of that paper (no copied ink)
    y0, y1, x0, x1 = patch
    std = grain[y0:y1, x0:x1].reshape(-1, 3).std(0)
    n = rng.normal(0, 1, (H, W, 1)).astype(np.float32)
    n = cv2.GaussianBlur(n, (0, 0), 1.2)[..., None]
    return n / n.std() * std.mean() * 0.45
cream_noise = paper_noise((236, 250, 360, 420))
clean = np.where(ink[..., None] > 0, np.clip(clean.astype(np.float32) + cream_noise, 0, 255), clean).astype(np.uint8)

# Footer words are several pieces of ink; group everything under y 960 into one piece.
names_by_pos = []
for (i, x, y, w, h) in comps:
    names_by_pos.append((y, x, i, w, h))
names_by_pos.sort()
rows_out = []
for (y, x, i, w, h) in names_by_pos:
    rows_out.append({"id": int(i), "x": int(x), "y": int(y), "w": int(w), "h": int(h)})
json.dump(rows_out, open(OUT / "components.json", "w"), indent=1)

def comp_mask(i):
    m = (labels == i) & (item > 0)
    return fill_holes(cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)))

def named(x, y):  # the component under a point
    return labels[y, x]

LAYOUT = {
    # name: a point inside the piece
    "title": (500, 130), "close": (1690, 130), "start": (320, 860),
    "stop01": (515, 880), "stop02": (737, 880), "stop03": (960, 880), "stop04": (1200, 905), "stop05": (1465, 880),
    "stop06": (1530, 600), "stop07": (1270, 600), "stop08": (965, 640), "stop09": (690, 600), "stop10": (430, 600),
    "stop11": (420, 360), "stop12": (655, 400), "stop13": (895, 360), "stop14": (1105, 360), "stop15": (1315, 360),
    "stop16": (1548, 368),
}
for name, (px, py) in LAYOUT.items():
    i = named(px, py)
    assert i > 0, name
    m = comp_mask(i)
    if name.startswith("stop") and name not in ("stop04", "stop08", "stop12", "stop16"):  # landmarks: water and navy are dash-coloured
        # bits of the dashed path touching an icon's edge belong to the sheet, not the piece
        edge = m - cv2.erode(m, np.ones((15, 15), np.uint8))
        dashlike = (hsv[..., 0] >= 98) & (hsv[..., 0] <= 118) & (hsv[..., 1] > 40) & (hsv[..., 2] < 185)
        m = (m & ~((edge > 0) & dashlike)).astype(np.uint8)
        m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
        nn, ll, ss, _ = cv2.connectedComponentsWithStats(m)
        m = (ll == 1 + int(np.argmax(ss[1:, 4]))).astype(np.uint8)
    src = clean if name.startswith("stop") else E
    save(name, src, m, 0, 0, W, H, z=2)
    pieces[name]["component"] = int(i)

# 2. The chest stands on its own (it bounces and opens): chest pixels = not red tape, not blue, in the chest's box.
cx0, cy0, cx1, cy1 = 1470, 190, 1660, 340
red = ((hsv[..., 0] < 9) | (hsv[..., 0] > 170)) & (hsv[..., 1] > 110)
chest = np.zeros((H, W), np.uint8)
chest[cy0:cy1, cx0:cx1] = ((item[cy0:cy1, cx0:cx1] > 0) & ~red[cy0:cy1, cx0:cx1]).astype(np.uint8)
chest = cv2.morphologyEx(chest, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
n2, l2, s2, _ = cv2.connectedComponentsWithStats(chest)
chest = (l2 == 1 + int(np.argmax(s2[1:, 4]))).astype(np.uint8)
chest = fill_holes(chest)
save("chest", E, chest, 0, 0, W, H, z=4)
# the X and the "2 h" label without the chest: fill the chest's place from the tape and paper around it
stop16 = comp_mask(named(1548, 368))
under = cv2.inpaint(clean, cv2.dilate(chest, np.ones((5, 5), np.uint8)), 9, cv2.INPAINT_TELEA)
save("stop16", under, np.maximum(stop16 - chest, 0) | (cv2.dilate(chest, np.ones((9, 9), np.uint8)) & stop16), 0, 0, W, H, z=2)

# 3. Footer words + lines: everything drawn under y 960 on the sheet.
foot = np.zeros((H, W), np.uint8)
foot[955:1035, 500:1400] = item[955:1035, 500:1400]
save("footer", E, foot, 0, 0, W, H, z=2)

# 4. Star, tick and plane from map-c (row 3 shows them there).
Chsv = cv2.cvtColor(C, cv2.COLOR_BGR2HSV)
def from_c(name, box, keep):
    x0, y0, x1, y1 = box
    m = np.zeros((H, W), np.uint8)
    m[y0:y1, x0:x1] = keep(Chsv[y0:y1, x0:x1], C[y0:y1, x0:x1]).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    nn, ll, ss, _ = cv2.connectedComponentsWithStats(m)
    m = fill_holes(ll == 1 + int(np.argmax(ss[1:, 4])))
    save(name, C, m, 0, 0, W, H, z=5)
# star: gold with a dark outline (hue 15-35); tick: green; plane: white/grey paper with grey lines
save_star = from_c("star", (440, 795, 515, 865), lambda h, b: ((h[..., 0] >= 10) & (h[..., 0] <= 38) & (h[..., 1] > 90)) | (h[..., 2] < 90))
save_tick = from_c("tick", (530, 775, 595, 840), lambda h, b: ((h[..., 0] >= 35) & (h[..., 0] <= 85) & (h[..., 1] > 80)) | ((h[..., 2] < 90)))
save_plane = from_c("plane", (1575, 700, 1700, 810), lambda h, b: (h[..., 1] < 45) & (h[..., 2] > 120) | (h[..., 2] < 140) & (h[..., 1] < 60))

# 5. The tape at the top stays on the sheet picture (it crosses the sheet's edge onto the cork).
TAPE = (770, 5, 1160, 115)
# 6. The blank sheet: the blue paper with its torn edge and dashed path; drawn items filled from the paper round them
# (always covered by their pieces in the game). Shadows and dashes stay.
holes = cv2.dilate(((inner == 1) & (item > 0)).astype(np.uint8), np.ones((7, 7), np.uint8))
holes[TAPE[1]:TAPE[3], TAPE[0]:TAPE[2]] &= 0  # the tape is part of the sheet picture
blank = cv2.inpaint(E, holes, 9, cv2.INPAINT_TELEA)
# Gaps get the paper's own average blue with a little fresh grain: no copied or mirrored texture (mirrored tiles made
# symmetric shapes, and symbol-like shapes have cost the account before: lessons, "look at textures before upload").
blue = np.median(E[700:760, 1000:1100].reshape(-1, 3), 0).astype(np.float32)
flat = np.clip(blue + paper_noise((700, 760, 1000, 1100)), 0, 255)
soft = cv2.GaussianBlur(holes.astype(np.float32), (0, 0), 2)[..., None]
blank = (E.astype(np.float32) * (1 - soft) + flat * soft).astype(np.uint8)
# keep only the sheet itself (plus its tape): crayons, globe and cork bits touching its edge go
sheet = cv2.morphologyEx(sheet, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
nn, ll, ss, _ = cv2.connectedComponentsWithStats(sheet)
sheet = (ll == 1 + int(np.argmax(ss[1:, 4]))).astype(np.uint8)
save("sheet", blank, sheet, 0, 0, W, H, z=1)

json.dump(pieces, open(OUT / "pieces.json", "w"), indent=1)

# Contact sheet on grey and on magenta (the safety look, every piece by eye) and a reassembly over the cork.
board = C.copy()
board[sheet == 1] = (90, 90, 90)
order = sorted(pieces, key=lambda k: pieces[k]["z"])
canvas = C.astype(np.float32).copy()
for k in order:
    p = pieces[k]
    rgba = cv2.imread(str(OUT / f"{k}.png"), cv2.IMREAD_UNCHANGED).astype(np.float32)
    a = rgba[..., 3:] / 255
    sl = (slice(p["y"], p["y"] + p["h"]), slice(p["x"], p["x"] + p["w"]))
    canvas[sl] = canvas[sl] * (1 - a) + rgba[..., :3] * a
cv2.imwrite(str(OUT / "_reassembled.png"), canvas.astype(np.uint8))
print(json.dumps({k: (v["x"], v["y"], v["w"], v["h"]) for k, v in pieces.items()}))
