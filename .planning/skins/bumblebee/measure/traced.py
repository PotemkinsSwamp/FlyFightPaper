"""Bumblebee sheet: every number read off the sheet, in one place (sheet pixels), and a picture that lays them over the sheet.
    python .planning/skins/bumblebee/measure/traced.py        writes lines-check.png (run from anywhere)
The build (build/make_spec.py) imports these; nothing is typed twice. Rulings: piece-map.json (questions, exceptions).
The side view looks a little down on the plane and from ahead (lessons.md, sheets whose views disagree, point 8): only
what lies on the middle line is read off it as drawn.
"""
import math
import os

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "bumblebee", "bumblebee-sheet.png")
# nose tip x, y and the whole length (nose tip to the stinger's tip) in each flat view: piece-map.json's cameras
SIDE, TOP, BOTTOM = (41, 322, 540), (41, 662, 538), (1081, 662, 541)
END_X = 517                             # the body's back plate (the stinger's foot)

# ---- 1 body: one folded-paper hull. Side-view fold lines (x, row).
RIDGE = [(41, 322), (75, 310), (120, 293), (165, 276), (210, 270), (220, 269), (240, 262), (440, 262), (505, 264), (517, 266)]
# top fold: a sloping ridge on the nose, a step up at the shoulder (x 220 to 240), then a flat deck (rails, fins and bee wings stand on it)
CHINE = [(41, 322), (130, 311), (220, 291), (430, 289), (517, 284)]     # the side fold, where the wings leave: MY READING (the side view hides it behind the wing strip,
# exception 2). whole-04 had it at 297: beside the sheet's three-quarter picture the walls stood too tall; the front view puts the wings about 20 under the deck
KEEL = [(41, 322), (60, 323), (250, 323), (300, 321), (345, 318), (385, 313), (425, 309), (465, 304), (505, 300), (517, 298)]
HALF_WIDTH = [(41, 0), (60, 4.5), (90, 12), (120, 19.5), (150, 26.5), (180, 31.5), (210, 39.5), (220, 42.5), (300, 41), (430, 39),
              (445, 37), (460, 33), (475, 29), (490, 24), (505, 19.5), (517, 13)]   # top view x, half width (hidden under the wings from 220 to 430).
# Behind the wings it is read off the BOTTOM view: in the top view the fins' leaning tops lie 23 to 36 out and were measured as the
# body (whole-05: a blunt box ending 54 wide where the sheet tapers into the stinger; its reviewer saw a crate from the game's camera)
NOSE_DECK, BODY_DECK = 0.5, 0.84        # the flat top as a share of the hull's width. Nose: the front view draws a flat head the antennae stand on, 14 either side
# of the middle where the hull is 27 (whole-01: a ridged roof left the antennae hanging over a slope); a deck 72 wide between the wings
NOSE_TO, DECK_FROM = 212, 240
TAIL_DECK = (440, 490, 0.96)             # over the tapering tail the flat top widens to nearly the whole hull, so the fins keep a deck to stand on

# ---- 2 wing (top view; d = pixels out from the middle line): root front, tip, root back. Flat and level on the side fold.
WING = [(220, 43), (441, 212), (427, 38)]
WING_ROW = 289
WING_THICK = (8, 3)                     # root, tip: MY ESTIMATE, no view shows a wing edge-on (the card says so)

# ---- 3 two deck rails (top view box, side view rows), a groove 6 wide between them
RAILS = {"x": (258, 392), "inner": 3.0, "outer": 12.0, "rows": (253, 262)}

# ---- 4 twin tail fins: the side view's REAR fin (root front, tip front, tip back, root back), which stands at the top view's
# place. 26 either side of the middle at the foot, leaning out 8 degrees (front view 11, top view about 6), 5 thick at the foot.
FIN_LEAD, FIN_TRAIL = [(449, 263), (526, 168), (560, 158)], [(519, 263), (564, 158)]      # the drawn fin's front edge (with its sloped top) and back edge
FIN = FIN_LEAD + FIN_TRAIL[::-1]
FIN_SHIFT = 26      # the side view looks from a little ahead and draws the near fin this far behind its real place: built this much further forward, where
# the top view ends the fins' tops (538). whole-06 used a guessed outline (square top, 20 narrower at the back): its front upper corner lay on the
# sheet's background and the fins came out with pink blotches
FIN_HALF_GAP, FIN_LEAN, FIN_THICK = 26, 8.0, (5, 3)
FIN_FOOT = (25, 17)                     # the foot's front and back ends, out from the middle: toed in 8 degrees to follow the tapering tail (the sheet's top view leaves the back half hanging over it)

# ---- 5, 6 bee wings (Alan, 2026-12-07: a forewing and a hind wing each side, as on a real bee; the small lobe the sheet draws
# at the big wing's root is a glitch, not built). Each is a flat teardrop: its root (top-view x, d out, side-view row), which way
# it points (degrees out from the body line, degrees up), its length, its greatest width, how far its outer edge is rolled down.
FOREWING = {"root": (236, 28, 268), "out": 15.0, "up": 17.0, "long": 215, "wide": 80, "roll": 32.0}
HINDWING = {"root": (250, 33, 266), "out": 32.0, "up": 10.0, "long": 150, "wide": 50, "roll": 20.0}    # MY NUMBERS, from a real bee: 70% of the forewing.
# Beside the forewing's outer edge and a little under it, as in Alan's reference (whole-01: at 30 out and 6 up it hid under the forewing from above)
BEE_WING_THICK = 3

# ---- 7 antennae: the near antenna's middle line in the side view (x, row), foot first (sunk 5 into the head). Alan,
# 2026-12-07 (build/alan-antenna-sketch.png): half the sheet's height, the stalk leaning BACK from its foot, then curling
# forward over the top, down and in. The sheet draws a tall stalk leaning forward (80 tall, the curl 50 ahead of the foot):
# that is not built. In the top view each leans out as it rises, as the sheet draws it.
ANTENNA_WIRE = 7.5                      # 9 (whole-03) read as heavy horns from the game's camera; 7.5 is a quarter thicker than the sheet's 6
_STEM = [(161, 283), (165.0, 275.75), (169.0, 268.5), (172.9, 261.25), (176.9, 254.0)]     # a straight stalk, 29 degrees back from upright
_C, _N, _TURNS, _END = (166.5, 248.0), 16, 0.9, 4.5    # the curl: from the stalk's top round a centre, up, forward, down and back in; under one turn, so the
# thick wire never lies on itself (whole-02: 1.3 turns closing to 4.5 made a knot). Its top is 42 above the deck where the sheet's is 85
_r0, _a0 = math.hypot(_STEM[-1][0] - _C[0], _STEM[-1][1] - _C[1]), math.atan2(_STEM[-1][1] - _C[1], _STEM[-1][0] - _C[0])
_SIDE = _STEM + [(_C[0] + (_r0 - (_r0 - _END) * k / _N) * math.cos(_a0 - 2 * math.pi * _TURNS * k / _N), _C[1] + (_r0 - (_r0 - _END) * k / _N) * math.sin(_a0 - 2 * math.pi * _TURNS * k / _N)) for k in range(1, _N + 1)]
def _smooth(pts, n=26):
    """The traced line as n evenly spaced points on a smoothed curve (hand-read points left kinks the tube showed as lumps:
    whole-03). Corners cut twice, then stepped evenly along its length. numpy only: this file is also read inside Blender."""
    P = np.array(pts, float)
    for _ in range(2):
        P = np.vstack([P[:1], np.stack([0.75 * P[:-1] + 0.25 * P[1:], 0.25 * P[:-1] + 0.75 * P[1:]], 1).reshape(-1, 2), P[-1:]])
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); at = np.linspace(0, L[-1], n)
    return [(float(np.interp(a, L, P[:, 0])), float(np.interp(a, L, P[:, 1]))) for a in at]
_SIDE = _smooth(_SIDE)
_L = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(np.array(_SIDE), axis=0).T))])
ANTENNA_OUT = (12, 14)                  # out from the middle line at the foot, and how much further out by the tip: the stalk leans out 9 degrees and the curl
# winds on outwards, so its tip lies beside the stalk, not in it. The tube is built with a carried section (make_spec: "frame"), so no drift is needed against pinching
_thin = lambda i: (1.0 if i < 14 else 1.0 - 0.036 * (i - 13)) * (0.55 if i == len(_SIDE) - 1 else 1.0)     # thinning round the curl to 0.6, as the sheet draws it; a rounded tip
ANTENNA = [(x, ANTENNA_OUT[0] + ANTENNA_OUT[1] * float(_L[i] / _L[-1]), r, ANTENNA_WIRE * _thin(i)) for i, (x, r) in enumerate(_SIDE)]   # x, d out, row, wire

# ---- 8 stinger: a cone on the back plate
STINGER = {"x": (517, 579), "row": 277, "foot": (12.5, 8.5)}    # half across (bottom view), half up (side view): it carries on the tail's taper

sx = lambda x: (x - SIDE[0]) / SIDE[2]; sz = lambda row: (SIDE[1] - row) / SIDE[2]
tx = lambda x: (x - TOP[0]) / TOP[2]; px = 1.0 / TOP[2]


BEE_IN, BEE_OUT = 0.85, 1.15           # the teardrop's inner and outer halves, as shares of its half width (the outer edge bulges more)


def bee_half(W, s):
    """A bee wing's half width at s (0 root .. 1 tip): a narrow stem, widest three quarters of the way out, a round end
    (beewings-01: sin(pi s^1.45)^0.8 ended in a point; the sheet's wing ends round)."""
    s = np.asarray(s, float)
    return W["wide"] / 2 * np.where(s < 0.62, (np.clip(s, 0, 1) / 0.62) ** 0.75, np.sqrt(np.clip(1 - ((s - 0.62) / 0.38) ** 2, 0, 1)))    # widest at 0.75 with a quarter-length cap was blunter than the sheet's long oval (whole-05)


def bee_wing(W, n=19):
    """A bee wing's frame and outline in sheet pixels (x along the body, d out from the middle, h up from the nose tip's row).
    Returns (root, u along the wing, v across it towards its outer edge, outline points round the edge)."""
    x0, d0, row = W["root"]; R = np.array([x0, d0, SIDE[1] - row], float)
    a, e = math.radians(W["out"]), math.radians(W["up"])
    u = np.array([math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)])
    v0 = np.cross(u, [0, 0, 1.0]); v0 /= np.linalg.norm(v0)                 # level, pointing outwards
    if v0[1] < 0: v0 = -v0
    w0 = np.cross(v0, u); w0 = w0 if w0[2] > 0 else -w0                      # the wing's upper face
    r = math.radians(W["roll"]); v = v0 * math.cos(r) - w0 * math.sin(r)     # the outer edge rolled down
    s = np.concatenate([np.linspace(0, 0.6, n - 10, endpoint=False), 0.62 + 0.38 * np.sin(np.linspace(-0.05, 1, 10) * np.pi / 2)])   # closer together round the end
    half = bee_half(W, s)
    inner, outer = [R + u * W["long"] * a_ - v * h * BEE_IN for a_, h in zip(s, half)], [R + u * W["long"] * a_ + v * h * BEE_OUT for a_, h in zip(s, half)]
    return R, u, v, outer + inner[-2:0:-1]


def extents(P, thick):
    """Long, wide, thick of a flat traced outline (pixels) along its own axes: what sheet_tools.py `numbers` measures on the build."""
    P = np.array(P, float); c = P - P.mean(0); e = np.sort(np.ptp(c @ np.linalg.svd(c, full_matrices=False)[2].T, 0))[::-1]
    return [round(float(e[0]), 1), round(float(e[1]), 1), thick]


def sizes():
    return {"wing (2)": extents(WING, WING_THICK[0]), "fin (4)": extents(FIN, FIN_THICK[0]),
            "forewing (5)": extents(bee_wing(FOREWING)[3], BEE_WING_THICK), "hind wing (6)": extents(bee_wing(HINDWING)[3], BEE_WING_THICK)}


if __name__ == "__main__":
    from PIL import Image, ImageDraw
    Z = 3; sheet = Image.open(SHEET).convert("RGB"); pics = []
    def view(box):
        im = sheet.crop(box).resize(((box[2] - box[0]) * Z, (box[3] - box[1]) * Z), Image.LANCZOS)
        return im, ImageDraw.Draw(im), (lambda pts: [((x - box[0]) * Z, (y - box[1]) * Z) for x, y in pts])
    im, d, P = view((20, 140, 600, 340))                                                    # side view
    for line, col in ((RIDGE, (0, 255, 255)), (CHINE, (255, 255, 255)), (KEEL, (0, 255, 0))): d.line(P(line), fill=col, width=2)
    d.rectangle(P([(RAILS["x"][0], RAILS["rows"][0]), (RAILS["x"][1], RAILS["rows"][1])]), outline=(255, 255, 0), width=2)
    d.line(P(FIN + FIN[:1]), fill=(0, 255, 255), width=2)
    for W, col in ((FOREWING, (0, 90, 255)), (HINDWING, (255, 255, 255))):
        o = bee_wing(W)[3]; d.line(P([(q[0], SIDE[1] - q[2]) for q in o + o[:1]]), fill=col, width=2)
    s = STINGER; d.line(P([(s["x"][0], s["row"] - s["foot"][1]), (s["x"][1], s["row"]), (s["x"][0], s["row"] + s["foot"][1])]), fill=(0, 255, 0), width=2)
    pics.append(im)
    im, d, P = view((20, 436, 600, 888))                                                    # top view
    for m in (1, -1):
        y = lambda dd: TOP[1] - m * dd
        d.line(P([(x, y(h)) for x, h in HALF_WIDTH]), fill=(255, 255, 255), width=2)
        d.line(P([(x, y(dd)) for x, dd in WING + WING[:1]]), fill=(0, 255, 255), width=2)
        ya, yb = sorted((y(RAILS["inner"]), y(RAILS["outer"]))); d.rectangle(P([(RAILS["x"][0], ya), (RAILS["x"][1], yb)]), outline=(255, 255, 0), width=2)
        d.line(P([(FIN[0][0], y(FIN_HALF_GAP)), (FIN[3][0], y(FIN_HALF_GAP))]), fill=(0, 255, 0), width=3)
        for W, col in ((FOREWING, (0, 90, 255)), (HINDWING, (255, 255, 255))):
            o = bee_wing(W)[3]; d.line(P([(q[0], y(q[1])) for q in o + o[:1]]), fill=col, width=2)
    pics.append(im)
    W_ = max(p.width for p in pics); page = Image.new("RGB", (W_, sum(p.height + 8 for p in pics)), (238, 233, 221)); y0 = 0
    for p in pics: page.paste(p, (0, y0)); y0 += p.height + 8
    page.save(os.path.join(HERE, "lines-check.png")); print(os.path.join(HERE, "lines-check.png")); print(sizes())
