"""Bumblebee: the build spec for tools/art/sheet_model.py, from the numbers in measure/traced.py (sheet pixels, converted here).
    python .planning/skins/bumblebee/build/make_spec.py ROUND [only map numbers...]     writes build/ROUND/spec.json
One round, start to close-ups:  sh .planning/skins/bumblebee/build/round.sh ROUND [only map numbers...]
"""
import json, math, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "measure"))
import traced as t
sx, sz, tx, px = t.sx, t.sz, t.tx, t.px
REL = ".planning/skins/bumblebee/build"

# The sheet without its own big words (SIDE, FRONT, TOP, BOTTOM): TOP and BOTTOM sit level with the wingtips, so a view's
# box cannot be cut short of them, and the builder would take a word for part of the plane.
CLEAN = os.path.join(HERE, "bumblebee-sheet-clean.png")
if not os.path.exists(CLEAN):
    im = Image.open(t.SHEET).convert("RGB")
    for box in ((275, 362, 345, 398), (785, 362, 885, 398), (280, 866, 342, 896), (1284, 866, 1400, 896)): im.paste(im.getpixel((5, 5)), box)
    im.save(CLEAN)

# ---- 1 body: a folded-paper hull. A ridge down the nose, a step up at the shoulder, then a flat deck over walls that lean
# out to the side fold (where the wings leave); a V underneath all the way; the belly rises to the back plate.
END = sx(t.END_X)
ridge = [[sx(x), sz(r)] for x, r in t.RIDGE]; keel = [[sx(x), sz(r)] for x, r in t.KEEL]; chine = np.array([[sx(x), sz(r)] for x, r in t.CHINE])
ridge[-1][0] = keel[-1][0] = END + 0.01; xs = np.linspace(0.0, END, 40)
zr, zk, zc = (np.interp(xs, *np.array(l).T) for l in (ridge, keel, chine))
mid = np.clip((zc - zk) / np.maximum(zr - zk, 1e-6), 0.03, 0.97); mid[0] = 0.5
width = [[tx(x), h * px] for x, h in t.HALF_WIDTH]; width[-1][0] = END + 0.01
half = lambda x: float(np.interp(x, *np.array(t.HALF_WIDTH).T))             # the body's half width at a top-view x, pixels
body = {"from": 0.0, "to": END, "stations": 47, "sides": 8, "smooth": False,
        "shoulder": [[0, t.NOSE_DECK, 0.97], [sx(t.NOSE_TO), t.NOSE_DECK, 0.97], [sx(t.DECK_FROM), t.BODY_DECK, 0.97], [sx(t.TAIL_DECK[0]), t.BODY_DECK, 0.97],
                     [sx(t.TAIL_DECK[1]), t.TAIL_DECK[2], 0.97], [1, t.TAIL_DECK[2], 0.97]], "round_under": 1.0,
        "mid": [[float(a), float(b)] for a, b in zip(xs, mid)], "top_line": ridge, "bottom_line": keel, "width_line": width}

# ---- 2 wings: flat, level, on the side fold. Stations out along the span (d = pixels from the middle line).
(rx, d0), (tipx, d1), (bx, _) = t.WING
lead = lambda d: rx + (tipx - rx) * (d - d0) / (d1 - d0); trail = lambda d: bx + (tipx - bx) * (d - d0) / (d1 - d0)
WING_ROOT = 6                                                # carried this far into the body
ds = [d0 - WING_ROOT, d0, 75, 105, 135, 165, 190, 204, d1 - 0.6]
wt = [t.WING_THICK[0] + (t.WING_THICK[1] - t.WING_THICK[0]) * min(max((d - d0) / (d1 - d0), 0), 1) for d in ds]; wt[-1] = 1.5
wz = sz(t.WING_ROW)
wing = {"name": "wing", "map": 2, "kind": "fin", "paint": ["top", "bottom"], "unseen": ["side", "front"], "mirror": True, "smooth": False, "ridge": 0.45, "texel": 1.2,
        "lead": [[tx(lead(d)), d * px, wz] for d in ds], "trail": [[tx(trail(d)), d * px, wz] for d in ds], "thick": [w * px for w in wt]}

# ---- 3 deck rails: square beams (a 4-sided tube turned 45 degrees), sloped front end, underside sunk into the deck
RAIL_SUNK = 2; r0, r1 = t.RAILS["rows"]; ry = (t.RAILS["inner"] + t.RAILS["outer"]) / 2 * px
hw = (t.RAILS["outer"] - t.RAILS["inner"]) / 2 * px; hh = (r1 - r0 + RAIL_SUNK) / 2 / t.SIDE[2]; rzc = sz((r0 + r1 + RAIL_SUNK) / 2)
x0, x1 = (tx(x) for x in t.RAILS["x"]); q = 2 ** 0.5
rail = {"name": "rail", "map": 3, "sides": 4, "phase": 45, "mirror": True, "smooth": False, "paint": ["top"], "unseen": ["side", "front", "bottom"],
        "spine": [[x0, ry, rzc - hh * 0.6], [x0 + 0.012, ry, rzc], [x1 - 0.012, ry, rzc], [x1, ry, rzc - hh * 0.6]], "radius": [[hw * q, hh * 0.4 * q], [hw * q, hh * q], [hw * q, hh * q], [hw * q, hh * 0.4 * q]]}

# ---- 4 tail fins: on the deck at the back, leaning out. Stations up the fin (side-view rows): front edge x, back edge x.
fr0, fr1 = t.FIN_LEAD[0][1], t.FIN_LEAD[-1][1]
_edge = lambda line: (lambda r: float(np.interp(-r, [-q[1] for q in line], [q[0] for q in line])) - t.FIN_SHIFT)       # the drawn edge at a row, moved to its real place
flead, ftrail = _edge(t.FIN_LEAD), _edge(t.FIN_TRAIL)
FIN_ROOT = 5; rows = [fr0 + FIN_ROOT, fr0, 240, 218, 196, 180, 168, 163, fr1]
ft = [t.FIN_THICK[0] + (t.FIN_THICK[1] - t.FIN_THICK[0]) * min(max((fr0 - r) / (fr0 - fr1), 0), 1) for r in rows]
fy = lambda r, foot: (foot + (fr0 - r) * math.tan(math.radians(t.FIN_LEAN))) * px
fin = {"name": "fin", "map": 4, "kind": "fin", "paint": ["side"], "unseen": ["top", "front", "bottom"], "mirror": True, "smooth": False, "ridge": 0.45,
       "lead": [[sx(flead(r)), fy(r, t.FIN_FOOT[0]), sz(r)] for r in rows], "trail": [[sx(ftrail(r)), fy(r, t.FIN_FOOT[1]), sz(r)] for r in rows], "thick": [w * px for w in ft]}

# ---- 8 stinger: a plain paper cone, its foot sunk into the back plate
S = t.STINGER; stz = sz(S["row"]); k8 = 1.08                 # 8 flat sides: 1.08 keeps the drawn width across
stinger = {"name": "stinger", "map": 8, "sides": 8, "mirror": False, "smooth": False, "paint": ["side", "top", "bottom"],
           "spine": [[END - 0.008, 0, stz], [sx(S["x"][0] + 2), 0, stz], [sx(S["x"][1]), 0, stz]],
           "radius": [[S["foot"][0] * k8 * px, S["foot"][1] * k8 * px], [S["foot"][0] * k8 * px, S["foot"][1] * k8 * px], [0.6 * px, 0.6 * px]]}

# ---- 5, 6 bee wings: flat see-through teardrops (thin closed slabs), a forewing and a hind wing each side. Painted clean by
# paint.py (pale paper, a white rim, yellow veins), not with the sheet's drawing: the hind wing is on no picture at its size.
def bee(name, num, W):
    pts = t.bee_wing(W)[3]
    return {"name": name, "map": num, "kind": "sheet", "mirror": True, "smooth": False, "thick": t.BEE_WING_THICK * px, "paint": ["top"], "texel": 0.75,     # 1.6 gave the four bee wings most of the picture and left the body's bands soft (whole-05)
            "unseen": ["top", "side", "front", "bottom"], "points": [[tx(p[0]), p[1] * px, p[2] / t.SIDE[2]] for p in pts]}
forewing, hindwing = bee("forewing", 5, t.FOREWING), bee("hindwing", 6, t.HINDWING)

parts = [wing, rail, fin, stinger, hindwing, forewing]
# ---- 7 antennae: a curled wire, a 6-sided tube along the traced line, its foot sunk into the head
antenna = {"name": "antenna", "map": 7, "sides": 6, "mirror": True, "smooth": True, "frame": "carried", "paint": ["side"], "unseen": ["top", "side", "front", "bottom"], "texel": 0.9,
           "spine": [[sx(x), d * px, sz(r)] for x, d, r, _ in t.ANTENNA], "radius": [w / 2 * px for _, _, _, w in t.ANTENNA]}
parts.append(antenna)
rnd = sys.argv[1]; only = [int(a) for a in sys.argv[2:]]
spec = {"sheet": REL + "/bumblebee-sheet-clean.png", "out": REL + "/" + rnd,
        "views": {"side": [20, 140, 600, 340], "front": [605, 125, 1065, 355], "three_quarter": [1110, 30, 1672, 445], "top": [20, 436, 600, 888], "bottom": [1060, 436, 1640, 888]},
        "body": body, "parts": parts, "paint": ["side", "top", "bottom"],     # the front view is drawn from a little above
        "facets": {"dark": 0.72, "line": 0.8, "width": 1.5, "highlight": 0.3},
        "uv": {"angle": 66, "margin": 0.004, "upright": True}, "glow": [], "tex": 1024, "sun": 0.25, "ambient": 1.3, "bump": 3.0,      # 1.18 rendered the yellows 0.88 of the sheet's (tone.py, whole-04)
        "ao": {"distance": 0.035, "strength": 0.55, "tint": [0.2, 0.11, 0.02], "samples": 24},     # a baked shadow line where pieces meet the body
        "paint_script": REL + "/paint.py", "paint_script_pieces": True, "camera": {"yaw": 58, "pitch": 30}}
if only: spec["only"] = only
os.makedirs(os.path.join(HERE, rnd), exist_ok=True)
json.dump(spec, open(os.path.join(HERE, rnd, "spec.json"), "w"), indent=1); print(os.path.join(HERE, rnd, "spec.json"))
