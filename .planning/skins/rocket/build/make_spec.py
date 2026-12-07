"""Rocket: the build spec for tools/art/sheet_model.py, from the numbers in measure/traced.py (sheet pixels, converted here).
    python .planning/skins/rocket/build/make_spec.py ROUND [only map numbers...]     writes build/ROUND/spec.json
One round, start to close-ups:  sh .planning/skins/rocket/build/round.sh ROUND [only map numbers...]
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "measure"))
import traced as t
sx, sz, tx, px = t.sx, t.sz, t.tx, t.px
REL = ".planning/skins/rocket/build"

# ---- 1 body: a folded-paper hull. A flat deck over upright walls, tapering to a point at the nose; a shallow V
# underneath all the way; the belly rises to the back plate.
END = sx(t.END_X)
ridge = [[sx(x), sz(r)] for x, r in t.RIDGE]; keel = [[sx(x), sz(r)] for x, r in t.KEEL]; chine = np.array([[sx(x), sz(r)] for x, r in t.CHINE])
ridge[-1][0] = keel[-1][0] = END + 0.01; xs = np.linspace(0.0, END, 40)
zr, zk, zc = (np.interp(xs, *np.array(l).T) for l in (ridge, keel, chine))
mid = np.clip((zc - zk) / np.maximum(zr - zk, 1e-6), 0.03, 0.97); mid[0] = 0.5
width = [[tx(x), h * px] for x, h in t.HALF_WIDTH]; width[-1][0] = END + 0.01
half = lambda x: float(np.interp(x, *np.array(t.HALF_WIDTH).T))             # the body's half width at a top-view x, pixels
body = {"from": 0.0, "to": END, "stations": 47, "sides": 8, "smooth": False,
        # a flat top all the way: narrow on the nose over walls that lean out, widening into the deck where the top view
        # draws its V of folds, ahead of the rails and the first porthole (body-01: a diamond nose, wrong; body-02: a full-width
        # flat nose, twice the approved picture's top face; body-03: a ridged roof, which no view draws)
        "shoulder": [[0, t.NOSE_DECK, 0.97], [sx(t.NOSE_TO), t.NOSE_DECK, 0.97], [sx(t.DECK_FROM), t.BODY_DECK, 0.97], [1, t.BODY_DECK, 0.97]], "round_under": 1.0,
        "mid": [[float(a), float(b)] for a, b in zip(xs, mid)], "top_line": ridge, "bottom_line": keel, "width_line": width}

# ---- 2 wings: flat, level, on the side fold. Stations out along the span (d = pixels from the middle line).
(rx, d0), (tipx, d1), (bx, _) = t.WING
lead = lambda d: rx + (tipx - rx) * (d - d0) / (d1 - d0); trail = lambda d: bx + (tipx - bx) * (d - d0) / (d1 - d0)
WING_ROOT = 6                                                # carried this far into the body
ds = [d0 - WING_ROOT, d0, 75, 105, 135, 165, 190, 206, d1 - 0.6]
wt = [t.WING_THICK[0] + (t.WING_THICK[1] - t.WING_THICK[0]) * min(max((d - d0) / (d1 - d0), 0), 1) for d in ds]; wt[-1] = 1.5
wz = sz(t.WING_ROW)
wing = {"name": "wing", "map": 2, "kind": "fin", "paint": ["top", "bottom"], "unseen": ["side", "front"], "mirror": True, "smooth": False, "ridge": 0.45, "texel": 1.5,
        "lead": [[tx(lead(d)), d * px, wz] for d in ds], "trail": [[tx(trail(d)), d * px, wz] for d in ds], "thick": [w * px for w in wt]}

# ---- 3 fold rails: square beams (a 4-sided tube turned 45 degrees), sloped front end, underside sunk into the deck
RAIL_SUNK = 2; r0, r1 = t.RAILS["rows"]; ry = (t.RAILS["inner"] + t.RAILS["outer"]) / 2 * px
hw = (t.RAILS["outer"] - t.RAILS["inner"]) / 2 * px; hh = (r1 - r0 + RAIL_SUNK) / 2 / t.SIDE[2]; rzc = sz((r0 + r1 + RAIL_SUNK) / 2)
x0, x1 = (tx(x) for x in t.RAILS["x"]); q = 2 ** 0.5
rail = {"name": "rail", "map": 3, "sides": 4, "phase": 45, "mirror": True, "smooth": False, "paint": ["top"], "unseen": ["side", "front", "bottom"],   # the top view draws them where they are built; the side view draws stairs (exception 3)
        "spine": [[x0, ry, rzc - hh * 0.6], [x0 + 0.016, ry, rzc], [x1, ry, rzc]], "radius": [[hw * q, hh * 0.4 * q], [hw * q, hh * q], [hw * q, hh * q]]}

# ---- 4 tail fins: on the deck behind the rails, leaning out. Stations up the fin (side-view rows): front edge x, back edge x.
(fx0, fr0), (fx1, fr1), (fx2, _), (fx3, _) = t.FIN
flead = lambda r: fx0 + (fx1 - fx0) * (fr0 - r) / (fr0 - fr1); ftrail = lambda r: fx3 + (fx2 - fx3) * (fr0 - r) / (fr0 - fr1)
FIN_ROOT = 5; rows = [fr0 + FIN_ROOT, fr0, 225, 205, 185, 165, fr1]
ft = [t.FIN_THICK[0] + (t.FIN_THICK[1] - t.FIN_THICK[0]) * min(max((fr0 - r) / (fr0 - fr1), 0), 1) for r in rows]
fy = lambda r: (t.FIN_HALF_GAP + (fr0 - r) * math.tan(math.radians(t.FIN_LEAN))) * px
fin = {"name": "fin", "map": 4, "kind": "fin", "paint": ["side"], "unseen": ["top", "front", "bottom"], "mirror": True, "smooth": False, "ridge": 0.45,
       "lead": [[sx(flead(r)), fy(r), sz(r)] for r in rows], "trail": [[sx(ftrail(r)), fy(r), sz(r)] for r in rows], "thick": [w * px for w in ft]}

# ---- 5 tailplanes: flat, level, at the wings' height. Stations out along the span.
(ax, e0), (bx_, e1), (cx, _), (dx, _) = t.TAILPLANE
plead = lambda d: ax + (bx_ - ax) * (d - e0) / (e1 - e0); ptrail = lambda d: dx + (cx - dx) * (d - e0) / (e1 - e0)
es = [e0 - 14, e0, 55, 70, 85, e1]                         # the body narrows to 33 at the root's back end: carried in far enough to stay inside it
pt = [t.TAILPLANE_THICK[0] + (t.TAILPLANE_THICK[1] - t.TAILPLANE_THICK[0]) * min(max((d - e0) / (e1 - e0), 0), 1) for d in es]
tailplane = {"name": "tailplane", "map": 5, "kind": "fin", "paint": ["top", "bottom"], "unseen": ["side", "front"], "mirror": True, "smooth": False, "ridge": 0.45,
             "lead": [[tx(plead(d)), d * px, wz] for d in es], "trail": [[tx(ptrail(d)), d * px, wz] for d in es], "thick": [w * px for w in pt]}

# ---- 6, 13 portholes: a metal ring and a glass dome, each its own closed shell, out from the wall where it stands at the
# porthole's own height (the walls lean). Ring's foot sunk 1.2 into the wall, the glass 1 into the ring. They hide nothing
# from the side view (portholes-01: the wall behind them took another view's paint, grey streaks).
def wall(x, row):
    zt, zc = (float(np.interp(x, *np.array(l).T)) for l in (t.RIDGE, t.CHINE)); corner = zc - 0.97 * (zc - zt)
    return half(x) * (t.BODY_DECK + (1 - t.BODY_DECK) * min(max((row - corner) / (zc - corner), 0), 1))
P = t.PORT; R, G, LIP, B = P["ring"], P["glass"], P["lip"], P["bulge"]
RING = [(-1.2, R), (LIP - 2.8, R), (LIP - 0.8, R - 1.1), (LIP, R - 2.9), (LIP + 0.05, G - 0.5)]                     # a low puck with a rounded shoulder; its flat top is the ring's face
H = B - LIP                                                    # how far the dome rises above the ring's face
GLASS = [(LIP - 1.0, G)] + [(LIP + H * a, G * b) for a, b in ((0.17, 0.95), (0.5, 0.81), (0.78, 0.57), (0.94, 0.30), (1.0, 0.10))]   # a dome sitting 1 into the ring
def shells(name, num, profile, sides):
    return [{"name": "%s%d" % (name, i + 1), "map": num, "sides": sides, "mirror": True, "smooth": True, "paint": ["side"], "unseen": ["top", "side", "front", "bottom"],
             "spine": [[sx(x), (wall(x, r) + o) * px, sz(r)] for o, _ in profile], "radius": [rr * px for _, rr in profile]} for i, (x, r) in enumerate(t.PORTHOLES)]
portholes = shells("ring", 6, RING, 14) + shells("glass", 13, GLASS, 12)     # painted plain and clean by paint.py, not with the sheet's drawing

# ---- 7 nozzle: a chrome can, its foot sunk into the back plate, narrowing to a rounded rim
N = t.NOZZLE; nz = sz(N["row"]); k12 = 1.035                 # 12 flat sides: 1.035 keeps the drawn width across
nozzle = {"name": "nozzle", "map": 7, "sides": 12, "mirror": False, "smooth": True,
          "spine": [[END - 0.008, 0, nz], [sx(N["x"][0] + 3), 0, nz], [sx(N["x"][1] - 9), 0, nz], [sx(N["x"][1] - 3), 0, nz], [sx(N["x"][1]), 0, nz]],
          "radius": [N["foot"] * k12 * px, N["foot"] * k12 * px, (N["foot"] - 1.5) * k12 * px, (N["rim"] + 1.5) * k12 * px, (N["rim"] - 1.5) * k12 * px]}

parts = [wing, rail, fin, tailplane] + portholes + [nozzle]
rnd = sys.argv[1]; only = [int(a) for a in sys.argv[2:]]
spec = {"sheet": ".planning/skins/model-sheets/legendary/rocket/rocket-sheet.png", "out": REL + "/" + rnd,
        "views": {"side": [20, 120, 565, 335], "front": [610, 120, 1062, 350], "three_quarter": [1095, 50, 1662, 436], "top": [20, 436, 565, 856], "bottom": [1040, 436, 1582, 856]},
        "body": body, "parts": parts, "paint": ["side", "top", "bottom"],     # the front view is drawn from a little above (exception 5)
        "facets": {"dark": 0.72, "line": 0.8, "width": 1.5, "highlight": 0.3},
        "uv": {"angle": 66, "margin": 0.004, "upright": True}, "glow": [], "tex": 1024, "sun": 0.25, "ambient": 1.18, "bump": 3.0,   # 1.45 rendered the reds 1.23 times the sheet's (washed out: tone.py)
        "ao": {"distance": 0.035, "strength": 0.55, "tint": [0.22, 0.03, 0.05], "samples": 24},     # a baked shadow line where pieces meet the body
        "paint_script": REL + "/paint.py", "paint_script_pieces": True, "camera": {"yaw": 58, "pitch": 30}}
if only: spec["only"] = only
os.makedirs(os.path.join(HERE, rnd), exist_ok=True)
json.dump(spec, open(os.path.join(HERE, rnd, "spec.json"), "w"), indent=1); print(os.path.join(HERE, rnd, "spec.json"))
