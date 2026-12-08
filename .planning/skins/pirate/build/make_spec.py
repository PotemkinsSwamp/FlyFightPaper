"""Pirate: the build spec for tools/art/sheet_model.py, from the numbers in measure/traced.py (sheet pixels, converted here).
    python .planning/skins/pirate/build/make_spec.py ROUND [only map numbers...]     writes build/ROUND/spec.json
One round, start to close-ups:  sh .planning/skins/pirate/build/round.sh ROUND [only map numbers...]

THE STACK (as on the Mech; Alan, 2026-12-07: what is drawn on top of something is a raised piece):
  hull        one wooden body: a pointed nose, a flat outer deck over walls, a V underside, a raked back plate
  on it       two rails down the middle with a groove between; a mast on both; the wings out of its side fold; a fin each side
  wing, fin   ONE solid wooden piece each; its planks are paint (paint.py)
  gold        each strip is one slab THROUGH its wing or fin: thicker than the wood, so it stands off both faces, and a
              little past the edge, so it caps it. The tip bracket is lower, so both strips lie over its ends.
  nose        the cone's gold is a skin over the hull's point; the riveted band lies over the skin's back edge
  on top      a rivet head on every strip and on the band
  rigging     yards across the masts, a bellied sail hung from each, a flag on the rear mast's ball
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "measure"))
import traced as t
sys.path.insert(0, os.path.join(HERE, "..", "..")); from outline_tools import offset, clip, inside
mx, my, mz, L, at = t.mx, t.my, t.mz, t.L, t.at
REL = ".planning/skins/pirate/build"
C = lambda name: list(t.COLORS[name])
P3 = lambda a, d, r: [mx(a), my(d), mz(r)]
HOOK = {"paint": ["top"], "unseen": ["side", "front", "bottom", "top"]}      # no plain colour: paint.py paints it (wood)
GOLD = {"color": C("gold"), "smooth": False}
parts = []

# ---- 1 body
END = mx(t.BODY_END)
line = lambda pts, f: [[mx(a), f(v)] for a, v in pts]
deck, keel, width = line(t.DECK, mz), line(t.KEEL, mz), line(t.HALF, my)
for l in (deck, keel, width): l[-1][0] = END + 0.01
xs = np.linspace(0.0, END, 60); A = xs * L
zr, zk, zc = (np.array([mz(at(l, a)) for a in A]) for l in (t.DECK, t.KEEL, t.CHINE))
mid = np.clip((zc - zk) / np.maximum(zr - zk, 1e-6), 0.03, 0.97); mid[0] = 0.5
body = {"from": 0.0, "to": END, "stations": 36, "sides": 8, "smooth": False, "round": 1.0, "round_under": 1.0,
        "shoulder": [[mx(a), s, u] for a, s, u in t.ROOF], "mid": [[float(a), float(b)] for a, b in zip(xs, mid)],
        "top_line": deck, "bottom_line": keel, "width_line": width, "extra_stations": [mx(a) for a in (166, 173, 180, 186)]}

# ---- 11 the nose cone's gold skin, 12 the riveted band over its back edge (the hull's point is a true diamond there)
half = lambda a: at(t.HALF, a); tall = lambda a: (at(t.KEEL, a) - at(t.DECK, a)) / 2; mrow = lambda a: (at(t.KEEL, a) + at(t.DECK, a)) / 2
g = t.CAP["over"]; cone = [-1.0, 10.0, 25.0, t.CAP["cone"]]
parts.append({"name": "cap", "map": 11, "sides": 4, "mirror": False, **GOLD,
              "spine": [P3(a, 0, mrow(max(a, 0))) for a in cone], "radius": [[(half(a) + g) / L, (tall(a) + g) / L] if a > 0 else [0.3 / L, 0.3 / L] for a in cone]})
b0, b1 = t.CAP["band"]; g = t.CAP["band_over"]; band = [(b0, g), (b1 - 2, g), (b1 + 1, -1.5)]             # its back edge turns in to the hull
parts.append({"name": "cap_band", "map": 12, "sides": 4, "mirror": False, **GOLD,
              "spine": [P3(a, 0, mrow(a)) for a, _ in band], "radius": [[(half(a) + o) / L, (tall(a) + o) / L] for a, o in band]})


def stud(name, p, n, size, mirror=True, both=0.0, sunk=1.0):
    r, h = size
    parts.append({"name": name, "map": 18, "kind": "stud", "at": list(p), "normal": list(n), "radius": r / L, "height": h / L, "sunk": sunk / L,
                  "sides": 6 if r > 3 else 5, "mirror": mirror, "both": both / L, "smooth": True, "color": C("gold_light")})


a = t.NOSE_RIVET_A; w, h = half(a) + g, tall(a) + g
for i, f in enumerate((0.36, 0.70)):                                # two on each of the band's four faces
    for face, s in (("up", 1.0), ("dn", -1.0)):
        n = np.array((0.0, h, s * w)); n /= np.linalg.norm(n)
        stud("nose_rivet_%s%d" % (face, i + 1), [mx(a), my(f * w), mz(mrow(a)) + s * (1 - f) * h / L], n, t.RIVET_NOSE)

# ---- 2 wing: ONE solid wooden piece, thicker at the root, carried into the body
IN = 9.0; W = t.WING
# its root runs IN inside the hull, from behind where the hull is at its full width (carried along the front edge it poked out of the nose's side: r01)
wing_pts = W + [(W[4][0] - 4, W[4][1] - IN), (188.0, W[0][1] - IN)]
wt = t.wt
parts.append({"name": "wing", "map": 2, "kind": "sheet", "mirror": True, "smooth": False, "texel": 1.3, **HOOK,
              "points": [P3(a, d, t.WING_ROW) for a, d in wing_pts], "thick": [wt(d) / L for a, d in wing_pts]})
EDGE = offset(wing_pts, t.OVER); mid_w = np.mean(W, 0)


def through(name, mp, outline, proud, mat="gold"):
    """A slab THROUGH the wing: the wing's thickness there plus `proud` on each face. Where its root end runs into the hull
    (under 50 out) it thins to less than the wing, so that end is sunk in the hull's side."""
    cut = []                                                        # a point where the outline crosses 50.5 out: the thin end stays at the hull
    for p, q_ in zip(outline, outline[1:] + outline[:1]):
        cut.append(tuple(p))
        if (p[1] - 50.5) * (q_[1] - 50.5) < 0: k = (50.5 - p[1]) / (q_[1] - p[1]); cut.append((p[0] + k * (q_[0] - p[0]), 50.5))
    outline = cut
    parts.append({"name": name, "map": mp, "kind": "sheet", "mirror": True, "smooth": False, "color": C(mat),
                  "points": [P3(a, d, t.WING_ROW) for a, d in outline], "thick": [((wt(d) + 2 * proud) if d > 50 else wt(d) - 2) / L for a, d in outline]})



# 13, 14 the gold strips along its front and back edges (each caps the edge); 15 the tip bracket, lower, its ends under both
through("wing_strip_front", 13, clip(t.strip(W[0], W[1], t.STRIP_FRONT, ext=30)(mid_w), EDGE), t.PROUD["front"])
through("wing_strip_back", 14, clip(t.strip(W[3], W[4], t.STRIP_BACK, ext=30)(mid_w), EDGE), t.PROUD["back"])
through("wing_bracket", 15, t.BRACKET, t.PROUD["bracket"])
# 18 a rivet head on each, top and underside alike (the bottom view draws the same strips)
inside_strip = lambda a, d: t.PROUD["bracket"] if (a, d) in t.RIVETS[-3:] else (t.PROUD["back"] if a > t.back_a(d) - t.STRIP_BACK - 2 else t.PROUD["front"])
for i, (a, d) in enumerate(t.RIVETS + [t.RIVET_TIP]):
    big = (a, d) == t.RIVET_TIP; up = wt(d) / 2 + (t.PROUD["front"] if big else inside_strip(a, d))
    stud("wing_rivet%d" % (i + 1), [mx(a), my(d), mz(t.WING_ROW) + up / L], (0, 0, 1), t.RIVET_BIG if big else t.RIVET, both=2 * up)

# ---- 3 the two rails down the middle: square beams with a pointed front, sunk into the deck
R = t.RAIL; ry = (R["inner"] + R["outer"]) / 2; hw = (R["outer"] - R["inner"]) / 2; q = 2 ** 0.5
feet = [r + (3 if i == 0 else R["deep"]) for i, (a, r) in enumerate(R["top"])]
parts.append({"name": "rail", "map": 3, "sides": 4, "phase": 45, "mirror": True, "smooth": False, **HOOK,
              "spine": [P3(a, ry, (r + f) / 2) for (a, r), f in zip(R["top"], feet)], "radius": [[hw * q / L, (f - r) / 2 * q / L] for (a, r), f in zip(R["top"], feet)]})

# ---- 4 tail fins: ONE solid wooden piece each, leaning out, its foot sunk into the deck; 16, 17 its gold: slabs through it
ca, sa = math.cos(math.radians(t.FIN_LEAN)), math.sin(math.radians(t.FIN_LEAN))
F3 = lambda a, r: [mx(a), my(t.FIN_OUT + (t.FIN_FOOT_ROW - r) * sa / ca), mz(r)]
ft = lambda r: float(np.interp(r, [min(r for _, r in t.FIN), t.FIN_FOOT_ROW], t.FIN_T[::-1]))
fin_pts = [(a, r + (5 if r > t.FIN_FOOT_ROW - 2 else 0)) for a, r in t.FIN]
parts.append({"name": "fin", "map": 4, "kind": "sheet", "mirror": True, "smooth": False, **HOOK,
              "points": [F3(a, r) for a, r in fin_pts], "thick": [ft(r) / L for a, r in fin_pts]})
FEDGE = offset(fin_pts, t.OVER); mid_f = np.mean(t.FIN, 0); front = []
for name, mp, (p, q_), wd, proud in (("fin_strip_front", 16, (fin_pts[0], fin_pts[1]), t.FIN_STRIP_FRONT, t.PROUD["fin_front"]),
                                     ("fin_strip_top", 17, (fin_pts[1], fin_pts[2]), t.FIN_STRIP_TOP, t.PROUD["fin_top"])):
    P = [tuple(v) for v in clip(t.strip(p, q_, wd, ext=20)(mid_f), FEDGE)]
    # the top strip stops 3 short of the fin's front edge, and that end is tucked just under the front strip's face: one joined frame
    if mp == 17: P = [tuple(v) for v in clip(P, [(a + 3.3, r) for a, r in FEDGE])]
    tucked = [v for v in P if inside(v, front)] if mp == 17 else []; tuck = t.PROUD["fin_front"] - 0.6; front = P if mp == 16 else front
    parts.append({"name": name, "map": mp, "kind": "sheet", "mirror": True, "smooth": False, "color": C("gold"),
                  "points": [F3(a, r) for a, r in P], "thick": [(ft(r) + 2 * (tuck if (a, r) in tucked else proud)) / L for a, r in P]})

# ---- 5, 6 masts: a gold foot ring on both rails, a collar, a wooden pole, a neck and a gold ball (one turned piece)
M = t.MAST
for k, mp in (("front", 5), ("rear", 6)):
    a = t.MASTS[k]["a"]; foot = at(R["top"], a); top = t.MASTS[k]["top"]; b = M["ball"]; cen = top + b
    prof = [(foot + 3, M["ring"][0]), (foot - M["ring"][1] + 3, M["ring"][0]), (foot - M["ring"][1], M["ring"][0] - 2.5),            # ring (its foot 3 inside the rails)
            (foot - M["ring"][1] + 1, M["collar"][0]), (foot - M["ring"][1] - M["collar"][1], M["collar"][0] - 1),                    # collar
            (foot - M["ring"][1] - M["collar"][1] + 1, M["pole"]), (cen + b + 4, M["pole"]),                                          # pole
            (cen + b + 5, M["neck"]), (cen + b - 2, M["neck"]),                                                                       # neck
            (cen + 0.9 * b, 0.44 * b), (cen + 0.5 * b, 0.87 * b), (cen, b), (cen - 0.5 * b, 0.87 * b), (cen - 0.9 * b, 0.44 * b)]    # ball
    parts.append({"name": "mast_" + k, "map": mp, "sides": 8, "mirror": False, "smooth": True, **HOOK,
                  "spine": [P3(a, 0, r) for r, _ in prof], "radius": [rr / L for _, rr in prof]})

    # ---- 7 its yard: a gold bar across the body with a knob at each end, through the pole
    y = t.YARDS[k]; h2 = y["long"] / 2; ys = [-h2, -h2 + 1.5, -h2 + 5, -h2 + 6.5, -3, 3, h2 - 6.5, h2 - 5, h2 - 1.5, h2]
    rs = [1.5, t.KNOB_R, t.KNOB_R, t.YARD_R, t.YARD_R, t.YARD_R, t.YARD_R, t.KNOB_R, t.KNOB_R, 1.5]
    parts.append({"name": "yard_" + k, "map": 7, "sides": 6, "mirror": False, "smooth": True, "color": C("gold"),
                  "spine": [P3(y["a"], d, y["row"]) for d in ys], "radius": [r / L for r in rs]})

    # ---- 8 its sail: hung from the yard across the body, bellied forward, its foot arched up in the middle
    s = t.SAILS[k]; rows = []
    for v in np.linspace(0, 1, 7):
        row = []
        for u in np.linspace(-1, 1, 9):
            # a filled square sail: fullest a little below the middle, its foot coming back towards the mast, the corners nearly under the yard's ends
            # (fullest at the foot it leaned forward like an awning: r08)
            fwd = s["belly"] * (1 - 0.55 * u * u) * (0.4 * v + 0.72 * math.sin(math.pi * v ** 0.9)) / 0.95 * (1 - 0.2 * u * u * v * v)
            row.append(P3(y["a"] - fwd, u * s["wide"] / 2 * (1 + t.SAIL_FLARE * v - 0.07 * math.sin(math.pi * v)) / (1 + t.SAIL_FLARE), y["row"] + v * s["tall"] * (1 - t.SAIL_ARCH * (1 - u * u))))
        rows.append(row)
    parts.append({"name": "sail_" + k, "map": 8, "kind": "grid", "mirror": False, "smooth": True, "color": C("cream"), "points": rows, "thick": t.SAIL_T / L})

# ---- 9 the flag: a black swallow-tailed pennant flying back from the rear mast's ball, waving
f = t.FLAG; a0 = t.MASTS["rear"]["a"]; rows = []
for v in (0.0, 0.5, 1.0):
    row = []
    for sx in np.linspace(0, 1, 7):
        end = sx == 1.0 and v == 0.5
        s_ = 0.78 if end else sx; tall_ = f["tall"] * (1 - 0.2 * s_)
        row.append(P3(a0 + s_ * f["long"] * math.cos(math.radians(f["swing"])), s_ * f["long"] * math.sin(math.radians(f["swing"])) + f["wave"] * s_ * math.sin(2 * math.pi * 1.25 * s_), f["top"] + (f["tall"] - tall_) / 2 + v * tall_))
    rows.append(row)
parts.append({"name": "flag", "map": 9, "kind": "grid", "mirror": False, "smooth": True, "color": C("flag"), "points": rows, "thick": f["thick"] / L})

rnd = sys.argv[1]; only = [int(a) for a in sys.argv[2:]]
spec = {"sheet": ".planning/skins/model-sheets/legendary/pirate/pirate-sheet.png", "out": REL + "/" + rnd,
        "views": {"side": [22, 146, 612, 374], "front": [626, 158, 1046, 388], "three_quarter": [1102, 76, 1668, 440], "top": [84, 466, 680, 870], "bottom": [938, 466, 1534, 870]},
        "body": body, "parts": parts, "paint": ["top"],                # everything wooden is painted by paint.py: planks that follow each surface
        "facets": {"dark": 0.42, "line": 0.5, "width": 1.8, "highlight": 0.55},
        "uv": {"angle": 66, "margin": 0.004, "upright": True}, "tex": 1024, "sun": 0.25, "ambient": 1.18, "specular": 0.15, "bump": 3.0,
        "ao": {"distance": 0.06, "strength": 0.95, "tint": [0.05, 0.02, 0.01], "samples": 32},      # a deep baked shadow under every strip's edge, in the groove, under the sails
        "paint_script": REL + "/paint.py", "paint_script_pieces": True, "paint_script_all": True, "camera": {"yaw": 60, "pitch": 26}}
if only: spec["only"] = only
os.makedirs(os.path.join(HERE, rnd), exist_ok=True)
json.dump(spec, open(os.path.join(HERE, rnd, "spec.json"), "w"), indent=1); print(os.path.join(HERE, rnd, "spec.json"), len(parts), "parts")
