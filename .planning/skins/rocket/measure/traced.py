"""Rocket sheet: every number read off the sheet, in one place (sheet pixels), and a picture that lays them over the sheet.
    python .planning/skins/rocket/measure/traced.py        writes lines-check.png (run from anywhere)
The build (build/make_spec.py) imports these; nothing is typed twice. Rulings: piece-map.json (questions, exceptions).
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "rocket", "rocket-sheet.png")
# nose tip x, y and the whole length (nose tip to the nozzle's end) in each flat view: piece-map.json's cameras
SIDE, TOP, BOTTOM = (30, 298.5, 524), (30, 661, 525), (1051, 661, 522)
END_X = 516                             # the body's back plate (the nozzle's foot), side and top view alike

# ---- 1 body: one folded-paper hull. Side-view fold lines (x, row).
RIDGE = [(30, 298.5), (60, 290), (80, 283), (100, 277), (120, 271), (150, 262), (170, 258), (200, 252), (220, 249), (232, 248),
         (440, 248), (505, 247), (516, 250)]              # top fold; a flat deck from x 232 (the rails and fins stand on it)
CHINE = [(30, 298.5), (110, 300), (215, 301), (441, 300), (516, 299)]       # the side fold: upright wall above, V underside below; wings leave from it
KEEL = [(30, 298.5), (40, 303), (60, 305), (100, 310), (150, 314), (200, 318), (240, 320), (300, 321), (441, 322), (516, 305)]
# rows 321-322 from x 243 to 446 are read through the wing the side view hangs there (exception 1): the outline's lowest row
HALF_WIDTH = [(30, 0), (40, 2.5), (80, 12.5), (130, 23.5), (180, 33.5), (220, 40.5), (240, 44), (255, 45.5), (350, 45), (400, 44),
              (440, 42.5), (470, 39), (500, 35), (516, 31)]   # top view x, half width (the bottom view agrees to 2 px where no wing covers it)
# the back: 42 at x 430-440 in the bottom view, 43 in the top view; 62 wide at the back plate (the card). body-06 ended 66 wide and
# kept its full width to x 441: its reviewer saw an even-width box from below
# The deck (flat top) as a share of the hull's width. Body: the top view draws the deck's edge 41 out where the hull is 44.5
# (walls lean out 4 degrees). Nose: the views disagree. The top view draws the top face full width; the three-quarter view
# (the approved picture) draws it a third as wide as the wall is tall; the front view about 0.55 of the width. 0.55 is MY CALL.
NOSE_DECK, BODY_DECK = 0.55, 0.92
NOSE_TO, DECK_FROM = 195, 232           # top view: the nose ends at 195-215 and a V of folds runs back to the deck's corners

# ---- 2 wing (top view; d = pixels out from the middle line): root front, tip, root back. Flat and level on the side fold (Q4).
WING = [(261.5, 44), (462, 216), (427, 44)]
WING_ROW = 300
WING_THICK = (8, 3)                     # root, tip: MY ESTIMATE, no view shows a wing edge-on (the card says so)

# ---- 3 two fold rails on the deck (top view box, side view rows), a groove 19 wide between them (Q6)
RAILS = {"x": (243, 432), "inner": 9.5, "outer": 23.5, "rows": (238, 248)}

# ---- 4 twin tail fins: the side view's REAR fin (root front, tip front, tip back, root back), which stands at the top view's
# place (Q2, Q2b). 22 either side of the middle at the foot, leaning out 8 degrees (front view), 6 thick at the foot, 3 at the top.
FIN = [(432, 245), (517, 146), (545, 146), (507, 245)]
FIN_HALF_GAP, FIN_LEAN, FIN_THICK = 22, 8.0, (6, 3)

# ---- 5 tailplanes (top view; x, d): root front, tip front, tip back, root back. Flat and level at the wings' height (Q3).
TAILPLANE = [(439, 40), (498, 99.5), (521, 99.5), (509, 40)]
TAILPLANE_THICK = (5, 3)

# ---- 6, 13 portholes: four a side on the wall. Side view centres; a silver ring 33 across, glass 23 across.
# Alan, 2026-12-07, on the first build (one shell wearing the sheet's drawn porthole, standing 7 out as the top view measures):
# "kind of a textured mess they could be deeper but also the glass and metal ring could be separate joined pieces".
# So: a metal ring standing 5 out (`lip`) and a glass dome of its own sitting in it, 12 out at its middle (`bulge`), plain clean paint.
PORTHOLES = [(239, 279), (288, 278), (334, 277), (378, 276)]
PORT = {"ring": 16.5, "glass": 11.5, "lip": 5.0, "bulge": 12.0}      # 14 (portholes-04) read as bubbles stuck on; 12 keeps the sheet's lens look

# ---- 7 nozzle (side view): a chrome can on the back plate, 50 across at its foot, 42 at its rounded rim
NOZZLE = {"x": (516, 552), "row": 277.5, "foot": 25.0, "rim": 21.0}

# ---- 8-11 paint (bands), for the checks: cream 80 from the tip, red 21, cream 30 (nose); see piece-map.json's notes

sx = lambda x: (x - SIDE[0]) / SIDE[2]; sz = lambda row: (SIDE[1] - row) / SIDE[2]
tx = lambda x: (x - TOP[0]) / TOP[2]; px = 1.0 / TOP[2]


def extents(P, thick):
    """Long, wide, thick of a flat traced outline (pixels) along its own axes: what sheet_tools.py `numbers` measures on the build.
    A swept wing's `wide` is across its own long axis, less than how far it reaches out from the body."""
    import numpy as np
    P = np.array(P, float); c = P - P.mean(0); e = np.sort(np.ptp(c @ np.linalg.svd(c, full_matrices=False)[2].T, 0))[::-1]
    return [round(float(e[0]), 1), round(float(e[1]), 1), thick]


def sizes():
    return {"wing (2)": extents(WING, WING_THICK[0]), "fin (4)": extents(FIN, FIN_THICK[0]), "tailplane (5)": extents(TAILPLANE, TAILPLANE_THICK[0])}


if __name__ == "__main__":
    from PIL import Image, ImageDraw
    Z = 3; sheet = Image.open(SHEET).convert("RGB"); pics = []
    def view(box):
        im = sheet.crop(box).resize(((box[2] - box[0]) * Z, (box[3] - box[1]) * Z), Image.LANCZOS)
        return im, ImageDraw.Draw(im), (lambda pts: [((x - box[0]) * Z, (y - box[1]) * Z) for x, y in pts])
    im, d, P = view((20, 120, 565, 335))                                                    # side view
    for line, col in ((RIDGE, (0, 255, 255)), (CHINE, (255, 255, 255)), (KEEL, (0, 255, 0))): d.line(P(line), fill=col, width=2)
    d.line(P([(WING[0][0], WING_ROW), (WING[2][0], WING_ROW)]), fill=(0, 90, 255), width=2)
    d.rectangle(P([(RAILS["x"][0], RAILS["rows"][0]), (RAILS["x"][1], RAILS["rows"][1])]), outline=(255, 255, 0), width=2)
    d.line(P(FIN + FIN[:1]), fill=(0, 255, 255), width=2)
    for x, r in PORTHOLES:
        for k in ("ring", "glass"): d.ellipse(P([(x - PORT[k], r - PORT[k]), (x + PORT[k], r + PORT[k])]), outline=(255, 255, 0), width=2)
    n = NOZZLE; d.rectangle(P([(n["x"][0], n["row"] - n["foot"]), (n["x"][1], n["row"] + n["foot"])]), outline=(0, 255, 0), width=2)
    pics.append(im)
    im, d, P = view((20, 436, 565, 888))                                                    # top view
    for s in (1, -1):
        y = lambda dd: TOP[1] - s * dd
        d.line(P([(x, y(h)) for x, h in HALF_WIDTH]), fill=(255, 255, 255), width=2)
        d.line(P([(x, y(dd)) for x, dd in WING + WING[:1]]), fill=(0, 255, 255), width=2)
        d.line(P([(x, y(dd)) for x, dd in TAILPLANE + TAILPLANE[:1]]), fill=(0, 255, 255), width=2)
        ya, yb = sorted((y(RAILS["inner"]), y(RAILS["outer"]))); d.rectangle(P([(RAILS["x"][0], ya), (RAILS["x"][1], yb)]), outline=(255, 255, 0), width=2)
        d.line(P([(FIN[0][0], y(FIN_HALF_GAP)), (FIN[3][0], y(FIN_HALF_GAP))]), fill=(0, 255, 0), width=3)
        for x, _ in PORTHOLES: d.line(P([(x - PORT["ring"], y(HALF_WIDTH[8][1] + PORT["bulge"])), (x + PORT["ring"], y(HALF_WIDTH[8][1] + PORT["bulge"]))]), fill=(255, 255, 0), width=2)
    n = NOZZLE; d.rectangle(P([(n["x"][0], TOP[1] - n["foot"]), (n["x"][1], TOP[1] + n["foot"])]), outline=(0, 255, 0), width=2)
    pics.append(im)
    W = max(p.width for p in pics); page = Image.new("RGB", (W, sum(p.height + 8 for p in pics)), (238, 233, 221)); y0 = 0
    for p in pics: page.paste(p, (0, y0)); y0 += p.height + 8
    page.save(os.path.join(HERE, "lines-check.png")); print(os.path.join(HERE, "lines-check.png")); print(sizes())
