"""Pirate sheet: every number read off the sheet, in one place, and a picture that lays them over the sheet.
    python .planning/skins/pirate/measure/traced.py        writes lines-check.png (run from anywhere)
The build (build/make_spec.py) imports these; nothing is typed twice. Rulings: piece-map.json (questions, exceptions).

Units: `a` = sheet pixels ALONG the body from the nose tip, `d` = pixels OUT from the middle line, `r` = side-view row
(up is smaller). The top view leads for a and d (gold edges read by gold_probe.py, not by eye); the side view for heights
ON the middle line (deck, masts); the front view for the wing's height (the side view draws the wing down by the keel:
exception X2).

MY CALLS where the views disagree (told to Alan with the model):
  the wing's level   front view: 59 above the keel (row 302); side view: 18 above it (row 343). Built at row 320, with the
                     outer deck 7 lower than the side view's top line: at 332 the hull was a deep tub with a wall twice as
                     tall as his picture's (r12's reviewer); at 312 with a full-height deck it read as a flat dart (r04).
  the hull's top     three levels, as the three-quarter view draws them: the wing; a narrow outer deck each side (the
                     body's own flat top, a wall down to the wing); two big box beams down the middle (30 wide, 16 to 18
                     above the deck, a sloped front face, ending where the fins stand) with the groove between, the masts
                     standing on both. His picture's strongest shapes are those two beams (22 wide and 10 high they were
                     lost: r12's reviewer).
"""
import os

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "pirate", "pirate-sheet.png")
L = 571.0                               # the whole length in pixels: nose tip to the fins' tips (side, top and bottom alike)
TOP, SIDE, BOTTOM = (96, 669), (31, 358), (949, 669)        # the nose tip in each view (x, y)
at = lambda line, a: float(np.interp(a, *np.array(line, float).T))

# ---- 1 body (a, r): a pointed nose with a ridge; behind it a flat outer deck over walls; a V underside; a raked back plate
WING_ROW = 320
DECK = [(0, 358), (25, 346), (50, 334), (100, 316), (150, 300), (186, 303), (237, 303), (347, 290), (455, 280), (529, 278)]     # the body's top on the middle line
KEEL = [(0, 358), (20, 361), (455, 361), (519, 304), (529, 298)]
# the nose is straight-sided, tip to wing root (the top view reads up to 5 narrower in the middle; followed exactly, with the
# root widened to meet the wing, it flared like a trumpet: r12's reviewer)
HALF = [(0, 0), (185, 54), (427, 54), (480, 44), (529, 38)]
# the widest line (the side fold the wings leave from): halfway between ridge and keel on the nose (so the gold cap is a
# true diamond), then up to the wing's level; behind the wings it rises with the raked back plate
CHINE = [(0, 358), (25, 353.5), (50, 347.5), (70, 343), (169, WING_ROW), (427, WING_ROW), (480, 311), (529, 290)]
# the top's corner: how far out (share of the half width) and how high (share of the top's height above the widest line).
# On the nose it sits on the straight line from ridge to fold (a plain pyramid); from 186 on it is the outer deck's edge.
ROOF = [(0, 0.5, 0.5), (166, 0.5, 0.5), (186, 0.9, 1.0), (571, 0.9, 1.0)]       # 166 to 186: the outer deck's sloped front end (over 45 px it was a ramp, not a beam's end: r08)
BODY_END = 529

# ---- 2 wing (a, d), read by gold_probe.py: front edge d = 54 + 0.4374 (a - 167.3); back edge a = 431.3 + 0.447 (d - 54);
# the tip is blunt. Flat and level.
WING = [(167.3, 54.0), (480.5, 191.0), (484.0, 190.0), (488.5, 182.0), (431.3, 54.0)]
WING_T = (5.0, 3.0)                     # thickness at the root and at the tip (MY ESTIMATE: no view shows the wing edge-on; 8 at the root made each gold strip a square bar: r09)
wt = lambda d: float(np.interp(d, [54.0, 191.0], WING_T))
front_d = lambda a: 54.0 + 0.4374 * (a - 167.3)          # the front edge
back_a = lambda d: 431.3 + 0.447 * (d - 54.0)            # the back edge

# ---- 3 the two rails down the middle (the masts stand on both), a groove 8 wide between: top line (a, r), pointed front
RAIL = {"top": [(170, 303), (184, 288), (237, 287), (347, 272), (440, 263), (462, 261)], "inner": 4, "outer": 34, "deep": 26}

# ---- 4 tail fins (a, r): foot front, top front, top back, foot back. The side view draws the near one 11 low: moved up.
# Alan, 2026-12-07, on the back view: "those fins are too high ... about the top of the mast, or the top of the sails, meaning
# the flag would be taller than them ... about 3/4 about as tall as they are now". So each top corner is three quarters of the
# way up its own edge: the tops at rows 205 to 188 (the rear sail's top is 205, the flag's 170, the mast's ball 168).
FIN_DRAWN = [(459, 280), (506, 189), (569, 161), (517, 297)]       # as the sheet draws them (118 tall), standing on the outer deck
FIN_SHARE = 0.75
FIN = [FIN_DRAWN[0], tuple(f + FIN_SHARE * (t_ - f) for f, t_ in zip(FIN_DRAWN[0], FIN_DRAWN[1])), tuple(f + FIN_SHARE * (t_ - f) for f, t_ in zip(FIN_DRAWN[3], FIN_DRAWN[2])), FIN_DRAWN[3]]
FIN_OUT, FIN_LEAN, FIN_FOOT_ROW, FIN_T = 30.0, 8.0, 279.0, (5.0, 3.5)       # foot this far out, leaning out; thickness at the foot and at the top

# ---- 5, 6 masts on the middle line: a gold foot ring, a wooden pole, a gold ball. 7 yards, 8 sails, 9 flag
MASTS = {"front": {"a": 245, "top": 210}, "rear": {"a": 345, "top": 168}}        # the ball's top row; the foot stands on the rails
MAST = {"ring": (15.0, 12.0), "collar": (8.5, 6.0), "pole": 4.0, "neck": 5.5, "ball": 8.0}       # ring: radius, height
YARDS = {"front": {"a": 241, "row": 235, "long": 87}, "rear": {"a": 341, "row": 205, "long": 94}}
YARD_R, KNOB_R = 2.5, 4.2
# Alan, 2026-12-07: the smaller sails (the sheet's). Across, how far it bellies ahead of its yard (top view), the cloth's
# height at its corners (MY CALL: the three-quarter view's share of the fins, 0.63); its foot arches up in the middle.
SAILS = {"front": {"wide": 84, "belly": 41, "tall": 60}, "rear": {"wide": 94, "belly": 48, "tall": 76}}
SAIL_T, SAIL_ARCH, SAIL_FLARE = 3.0, 0.24, 0.09        # its foot arches up in the middle; it is wider at the foot (the top view's width) than at the yard (the three-quarter view)
FLAG = {"long": 70, "tall": 30, "top": 170, "thick": 3.0, "wave": 7.0, "swing": 20.0}       # it flies back and 20 degrees to one side: straight back it was a black spike from behind (r12)          # MY CALL: between the sheet's (40) and his picture's (95)

# ---- the raised gold (Alan, 2026-12-07: what is drawn on top of something is a raised piece)
CAP = {"cone": 47, "band": (46, 69), "over": 1.2, "band_over": 2.6}             # 11 the nose cone's gold skin; 12 the riveted band behind it
STRIP_FRONT, STRIP_BACK = 11.5, 13.7    # 13, 14 the wing's edge strips: widths across (12.5 in d; 15 in a)
PROUD = {"front": 1.6, "back": 1.3, "bracket": 0.9, "fin_front": 1.3, "fin_top": 1.6}       # above the skin, each face; stepped so the upper lies over the lower
OVER = 0.8                              # every strip reaches this far past the edge it caps
# 15 the tip bracket (a, d): an arc from the front strip round to the back strip; the wood shows through the hole it leaves
BRACKET = [(408, 150), (401, 143), (405, 135), (412, 128), (422, 123), (434, 120.5), (446, 120.5),         # the outer arc
           (455, 139), (452, 137), (442, 136.5), (434, 138), (428, 142), (425.5, 149), (427, 157), (422, 158)]   # the hole's edge, back to the front strip
FIN_STRIP_FRONT, FIN_STRIP_TOP = 8.0, 7.0       # 16, 17 the fin's gold: up its front edge, along its top
# 18 rivets (a, d): on the front strip's middle line, on the back strip's, on the bracket; one big one at the tip
_f = lambda a: (a, front_d(a) - 6.3)
_b = lambda d: (back_a(d) - 7.5, d)
RIVETS = [_f(a) for a in (207, 232, 256, 280, 304, 330, 357, 384, 411, 445)] + [_b(d) for d in (150, 89, 61)] + [(411, 141), (439, 128.5), (456.5, 131)]
RIVET_TIP = (477.5, 182.5)
RIVET, RIVET_BIG, RIVET_NOSE = (4.2, 1.9), (5.2, 2.3), (3.1, 1.3)        # low domes: 2.4 high they read as spikes (r07)               # radius, height
NOSE_RIVET_A = 57

# Colours: medians sampled off Alan's picture (build/tones.py)
COLORS = {"wood": (126, 58, 28), "wood_dark": (14, 5, 3), "wood_light": (210, 120, 62), "gold": (255, 172, 56), "gold_light": (255, 232, 150),
          "cream": (255, 234, 196), "flag": (40, 40, 46)}
# His picture, measured (darkest tenth, middle, lightest tenth; middle colour): wood 32, 70, 110 (106, 57, 36); gold 107, 165, 212
# (219, 156, 70); cloth 192, 222, 242 (241, 218, 193). The sheet's three-quarter view: wood 44, 86, 127; gold 126, 177, 212.

mx = lambda a: a / L
my = lambda d: d / L
mz = lambda r: (SIDE[1] - r) / L


def strip(p, q, width, over=OVER, ext=12.0):
    """The band along the edge p -> q of a shape that lies to the LEFT of it ... or right: the side is found from `inside`.
    Returns a function inside_point -> quad [(x, y) * 4]: `over` past the edge, `width` in from it, `ext` past both ends."""
    p, q = np.array(p, float), np.array(q, float); t = (q - p) / np.linalg.norm(q - p); n = np.array((-t[1], t[0]))

    def quad(inner):
        s = 1.0 if (np.array(inner, float) - p) @ n > 0 else -1.0
        return [(p - t * ext - s * n * over).tolist(), (q + t * ext - s * n * over).tolist(), (q + t * ext + s * n * width).tolist(), (p - t * ext + s * n * width).tolist()]
    return quad


if __name__ == "__main__":
    from PIL import Image, ImageDraw
    Z = 3; sheet = Image.open(SHEET).convert("RGB"); pics = []

    def view(box):
        im = sheet.crop(box).resize(((box[2] - box[0]) * Z, (box[3] - box[1]) * Z), Image.LANCZOS)
        return im, ImageDraw.Draw(im), box

    def poly(d, box, pts, col, w=2, close=True):
        q = [((x - box[0]) * Z, (y - box[1]) * Z) for x, y in pts]; d.line(q + (q[:1] if close else []), fill=col, width=w)

    im, d, box = view((84, 466, 680, 680))                                                  # top view, the upper half (d up)
    tp = lambda P: [(TOP[0] + a, TOP[1] - dd) for a, dd in P]
    poly(d, box, tp(HALF), (255, 255, 255), close=False); poly(d, box, tp(WING), (0, 255, 255))
    c = np.mean(WING, 0)
    poly(d, box, tp(strip(WING[0], WING[1], STRIP_FRONT)(c)), (0, 255, 0)); poly(d, box, tp(strip(WING[3], WING[4], STRIP_BACK)(c)), (0, 255, 0))
    poly(d, box, tp(BRACKET), (255, 0, 255))
    for a, dd in RIVETS + [RIVET_TIP]:
        x, y = (TOP[0] + a - box[0]) * Z, (TOP[1] - dd - box[1]) * Z; d.ellipse([x - 6, y - 6, x + 6, y + 6], outline=(255, 0, 0), width=2)
    for s in (RAIL["inner"], RAIL["outer"]): poly(d, box, tp([(RAIL["top"][0][0], s), (RAIL["top"][-1][0], s)]), (255, 255, 0), close=False)
    for k in MASTS:
        m, y_, s = MASTS[k], YARDS[k], SAILS[k]
        poly(d, box, tp([(y_["a"], 0), (y_["a"], y_["long"] / 2)]), (255, 255, 0), 3, close=False)
        poly(d, box, tp([(y_["a"], s["wide"] / 2), (y_["a"] - 0.55 * s["belly"], s["wide"] / 2 * 1.06), (y_["a"] - s["belly"], 0)]), (0, 0, 255), close=False)
    pics.append(im)
    im, d, box = view((22, 146, 612, 374))                                                  # side view
    sp = lambda P, low=0: [(SIDE[0] + a, r + low) for a, r in P]
    for line, col in ((DECK, (0, 255, 255)), (KEEL, (0, 255, 0)), (RAIL["top"], (255, 255, 0)), (CHINE, (255, 255, 255))): poly(d, box, sp(line), col, close=False)
    poly(d, box, sp(FIN, 11), (0, 255, 255), 3)                                             # where the side view draws the near fin (11 low)
    for k in MASTS:
        m = MASTS[k]; foot = at(RAIL["top"], m["a"]); poly(d, box, sp([(m["a"], foot), (m["a"], m["top"])]), (255, 0, 0), 3, close=False)
        y_, s = YARDS[k], SAILS[k]; poly(d, box, sp([(y_["a"], y_["row"]), (y_["a"] - s["belly"], y_["row"] + s["tall"] * (1 - SAIL_ARCH))]), (0, 0, 255), 3, close=False)
    pics.append(im)
    W = max(p.width for p in pics); page = Image.new("RGB", (W, sum(p.height + 8 for p in pics)), (238, 233, 221)); y0 = 0
    for p in pics: page.paste(p, (0, y0)); y0 += p.height + 8
    page.save(os.path.join(HERE, "lines-check.png")); print(os.path.join(HERE, "lines-check.png"), page.size)
