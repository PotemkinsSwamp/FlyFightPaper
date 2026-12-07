"""Mech: the build spec for tools/art/sheet_model.py, from the numbers in measure/traced.py (sheet pixels, converted here).
    python .planning/skins/mech/build/make_spec.py ROUND [only map numbers...]     writes build/ROUND/spec.json
One round, start to close-ups:  sh .planning/skins/mech/build/round.sh ROUND [only map numbers...]
Every plate Alan's picture draws is a raised piece (his ruling, 2026-12-07): a slab through the wing or fin that stands off
both faces, a slab lying on the nose or the shoulder; every bolt head is a low dome. Paint is plain per material (paint.py
paints the body and rails: glow, vent slits, the lines that cut a rail into blocks).
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "measure"))
import traced as t
mx, my, mz, L = t.mx, t.my, t.mz, t.L
REL = ".planning/skins/mech/build"
C = lambda name: list(t.COLORS[name])
P3 = lambda a, d, r: [mx(a), my(d), mz(r)]
PLATE = t.WING_BASE + 2 * t.PLATE_OUT                         # a through-plate's whole thickness (pixels)
GAP = 0.9                                                    # each plate is drawn in this far from its traced edge: a groove between neighbours


def inset(P, g=GAP):
    """A traced outline pulled in by about g pixels (towards its middle), so two neighbours leave a groove."""
    P = np.array(P, float); c = P.mean(0); r = np.linalg.norm(P - c, axis=1).mean()
    return (c + (P - c) * max(1 - g / r, 0.5)).tolist()


parts = []
# ---- 1 body: a wedge nose with a ridge, then a flat ledge over low walls; a nearly flat underside
END = mx(t.BODY_END)
line = lambda pts, f: [[mx(a), f(v)] for a, v in pts]
ridge, keel, width = line(t.RIDGE, mz), line(t.KEEL, mz), line(t.HALF, my)
for l in (ridge, keel, width): l[-1][0] = END + 0.01
xs = np.linspace(0.0, END, 40)
zr, zk = (np.interp(xs, *np.array(l).T) for l in (ridge, keel)); zc = mz(t.CHINE_ROW)
mid = np.clip((zc - zk) / np.maximum(zr - zk, 1e-6), 0.03, 0.97); mid[0] = 0.5
body = {"from": 0.0, "to": END, "stations": 30, "sides": 8, "smooth": False, "round": 1.0, "round_under": 3.0,
        "shoulder": [[mx(a), s, 1.0] for a, s in t.ROOF], "mid": [[float(a), float(b)] for a, b in zip(xs, mid)],
        "top_line": ridge, "bottom_line": keel, "width_line": width}


def roof_row(a, d):
    """The hull's top surface at (a, d), as a side-view row: the ridge or deck, then the slope down to the side fold."""
    zt, w, sa = (float(np.interp(a, *np.array(l).T)) for l in (t.RIDGE, t.HALF, t.ROOF))
    return zt if d <= sa * w else min(zt + (d - sa * w) / max((1 - sa) * w, 1e-6) * (t.CHINE_ROW - zt), t.CHINE_ROW)


def roof_normal(a, d):
    zt, w, sa = (float(np.interp(a, *np.array(l).T)) for l in (t.RIDGE, t.HALF, t.ROOF))
    drop = 0.0 if d <= sa * w else (t.CHINE_ROW - zt) / max((1 - sa) * w, 1e-6)
    n = np.array((0.0, drop, 1.0)); return (n / np.linalg.norm(n)).tolist()


def studs(name, pts, place, normal, r, h, both=0.0, mirror=True, color="bolt", sunk=0.8):
    for i, p in enumerate(pts):
        parts.append({"name": "%s%d" % (name, i + 1), "map": 16, "kind": "stud", "at": place(*p), "normal": normal(*p) if callable(normal) else normal,
                      "radius": r / L, "height": h / L, "sunk": sunk / L, "sides": 6 if r > 3 else 5, "both": both / L, "mirror": mirror, "smooth": True, "color": C(color)})


# ---- 10 back block: as tall as the rails, the fins stand on it
parts.append({"name": "block", "map": 10, "kind": "sheet", "mirror": False, "smooth": False, "color": C("hull"),
              "points": [[mx(a), 0.0, mz(r)] for a, r in t.BLOCK], "thick": 2 * t.BLOCK_HALF / L})

# ---- 2 wings: a thin dark slab (what shows in the grooves), carried into the body; 12 its plates; 16 their bolts
(rf, d0), (tf, d1), (tb, d2), (rb, _) = t.WING; IN = 9
k1, k2 = (tf - rf) / (d1 - d0), (tb - rb) / (d2 - d0)
wing_pts = [(rf - IN * k1, d0 - IN), (tf, d1), (tb, d2), (rb - IN * k2, d0 - IN)]
parts.append({"name": "wing", "map": 2, "kind": "sheet", "mirror": True, "smooth": False, "color": C("seam"),
              "points": [P3(a, d, t.WING_ROW) for a, d in wing_pts], "thick": t.WING_BASE / L})
for name, (mat, P) in t.WING_PLATES.items():
    parts.append({"name": "wing_" + name, "map": 12, "kind": "sheet", "mirror": True, "smooth": False, "color": C(mat),
                  "points": [P3(a, d, t.WING_ROW) for a, d in inset(P)], "thick": PLATE / L})
up = lambda a, d: P3(a, d, t.WING_ROW - PLATE / 2)
# drawn about 6 across; built 7 and 5 so they read from the game camera (2.5 read as specks of paint: whole-06)
studs("wing_bolt", t.WING_BOLTS, up, [0, 0, 1], 3.6, 2.4, both=PLATE)
studs("wing_rivet", t.WING_BOLTS_SMALL, up, [0, 0, 1], 2.6, 1.9, both=PLATE)

# ---- 3 deck rails: square beams with a sloped front, sunk into the ledge; 15 the vent's frame on each outer wall
R = t.RAIL; ry = (R["inner"] + R["outer"]) / 2; hw = (R["outer"] - R["inner"]) / 2; q = 2 ** 0.5
parts.append({"name": "rail", "map": 3, "sides": 4, "phase": 45, "mirror": True, "smooth": False, "paint": ["top"], "unseen": ["side", "front", "bottom", "top"],
              "spine": [P3(a, ry, (r + f) / 2) for (a, r), f in zip(R["top"], R["feet"])], "radius": [[hw * q / L, (f - r) / 2 * q / L] for (a, r), f in zip(R["top"], R["feet"])]})
V = np.array(t.VENT, float); vc = V.mean(0); Vi = vc + (V - vc) * (1 - 2 * t.VENT_BAR / np.linalg.norm(V[2] - V[0]) * 2.0)
for i in range(4):
    j = (i + 1) % 4; bar = [V[i], V[j], Vi[j], Vi[i]]
    parts.append({"name": "vent_bar%d" % (i + 1), "map": 15, "kind": "sheet", "mirror": True, "smooth": False, "color": C("rail"),
                  "points": [P3(a, R["outer"] + 1.0, r) for a, r in bar], "thick": 5.0 / L})

# ---- 4 tail fins: a thin dark slab leaning out, its foot sunk into the block; 13 its plates; 16 their bolts
lean = math.tan(math.radians(t.FIN_LEAN)); fy = lambda r: t.FIN_OUT + (t.FIN_FOOT_ROW - r) * lean
F3 = lambda a, r, off=0.0: [mx(a), my(fy(r) + off * math.cos(math.radians(t.FIN_LEAN))), mz(r + off * math.sin(math.radians(t.FIN_LEAN)))]
fin_pts = [(a, r + (5 if r > t.FIN_FOOT_ROW - 2 else 0)) for a, r in t.FIN]
parts.append({"name": "fin", "map": 4, "kind": "sheet", "mirror": True, "smooth": False, "color": C("seam"),
              "points": [F3(a, r) for a, r in fin_pts], "thick": t.FIN_BASE / L})
for name, (mat, P) in t.FIN_PLATES.items():
    parts.append({"name": "fin_" + name, "map": 13, "kind": "sheet", "mirror": True, "smooth": False, "color": C(mat),
                  "points": [F3(a, r) for a, r in inset(P)], "thick": (PLATE + (2 if name == "cap" else 0)) / L})
fn = [0.0, math.cos(math.radians(t.FIN_LEAN)), -math.sin(math.radians(t.FIN_LEAN))]
out = lambda a, r: F3(a, r, PLATE / 2)
studs("fin_bolt", t.FIN_BOLTS, out, fn, 3.6, 2.4, both=PLATE)
studs("fin_rivet", t.FIN_BOLTS_SMALL, out, fn, 2.6, 1.9, both=PLATE)

# ---- 5 side pods: a silver ball on the ledge; 17 its gold band
p = t.POD; a0, a1 = p["a"]; r = p["r"]; z = p["row"]
prof = [(a0, r * 0.33), (a0 + 5, r * 0.72), (a0 + 14, r), (a1 - 14, r), (a1 - 5, r * 0.72), (a1, r * 0.33)]
# (no plain colour: paint.py paints both as polished metal, lit from above)
parts.append({"name": "pod", "map": 5, "sides": 14, "mirror": True, "smooth": True, "paint": ["top"], "unseen": ["side", "front", "bottom", "top"],
              "spine": [P3(a, p["d"], z) for a, _ in prof], "radius": [rr / L for _, rr in prof]})
parts.append({"name": "pod_band", "map": 17, "sides": 14, "mirror": True, "smooth": True, "paint": ["top"], "unseen": ["side", "front", "bottom", "top"],
              "spine": [P3(a, p["d"], z) for a in p["band"]], "radius": [p["band_r"] / L] * 2})

# ---- 11 shoulder housing: a low block on the ledge; 6 the silver plates on it; 16 their bolts
h = t.HOUSING; hr = (h["rows"][1] - h["rows"][0]) / 2; hd = (h["d"][1] - h["d"][0]) / 2
parts.append({"name": "housing", "map": 11, "sides": 4, "phase": 45, "mirror": True, "smooth": False, "color": C("hull"),
              "spine": [P3(a, sum(h["d"]) / 2, sum(h["rows"]) / 2) for a in h["a"]], "radius": [[hd * q / L, hr * q / L]] * 2})
def sh_top(name, d):
    r0, s = t.SHOULDER_TOP[name]; return r0 + (d - 45) * s          # the plate's top row at d out: tilted outward and down


for name, P in t.SHOULDER.items():
    th = t.SHOULDER_THICK[name]
    parts.append({"name": "shoulder_" + name, "map": 6, "kind": "sheet", "mirror": True, "smooth": False, "color": C("silver"),
                  "points": [P3(a, d, sh_top(name, d) + th / 2) for a, d in inset(P)], "thick": th / L})
for name, pts in t.SHOULDER_BOLTS.items():
    studs("shoulder_bolt_" + name, pts, lambda a, d, n=name: P3(a, d, sh_top(n, d)), [0, t.SHOULDER_TOP[name][1], 1], 3.8, 2.5)

# ---- 14 nose plates: slabs lying on the nose's slope, 4.5 proud and 2.5 sunk; 16 their bolts
NT, NUP = 6.0, 1.0
on_hull = lambda a, d: min(max(d, 0.4), float(np.interp(a, *np.array(t.HALF).T)) - 0.5)       # never past the ridge or the hull's edge
for name, (mat, P) in t.NOSE_PLATES.items():
    parts.append({"name": "nose_" + name, "map": 14, "kind": "sheet", "mirror": True, "smooth": False, "color": C(mat),
                  "points": [P3(a, on_hull(a, d), roof_row(a, on_hull(a, d)) - NUP) for a, d in inset(P)], "thick": NT / L})
on = lambda a, d: (np.array(P3(a, d, roof_row(a, d))) + np.array(roof_normal(a, d)) * (NUP + NT / 2) / L).tolist()
studs("nose_bolt", t.NOSE_BOLTS, on, roof_normal, 3.6, 2.4)
studs("nose_rivet", t.NOSE_BOLTS_SMALL, on, roof_normal, 2.6, 1.9)
# the one on the ridge sits in the V between the two brow plates' top edges: lower and wider, so its foot is inside both
studs("nose_bolt_mid", [(t.NOSE_BOLT_MID[0], 0.0)], lambda a, d: P3(a, 0.0, roof_row(a, 0.0) - 1.8), [0, 0, 1], 4.2, 2.8, mirror=False, sunk=1.3)

rnd = sys.argv[1]; only = [int(a) for a in sys.argv[2:]]
spec = {"sheet": ".planning/skins/model-sheets/legendary/mech/mech-sheet.png", "out": REL + "/" + rnd,
        "views": {"side": [8, 124, 576, 338], "front": [586, 88, 1094, 350], "three_quarter": [1092, 30, 1670, 428], "top": [40, 432, 612, 880], "bottom": [1008, 432, 1566, 880]},
        "body": body, "parts": parts, "paint": ["top"],                # the body and rails are painted plainly by paint.py; the sheet's side view is drawn oblique
        "facets": {"dark": 0.70, "line": 0.8, "width": 1.5, "highlight": 0.3},
        "uv": {"angle": 66, "margin": 0.004, "upright": True}, "glow": [[252, 160, 18, 110], [253, 214, 40, 110]], "tex": 1024, "sun": 0.25, "ambient": 1.18, "bump": 3.0,
        "ao": {"distance": 0.03, "strength": 0.6, "tint": [0.04, 0.04, 0.07], "samples": 24},     # a baked shadow in every groove and under every plate's edge
        "paint_script": REL + "/paint.py", "paint_script_pieces": True, "camera": {"yaw": 55, "pitch": 38}}
if only: spec["only"] = only
os.makedirs(os.path.join(HERE, rnd), exist_ok=True)
json.dump(spec, open(os.path.join(HERE, rnd, "spec.json"), "w"), indent=1); print(os.path.join(HERE, rnd, "spec.json"), len(parts), "parts")
