"""The Treasure Map's trail: its centre line (row 3 from the concept's own teal ribbon in map-c.png, the rest from the
concept's dashes), where it meets Start and the 16 stops, and the teal "how far you've got" ribbon drawn along all
of it as the concept draws it on row 3, cut across into short pieces (the game shows the pieces behind the plane, so
the ribbon's end is always under the plane).

    python .planning/playtime/path_map.py     (after cut_map.py)

Writes .planning/playtime/pieces/trail000.. .png, adds them to pieces.json (each with "s", how far along the trail it
ends), and path.json (the line, for the paper plane).
"""
from pathlib import Path
import json
import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / ".planning/playtime/pieces"
E = cv2.imread(str(ROOT / "assets/ui/playtime/concept/map-empty.png"))
C = cv2.imread(str(ROOT / ".planning/playtime/map-c.png"))
H, W = E.shape[:2]
hsv = cv2.cvtColor(E, cv2.COLOR_BGR2HSV)
Chsv = cv2.cvtColor(C, cv2.COLOR_BGR2HSV)
pieces = json.load(open(OUT / "pieces.json"))

# Dashes: dark slate blue on the sheet.
dash = ((hsv[..., 0] >= 100) & (hsv[..., 0] <= 116) & (hsv[..., 1] > 45) & (hsv[..., 2] < 175)).astype(np.uint8)
dash[:150] = 0
dash[960:] = 0
dash = cv2.morphologyEx(dash, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
n, lab, st, cen = cv2.connectedComponentsWithStats(dash)
pts = [tuple(cen[i]) for i in range(1, n) if 25 <= st[i][4] <= 400 and not (cen[i][1] > 700 and cen[i][0] < 1560)]
# Row 3 (Start to the last stop before the curve): the middle of the concept's teal ribbon, where it shows.
teal = ((Chsv[..., 0] >= 80) & (Chsv[..., 0] <= 98) & (Chsv[..., 1] > 120)).astype(np.uint8)
teal[:740] = 0
teal[860:] = 0
for x in range(365, 1560, 12):
    ys = np.where(teal[:, x])[0]
    if 16 <= len(ys) <= 30:  # the whole ribbon shows here (not half hidden by a stop)
        pts.append((float(x), float(ys.mean())))

# Rough route (Start -> row 3 right -> up -> row 2 left -> up -> row 1 right -> chest), to put the points in order.
ROUTE = np.array([(330, 806), (1540, 800), (1700, 700), (1712, 600), (1650, 535), (1540, 525), (330, 520),
                  (290, 460), (290, 330), (360, 290), (1560, 285)], float)
seg_len = np.hypot(*np.diff(ROUTE, axis=0).T)
cum = np.concatenate([[0], np.cumsum(seg_len)])

def project(p):
    best = (1e9, 0.0)
    for i in range(len(ROUTE) - 1):
        a, b = ROUTE[i], ROUTE[i + 1]
        t = np.clip(np.dot(p - a, b - a) / np.dot(b - a, b - a), 0, 1)
        d = np.hypot(*(a + t * (b - a) - p))
        if d < best[0]:
            best = (d, cum[i] + t * seg_len[i])
    return best

ordered = sorted([(project(np.array(p))[1], p) for p in pts if project(np.array(p))[0] < 60])
# Where the trail passes Start and each stop (x of the stop's middle; y joins the line on each side).
STOP_X = {"start": 352, "stop01": 515, "stop02": 737, "stop03": 958, "stop04": 1198, "stop05": 1458, "stop06": 1530,
          "stop07": 1268, "stop08": 970, "stop09": 690, "stop10": 434, "stop11": 420, "stop12": 650, "stop13": 896,
          "stop14": 1103, "stop15": 1314, "stop16": 1548}
ROW_Y = {3: 802, 2: 523, 1: 288}
def row_of(name):
    i = 0 if name == "start" else int(name[4:])
    return 3 if i <= 5 else 2 if i <= 10 else 1
line = np.array([p for _, p in ordered], float)
keep = [line[0]]
for p in line[1:]:
    if np.hypot(*(p - keep[-1])) >= 12:
        keep.append(p)
line = np.array(keep)
# even spacing, then a wide smoothing so the line runs as level as the concept's ribbon (single dashes wobble)
step = np.hypot(*np.diff(line, axis=0).T)
s = np.concatenate([[0], np.cumsum(step)])
even = np.arange(0, s[-1], 3.0)
line = np.stack([np.interp(even, s, line[:, 0]), np.interp(even, s, line[:, 1])], 1)
# the ends: out to Start and to the chest, level
first, last = np.array([STOP_X["start"], line[0][1]]), np.array([STOP_X["stop16"], line[-1][1]])
if line[0][0] > first[0]:
    line = np.concatenate([np.linspace(first, line[0], max(2, int((line[0][0] - first[0]) / 3)), endpoint=False), line])
if line[-1][0] < last[0]:
    line = np.concatenate([line, np.linspace(line[-1], last, max(2, int((last[0] - line[-1][0]) / 3)) + 1)[1:]])
pad = 60
padded = np.concatenate([np.repeat(line[:1], pad, 0), line, np.repeat(line[-1:], pad, 0)])
kernel = cv2.getGaussianKernel(121, 16).ravel()
line = np.stack([np.convolve(padded[:, i], kernel, "same") for i in range(2)], 1)[pad:-pad]
step = np.hypot(*np.diff(line, axis=0).T)
s = np.concatenate([[0], np.cumsum(step)])

def s_at_x(name):  # the point of the line on the stop's row nearest its x
    y = ROW_Y[row_of(name)]
    on_row = np.abs(line[:, 1] - y) < 40
    i = np.where(on_row)[0][np.argmin(np.abs(line[on_row, 0] - STOP_X[name]))]
    return float(s[i])
stops = [s_at_x(k) for k in STOP_X]
assert stops == sorted(stops), stops

# The ribbon, drawn as the concept draws it on row 3: teal, about 22 px, a lighter top edge, a darker bottom edge and
# a soft shadow under it.
TEAL, DARK = (150, 140, 2), (128, 119, 0)  # BGR, measured from map-c.png row 3
pts_i = np.round(line * 8).astype(np.int32).reshape(-1, 1, 2)  # 1/8 pixel
def poly(img, colour, width, dy=0):
    cv2.polylines(img, [pts_i + np.array([0, dy * 8])], False, colour, width, cv2.LINE_AA, shift=3)
canvas = np.zeros((H, W, 3), np.uint8)
alpha = np.zeros((H, W), np.uint8)
shadow = np.zeros((H, W), np.uint8)
poly(shadow, 255, 21, 4)
poly(canvas, DARK, 21, 1)   # a slightly darker lower edge only (the concept's ribbon has no outline)
poly(canvas, TEAL, 21, -1)
poly(alpha, 255, 22, 0)
shadow = (cv2.GaussianBlur(shadow, (0, 0), 3) * 0.30).astype(np.uint8)
ribbon = np.dstack([np.where(alpha[..., None] > 0, canvas, 0).astype(np.uint8), np.maximum(alpha, shadow)])

# Cut across into pieces about 30 px long: every ribbon pixel belongs to the nearest point of the line.
ys, xs = np.where(ribbon[..., 3] > 4)
px_xy = np.stack([xs, ys], 1).astype(np.float32)
nearest = np.concatenate([np.argmin(((px_xy[i:i + 4000, None, :] - line[None, :, :].astype(np.float32)) ** 2).sum(2), 1)
                          for i in range(0, len(px_xy), 4000)])
along = np.zeros((H, W), np.float32)
along[ys, xs] = s[nearest]
for old in OUT.glob("leg*.png"):
    old.unlink()
pieces = {k: v for k, v in pieces.items() if not k.startswith(("leg", "trail"))}
count = int(np.ceil(s[-1] / 30))
edges = np.linspace(0, s[-1], count + 1)
for i in range(count):
    # each piece runs 3 px on under the next one, so no hairline shows between them at odd screen scales
    m = (ribbon[..., 3] > 4) & (along >= edges[i]) & (along < edges[i + 1] + (3 if i < count - 1 else 1e9))
    if i == 0:
        m |= (ribbon[..., 3] > 4) & (along < edges[1])
    py, px = np.where(m)
    x0, y0, x1, y1 = px.min(), py.min(), px.max() + 1, py.max() + 1
    part = ribbon[y0:y1, x0:x1].copy()
    part[~m[y0:y1, x0:x1]] = 0
    cv2.imwrite(str(OUT / f"trail{i:03d}.png"), part)
    pieces[f"trail{i:03d}"] = {"x": int(x0), "y": int(y0), "w": int(x1 - x0), "h": int(y1 - y0), "z": 1, "s": round(float(edges[i + 1]), 1)}

json.dump(pieces, open(OUT / "pieces.json", "w"), indent=1)
thin = [0]
for i in range(1, len(line)):
    if s[i] - s[thin[-1]] >= 24:
        thin.append(i)
if thin[-1] != len(line) - 1:
    thin.append(len(line) - 1)
json.dump({"points": [[round(float(line[i][0]), 1), round(float(line[i][1]), 1)] for i in thin],
           "s": [round(float(s[i]), 1) for i in thin], "stops": [round(v, 1) for v in stops]},
          open(OUT / "path.json", "w"))
print(count, "trail pieces;", len(thin), "line points; stops at", [round(v) for v in stops])
