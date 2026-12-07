"""Twin Bottle Rockets (the Twin Booster's new look; Alan, 2026-12-06), built in Blender from their measured piece map
(.planning/boosters/bottles/map.json, sheet .planning/boosters/sheet-bottles-2.png) on the boosters' shared workbench
(booster_kit.py). Numbers are read off the sheet in pixels and placed in model units: 1 = the booster's whole length
(741 px), x from its front (the bottles' bases) backwards, y across, z up from the bottles' middle line.

    D:/Blender/blender.exe -b --factory-startup --python tools/art/bottle_booster.py -- OUT [--only=6,7] [--roblox=DIR]

Writes OUT/mesh.npz and OUT/model.blend for the concept-to-blender checks, OUT/bottles-color.png (the one 1024 picture
every piece wears) and OUT/render-*.png. The bottles are the model's body (part 0): every close-up keeps them.

Alan's rulings (2026-12-06, "OK, build it"): the strap is the side and top views' block over the valley between the
bottles, taped at its front and back; the bottles are round at the top view's width (the side view draws them 11%
taller: heights of round things are the top view's, everything else keeps its height above or below the bottle);
fins swept back toward the caps, the side fins at the bottles' middle height; plain see-through bottles with the soda
its own piece inside, full to the shoulder at a full tank; soft edge shading, no hard outlines. The caps wear a skin's
pattern like the label (Alan, 2026-12-07: "the caps should skin aswell"): cut after the label, so the label's wrap sets
the pattern's size and it runs on from label to caps. The strap is painted
near-white: the game tints it to the team colour, and the renders here tint it the sheet's blue.
"""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from booster_kit import Booster

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(ARGS[0] if ARGS else "bottles-out"); os.makedirs(OUT, exist_ok=True)
ONLY = next(([int(v) for v in a[7:].split(",")] for a in ARGS if a.startswith("--only=")), None)

L, NX = 741.0, 110.0            # the whole booster in sheet px = 1 model unit; the side view's front end
def X(px): return (px - NX) / L
def U(px): return px / L        # a size, or a height above the bottles' middle line (px up)
R, AXIS = 86.0, 84.0            # a bottle's radius; each bottle's middle line, off the booster's (they press 4 px into each other)

COLOURS = {"bottle": (178, 245, 135), "cap": (52, 196, 24), "soda": (40, 150, 245), "sodaneck": (40, 150, 245), "label": (252, 226, 12), "band": (158, 158, 158),
           "strap": (58, 150, 240), "tape": (253, 230, 184), "fin": (252, 226, 12), "sidefin": (252, 226, 12)}     # sampled off the sheet (sRGB 0-255)
PARTS = ["bottle", "cap", "soda", "sodaneck", "label", "band", "strap", "tape", "fin", "sidefin"]
K = Booster("bottles", PARTS, {"bottle": 1, "cap": 2, "soda": 3, "sodaneck": 3, "label": 4, "band": 5, "strap": 6, "tape": 7, "fin": 8, "sidefin": 9}, L, ONLY)
WRAPPED, PLASTIC = 1, 2         # variants, baked apart: the soda must not sit in its bottle's shadow
SIDES = (-1, 1)                 # the left bottle, the right bottle

def lathe(xs, rs, yc, sides, name, x_off=None):
    """A round piece turned about a line along x, `yc` px off the middle: one ring per (x, radius). x_off(r, angle)
    moves a point along x (the base's bumps)."""
    K.loft([[(X(x + (x_off(r, 2 * math.pi * k / sides) if x_off else 0)), U(yc + r * math.sin(2 * math.pi * k / sides)), U(-r * math.cos(2 * math.pi * k / sides)))
             for k in range(sides)] for x, r in zip(xs, rs)], name)

# 1 -- the bottle: its outline from the top view (round: Alan's ruling), base forward. Six bumps round a middle nub: in
#      a bump's plane the base reaches x 113.5; between bumps it is set back up to 20 px, most at half the radius.
#      One closed shell a bottle, nub included.
BX = [110, 112.5, 119.5, 129, 133.5, 122, 113.5, 117, 126, 144, 164, 192, 640, 652, 668, 686, 704, 722, 740, 778]
BR = [3, 11, 18.5, 18, 21, 28, 42, 54, 66, 77.5, 84, 86, 86, 83.5, 78, 70, 60, 51, 43, 38]
def wall(x): return float(np.interp(x, BX[11:], BR[11:]))        # the bottle's radius behind its base
def bump(r, a): return 20.0 * math.exp(-((r - 44) / 24.0) ** 2) * (1 - math.cos(6 * a)) / 2 * min(1.0, max(0.0, (r - 19) / 8.0))   # the nub stays round
K.variant = PLASTIC
for s in SIDES:
    lathe(BX, BR, s * AXIS, 30, "bottle", bump)                 # its first five rings: the nub in the base's dimple
K.variant = WRAPPED

# 2 -- the cap with its collar ring: collar 30 long, a groove, the ribbed cap with a domed end (ribs are painted)
if K.want("cap"):
    for s in SIDES: lathe([776, 780, 802, 806, 810, 838, 845, 850], [34, 45, 45, 40, 44.5, 44.5, 39, 14], s * AXIS, 12, "cap")

# 3 -- the soda: the bottle's inside 12 px in from its wall, flat on top at the full tank's level (85% of the bottle's
#      height: where the shoulder starts). The game squashes it toward the bottle's bottom as the tank empties.
LEVEL, INSET = -R + 0.85 * 2 * R, 12.0
#      Two pieces a bottle, cut where the shoulder starts (x 650): squashed toward the bottom, the shoulder's soda would
#      come out through the plastic under the neck, so the game also draws that piece back toward the cut by as much
#      (a reviewer's find, 2026-12-07).
NECK_X = 650.0
SX, SR = [152, 158, 172, 192, 640, NECK_X], [30, 56, 71, 74, 74, 72]
NX2, NR2 = [NECK_X, 662, 698, 734, 770], [72, 68, 51.5, 34, 26]
def soda_ring(x, r, yc, n=11):
    top = min(math.acos(-LEVEL / r), math.pi - 0.15) if r > LEVEL else math.pi - 0.15           # the arc under the surface; the ring's closing edge is the surface
    return [(X(x), U(yc + r * math.sin(a)), U(-r * math.cos(a))) for a in np.linspace(-top, top, n)]
if K.want("soda"):
    for s in SIDES:
        K.loft([soda_ring(x, r, s * AXIS) for x, r in zip(SX, SR)], "soda")
        K.loft([soda_ring(x, r, s * AXIS) for x, r in zip(NX2, NR2)], "sodaneck")

# 4, 5 -- the label and the two duct tape bands: loops round both bottles, each bottle's ring joined to the other's
#         where the bottles touch (the front and back views' figure of eight; only its outside shows)
def loop(x, mid, n=10):
    """Round both bottles at radius `mid`, from the cusp under the valley, round the right bottle, over, round the left."""
    cusp = math.degrees(math.atan2(math.sqrt(mid * mid - AXIS * AXIS), AXIS)); pts = []
    for yc, a0, a1 in ((AXIS, 180 + cusp, 540 - cusp), (-AXIS, cusp, 360 - cusp)):
        for a in np.linspace(a0, a1, n + 1): pts.append((X(x), U(yc + mid * math.cos(math.radians(a))), U(mid * math.sin(math.radians(a)))))
    return pts
if K.want("label"):
    p = loop(490, R + 2.0); K.strip(p, [U(81)] * len(p), [U(1.5)] * len(p), "label", across=True)       # x 409 to 571: it meets the bands; 2 px proud
if K.want("band"):
    for xc in (374.0, 605.5):
        p = loop(xc, R + 4.0); K.strip(p, [U(34.5)] * len(p), [U(2.5)] * len(p), "band", across=True)   # 69 wide, 4 px proud at its middle

def valley(y, r): return math.sqrt(max(0.0, r * r - (AXIS - abs(y)) ** 2))   # how high a round wrap of radius r stands, y px off the middle

# 6 -- the blue paper strap: a block over the valley, 104 across; side view: foot x 392-588 on the bottles' tops,
#      flat top x 430-550, 70 above the bottles; its underside follows the bottles down into the valley (4 px sunk
#      under the label's face), so no daylight shows under it. Its flat top meets the plane's belly.
STRAP_TOP, STRAP_HALF = R + 70.0, 52.0
if K.want("strap"):
    under = [(y, valley(y, R + 2.0) - 4.0) for y in (52, 26, 0, -26, -52)]
    K.loft([[(X(x), U(-STRAP_HALF), U(top)), (X(x), U(STRAP_HALF), U(top))] + [(X(x), U(y), U(z)) for y, z in under]
            for x, top in ((392, R + 9.0), (430, STRAP_TOP), (550, STRAP_TOP), (588, R + 9.0))], "strap")

# 7 -- two masking tape tabs: 53 long, 103 across, over each grey band at the strap's front and back foot, sagging
#      into the valley between the bottles (their own box 29 tall)
if K.want("tape"):
    for xc in (380.0, 601.0):
        path = [(-51.5, 89.5), (-30, 81), (-12, 69), (0, 65), (12, 69), (30, 81), (51.5, 89.5)]
        K.strip([(X(xc), U(y), U(z)) for y, z in path], [U(26.5)] * len(path), [U(2.5)] * len(path), "tape", across=True)

# 8, 9 -- the fins: yellow card 11 px thick, swept back toward the caps (Alan's ruling), roots 4 px into the shoulder.
#         One under each bottle (its tip 47 px below the bottle), one on each bottle's outer side at middle height
#         (its tip 36 px out past the bottle's side).
def fin(points, thick, name):
    """A flat card: `points` (x, y, z) px round its outline, `thick`: its thickness as a (y, z) px offset."""
    n = len(points); dy, dz = thick
    verts = [(X(x), U(y - dy / 2), U(z - dz / 2)) for x, y, z in points] + [(X(x), U(y + dy / 2), U(z + dz / 2)) for x, y, z in points]
    faces = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
    K.shell(verts, faces, name)
f0, f1 = wall(696) - 4, wall(750) - 4
for s in SIDES:
    if K.want("fin"): fin([(696, s * AXIS, -f0), (750, s * AXIS, -f1), (750, s * AXIS, -(R + 47)), (742, s * AXIS, -(R + 47))], (11, 0), "fin")
    if K.want("sidefin"): fin([(696, s * (AXIS + f0), 0), (750, s * (AXIS + f1), 0), (750, s * (AXIS + R + 36), 0), (742, s * (AXIS + R + 36), 0)], (0, 11), "sidefin")

K.finish(shrink={PLASTIC: 0.7})                                 # see-through in the game (no picture): the bottles need little of it

# ------------------------------------------------------------------------------------------------- the picture
PAINT = dict(COLOURS, strap=(250, 250, 250))
BUBBLES = [(215, -29, 8), (243, -53, 9), (275, -32, 13), (305, -54, 7), (662, -31, 8), (690, -28, 6)]   # x px, px under the middle line, radius (side view)
def colour(nm, fi, P, c):
    n = K.FN[fi]; xp = P[:, 0] * L + NX; yp = P[:, 1] * L; zp = P[:, 2] * L
    if nm in ("soda", "sodaneck"):
        if n[2] > 0.7: return np.repeat([np.array((204, 246, 252)) / 255.0], len(P), 0)          # its surface: the sheet's pale line
        for bx, bz, br in BUBBLES: c = np.where((np.hypot(xp - bx, zp - bz) < br)[:, None], np.array((214, 244, 255)) / 255.0, c)
        return c
    if nm == "cap":
        a = np.arctan2(np.abs(yp) - AXIS, zp); ribbed = (xp > 811) & (xp < 843)
        return c * np.where(ribbed & (np.cos(16 * a) < -0.3), 0.72, 1.0)[:, None]                # sixteen ribs along the cap
    if nm == "bottle":
        a = np.arctan2(np.abs(yp) - AXIS, zp); r = np.hypot(np.abs(yp) - AXIS, zp)
        return c * (1 - 0.12 * np.clip((176 - xp) / 40, 0, 1) * np.clip((np.cos(6 * a) + 0.2) / 0.5, 0, 1) * np.clip((r - 20) / 20, 0, 1))[:, None]   # the grooves between the base's bumps
    if nm == "strap" and abs(n[2]) < 0.6: return c * 0.84        # the walls a darker blue than the flat top, as drawn
    return c
K.paint(PAINT, colour, lined={"tape", "strap", "fin", "sidefin", "band", "label", "cap"}, line={"tape": (0.74, 0.68, 0.60)}, soft=U(6))
K.bake([(WRAPPED,), (PLASTIC,)], U(28), strength={"soda": 0.0, "sodaneck": 0.0, "bottle": 0.35}, grey=("strap",))
K.picture(os.path.join(OUT, "bottles-color.png"), team=("strap",), team_colour=COLOURS["strap"])

# ------------------------------------------------------------------------------------------- the Roblox pieces
ROBLOX = next((a[9:] for a in ARGS if a.startswith("--roblox=")), None)
if ROBLOX and ONLY is None:
    is_ = lambda *names: np.isin(K.PART, [PARTS.index(n) for n in names])
    K.roblox(ROBLOX, "boost_twin", 2.40,
             [("bottles", is_("bottle"), 0, dict(Clear="0.65"), False), ("soda-L", is_("soda"), 1, dict(Role="tank"), False),
              ("soda-R", is_("soda"), -1, dict(Role="tank"), False), ("sodaneck-L", is_("sodaneck"), 1, dict(Role="tank", Neck="1"), False),
              ("sodaneck-R", is_("sodaneck"), -1, dict(Role="tank", Neck="1"), False), ("bands", is_("band"), 0, {}, False),
              ("labels", is_("label"), 0, {}, "wrap"), ("caps", is_("cap"), 0, {}, "wrap-ends"), ("tape", is_("tape"), 0, {}, False), ("fins", is_("fin", "sidefin"), 0, {}, False),
              ("strap-L", is_("strap"), 1, dict(Region="paper"), True), ("strap-R", is_("strap"), -1, dict(Region="paper"), True)],
             dict(top="strap", strap_top=round(U(STRAP_TOP) * 2.40, 4), strap_z=round(X(490) * 2.40, 4), place_z=3.19,
                  soda=dict(bottom=round(U(-(R - INSET)) * 2.40, 4), radius=round(U(R - INSET) * 2.40, 4), inside=round(U(R - 2) * 2.40, 4), axis=round(U(AXIS) * 2.40, 4), neck_z=round(X(NECK_X) * 2.40, 4))),
             "tools/art/bottle_booster.py")

K.checks(OUT, K.variants > 0)
