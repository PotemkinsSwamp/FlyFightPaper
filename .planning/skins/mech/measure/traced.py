"""Mech sheet: every number read off the sheet, in one place, and a picture that lays them over the sheet.
    python .planning/skins/mech/measure/traced.py        writes lines-check.png (run from anywhere)
The build (build/make_spec.py) imports these; nothing is typed twice. Rulings: piece-map.json (questions, exceptions).

Units here: `a` = sheet pixels ALONG the body from the nose tip, `d` = pixels OUT from the middle line, `r` = side-view
row (up is smaller). The top view leads for a and d. The side view is drawn from ahead and above (make_map.py's
docstring): a piece d out is drawn about d behind its place and 0.57 d lower, so side-view readings are moved back
(the fin: 18 forward, 7.5 up). Plates were read by eye off 4x clean zooms of the sheet (`ZT`: each zoom's corner and
scale; its points are that zoom picture's pixels) so they can be checked against the same zoom again.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "mech", "mech-sheet.png")
L = 535.0                               # the whole length in pixels, nose tip to the fins' tips (side and top view alike)
TOP, SIDE = (61, 653), (17, 306)        # the nose tip in the top view (x, y) and in the side view (x, row)
ZT = {"wing": (300, 686, 4), "nose": (60, 596, 4), "sh": (290, 650, 4)}       # top-view zooms: x0, y0, zoom (margin 26)
FIN_ZOOM = (436, 132, 4)                # the side-view zoom of the near fin


def T(zone, pts):
    """Top-view zoom points -> (a, d)."""
    x0, y0, z = ZT[zone]
    return [(x0 + (X - 26) / z - TOP[0], y0 + (Y - 26) / z - TOP[1]) for X, Y in pts]


def F(pts):
    """Side-view fin zoom points -> (a, r) at the fin's true place: drawn 18 behind and 7.5 low (the near copy)."""
    x0, y0, z = FIN_ZOOM
    return [(x0 + (X - 26) / z - SIDE[0] - 18, y0 + (Y - 26) / z - 7.5) for X, Y in pts]


# ---- 1 body: a gunmetal folded-paper hull (a, r). A wedge nose with its ridge on the middle line, a low wide ledge behind
# it (row 282) that the rails, pods and shoulder plates stand on, a nearly flat underside. The wings leave at the side fold.
RIDGE = [(0, 306), (25, 294), (50, 282), (75, 269), (100, 257), (165, 257), (200, 282), (448, 282)]
KEEL = [(0, 306), (20, 310), (60, 312), (420, 312), (435, 300), (448, 287)]     # the back plate is raked: the hull ends in an edge under the back block
HALF = [(0, 0), (25, 9), (50, 17), (75, 25), (100, 33), (125, 41), (150, 44), (185, 52), (230, 55), (420, 55), (448, 53)]
CHINE_ROW, BODY_END = 306, 448
ROOF = [(0, 0.02), (165, 0.02), (200, 0.93), (535, 0.93)]     # how far out the top's corner sits (share of the half width): a sharp ridge on the nose (each plate then lies on one slope), a deck behind
# the back block: as tall as the rails, the fins stand on its edges. Side profile (a, r) and its half width.
BLOCK, BLOCK_HALF = [(420, 286), (420, 236), (492, 236), (450, 286)], 38      # the top view draws the hull about 36 wide here, out to the fins' feet (50: whole-04's outline was too big there)

# ---- 2 wing (a, d): root front, tip front, tip back, root back. Flat and level at the side fold.
WING, WING_ROW = [(185, 53), (449, 210), (455, 206), (409, 53)], 306
WING_BASE, PLATE_OUT = 3.0, 3.0         # the bare slab's thickness; how far a plate stands off each face (MY ESTIMATE: no view shows a wing edge-on)

# ---- 3 two deck rails with a groove 10 wide between them: top line (a, r), sloped front; they stand on the ledge
RAIL = {"top": [(168, 258), (205, 241), (230, 236), (450, 236), (491, 236)], "feet": [284, 284, 284, 284, 243], "inner": 5, "outer": 24}
# its underside rises with the block's raked back face from 450 (a square end stuck out behind the block like an exhaust: whole-06)
# level, not rising to the back as the side view draws the near one (my call: Alan's picture draws them level with the hull)

# ---- 4 tail fins: outline (a, r) foot front, top front, cap's front top, top back, foot back. Foot 36 out, leaning out 8 degrees.
FIN = F([(108, 470), (300, 100), (320, 85), (518, 42), (405, 470)])
FIN_OUT, FIN_LEAN, FIN_FOOT_ROW, FIN_BASE = 36, 8.0, 236, 3.0

# ---- 5 side pods: a silver ball with a gold band, lying along the ledge beside the rail (Alan: the ball, not a piston)
POD = {"a": (244, 293), "d": 54, "row": 268, "r": 18, "band": (261.5, 275.5), "band_r": 19.3}

# ---- 6 shoulder plates (top view): thick silver slabs on a low housing behind the pod
SHOULDER = {"main": T("sh", [(335, 165), (400, 152), (545, 155), (760, 185), (755, 225), (630, 250), (490, 285), (440, 240)]),
            "low_front": T("sh", [(400, 280), (490, 288), (455, 335), (378, 322)]),
            "low": T("sh", [(490, 288), (630, 252), (755, 228), (745, 300), (610, 355), (450, 345)])}
# chunky and tilted outward and down, the lower ones more (9 thick and level read as thin sheets: whole-06): top row at 45 out, rows down per pixel out; thickness
SHOULDER_TOP = {"main": (257, 0.10), "low_front": (263, 0.38), "low": (263, 0.38)}
SHOULDER_THICK = {"main": 13, "low_front": 11, "low": 11}
HOUSING = {"a": (286, 405), "d": (34, 72), "rows": (271, 285)}
SHOULDER_BOLTS = {"main": T("sh", [(418, 185), (498, 250), (638, 213), (722, 198)]), "low": T("sh", [(522, 322), (577, 327), (660, 310), (723, 275)])}

# ---- 10 wing plates (top view of the lower wing): name -> (material, outline). One slab each, through the wing: it stands
# off the top and the underside alike (told to Alan: the undersides get the same plates as the faces his picture shows).
WING_PLATES = {
    "tip": ("dark", T("wing", [(708, 560), (830, 545), (895, 735), (860, 745), (728, 660)])),
    "band_a": ("silver", T("wing", [(452, 488), (538, 452), (612, 470), (572, 548)])),
    "band_b": ("silver", T("wing", [(612, 470), (650, 460), (815, 490), (830, 545), (708, 560), (728, 660), (572, 548)])),
    "raised": ("blue_light", T("wing", [(465, 300), (600, 280), (628, 340), (655, 450), (540, 455), (520, 440)])),
    "outer_a": ("blue", T("wing", [(578, 215), (700, 170), (755, 320), (625, 332), (600, 280)])),
    "outer_b": ("blue", T("wing", [(628, 340), (755, 325), (790, 410), (815, 488), (650, 458), (645, 388)])),
    "inner": ("blue_dark", T("wing", [(222, 190), (420, 205), (575, 215), (600, 280), (468, 297)])),
    "root_panel": ("blue_dark", [(192, 55), (222, 74), (414, 74), (409, 55)]),     # under the pod and the shoulder plates: the top view hides it; bare, it showed as a black strip from behind (whole-06)
    "tile_a": ("blue", T("wing", [(110, 268), (250, 247), (330, 320), (228, 336)])),
    "tile_b": ("blue", T("wing", [(258, 245), (290, 222), (466, 298), (462, 312), (332, 320)])),
    "tile_c": ("blue", T("wing", [(232, 340), (332, 324), (462, 315), (480, 388), (335, 402)])),
    "tile_d": ("blue", T("wing", [(338, 408), (482, 392), (520, 442), (540, 455), (452, 486)])),
    "root": ("silver", [(227, 75), (285, 74), (295, 87), (257, 93), (239, 87)]),
}
WING_BOLTS = T("wing", [(90, 225), (215, 222), (312, 208), (388, 235), (230, 313), (495, 312), (553, 413), (690, 255), (750, 437), (540, 498),
                        (760, 515), (678, 588), (770, 645), (855, 705)])
WING_BOLTS_SMALL = T("wing", [(445, 352), (622, 405), (683, 237), (745, 352)])

# ---- 11 fin plates (side view of the near fin; a, r): one slab each through the fin, both faces
FIN_PLATES = {
    "cap": ("silver", F([(300, 100), (320, 85), (515, 38), (520, 62), (318, 110)])),
    "blue": ("blue", F([(320, 112), (518, 66), (470, 214), (225, 276)])),
    "band_a": ("silver", F([(305, 262), (470, 218), (432, 368), (270, 390)])),
    "band_b": ("silver", F([(225, 280), (303, 263), (268, 392), (165, 468), (112, 468)])),
    "foot": ("blue_deep", F([(272, 394), (432, 372), (405, 468), (170, 468)])),
    "strip": ("blue_light", F([(300, 100), (318, 112), (225, 278), (125, 470), (108, 470)])),
}
FIN_BOLTS = F([(330, 148), (460, 118), (248, 300), (422, 255), (400, 340), (163, 435)])
FIN_BOLTS_SMALL = F([(385, 392)])

# ---- 12 nose plates (top view, the lower half; a, d): they lie on the nose's sloped side
NOSE_PLATES = {
    "brow": ("rail", T("nose", [(438, 256), (700, 256), (700, 338), (560, 300), (455, 278)])),
    "hood": ("dark", T("nose", [(288, 256), (438, 257), (456, 280), (520, 300), (512, 342)])),
    "panel": ("dark", T("nose", [(522, 300), (700, 340), (700, 352), (590, 370), (515, 346)])),
    "jaw": ("dark", T("nose", [(296, 342), (515, 348), (590, 372), (470, 392)])),
    "cheek": ("silver", T("nose", [(470, 392), (590, 372), (720, 375), (760, 412), (600, 405), (470, 402)])),
    "cheek_rear": ("silver", T("nose", [(765, 462), (950, 462), (945, 490), (765, 488)])),      # the second silver strip on the hull's edge, ahead of the pod
}
NOSE_BOLTS = T("nose", [(580, 395), (632, 385), (708, 387)])
NOSE_BOLTS_SMALL = T("nose", [(598, 298), (637, 300)])
NOSE_BOLT_MID = T("nose", [(490, 255)])[0]                  # one on the ridge
# the glow (paint): the whole tip, then an arm down each side of the nose between the hood and the jaw (top view, a, d)
GLOW = T("nose", [(30, 256), (285, 256), (512, 344), (440, 356), (296, 340)])
GLOW_TIP = 64                           # the tip is all glow this far along

# ---- 13 vent frame on each rail's outer wall (a, r): bottom front, top front, top back, bottom back; four painted slits inside
VENT = [(183, 281), (203, 246), (283, 241), (266, 276)]
VENT_BAR, VENT_SLITS = 4.0, 4

# sampled off Alan's picture (design.png), which is a little bluer and brighter than the sheet
COLORS = {"blue": (72, 122, 186), "blue_light": (86, 136, 198), "blue_dark": (58, 106, 168), "silver": (170, 172, 188), "dark": (78, 84, 108),
          "rail": (98, 105, 133), "hull": (88, 94, 118), "blue_deep": (44, 66, 104), "seam": (28, 32, 44), "gold": (245, 172, 22), "pod": (196, 198, 200),
          "glow": (252, 160, 18), "glow_hot": (253, 214, 40), "bolt": (234, 235, 240)}

mx = lambda a: a / L
my = lambda d: d / L
mz = lambda r: (SIDE[1] - r) / L


def sizes():
    """Long, wide of the traced outlines along their own axes (what sheet_tools.py `numbers` measures), for the cards."""
    import numpy as np

    def ext(P):
        P = np.array(P, float); c = P - P.mean(0)
        e = np.sort(np.ptp(c @ np.linalg.svd(c, full_matrices=False)[2].T, 0))[::-1]
        return [round(float(e[0]), 1), round(float(e[1]), 1)]
    out = {"wing": ext(WING), "fin": ext(FIN)}
    for group, plates in (("wing plate", WING_PLATES), ("fin plate", FIN_PLATES), ("nose plate", NOSE_PLATES)):
        e = np.array([ext(p) for _, p in plates.values()]); out[group + " (median)"] = [round(float(v), 1) for v in np.median(e, 0)]
    out["shoulder plate (median)"] = [round(float(v), 1) for v in np.median([ext(p) for p in SHOULDER.values()], 0)]
    return out


if __name__ == "__main__":
    from PIL import Image, ImageDraw
    Z = 3; sheet = Image.open(SHEET).convert("RGB"); pics = []
    COL = {"silver": (255, 255, 0), "dark": (255, 80, 255), "rail": (255, 80, 255)}

    def view(box):
        im = sheet.crop(box).resize(((box[2] - box[0]) * Z, (box[3] - box[1]) * Z), Image.LANCZOS)
        return im, ImageDraw.Draw(im), box

    def poly(d, box, pts, col, w=2):
        q = [((x - box[0]) * Z, (y - box[1]) * Z) for x, y in pts]; d.line(q + q[:1], fill=col, width=w)

    im, d, box = view((40, 432, 612, 880))                                                  # top view: the lower half's pieces
    tp = lambda P: [(TOP[0] + a, TOP[1] + dd) for a, dd in P]
    poly(d, box, tp(HALF + [(a, -h) for a, h in HALF[::-1]]), (255, 255, 255))
    poly(d, box, tp(WING), (0, 255, 255), 3)
    for plates in (WING_PLATES, NOSE_PLATES):
        for mat, P in plates.values(): poly(d, box, tp(P), COL.get(mat, (0, 255, 0)))
    for P in SHOULDER.values(): poly(d, box, tp(P), (255, 255, 0))
    poly(d, box, tp(GLOW), (255, 255, 255))
    for a, dd in WING_BOLTS + WING_BOLTS_SMALL + NOSE_BOLTS + NOSE_BOLTS_SMALL + [NOSE_BOLT_MID] + sum(SHOULDER_BOLTS.values(), []):
        x, y = (TOP[0] + a - box[0]) * Z, (TOP[1] + dd - box[1]) * Z; d.ellipse([x - 5, y - 5, x + 5, y + 5], outline=(255, 0, 0), width=2)
    p = POD; d.rectangle([((TOP[0] + p["a"][0]) - box[0]) * Z, (TOP[1] + p["d"] - p["r"] - box[1]) * Z, (TOP[0] + p["a"][1] - box[0]) * Z, (TOP[1] + p["d"] + p["r"] - box[1]) * Z], outline=(0, 255, 0), width=2)
    for s in (RAIL["inner"], RAIL["outer"]): d.line([((TOP[0] + RAIL["top"][0][0] - box[0]) * Z, (TOP[1] + s - box[1]) * Z), ((TOP[0] + 490 - box[0]) * Z, (TOP[1] + s - box[1]) * Z)], fill=(255, 255, 0), width=2)
    pics.append(im)
    im, d, box = view((8, 124, 576, 338))                                                   # side view: lines at their true places, the fin where it is drawn
    sp = lambda P, back=0, low=0: [(SIDE[0] + a + back, r + low) for a, r in P]
    for line, col in ((RIDGE, (0, 255, 255)), (KEEL, (0, 255, 0)), (RAIL["top"], (255, 255, 0))): d.line([((x - box[0]) * Z, (y - box[1]) * Z) for x, y in sp(line)], fill=col, width=2)
    poly(d, box, sp(BLOCK), (255, 255, 255)); poly(d, box, sp(FIN, 18, 7.5), (0, 255, 255), 3)
    for mat, P in FIN_PLATES.values(): poly(d, box, sp(P, 18, 7.5), COL.get(mat, (0, 255, 0)))
    for a, r in FIN_BOLTS + FIN_BOLTS_SMALL:
        x, y = (SIDE[0] + a + 18 - box[0]) * Z, (r + 7.5 - box[1]) * Z; d.ellipse([x - 5, y - 5, x + 5, y + 5], outline=(255, 0, 0), width=2)
    poly(d, box, sp(VENT, 24, 14), (255, 255, 255))
    pics.append(im)
    W = max(p.width for p in pics); page = Image.new("RGB", (W, sum(p.height + 8 for p in pics)), (238, 233, 221)); y0 = 0
    for p in pics: page.paste(p, (0, y0)); y0 += p.height + 8
    page.save(os.path.join(HERE, "lines-check.png")); print(os.path.join(HERE, "lines-check.png")); print(sizes())
