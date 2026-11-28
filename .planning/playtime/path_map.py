"""The Treasure Map's path: its centre line from the concept's dashes, the 17 points where it meets Start and the 16
stops, and the teal "how far you've got" ribbon drawn along it as the concept draws it on row 3 (one picture per leg,
so the game can show the legs walked so far).

    python .planning/playtime/path_map.py     (after cut_map.py)

Writes .planning/playtime/pieces/leg01..leg16.png, adds them to pieces.json, and writes path.json (the line, for the
paper plane).
"""
from pathlib import Path
import json
import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / ".planning/playtime/pieces"
E = cv2.imread(str(ROOT / "assets/ui/playtime/concept/map-empty.png"))
H, W = E.shape[:2]
hsv = cv2.cvtColor(E, cv2.COLOR_BGR2HSV)
pieces = json.load(open(OUT / "pieces.json"))

# Dashes: dark slate blue on the sheet.
dash = ((hsv[..., 0] >= 100) & (hsv[..., 0] <= 116) & (hsv[..., 1] > 45) & (hsv[..., 2] < 175)).astype(np.uint8)
dash[:150] = 0
dash[960:] = 0
dash = cv2.morphologyEx(dash, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
n, lab, st, cen = cv2.connectedComponentsWithStats(dash)
pts = [tuple(cen[i]) for i in range(1, n) if 25 <= st[i][4] <= 400]

# Rough route (Start -> row 3 right -> up -> row 2 left -> up -> row 1 right -> chest), to put the dashes in order.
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
# Stop anchors: where the path passes each stop (its icon's centre line), in walking order.
ANCHOR = {"start": (352, 806), "stop01": (515, 800), "stop02": (737, 800), "stop03": (958, 800),
          "stop04": (1198, 800), "stop05": (1458, 800), "stop06": (1530, 523), "stop07": (1268, 523),
          "stop08": (970, 523), "stop09": (690, 523), "stop10": (434, 523), "stop11": (420, 290),
          "stop12": (650, 290), "stop13": (896, 290), "stop14": (1103, 290), "stop15": (1314, 290),
          "stop16": (1548, 285)}
for name, p in ANCHOR.items():
    ordered.append((project(np.array(p, float))[1], p))
ordered.sort()
line = np.array([p for _, p in ordered], float)
# drop points closer than 12 px, then smooth (Chaikin, 3 rounds) keeping the ends
keep = [line[0]]
for p in line[1:]:
    if np.hypot(*(p - keep[-1])) >= 12:
        keep.append(p)
line = np.array(keep)
for _ in range(3):
    q = [line[0]]
    for a, b in zip(line[:-1], line[1:]):
        q += [0.75 * a + 0.25 * b, 0.25 * a + 0.75 * b]
    q.append(line[-1])
    line = np.array(q)
# even spacing, then a wide smoothing so the line runs level like the concept's (the dashes wobble a little)
step = np.hypot(*np.diff(line, axis=0).T)
s = np.concatenate([[0], np.cumsum(step)])
even = np.arange(0, s[-1], 3.0)
line = np.stack([np.interp(even, s, line[:, 0]), np.interp(even, s, line[:, 1])], 1)
pad = 40
padded = np.concatenate([np.repeat(line[:1], pad, 0), line, np.repeat(line[-1:], pad, 0)])
kernel = cv2.getGaussianKernel(81, 11).ravel()
line = np.stack([np.convolve(padded[:, i], kernel, "same") for i in range(2)], 1)[pad:-pad]
step = np.hypot(*np.diff(line, axis=0).T)
s = np.concatenate([[0], np.cumsum(step)])

def s_at(p):
    return float(s[int(np.argmin(np.hypot(*(line - np.array(p, float)).T)))])

stops = [s_at(ANCHOR[k]) for k in ANCHOR]

# The ribbon, drawn as the concept draws it on row 3: teal, 22 px, a lighter top edge, a darker bottom edge and a
# soft shadow under it.
TEAL, LIGHT, DARK = (150, 140, 2), (178, 168, 40), (112, 104, 0)  # BGR, measured from map-c.png row 3
def ribbon(points):
    pts_i = np.round(points).astype(np.int32).reshape(-1, 1, 2)
    canvas = np.zeros((H, W, 3), np.uint8)
    alpha = np.zeros((H, W), np.uint8)
    shadow = np.zeros((H, W), np.uint8)
    cv2.polylines(shadow, [pts_i + np.array([0, 4])], False, 255, 22, cv2.LINE_AA)
    cv2.polylines(canvas, [pts_i + np.array([0, 2])], False, DARK, 22, cv2.LINE_AA)
    cv2.polylines(canvas, [pts_i], False, TEAL, 19, cv2.LINE_AA)
    cv2.polylines(canvas, [pts_i - np.array([0, 6])], False, LIGHT, 4, cv2.LINE_AA)
    cv2.polylines(canvas, [pts_i - np.array([0, 4])], False, TEAL, 5, cv2.LINE_AA)
    cv2.polylines(alpha, [pts_i + np.array([0, 1])], False, 255, 23, cv2.LINE_AA)
    shadow = (cv2.GaussianBlur(shadow, (0, 0), 3) * 0.28).astype(np.uint8)
    a = np.maximum(alpha, shadow)
    rgb = np.where(alpha[..., None] > 0, canvas, 0).astype(np.uint8)
    return np.dstack([rgb, a])

for k in range(1, 17):
    lo, hi = stops[k - 1], stops[k]
    seg = line[(s >= lo) & (s <= hi)]
    rgba = ribbon(seg)
    ys, xs = np.where(rgba[..., 3] > 4)
    x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
    cv2.imwrite(str(OUT / f"leg{k:02d}.png"), rgba[y0:y1, x0:x1])
    # which way the leg runs, for revealing part of it: right, left or up
    dx, dy = seg[-1] - seg[0]
    way = "up" if abs(dy) > abs(dx) else ("right" if dx > 0 else "left")
    pieces[f"leg{k:02d}"] = {"x": int(x0), "y": int(y0), "w": int(x1 - x0), "h": int(y1 - y0), "z": 1, "way": way}

json.dump(pieces, open(OUT / "pieces.json", "w"), indent=1)
# the line for the plane: every ~24 px, with the distance along it, and where each stop sits
thin = [0]
for i in range(1, len(line)):
    if s[i] - s[thin[-1]] >= 24:
        thin.append(i)
if thin[-1] != len(line) - 1:
    thin.append(len(line) - 1)
json.dump({"points": [[round(float(line[i][0]), 1), round(float(line[i][1]), 1)] for i in thin],
           "s": [round(float(s[i]), 1) for i in thin], "stops": [round(v, 1) for v in stops]},
          open(OUT / "path.json", "w"))
print(len(pts), "dashes;", len(thin), "line points; stops at", [round(v) for v in stops])
