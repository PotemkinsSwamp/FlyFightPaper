"""Mech: Alan's picture with every part that will be a RAISED piece tinted (his ruling, 2026-12-07: every plate and
every bolt his picture draws is a raised piece), the count and the triangle estimate. For Alan to look at before the
build.
    python .planning/skins/mech/measure/raised_parts.py [OUT.jpg]
Each plate is a polygon read by eye off a clean zoom of design.png (zone = that zoom's corner and scale); the script
then snaps its edge onto the drawn edge within 4 px (a watershed between the polygon shrunk and grown by 4 px).
`whole` says how many copies the model gets for each one marked (far side, underside, the fin's other face); the wing
and fin layouts are taken from the NEAR wing and fin and mirrored, so the far ones are marked but count 0.
"""
import os
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "mech", "design.png")
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "mech-raised-parts.jpg")
F = lambda n, bold=False: ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", n)

# zoom pictures the points were read from: (x0, y0, zoom, margin)
ZONES = {"real": (0, 0, 1, 0), "lw": (295, 150, 3, 26), "fins": (850, 35, 3, 26), "mid": (440, 280, 3, 26),
         "rear": (780, 280, 3, 26), "vent": (540, 440, 3, 26), "nose2": (300, 540, 3, 26), "nose3": (200, 570, 3, 26),
         "rw1": (760, 480, 3, 26), "rw2": (1050, 500, 3, 26)}

# (name, whole-model copies, zone, corners)
PLATES = [
    # far wing, top face (layout not used: the near wing's is mirrored)
    ("far wing tip", 0, "lw", [(72, 58), (347, 240), (318, 268), (238, 292), (88, 214), (58, 75)]),
    ("far wing silver band", 0, "lw", [(88, 216), (238, 294), (318, 270), (347, 242), (432, 292), (345, 432), (140, 528)]),
    ("far wing blue a", 0, "lw", [(436, 296), (585, 408), (508, 488), (352, 434)]),
    ("far wing blue b", 0, "lw", [(590, 412), (798, 550), (510, 492)]),
    ("far wing raised blue panel", 0, "lw", [(290, 508), (347, 436), (508, 494), (798, 553), (455, 640)]),
    ("far wing blue c", 0, "lw", [(145, 533), (343, 436), (290, 508), (452, 645), (438, 742), (196, 764)]),
    ("far wing blue d", 0, "lw", [(197, 770), (436, 748), (422, 832), (236, 955)]),
    ("far wing blue e", 0, "lw", [(460, 648), (600, 612), (622, 700), (548, 722), (505, 788), (430, 830)]),
    ("far wing blue f", 0, "lw", [(612, 610), (782, 566), (762, 690), (640, 712)]),
    ("far wing blue g", 0, "lw", [(795, 562), (912, 640), (830, 662), (770, 688)]),
    ("far wing root band", 0, "real", [(361, 466), (425, 421), (444, 447), (401, 474), (371, 516), (360, 510)]),
    # far fin (the face towards the middle; layout not used)
    ("far fin cap", 0, "fins", [(160, 215), (185, 175), (400, 40), (420, 48), (418, 80), (200, 222)]),
    ("far fin blue", 0, "fins", [(203, 230), (418, 90), (436, 290), (163, 492)]),
    ("far fin silver a", 0, "fins", [(292, 405), (436, 296), (445, 500), (260, 625)]),
    ("far fin silver b", 0, "fins", [(163, 497), (290, 408), (257, 628), (188, 805), (100, 805)]),
    ("far fin foot", 0, "fins", [(268, 626), (446, 503), (452, 645), (215, 760)]),
    ("far fin front strip", 0, "fins", [(158, 225), (198, 230), (158, 495), (98, 800), (58, 805), (125, 470)]),
    # near fin: cap and front strip once a fin, the four face plates on both faces, two fins
    ("fin cap", 2, "fins", [(738, 385), (770, 350), (985, 200), (1003, 210), (995, 240), (775, 400)]),
    ("fin blue", 4, "fins", [(780, 408), (988, 252), (878, 543), (594, 708)]),
    ("fin silver a", 4, "fins", [(640, 688), (878, 548), (800, 750), (650, 800)]),
    ("fin silver b", 4, "fins", [(594, 714), (640, 690), (650, 800), (540, 900), (490, 905)]),
    ("fin foot", 4, "fins", [(650, 800), (800, 750), (758, 850), (680, 898), (560, 892)]),
    ("fin front strip", 2, "fins", [(740, 390), (775, 402), (590, 712), (480, 905), (435, 905), (560, 690)]),
    # shoulder plates (far: layout not used; near: two sides)
    ("far shoulder plate", 0, "mid", [(585, 252), (600, 205), (700, 135), (760, 150), (948, 160), (958, 180), (858, 302), (592, 420)]),
    ("far shoulder end block", 0, "mid", [(464, 290), (500, 240), (585, 256), (592, 420), (602, 445), (528, 445), (515, 380), (506, 300)]),
    ("far shoulder back slab", 0, "mid", [(805, 118), (1012, 72), (1136, 90), (1140, 150), (992, 203), (962, 178), (950, 158), (765, 148)]),
    ("shoulder long plate", 2, "rear", [(110, 600), (180, 520), (400, 385), (610, 290), (645, 320), (585, 440), (485, 578), (300, 583), (120, 625)]),
    ("shoulder back plate", 2, "rear", [(650, 325), (803, 368), (768, 472), (592, 445)]),
    ("shoulder lower plate", 2, "rear", [(590, 450), (765, 478), (725, 585), (540, 665), (490, 582)]),
    # nose: the near side's plates, both sides
    ("nose top plate", 2, "nose2", [(162, 150), (320, 95), (428, 168), (412, 180), (182, 265)]),
    ("brow plate", 2, "nose3", [(283, 322), (375, 250), (482, 178), (713, 92), (884, 173), (401, 378)]),
    ("far brow plate", 0, "nose3", [(285, 318), (456, 82), (481, 176), (375, 250)]),
    ("hood over the visor", 2, "nose3", [(92, 522), (180, 325), (278, 328), (398, 383), (208, 548)]),
    ("jaw plate", 2, "nose3", [(248, 705), (612, 508), (682, 562), (312, 742)]),
    ("silver cheek strip", 2, "nose3", [(232, 848), (312, 744), (682, 572), (735, 638), (400, 772)]),
    ("far cheek strip", 0, "nose3", [(208, 308), (432, 62), (458, 72), (278, 322), (215, 318)]),
    ("nose panel behind the brow", 2, "nose2", [(430, 172), (470, 187), (790, 167), (680, 298), (588, 262)]),
    ("nose corner panel", 2, "nose2", [(684, 300), (792, 172), (878, 295)]),
    ("silver cheek block, top", 2, "nose2", [(512, 425), (672, 312), (800, 335), (612, 460)]),
    ("silver cheek block, front", 2, "real", [(421, 749), (463, 677), (497, 688), (439, 774)]),
    # near wing, top face: both wings, top and underside
    ("wing blue inner", 4, "rw1", [(410, 322), (450, 200), (590, 152), (745, 66), (858, 108), (835, 203), (692, 287)]),
    ("wing blue tile 1", 4, "rw1", [(312, 340), (692, 296), (486, 442), (314, 602), (50, 640), (150, 500), (255, 400)]),
    ("wing blue tile 2", 4, "rw1", [(484, 442), (690, 297), (828, 345), (828, 375), (617, 553), (318, 602)]),
    ("wing blue tile 3", 4, "rw1", [(832, 378), (832, 347), (1000, 392), (935, 500), (622, 560)]),
    ("wing blue outer", 4, "real", [(1040, 510), (1050, 504), (1216, 542), (1144, 575), (1052, 545), (1030, 541)]),
    ("wing raised blue panel", 4, "real", [(982, 567), (1030, 541), (1141, 571), (1142, 581), (1093, 600), (1085, 602)]),
    ("wing silver a", 4, "rw2", [(68, 458), (155, 325), (302, 272), (330, 405), (332, 432)]),
    ("wing silver b", 4, "rw2", [(308, 262), (540, 152), (700, 186), (588, 268), (585, 285), (445, 392), (332, 402)]),
    ("wing silver c", 4, "rw2", [(588, 290), (745, 372), (450, 395)]),
    ("wing tip", 4, "rw2", [(590, 268), (702, 188), (1162, 292), (1120, 348), (748, 372), (588, 284)]),
]
# plates whose drawn edge is a shadow (under a piston, at a fin's foot) or too faint to snap to: used as read
NOSNAP = {"far wing blue e", "far wing blue f", "far wing blue g", "wing blue inner", "wing blue tile 1", "wing tip", "far fin foot",
          "fin foot", "fin front strip", "fin silver a", "fin silver b", "nose top plate", "far brow plate", "nose panel behind the brow"}
# the frame round the vent panel: a ring, one each side (the slits inside stay painted and glow)
VENT = ("vent frame", 2, "vent", [(298, 412), (708, 160), (648, 445), (205, 718)])

# bolts in picture pixels: (x, y, whole-model copies). Far wing, far fin and far shoulder count 0 (mirrored from near).
BOLTS = [(335, 235, 0), (407, 240, 0), (349, 293, 0), (443, 265, 0), (405, 305, 0), (445, 340, 0), (519, 316, 0), (565, 371, 0),
         (427, 429, 0), (381, 466, 0),
         (970, 79, 0), (921, 111, 0), (974, 148, 0), (912, 196, 0), (980, 211, 0), (978, 187, 0), (892, 272, 0),
         (1150, 142, 4), (1106, 172, 4), (1077, 215, 4), (1122, 206, 4), (1114, 233, 4), (1048, 273, 4), (1095, 272, 4),
         (1024, 313, 4),
         (771, 302, 0), (667, 317, 0), (621, 343, 0), (645, 382, 0), (727, 388, 2),
         (948, 398, 2), (962, 383, 2), (941, 408, 2), (916, 444, 2), (848, 448, 2), (1022, 397, 2), (987, 457, 2), (970, 467, 2),
         (891, 353, 2),
         (330, 661, 2), (471, 687, 2), (495, 665, 2), (536, 645, 2), (302, 812, 2), (412, 761, 2),
         (921, 564, 4), (931, 563, 4), (997, 560, 4), (1088, 580, 4), (842, 659, 4), (1165, 542, 4), (1228, 556, 4),
         (1118, 617, 4), (1237, 606, 4), (1321, 595, 4), (1393, 590, 4)]

# numbered pins on what is NOT a raised plate: (number, x, y)
PINS = [(1, 150, 852), (1, 345, 733), (1, 690, 580), (2, 690, 436), (2, 975, 536), (3, 760, 398), (3, 580, 705), (3, 1062, 346), (4, 470, 462), (4, 790, 582),
        (5, 1250, 215)]
NOTES = [
    "PINK = a raised plate: its own piece, standing a little off the surface.   GREEN DOT = a raised bolt head.   The vent gets a raised pink frame.",
    "Not tinted, stays PAINT:   1  the glow (the tip, the visor, the slits in the vent)    2  scratches, streaks, rust, fold lines inside a plate, the thin lines that cut a rail into blocks",
    "Not tinted, a REAL SHAPE already:   3  the dark body, its side walls and its two rails    4  the pistons, built as your silver balls with a gold band    5  sparks: a trail idea, later",
]
BASE_TRIS = (1650, 2150)  # hull, rails, wing and fin slabs, balls, shoulder housings (the handoff's estimate less its 40 slabs)


def real(zone, pts):
    x0, y0, z, m = ZONES[zone]
    return np.array([[x0 + (x - m) / z, y0 + (y - m) / z] for x, y in pts], np.float32)


def disc(r):
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))


def snapped(bgr):
    """Every plate's polygon -> a mask whose edge sits on the drawn edge (within 4 px of the polygon)."""
    h, w = bgr.shape[:2]
    soft = cv2.bilateralFilter(bgr, 7, 40, 7)
    masks = []
    for _, _, zone, pts in PLATES:
        m = np.zeros((h, w), np.uint8)
        cv2.fillPoly(m, [np.round(real(zone, pts)).astype(np.int32)], 1)
        masks.append(m)
    markers = np.ones((h, w), np.int32)
    for m in masks:
        markers[cv2.dilate(m, disc(4)) > 0] = 0
    for i, m in enumerate(masks):
        for r in (4, 3, 2, 1, 0):
            core = cv2.erode(m, disc(r)) if r else m
            if core.sum() > 30:
                break
        markers[core > 0] = i + 2
    cv2.watershed(soft, markers)
    out = []
    for i in range(len(masks)):
        m = (markers == i + 2).astype(np.uint8)
        n, lab, stats, _ = cv2.connectedComponentsWithStats(m)
        if n > 2:
            m = (lab == 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))).astype(np.uint8)
        out.append(masks[i] if PLATES[i][0] in NOSNAP else cv2.morphologyEx(m, cv2.MORPH_CLOSE, disc(1)))
    return out


def outline(mask, eps):
    cs, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    c = max(cs, key=cv2.contourArea)
    return cv2.approxPolyDP(c, eps, True)[:, 0, :].astype(np.float32)


def main():
    bgr = cv2.imread(SRC)
    h, w = bgr.shape[:2]
    Z = 3  # drawn at 3x, saved at 1.5x
    big = cv2.resize(bgr, (w * Z, h * Z), interpolation=cv2.INTER_CUBIC)
    fill = np.zeros((h * Z, w * Z), np.uint8)
    lines = np.zeros((h * Z, w * Z), np.uint8)
    plates = whole = tris = 0
    for (name, copies, _, pts), m in zip(PLATES, snapped(bgr)):
        edge = [np.round(outline(cv2.dilate(m, disc(1)), 2.5) * Z).astype(np.int32)]
        cv2.fillPoly(fill, edge, 255)
        cv2.polylines(lines, edge, True, 255, 5, cv2.LINE_AA)
        n = len(pts)  # the build's plate has the corners read off the picture, not the snapped edge's wiggles
        plates += 1; whole += copies; tris += copies * (3 * n - 2)  # top n-2, sides 2n, open underneath (sunk in)
    # vent frame: a ring 6 px wide
    name, copies, zone, pts = VENT
    ring = np.zeros((h, w), np.uint8); cv2.fillPoly(ring, [np.round(real(zone, pts)).astype(np.int32)], 1)
    ring = ring - cv2.erode(ring, disc(6))
    ringZ = cv2.resize(ring * 255, (w * Z, h * Z), interpolation=cv2.INTER_LINEAR)
    fill = np.maximum(fill, ringZ)
    cs, _ = cv2.findContours((ringZ > 127).astype(np.uint8), cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE)
    cv2.polylines(lines, cs, True, 255, 5, cv2.LINE_AA)
    plates += 1; whole += copies; tris += copies * 16
    a = (fill.astype(np.float32) / 255 * 0.5)[..., None]
    pic = big.astype(np.float32) * (1 - a) + np.array([200, 40, 255], np.float32) * a  # BGR pink
    la = (lines.astype(np.float32) / 255)[..., None]
    pic = pic * (1 - la) + np.array([255, 255, 255], np.float32) * la
    pic = pic.astype(np.uint8)
    bolts = bolts_whole = 0
    for x, y, copies in BOLTS:
        c = (int(x * Z), int(y * Z))
        cv2.circle(pic, c, 17, (20, 40, 20), -1, cv2.LINE_AA)
        cv2.circle(pic, c, 12, (60, 255, 90), -1, cv2.LINE_AA)
        bolts += 1; bolts_whole += copies
    pic = cv2.resize(pic, (w * 3 // 2, h * 3 // 2), interpolation=cv2.INTER_AREA)
    im = Image.fromarray(cv2.cvtColor(pic, cv2.COLOR_BGR2RGB))
    d = ImageDraw.Draw(im)
    for n, x, y in PINS:
        X, Y = x * 1.5, y * 1.5
        d.ellipse([X - 22, Y - 22, X + 22, Y + 22], fill=(255, 255, 255), outline=(20, 20, 30), width=4)
        d.text((X, Y - 1), str(n), font=F(30, True), fill=(20, 20, 30), anchor="mm")
    bolt_tris = bolts_whole * 5  # a five-sided low dome, open underneath
    lo, hi = BASE_TRIS[0] + tris + bolt_tris, BASE_TRIS[1] + tris + bolt_tris
    head = ["Mech: every raised part, marked on your picture",
            f"Marked here: {plates} plates and {bolts} bolts.   Whole model, with the far side, the undersides and both faces of the fins: "
            f"{whole} plates and {bolts_whole} bolts.",
            "Size: a skin may use 4,000 triangles (the small flat faces every 3D model is made of).",
            f"This one: about {tris:,} for the plates + {bolt_tris:,} for the bolts + {BASE_TRIS[0]:,} to {BASE_TRIS[1]:,} for the body, wings, fins and balls "
            f"= about {round(lo, -2):,} to {round(hi, -2):,}."]
    PAD, W = 36, im.width
    top = 70 + 46 * 3 + 30
    bottom = 30 + 46 * len(NOTES) + 20
    page = Image.new("RGB", (W, top + im.height + bottom), (250, 248, 240))
    page.paste(im, (0, top))
    d = ImageDraw.Draw(page)
    d.text((PAD, 14), head[0], font=F(46, True), fill=(20, 20, 30))
    for i, ln in enumerate(head[1:]):
        assert d.textlength(ln, font=F(31)) < W - 2 * PAD, ln
        d.text((PAD, 80 + 46 * i), ln, font=F(31), fill=(20, 20, 30))
    for i, ln in enumerate(NOTES):
        assert d.textlength(ln, font=F(29)) < W - 2 * PAD, ln
        d.text((PAD, top + im.height + 22 + 46 * i), ln, font=F(29, i == 0), fill=(20, 20, 30))
    page.save(OUT, quality=92)
    print(OUT, page.size)
    print("marked", plates, "plates", bolts, "bolts; whole", whole, "plates", bolts_whole, "bolts; plate tris", tris, "bolt tris", bolt_tris, "total", lo, hi)


main()
