"""Balloon Booster (the Elastic Booster's new look; Alan, 2026-12-06), built in Blender from its measured piece map
(.planning/boosters/balloon/map.json, sheet .planning/boosters/sheet-balloon.png) on the boosters' shared workbench
(booster_kit.py). Every number is read off the sheet in pixels (side view for lengths and heights, top view for widths)
and placed in model units: 1 = the booster's whole length (569 px), x from its front backwards, y across, z up from
the straw's middle.

    D:/Blender/blender.exe -b --factory-startup --python tools/art/balloon_booster.py -- OUT [--only=2] [--limp] [--roblox=DIR]

Writes OUT/mesh.npz and OUT/model.blend for the concept-to-blender checks, OUT/balloon-color.png (the one 1024 picture
every piece wears) and OUT/render-*.png. The balloon is the model's body (part 0): every close-up keeps it. `--only`
builds just those map pieces on the balloon; `--limp` leaves the limp balloon on the checks' model instead of the full
one (both are always on the picture).

Alan's rulings (2026-12-06): the straw runs through the strap, whose two walls come down to the balloon; sizes from the
side and top views (the balloon a little wider than tall); soft edge shading, no hard outlines. The strap is painted
near-white: the game tints it to the team colour, and the renders here tint it the sheet's blue.
"""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from booster_kit import Booster, catmull

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(ARGS[0] if ARGS else "balloon-out"); os.makedirs(OUT, exist_ok=True)
ONLY = next(([int(v) for v in a[7:].split(",")] for a in ARGS if a.startswith("--only=")), None)
LIMP = "--limp" in ARGS

L = 569.0                       # the whole booster in sheet px = 1 model unit
NX, NY = 205.0, 219.0           # side view: the booster's front, the straw's middle height
def X(px): return (px - NX) / L
def Z(py): return (NY - py) / L
def U(px): return px / L

COLOURS = {"balloon": (248, 32, 35), "neck": (249, 35, 38), "straw": (246, 38, 41), "tape": (253, 232, 203), "strap": (58, 128, 235),
           "clip": (54, 46, 48), "handle": (200, 205, 212)}     # sampled off the sheet (sRGB 0-255)
PARTS = ["balloon", "neck", "straw", "tape", "strap", "clip", "handle"]
K = Booster("balloon", PARTS, {"balloon": 1, "neck": 2, "straw": 3, "tape": 4, "strap": 5, "clip": 6, "handle": 7}, L, ONLY)
FULL, SACK = 1, 2               # variants: the blown-up balloon, the limp one that takes its place near empty

# 1 -- the balloon: an egg, fat end forward. Per station along it (side view px): its top and bottom lines (the top lies
#      flat under the straw from 330 to 625; hidden there, it is the straw's underside less 1 px, so no daylight shows between them) and its half width
#      (top view, stretched to the side view's length). Each section is an ellipse; the last one is the neck's start.
XS = [205.6, 207, 209, 212, 216, 222, 230, 240, 255, 275, 300, 330, 360, 390, 420, 450, 480, 510, 540, 570, 600, 625, 645, 660, 672, 682, 690]
TOP = [362, 343, 334, 325, 314, 303, 290, 270, 254, 247, 244, 242.5, 242.5, 242.5, 242.5, 242.5, 242.5, 242.5, 242.5, 242.5, 242.5, 242.5, 243.5, 249, 262, 276, 290]
BOT = [378, 397, 405, 414, 423, 435, 447, 459, 473, 488, 501, 513, 520, 524, 525, 523, 519, 511, 501, 486, 465, 439, 407, 378, 362, 354, 350]
HALF = [9, 24.5, 33, 43, 51, 63, 76, 88, 103.5, 118.5, 133.5, 146.5, 154.5, 160.5, 163, 163.5, 160, 155, 146, 133.5, 115, 93.5, 71, 52, 42, 35, 31]
SIDES = 28
def section(x, top, bot, half, lump=None, sides=SIDES):
    """One ellipse across the balloon; `lump(angle)` swells or pinches it (the limp balloon), never above its top line."""
    cz, hz = (top + bot) / 2, (bot - top) / 2; ring = []
    for k in range(sides):
        a = 2 * math.pi * k / sides; r = lump(a) if lump else 1.0
        ring.append((X(x), U(half * r * math.sin(a)), Z(max(top, cz - hz * r * math.cos(a)))))
    return ring
K.variant = FULL
K.loft([section(*row) for row in zip(XS, TOP, BOT, HALF)], "balloon")

# the limp balloon (no sheet: the concept art's lower-left drawing; Alan 2026-12-06): what the shrinking balloon hands
# over to near empty (3/4 as long, under half as fat), hanging from the straw, lumpy, its skin in long wrinkles
SACK_LEN, SACK_TALL, SACK_WIDE, TOPLINE = 0.72, 0.42, 0.50, 243.0
ANCHOR, NECK_AT = 247.0, 320.0  # the shrinking balloon keeps its top-back point (690, 247) still; its neck's middle is 73 px under that line
RISE = (NECK_AT - ANCHOR) * (1 - 0.15 ** (5 / 12))             # how far the neck has risen when the limp balloon takes over (15% of the tank): the knot and clip stay there
def sack_x(x): return 690 - (690 - x) * SACK_LEN
def sack_t(x): return (x - XS[0]) / (690 - XS[0])
def wrinkle(a, t): return 0.06 * math.sin(3 * a + 7 * t) + 0.04 * math.sin(5 * a - 13 * t)        # ridges along the sack, slowly twisting
K.variant = SACK
rings = []
for x, top, bot, half in list(zip(XS, TOP, BOT, HALF))[::2]:    # seen for a moment: half the rings, 16 sides
    t = sack_t(x); grip = min(1, (1 - t) / 0.08, t / 0.04)                    # smooth where it meets the neck and at its front tip
    top2 = TOPLINE + (top - TOPLINE) * 0.45
    bot2 = top2 + max(4.0, (bot - top) * SACK_TALL * (1 + 0.22 * math.sin(9 * t + 1) * grip)) + 15 * math.sin(math.pi * t ** 0.8)
    if t > 0.93: top2, bot2 = top - RISE + (top2 - top + RISE) * (1 - t) / 0.07, bot - RISE + (bot2 - bot + RISE) * (1 - t) / 0.07   # its neck end: the full balloon's, risen
    half2 = half * (SACK_WIDE * (1 + 0.18 * math.sin(11 * t + 2.3) * grip) if t < 0.93 else SACK_WIDE + (1 - SACK_WIDE) * (t - 0.93) / 0.07)
    rings.append(section(sack_x(x), top2, bot2, half2, lambda a, t=t, g=grip: 1 + g * wrinkle(a, t), 16))
K.loft(rings, "balloon")
K.variant = 0

def lathe(xs, rs, zc, sides, name):
    """A round piece turned about a line along x at height zc (sheet px): one ring per (x, radius)."""
    K.loft([[(X(x), U(r * math.sin(2 * math.pi * k / sides)), Z(zc - r * math.cos(2 * math.pi * k / sides))) for k in range(sides)] for x, r in zip(xs, rs)], name)

# 2 -- the neck: two knot rings and a flared lip with a dimple in its end, its front sunk into the balloon's back
NECK_Z = NECK_AT
if K.want("neck"):
    lathe([680, 688, 692, 698, 704, 708, 712, 719, 726, 731, 739, 748, 758, 766, 771, 774, 775, 773, 768],
          [20, 23, 26.5, 28.5, 26, 19.5, 26, 28.5, 25.5, 18, 24, 31.5, 36.5, 38.5, 38, 35, 29, 19, 8], NECK_Z, 18, "neck")

# 3 -- the drinking straw: 423 px long, 49 across, lying on the balloon's top (2 px sunk in); a real hole in its front end
STRAW_R, HOLE_R = 24.5, 14.0
if K.want("straw"): lathe([272, 239, 239, 662], [HOLE_R, HOLE_R, STRAW_R, STRAW_R], NY, 14, "straw")

def surface(x, y):
    """The balloon's top surface (sheet px, down the page) at station x, y px off its middle line."""
    top, bot, half = (np.interp(x, XS, v) for v in (TOP, BOT, HALF)); hz = (bot - top) / 2
    return top + hz - hz * math.sqrt(max(0.0, 1 - (y / half) ** 2))

# 4 -- masking tape: two strips 49 px long and 13 thick, each over the straw and down onto the balloon on both sides
#      (123 px across); where the side view puts them, the length the top view sees flat
if K.want("tape"):
    for xc in (377.5, 584.0):
        r = STRAW_R + 5.0; down = [(y, surface(xc, y) - 4.5) for y in (63, 52, 42)]          # mid-thickness: 1.5 px sunk into straw and balloon
        arc = [(r * math.cos(math.radians(a)), NY - r * math.sin(math.radians(a))) for a in range(-30, 211, 20)]
        path = catmull(down + arc + [(-y, z) for y, z in down[::-1]], 2)                     # one strip, bent smoothly over the straw
        wide = [U(24.5 + 4.5 * min(1.0, max(0.0, (abs(y) - 30) / 30))) for y, _ in path]     # pressed down wider where it sticks to the balloon
        K.strip([(X(xc), U(y), Z(z)) for y, z in path], wide, [U(6.5)] * len(path), "tape", across=True)

# 5 -- the blue paper strap: a folded bridge ACROSS the straw (Alan's ruling: the straw runs through it and its walls
#      come down to the balloon). Flat top 100 x 64 px where the side view draws it (113), walls leaning out to feet
#      140 long and 96 apart, paper 20 px (the straw just fits between the walls), feet sunk 5 px into the balloon
STRAP_X, STRAP_TOP = 472.0, 113.0
if K.want("strap"):
    foot = surface(STRAP_X, 38) + 5
    path = [(-38, foot), (-21.4, STRAP_TOP + 10), (21.4, STRAP_TOP + 10), (38, foot)]         # the paper's middle line, across
    K.strip([(X(STRAP_X), U(y), Z(z)) for y, z in path], [U(70), U(50), U(50), U(70)], [U(10)] * 4, "strap", across=True)

# 6 -- the binder clip's body: black folded steel 76 px across, the side view's outline (110 long, about 62 tall, its
#      top leaning down to the back) with corners cut and a rolled edge along the top's front and back (where the
#      handle hooks in), sitting on the neck's rings behind the straw's end, 8 px sunk onto them
CLIP_TOP = lambda x: 232 + (x - 675) * 12 / 81                  # the flat of its top between the two rolls (sheet px, down the page)
if K.want("clip"):
    side = [(660, 238), (661, 231), (664, 226), (669, 225), (673, 228), (675, 232), (756, 244), (758, 240), (762, 238), (766, 240), (769, 244),
            (769, 250), (766, 292), (762, 300), (674, 300), (668, 294)]
    K.loft([[(X(x), U(y), Z(z)) for x, z in side] for y in (-38, 0, 38)], "clip")

# 7 -- the clip's wire handle: ONE loop lying flat on the body's top, as the top view draws it (arms 56 apart at the
#      hinge, a slight waist, a round eye 52 across at the back), 12 px wire. The side view shows its two arms one over
#      the other because it draws the loop turned to face us. Its arms' ends go into the front roll; it lies on the top
#      (2 px sunk) and its eye rests on the back roll.
if K.want("handle"):
    plan = [(2, 28, 234), (9, 28, None), (30, 27, None), (52, 23, None), (64, 20, None), (72, 23, None), (84, 26, 236), (95, 17, 233), (99, 0, 233)]   # px back from 668, off the middle, down the page
    half = [(668 + dx, y, CLIP_TOP(668 + dx) - 4 if z is None else z) for dx, y, z in plan]
    K.tube([(X(x), U(y), Z(z)) for x, y, z in catmull(half + [(x, -y, z) for x, y, z in half[-2::-1]], 2)], U(6), 6, "handle")

K.finish(shrink={SACK: 0.8})                                    # the limp balloon is seen for a moment: a little less picture

# ------------------------------------------------------------------------------------------------- the picture
PAINT = dict(COLOURS, strap=(250, 250, 250))
FRONT, BACK = XS[0], 690.0
def balloon_paint(P, c, sack):
    xp = P[:, 0] * L + NX; t = np.clip((xp - (sack_x(FRONT) if sack else FRONT)) / ((BACK - FRONT) * (SACK_LEN if sack else 1)), 0, 1)
    xs = FRONT + t * (BACK - FRONT); top, bot = np.interp(xs, XS, TOP), np.interp(xs, XS, BOT)
    if sack: top = TOPLINE + (top - TOPLINE) * 0.45; cz = top + (bot - np.interp(xs, XS, TOP)) * SACK_TALL / 2
    else: cz = (top + bot) / 2
    zp = NY - P[:, 2] * L; a = np.arctan2(P[:, 1] * L, cz - zp)                              # 0 at the crest, +-pi at the bottom
    low = np.clip((np.abs(a) - 1.9) / 1.0, 0, 1); c = c * (1 - 0.17 * low * low * (3 - 2 * low))[:, None]   # the sheet's darker underside (204 against 248)
    if sack:
        f1 = np.sin(11 * a + 6 * t + 2.0 * np.sin(7 * t + a)); f2 = np.sin(17 * a - 9 * t + 1.3 * np.sin(11 * t))   # slack rubber: creases of two sizes
        fine = np.clip((np.maximum(f1, 0.8 * f2) - 0.5) / 0.5, 0, 1) * (0.6 + 0.4 * np.sin(23 * t + 2 * a))             # wandering along it, some deep, some faint
        c = c * (0.94 - 0.22 * fine)[:, None]
    else:
        streak = np.exp(-((np.abs(a) - 0.80) / 0.11) ** 2) * np.clip((t - 0.03) / 0.04, 0, 1) * np.clip((0.34 - t) / 0.07, 0, 1)
        dot = np.exp(-((np.abs(a) - 1.15) / 0.07) ** 2 - ((t - 0.085) / 0.03) ** 2)
        c = c + 0.75 * np.maximum(streak, dot)[:, None] * (1 - c)                           # the sheet's light streak on each shoulder, and the small one under it
    gather = np.clip((t - 0.80) / 0.17, 0, 1)                                               # creases gathering into the neck
    return c * (1 - 0.22 * gather * np.clip((np.cos(9 * a + 2 * np.sin(3 * a)) - 0.72) / 0.28, 0, 1))[:, None]

def colour(nm, fi, P, c):
    n = K.FN[fi]
    if nm == "balloon": return balloon_paint(P, c, K.variants[fi] == SACK)
    if nm == "neck":                                            # the lip's creases run on from the balloon's
        a = np.arctan2(P[:, 1] * L, NECK_Z - (NY - P[:, 2] * L)); lip = np.clip((P[:, 0] * L + NX - 731) / 10, 0, 1) * np.clip((768 - P[:, 0] * L - NX) / 6, 0, 1)   # on the flare, not on its end
        return c * (1 - 0.11 * lip * np.clip((np.cos(7 * a) - 0.72) / 0.28, 0, 1))[:, None]
    if nm == "straw":
        xp = P[:, 0] * L + NX; rad = np.hypot(P[:, 1], P[:, 2]) * L; a = np.arctan2(P[:, 1], P[:, 2])
        white = ((xp - 239 + 1.5 * a) % 72) < 30                  # candy stripes, a little slanted; the front end starts white, as drawn
        c = np.where(white[:, None], np.array((253, 231, 207)) / 255.0, c)
        return np.where((rad < STRAW_R - 2)[:, None], np.array((120, 22, 26)) / 255.0, c)   # down the hole: dark
    if nm == "strap" and abs(n[2]) < 0.6: return c * 0.84        # the walls and the paper's edge a darker blue than the flat top, as drawn
    if nm == "clip" and n[2] > 0.7: return c * 1.15               # its top face catches the light
    if nm == "handle": return c * (0.86 + 0.14 * n[2])
    return c
K.paint(PAINT, colour, lined={"tape", "strap", "clip"}, line={"tape": (0.74, 0.68, 0.60), "clip": (1.5, 1.5, 1.5)}, soft=U(6))
K.bake([(FULL,), (SACK,)], U(28), strength={"handle": 0.45}, grey=("strap",))
K.picture(os.path.join(OUT, "balloon-color.png"), team=("strap",), team_colour=COLOURS["strap"])

# ------------------------------------------------------------------------------------------- the Roblox pieces
ROBLOX = next((a[9:] for a in ARGS if a.startswith("--roblox=")), None)
if ROBLOX and ONLY is None:
    is_ = lambda *names: np.isin(K.PART, [PARTS.index(n) for n in names]); v = K.variants
    K.roblox(ROBLOX, "boost_band", 2.40,
             [("balloon", is_("balloon") & (v == FULL), 0, dict(Role="tank"), "wrap"), ("balloon-limp", is_("balloon") & (v == SACK), 0, dict(Role="limp"), "wrap"),
              ("neck", is_("neck"), 0, dict(Role="rider"), "wrap"), ("clip", is_("clip", "handle"), 0, dict(Role="rider"), False),
              ("straw", is_("straw"), 0, {}, False), ("tape", is_("tape"), 0, {}, False),
              ("strap-L", is_("strap"), 1, dict(Region="paper"), True), ("strap-R", is_("strap"), -1, dict(Region="paper"), True)],
             dict(top="strap", strap_top=round(float(K.V[K.T[is_("strap")]][..., 2].max()) * 2.40, 4), strap_z=round(X(STRAP_X) * 2.40, 4),
                  anchor=[0, round(Z(ANCHOR) * 2.40, 4), round(X(690) * 2.40, 4)], neck_drop=round(U(NECK_AT - ANCHOR) * 2.40, 4), place_z=3.19),
             "tools/art/balloon_booster.py")

K.checks(OUT, (K.variants == 0) | (K.variants == (SACK if LIMP else FULL)))
