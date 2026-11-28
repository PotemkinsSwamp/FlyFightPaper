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
first, last = np.array([318.0, line[0][1] + 6]), np.array([STOP_X["stop16"], line[-1][1]])  # (318: under the flag's grass)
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

# Every pixel near the line: how far along it (s) and how far to the side (d, + is right of the way of travel).
tang = np.gradient(line, axis=0)
tang /= np.maximum(np.hypot(tang[:, 0], tang[:, 1]), 1e-6)[:, None]
corridor = np.zeros((H, W), np.uint8)
cv2.polylines(corridor, [np.round(line).astype(np.int32).reshape(-1, 1, 2)], False, 1, 64)
ys, xs = np.where(corridor > 0)
px_xy = np.stack([xs, ys], 1).astype(np.float32)
nearest = np.concatenate([np.argmin(((px_xy[i:i + 4000, None, :] - line[None, :, :].astype(np.float32)) ** 2).sum(2), 1)
                          for i in range(0, len(px_xy), 4000)])
rel = px_xy - line[nearest]
along = np.full((H, W), -1.0, np.float32)
side = np.full((H, W), 99.0, np.float32)
along[ys, xs] = s[nearest]
side[ys, xs] = rel[:, 0] * -tang[nearest, 1] + rel[:, 1] * tang[nearest, 0]
side[ys, xs] = np.where(np.hypot(rel[:, 0], rel[:, 1]) > np.abs(side[ys, xs]) + 2, 99, side[ys, xs])  # past the line's ends

# The ribbon: the concept's own crayon ribbon (a clear stretch of it on row 3, map-c.png) laid along the whole trail.
strip = []
for x in range(596, 662):
    col = np.where(teal[:, x])[0]
    if 16 <= len(col) <= 30:
        mid = int(round(col.mean()))
        strip.append(C[mid - 13:mid + 14, x].astype(np.float32))
strip = np.array(strip)                      # along x across (27) x 3
half_w = float(np.median([len(np.where(teal[:, x])[0]) for x in range(596, 662)])) / 2
strip = np.concatenate([strip, strip[::-1]])  # there and back, so it repeats without a jump
ribbon = np.zeros((H, W, 4), np.float32)
on = np.abs(side) < half_w + 1
si = (along[on] % len(strip)).astype(int)
di = np.clip(np.round(side[on] * np.where(tang[nearest[on[ys, xs]], 0] < -0.5, -1, 1)).astype(int) + 13, 0, 26)  # row 2 runs leftwards: keep the top edge on top
ribbon[on, :3] = strip[si, di]
ribbon[on, 3] = np.clip(half_w + 0.5 - np.abs(side[on]), 0, 1) * 255
shadow = cv2.GaussianBlur(np.roll(ribbon[..., 3], 3, 0), (0, 0), 3) * 0.20   # soft, as under the concept's ribbon
ribbon[..., 3] = np.maximum(ribbon[..., 3], shadow)
ribbon[ribbon[..., 3] <= shadow + 0.5, :3] = (70, 55, 40)
ribbon = np.clip(ribbon, 0, 255).astype(np.uint8)

# ---- The blue sheet: the concept's own paper, torn edge, tape and dashes; Codex's blank sheet where items sat ------
masks = np.load(OUT / "masks.npz")
sheet, inner, item = masks["sheet"], masks["inner"], masks["item"]
blank = cv2.resize(cv2.imread(str(ROOT / "assets/ui/playtime/sheets/map-blank.png")), (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32)
# Up to here the concept layer's dashes are not the concept's (the layer repainted the walked ribbon and the plane's
# place as dashes, roughly): that stretch of the trail is wiped and drawn again with clean dashes on the line.
redo_to = float(s[np.argmin(np.hypot(line[:, 0] - 1712, line[:, 1] - 640))])
holes = cv2.dilate(item, np.ones((45, 45), np.uint8))
holes[(np.abs(side) < 26) & (along >= 0) & (along <= redo_to + 6)] = 1
holes[5:115, 788:1160] = 0  # the tape stays the concept's
soft = cv2.GaussianBlur(holes.astype(np.float32), (0, 0), 4)[..., None]
plain = E.astype(np.float32) * (1 - soft) + blank * soft
paper_c, dash_c = np.array([233, 213, 178], np.float32), np.array([150, 114, 96], np.float32)
# the concept's dashes that ran through replaced paper (beside items), from its own pixels, only on the line
near = cv2.dilate(dash, np.ones((5, 5), np.uint8)) > 0
a_dash = np.clip(((paper_c - E.astype(np.float32)) / (paper_c - dash_c)).mean(2), 0, 1) * near * (item == 0)
a_dash *= (np.abs(side) < 12) & (along > redo_to + 6)
a_dash = a_dash * soft[..., 0]
# clean dashes on the redone stretch: the concept's dash size and spacing
rects = [cv2.minAreaRect(np.argwhere(lab == i)[:, ::-1].astype(np.float32)) for i in range(1, n) if 60 <= st[i][4] <= 400]
d_len = float(np.median([max(r[1]) for r in rects])) + 1
d_wide = float(np.median([min(r[1]) for r in rects])) + 1
d_s = np.sort(np.array([along[int(r[0][1]), int(r[0][0])] for r in rects if along[int(r[0][1]), int(r[0][0])] > redo_to]))
period = float(np.median([g for g in np.diff(d_s) if g < 2 * d_len + 20]))
phase = (along - (redo_to % period)) % period
a_new = np.clip(d_wide / 2 + 0.5 - np.abs(side), 0, 1) * np.clip(np.minimum(phase, d_len - phase) + 0.5, 0, 1)
a_new *= (along >= 38) & (along <= redo_to)
alpha_d = np.maximum(a_dash, a_new * 0.92)[..., None]
plain = plain * (1 - alpha_d) + dash_c * alpha_d
rgba = np.dstack([np.clip(plain, 0, 255).astype(np.uint8), sheet * 255])
sy, sx = np.where(sheet > 0)
cv2.imwrite(str(OUT / "sheet.png"), rgba[sy.min():sy.max() + 1, sx.min():sx.max() + 1])
pieces["sheet"] = {"x": int(sx.min()), "y": int(sy.min()), "w": int(sx.max() + 1 - sx.min()), "h": int(sy.max() + 1 - sy.min()), "z": 0}
print("dash %.0f x %.0f every %.0f px; clean dashes up to s=%.0f" % (d_len, d_wide, period, redo_to))

# Cut the ribbon across into pieces about 30 px long.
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
