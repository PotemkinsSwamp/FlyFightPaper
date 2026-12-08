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
# How far out the top's corner sits (share of the half width) and how high (share of the ridge's height above the side fold).
# THE NOSE (whole-11): the top view draws the visor's glow as a narrow band beside the hood, the three-quarter view as a
# tall panel under it: both are true when the hood is a nearly flat top and the visor a STEEP WALL under its edge (seen
# from above a steep wall is narrow). So the corner follows the hood's outer edge (the glow's inner edge), not the ridge.
ROOF = [(0, 0.02), (64, 0.02), (75, 0.18), (90, 0.35), (105, 0.46), (120, 0.56), (165, 0.50), (200, 0.93), (535, 0.93)]
ROOF_UP = [(0, 1.0), (64, 1.0), (75, 0.90), (90, 0.86), (165, 0.88), (200, 1.0), (535, 1.0)]
# the back block: as tall as the rails, the fins stand on its edges. Side profile (a, r) and its half width.
BLOCK, BLOCK_HALF = [(420, 286), (420, 236), (492, 236), (450, 286)], 38      # the top view draws the hull about 36 wide here, out to the fins' feet (50: whole-04's outline was too big there)

# ---- 2 wing (a, d): root front, tip front, tip back, root back. Flat and level at the side fold.
WING, WING_ROW = [(185, 53), (449, 210), (455, 206), (409, 53)], 306
WING_T = (6.0, 3.5)                     # the solid wing's thickness at the root and at the tip (MY ESTIMATE: no view shows a wing edge-on; the front view draws it thick at the root)
# THE STACK (Alan, 2026-12-07, "Yes, that's it"): plates LIE ON the solid skin and on each other. Heights above the skin
# they lie on: a low plate, a high plate (it reaches LAP over the edge of every low neighbour), and how deep each base sits in.
LOW, HIGH, SINK, LAP = 2.4, 4.6, 1.2, 3.0
UNDER_LOW, UNDER_HIGH = 1.4, 2.6        # the underside's plates are thinner and stop at the wing's edge: at the top's heights, with a lip past the edge, they hung below the wing like skis (whole-13's reviewer)
# two high plates side by side: the first is this much lower, so the second lies over its edge too (at one height their
# overlapping tops fought and baked a dark smear: wing-01)
STEP, STEPPED = 0.7, {"wing": ("band_a",), "wing_under": ("strip",), "fin": ("band_b",)}

# ---- 3 two deck rails with a groove 10 wide between them: top line (a, r), sloped front; they stand on the ledge
RAIL = {"top": [(168, 258), (205, 241), (230, 236), (450, 236), (491, 236)], "feet": [284, 284, 284, 284, 243], "inner": 5, "outer": 24}
# its underside rises with the block's raked back face from 450 (a square end stuck out behind the block like an exhaust: whole-06)
# level, not rising to the back as the side view draws the near one (my call: Alan's picture draws them level with the hull)

# ---- 4 tail fins: outline (a, r) foot front, top front, cap's front top, top back, foot back. Foot 36 out, leaning out 8 degrees.
FIN = F([(108, 470), (300, 100), (320, 85), (518, 42), (405, 470)])
FIN_OUT, FIN_LEAN, FIN_FOOT_ROW = 36, 8.0, 236
FIN_T = (5.0, 3.5)                      # the solid fin's thickness at the foot and at the top (front and top views: about 7 and 5 with their plates)

# ---- 5 side pods: a silver ball with a gold band, lying along the ledge beside the rail (Alan: the ball, not a piston)
# ITS PLACE (Alan, 2026-12-07): the near side of the sheet's three-quarter view, mirrored: right behind the vent, against
# the rail's wall, its back end in the dark housing under the front of the shoulder plates; the gold band on its back half.
POD = {"a": (274, 322), "d": 45, "row": 266.5, "r": 17, "band": (298, 314), "band_r": 18.2}

# ---- 6 shoulder plates (top view): thick silver slabs on a low housing behind the pod
SHOULDER = {"main": T("sh", [(335, 165), (400, 152), (545, 155), (760, 185), (755, 225), (630, 250), (490, 285), (440, 240)]),
            "low_front": T("sh", [(400, 280), (490, 288), (455, 335), (378, 322)]),
            "low": T("sh", [(490, 288), (630, 252), (755, 228), (745, 300), (610, 355), (450, 345)])}
# chunky and tilted outward and down, the lower ones more (9 thick and level read as thin sheets: whole-06): top row at 45 out, rows down per pixel out; thickness
# The three-quarter view (the ball's picture): the upper plate's top is nearly level with the rail's top and it lies ON the
# lower plates, which step down and out; all three on a dark housing that the ball plugs into.
SHOULDER_TOP = {"main": (246.9, 0.22), "low_front": (254, 0.38), "low": (254, 0.38)}
SHOULDER_THICK = {"main": 10, "low_front": 9, "low": 9}
SHOULDER_UNDER = {"low_front": (0, 1), "low": (0, 1, 2)}       # the lower plates' inner-edge points: they run this far in under the upper plate
SHOULDER_LAP = 6.0
# the housing's section (d out, row), the same all along a: its top follows the plates' undersides; outside the hull it comes down to the wing
HOUSING = {"a": (312, 405), "section": [(28.5, 285), (28.5, 251.5), (47, 256.5), (67, 265.5), (67, 304), (52, 304), (52, 285)]}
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
    # ONE band from the hull's side along the wing's leading edge to the root plate: the picture with the balls draws the silver
    # there as one strip along the body's lower side; as two tiles (the top view's cheek_rear and root plate, 15 apart) they
    # read as loose pieces with blue between (whole-13's reviewer)
    "root": ("silver", [(184, 52), (230, 52), (285, 74), (295, 87), (257, 93), (239, 87), (214, 72), (184, 58.5)]),
}
WING_STACK = {"low": ("tip", "raised"), "high": ("band_a", "band_b", "root")}       # every other wing plate is the flat blue skin: painted panels with seam lines
WING_BOLTS = T("wing", [(90, 225), (215, 222), (312, 208), (388, 235), (230, 313), (495, 312), (553, 413), (690, 255), (750, 437), (540, 498),
                        (760, 515), (678, 588), (770, 645), (855, 705)])
WING_BOLTS_SMALL = T("wing", [(445, 352), (622, 405), (683, 237), (745, 352)]) + [(207.0, 55.5)]      # the last: on the band's front end

# ---- 11 fin plates (side view of the near fin; a, r): one slab each through the fin, both faces
FIN_PLATES = {
    "cap": ("silver", F([(300, 100), (320, 85), (515, 38), (520, 62), (318, 110)])),
    "blue": ("blue", F([(320, 112), (518, 66), (470, 214), (225, 276)])),
    "band_a": ("silver", F([(305, 262), (470, 218), (432, 368), (270, 390)])),
    "band_b": ("silver", F([(225, 280), (303, 263), (268, 392), (165, 468), (112, 468)])),
    "foot": ("blue_deep", F([(272, 394), (432, 372), (405, 468), (170, 468)])),
    "strip": ("blue_light", F([(300, 100), (318, 112), (225, 278), (125, 470), (108, 470)])),
}
FIN_STACK = {"low": ("foot", "strip"), "high": ("band_a", "band_b", "cap")}          # "blue" is the fin's own skin
FIN_BOLTS = F([(330, 148), (460, 118), (248, 300), (422, 255), (400, 340), (163, 435)])
FIN_BOLTS_SMALL = F([(385, 392)])

# ---- 12 nose plates (top view, the lower half; a, d): they lie on the nose's sloped side
NOSE_PLATES = {
    "brow": ("rail", T("nose", [(438, 256), (700, 256), (700, 338), (560, 300), (455, 278)])),
    "hood": ("dark", T("nose", [(288, 256), (438, 257), (456, 280), (520, 300), (512, 342)])),
    "panel": ("dark", T("nose", [(522, 300), (700, 340), (700, 352), (590, 370), (515, 346)])),
    "jaw": ("dark", T("nose", [(296, 342), (515, 348), (590, 372), (470, 392)])),
    "cheek": ("silver", T("nose", [(470, 392), (590, 372), (720, 375), (760, 412), (600, 405), (470, 402)])),
    "cheek_rear": ("silver", T("nose", [(765, 462), (950, 462), (945, 490), (765, 488)])),      # the second silver strip on the hull's edge, ahead of the pod: on top it is the front end of the wing's root band; the bottom view draws its twin underneath
    "sill": ("silver", [(66, 21.5), (121, 23.3), (121, 25.0), (66, 23.0)]),     # the thin light strip the top view draws along the windshield's lower edge: its silver frame (3 wide and high it was a blade across the glass: whole-19)
}
NOSE_STACK = {"low": ("hood", "panel", "jaw", "sill"), "high": ("brow", "cheek")}             # brow over hood over the visor's glow; cheek_rear lies on the wing's root corner (top, and its twin underneath)
NOSE_LOW, NOSE_HIGH, NOSE_LAP = 2.6, 4.4, 1.5     # (a 3 px lap grew the cheek into a blade on the steep wall: whole-11; 5.6 high it stuck out sideways like a fin: whole-13)
NOSE_ON = {"hood": "top", "brow": "top", "panel": "wall", "jaw": "wall", "cheek": "wall", "sill": "wall"}       # which face of the nose each plate lies on
NOSE_BOLTS = T("nose", [(580, 395), (632, 385), (708, 387)])
NOSE_BOLTS_SMALL = T("nose", [(598, 298), (637, 300)])
NOSE_BOLT_MID = T("nose", [(490, 255)])[0]                  # one on the ridge
# the WINDSHIELD (paint; Alan, 2026-12-07: one continuous piece of glass over the top and both sides of the nose, none of it
# underneath): the whole tip above the side fold, then an arm down each side between the hood and the jaw (top view, a, d)
GLOW = T("nose", [(30, 256), (285, 256), (512, 344), (440, 356), (296, 340)])
GLOW_TIP = 64                           # the tip is all glow this far along

# ---- 13 vent frame on each rail's outer wall (a, r): bottom front, top front, top back, bottom back; four painted slits inside
VENT = [(183, 281), (203, 246), (283, 241), (266, 276)]
VENT_BAR, VENT_SLITS = 4.0, 4
# A REAL pocket: the rail's outer wall is a skin CLAD thick with the vent's opening left out; the rail's own wall at the bottom
# of the pocket is the orange light; dark slats cross the opening flush with the wall's face, the light shows through the slits.
CLAD, SLAT_T = 6.0, 2.0
VENT_SLATS = [(0.0, 0.07), (0.20, 0.31), (0.44, 0.56), (0.69, 0.80), (0.93, 1.0)]      # shares of the opening, front to back: four slits between them
CLAD_SPAN = (170.0, 450.0)              # the clad wall, along the body


def vent_open():
    """The pocket's opening: the vent's outline in by its bar."""
    import numpy as np
    V = np.array(VENT, float); c = V.mean(0)
    return (c + (V - c) * (1 - 2 * VENT_BAR / np.linalg.norm(V[2] - V[0]) * 2.0)).tolist()


# ---- 14 the BOTTOM, from the sheet's bottom view (nose tip at 1021, 653; 529 px long). Zooms: x0, y0, zoom (no margin).
ZB = {"wing": (1200, 648, 4), "belly": (1010, 636, 3)}


def Bv(zone, pts):
    """Bottom-view zoom points -> (a, d)."""
    x0, y0, z = ZB[zone]
    return [((x0 + X / z - 1021) * L / 529, abs(y0 + Y / z - 653) * L / 529) for X, Y in pts]


WING_UNDER = {       # name -> (material, low or high, outline): the tip and the band as that view draws them
    "tip": ("dark", "low", Bv("wing", [(922, 628), (1042, 620), (1115, 845), (1080, 855), (940, 765)])),
    "band": ("silver", "high", Bv("wing", [(650, 605), (735, 557), (885, 570), (915, 630), (940, 765)])),
    "strip": ("silver", "high", Bv("wing", [(885, 568), (1028, 572), (1042, 620), (922, 628)])),
}
WING_UNDER_BOLTS = Bv("wing", [(237, 237), (530, 237), (375, 380), (607, 340), (875, 365), (730, 502), (930, 517), (745, 600), (962, 597), (888, 697), (1077, 815)])
WING_UNDER_BOLTS_SMALL = Bv("wing", [(392, 228), (838, 398)])
# the underside's seam lines (found by script: Hough lines on the dark pixels of the blue), (a, d) pairs
WING_UNDER_SEAMS = [((259.6, 42.5), (366.9, 135.8)), ((371.2, 74.2), (412.3, 136.2)), ((266.0, 100.0), (326.0, 99.0)), ((318.0, 89.5), (342.0, 68.5)), ((386.0, 93.0), (423.0, 98.0))]
# the silver plate under each wing root: it lies across the hull's floor and the wing's underside (rows at its inner and outer edge)
ROOT_UNDER = {"plate": Bv("wing", [(540, 140), (832, 140), (922, 296), (645, 283)]), "rows": ((30, 311.6), (70, 308.8)),
              "bolts": Bv("wing", [(618, 172), (805, 172), (678, 245), (843, 250)])}
# the belly's centre plates (half outlines, d >= 0): three in a row, the middle one lying over the ends of the other two
BELLY = {"front": Bv("belly", [(572, 51), (635, 120), (870, 120), (845, 51)]), "mid": Bv("belly", [(845, 51), (870, 120), (1120, 120), (1115, 51)]),
         "rear": [(364.7, 0.0), (366.4, 23.3), (420.0, 23.3), (420.0, 0.0)]}      # the last one ends where the floor starts to rise (the view draws it to 438)
BELLY_BOLTS = [(210.4, 14.8), (332.7, 15.5), (410.0, 15.8)]
BELLY_BOLTS_SMALL = [(150.0, 16.5), (296.3, 15.8), (373.2, 14.8)]
# (its inner edge 4 further in than first read: clamped to the floor it came out a sliver)
CHEEK_UNDER = {"plate": Bv("belly", [(238, 66), (395, 90), (450, 170), (270, 118)]), "bolts": Bv("belly", [(303, 117), (390, 143)])}
CHEEK_REAR_BOLT = (207.0, 55.5)         # the one bolt the bottom view draws on the wing-root strip's underside

# Matched to the picture with the balls (the sheet's three-quarter view; Alan's reference since 2026-12-07), by measuring:
# its medians are blue (65, 114, 177), silver (178, 177, 185), gunmetal (51, 52, 60); with the first set (sampled off his
# piston picture) the model rendered gunmetal (79, 83, 101) and silver (158, 160, 173): too light and too blue, and dull silver.
COLORS = {"blue": (62, 118, 192), "blue_light": (78, 136, 206), "blue_dark": (50, 102, 174), "silver": (194, 194, 203), "dark": (54, 57, 70),
          "rail": (70, 73, 88), "hull": (60, 62, 75), "blue_deep": (40, 60, 98), "seam": (24, 26, 34), "gold": (240, 190, 52), "pod": (196, 198, 200),
          "glow": (252, 160, 18), "glow_hot": (253, 214, 40), "bolt": (236, 237, 242), "slat": (34, 36, 46),
          "belly": (100, 104, 124)}       # the belly's centre plates: a little lighter than the slate floor they lie on, as the bottom view draws them (in the rails' tone they came out darker than the floor: whole-14)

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
