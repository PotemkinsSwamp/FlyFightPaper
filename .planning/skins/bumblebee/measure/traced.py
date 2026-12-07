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
CHINE = [(41, 322), (130, 313), (220, 300), (430, 297), (517, 289)]     # the side fold, where the wings leave: MY READING (the side view hides it behind the wing strip, exception 2)
KEEL = [(41, 322), (60, 323), (250, 323), (300, 321), (345, 318), (385, 313), (425, 309), (465, 304), (505, 300), (517, 298)]
HALF_WIDTH = [(41, 0), (60, 4.5), (90, 12), (120, 19.5), (150, 26.5), (180, 31.5), (210, 39.5), (220, 42.5), (300, 41), (430, 39),
              (450, 37.5), (470, 33), (490, 30.5), (510, 28), (517, 27)]   # top view x, half width (hidden under the wings from 220 to 430)
NOSE_DECK, BODY_DECK = 0.5, 0.84        # the flat top as a share of the hull's width. Nose: the front view draws a flat head the antennae stand on, 14 either side
# of the middle where the hull is 27 (whole-01: a ridged roof left the antennae hanging over a slope); a deck 72 wide between the wings
NOSE_TO, DECK_FROM = 212, 240

# ---- 2 wing (top view; d = pixels out from the middle line): root front, tip, root back. Flat and level on the side fold.
WING = [(220, 43), (441, 212), (427, 38)]
WING_ROW = 298
WING_THICK = (8, 3)                     # root, tip: MY ESTIMATE, no view shows a wing edge-on (the card says so)

# ---- 3 two deck rails (top view box, side view rows), a groove 6 wide between them
RAILS = {"x": (258, 392), "inner": 3.0, "outer": 12.0, "rows": (253, 262)}

# ---- 4 twin tail fins: the side view's REAR fin (root front, tip front, tip back, root back), which stands at the top view's
# place. 26 either side of the middle at the foot, leaning out 8 degrees (front view 11, top view about 6), 5 thick at the foot.
FIN = [(455, 263), (520, 161), (545, 161), (510, 263)]
FIN_HALF_GAP, FIN_LEAN, FIN_THICK = 26, 8.0, (5, 3)

# ---- 5, 6 bee wings (Alan, 2026-12-07: a forewing and a hind wing each side, as on a real bee; the small lobe the sheet draws
# at the big wing's root is a glitch, not built). Each is a flat teardrop: its root (top-view x, d out, side-view row), which way
# it points (degrees out from the body line, degrees up), its length, its greatest width, how far its outer edge is rolled down.
FOREWING = {"root": (236, 28, 268), "out": 15.0, "up": 17.0, "long": 215, "wide": 80, "roll": 32.0}
HINDWING = {"root": (250, 33, 266), "out": 38.0, "up": 10.0, "long": 150, "wide": 50, "roll": 20.0}    # MY NUMBERS, from a real bee: 70% of the forewing.
# Beside the forewing's outer edge and a little under it, as in Alan's reference (whole-01: at 30 out and 6 up it hid under the forewing from above)
BEE_WING_THICK = 3

# ---- 7 antennae: the near antenna's middle line in the side view (x, row), foot first (sunk 5 into the head), read off
# grid-antenna-side.png; the spiral at its end drawn 1.3 times its size so a thicker wire still reads as a curl. In the top
# view each is a straight bar from 15 out at its foot to 30 out at its far end (grid-antenna-top.png): it leans out as it
# reaches forward. Wire 9 thick (Alan, 2026-12-07: slightly thicker than the sheet's 6, so they can be seen), thinning round the curl.
ANTENNA_WIRE = 9.0
_STEM = [(158, 283), (158, 275), (158.6, 259.4), (160, 245), (160, 231), (158, 218), (153.6, 206.6), (146.4, 198.7), (137.9, 195.9), (129.3, 195.9)]
_C, _N, _TURNS, _END = (122.0, 212.0), 11, 1.0, 7.5   # the spiral: from the arch's end round a centre, forward, down and back up; one open turn closing in to 7.5
# (whole-02: 1.3 turns closing to 4.5 with the thicker wire made a knot; the sheet's curl is 13 across its middle, this one 18)
_r0, _a0 = math.hypot(_STEM[-1][0] - _C[0], _STEM[-1][1] - _C[1]), math.atan2(_STEM[-1][1] - _C[1], _STEM[-1][0] - _C[0])
_SIDE = _STEM + [(_C[0] + (_r0 - (_r0 - _END) * k / _N) * math.cos(_a0 - 2 * math.pi * _TURNS * k / _N), _C[1] + (_r0 - (_r0 - _END) * k / _N) * math.sin(_a0 - 2 * math.pi * _TURNS * k / _N)) for k in range(1, _N + 1)]
ANTENNA = [(x, 12 + 0.47 * max(0.0, 160 - x), r, ANTENNA_WIRE * (1.0 if i < 10 else 1.0 - 0.035 * (i - 9))) for i, (x, r) in enumerate(_SIDE)]   # x, d out, row, wire

# ---- 8 stinger: a cone on the back plate
STINGER = {"x": (517, 579), "row": 277, "foot": 9.5}

sx = lambda x: (x - SIDE[0]) / SIDE[2]; sz = lambda row: (SIDE[1] - row) / SIDE[2]
tx = lambda x: (x - TOP[0]) / TOP[2]; px = 1.0 / TOP[2]


BEE_IN, BEE_OUT = 0.85, 1.15           # the teardrop's inner and outer halves, as shares of its half width (the outer edge bulges more)


def bee_half(W, s):
    """A bee wing's half width at s (0 root .. 1 tip): a narrow stem, widest three quarters of the way out, a round end
    (beewings-01: sin(pi s^1.45)^0.8 ended in a point; the sheet's wing ends round)."""
    s = np.asarray(s, float)
    return W["wide"] / 2 * np.where(s < 0.75, (np.clip(s, 0, 1) / 0.75) ** 0.75, np.sqrt(np.clip(1 - ((s - 0.75) / 0.25) ** 2, 0, 1)))


def bee_wing(W, n=15):
    """A bee wing's frame and outline in sheet pixels (x along the body, d out from the middle, h up from the nose tip's row).
    Returns (root, u along the wing, v across it towards its outer edge, outline points round the edge)."""
    x0, d0, row = W["root"]; R = np.array([x0, d0, SIDE[1] - row], float)
    a, e = math.radians(W["out"]), math.radians(W["up"])
    u = np.array([math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)])
    v0 = np.cross(u, [0, 0, 1.0]); v0 /= np.linalg.norm(v0)                 # level, pointing outwards
    if v0[1] < 0: v0 = -v0
    w0 = np.cross(v0, u); w0 = w0 if w0[2] > 0 else -w0                      # the wing's upper face
    r = math.radians(W["roll"]); v = v0 * math.cos(r) - w0 * math.sin(r)     # the outer edge rolled down
    s = np.concatenate([np.linspace(0, 0.7, n - 7, endpoint=False), 0.75 + 0.25 * np.sin(np.linspace(-0.2, 1, 7) * np.pi / 2)])   # closer together round the end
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
    s = STINGER; d.line(P([(s["x"][0], s["row"] - s["foot"]), (s["x"][1], s["row"]), (s["x"][0], s["row"] + s["foot"])]), fill=(0, 255, 0), width=2)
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
