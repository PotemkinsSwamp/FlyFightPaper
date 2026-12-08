"""Mech: the build spec for tools/art/sheet_model.py, from the numbers in measure/traced.py (sheet pixels, converted here).
    python .planning/skins/mech/build/make_spec.py ROUND [only map numbers...]     writes build/ROUND/spec.json
One round, start to close-ups:  sh .planning/skins/mech/build/round.sh ROUND [only map numbers...]

THE STACK (Alan, 2026-12-07, "Yes, that's it"; the first build's separate same-height slabs were rejected):
  wing, fin   ONE solid blue piece each, thicker at the root; its flat panels are paint (tones and seam lines, paint.py)
  on it       low plates (dark tip, raised blue panel, fin foot and front strip), sunk a little into the skin
  on those    high plates (silver bands, root plate, fin cap): each reaches over the edge of its low neighbours
  on top      a bolt head on whatever is highest at its spot
  nose        the visor's glow is the hull's own skin; hood, panel and jaw lie on it; brow and cheek lie over their edges
  shoulders   a dark housing, two lower plates on it, the upper plate lying on both; the ball plugs into the housing's front
  vent        the rail's outer wall is a skin with the opening left out: a real pocket, light on its floor, slats across it
  bottom      from the sheet's bottom view: three centre plates (the middle one over the other two's ends), silver cheeks,
              a silver plate under each wing root, the wing's own underside plates, seams and bolts
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "measure"))
import traced as t
mx, my, mz, L = t.mx, t.my, t.mz, t.L
REL = ".planning/skins/mech/build"
C = lambda name: list(t.COLORS[name])
P3 = lambda a, d, r: [mx(a), my(d), mz(r)]
LOW, HIGH, SINK, LAP = t.LOW, t.HIGH, t.SINK, t.LAP
HOOK = {"paint": ["top"], "unseen": ["side", "front", "bottom", "top"]}      # no plain colour: paint.py paints it


def area(P):
    P = np.array(P, float); return 0.5 * float(np.sum(P[:, 0] * np.roll(P[:, 1], -1) - np.roll(P[:, 0], -1) * P[:, 1]))


def offset(P, g):
    """An outline moved OUT by g pixels all round (in, when g is negative): each corner along the middle of its two edges."""
    P = np.array(P, float); s = 1.0 if area(P) > 0 else -1.0; out = []
    for i in range(len(P)):
        e1, e2 = P[i] - P[i - 1], P[(i + 1) % len(P)] - P[i]
        n1 = s * np.array((e1[1], -e1[0])) / np.linalg.norm(e1); n2 = s * np.array((e2[1], -e2[0])) / np.linalg.norm(e2)
        b = n1 + n2; b /= max(np.linalg.norm(b), 1e-9); out.append((P[i] + b * g / max(float(b @ n1), 0.5)).tolist())
    return out


def clip(P, Q):
    """The outline P, kept inside the convex outline Q (a plate never hangs past the wing it lies on)."""
    Q = np.array(Q, float); Q = Q if area(Q) > 0 else Q[::-1]; out = [np.array(p, float) for p in P]
    for i in range(len(Q)):
        a, b = Q[i], Q[(i + 1) % len(Q)]; src, out = out, []
        side = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        for j in range(len(src)):
            p, q = src[j], src[(j + 1) % len(src)]; sp, sq = side(p), side(q)
            if sp >= 0: out.append(p)
            if (sp >= 0) != (sq >= 0): out.append(p + (q - p) * sp / (sp - sq))
    res = []
    for p in out:
        if not res or np.linalg.norm(p - res[-1]) > 0.3: res.append(p)
    if len(res) > 1 and np.linalg.norm(res[0] - res[-1]) <= 0.3: res.pop()
    return [p.tolist() for p in res]


def inside(pt, P):
    x, y = pt; k = False
    for (x0, y0), (x1, y1) in zip(P, P[1:] + P[:1]):
        if (y0 > y) != (y1 > y) and x < (x1 - x0) * (y - y0) / (y1 - y0) + x0: k = not k
    return k


def top_of(stack):
    """How high the stack stands at a spot: the highest plate there (0: bare skin). stack: [(outline, height), ...]."""
    return lambda u, v: max([h for P, h in stack if inside((u, v), P)] or [0.0])


parts = []


def lay(name, mp, outline, surf, mat, proud, mirror=True, sink=SINK):
    """A plate LYING ON a surface (surf(u, v) -> point, unit normal): its base `sink` inside, its top `proud` above."""
    pts = []
    for u, v in outline:
        p, n = surf(u, v); pts.append((np.array(p) + np.array(n) * (proud - sink) / 2 / L).tolist())
    parts.append({"name": name, "map": mp, "kind": "sheet", "mirror": mirror, "smooth": False, "color": C(mat), "points": pts, "thick": (proud + sink) / L})


def studs(name, pts, surf, high, r, h, mirror=True, sunk=1.0):
    """Bolt heads on top of the stack: drawn about 6 across; built 7 and 5 so they read from the game camera (whole-06)."""
    for i, (u, v) in enumerate(pts):
        p, n = surf(u, v)
        parts.append({"name": "%s%d" % (name, i + 1), "map": 16, "kind": "stud", "at": (np.array(p) + np.array(n) * high(u, v) / L).tolist(), "normal": list(n),
                      "radius": r / L, "height": h / L, "sunk": sunk / L, "sides": 6 if r > 3 else 5, "mirror": mirror, "smooth": True, "color": C("bolt")})


BIG, SMALL = (3.6, 1.8), (2.6, 1.4)                 # low domes: 2.4 tall read as spikes on the fins and wings seen edge-on (whole-09)

# ---- 1 body: a wedge nose with a ridge, then a flat ledge over low walls; a nearly flat underside
END = mx(t.BODY_END)
line = lambda pts, f: [[mx(a), f(v)] for a, v in pts]
ridge, keel, width = line(t.RIDGE, mz), line(t.KEEL, mz), line(t.HALF, my)
for l in (ridge, keel, width): l[-1][0] = END + 0.01
xs = np.linspace(0.0, END, 40)
zr, zk = (np.interp(xs, *np.array(l).T) for l in (ridge, keel)); zc = mz(t.CHINE_ROW)
mid = np.clip((zc - zk) / np.maximum(zr - zk, 1e-6), 0.03, 0.97); mid[0] = 0.5
body = {"from": 0.0, "to": END, "stations": 30, "sides": 8, "smooth": False, "round": 1.0, "round_under": 3.0,
        "shoulder": [[mx(a), s, float(np.interp(a, *np.array(t.ROOF_UP).T))] for a, s in t.ROOF], "mid": [[float(a), float(b)] for a, b in zip(xs, mid)],
        "top_line": ridge, "bottom_line": keel, "width_line": width}
at = lambda line, a: float(np.interp(a, *np.array(line).T))


def roof_corner(a):
    """The hull's top corner at a: how far out, its row (the nose: the hood's outer edge; behind it: the deck's edge)."""
    zt, w = at(t.RIDGE, a), at(t.HALF, a); return at(t.ROOF, a) * w, t.CHINE_ROW - at(t.ROOF_UP, a) * (t.CHINE_ROW - zt)


def roof_row(a, d):
    """The hull's top surface at (a, d), as a side-view row: the top (ridge to corner), then the wall down to the side fold."""
    zt, w = at(t.RIDGE, a), at(t.HALF, a); dc, rc = roof_corner(a)
    return zt + (rc - zt) * d / max(dc, 1e-6) if d <= dc else min(rc + (d - dc) / max(w - dc, 1e-6) * (t.CHINE_ROW - rc), t.CHINE_ROW)


def roof_normal(a, d):
    zt, w = at(t.RIDGE, a), at(t.HALF, a); dc, rc = roof_corner(a)
    drop = (rc - zt) / max(dc, 1e-6) if d <= dc else (t.CHINE_ROW - rc) / max(w - dc, 1e-6)
    n = np.array((0.0, drop, 1.0)); return (n / np.linalg.norm(n)).tolist()


def roof(face):
    """The nose's top (ridge to corner) or its wall (corner to the hull's edge) as a surface: a plate stays on its own face."""
    def surf(a, d):
        dc, w = roof_corner(a)[0], at(t.HALF, a)
        d = min(max(d, 0.4), max(dc - 0.3, 0.4)) if face == "top" else min(max(d, dc + 0.3), w - 0.5)
        return P3(a, d, roof_row(a, d)), roof_normal(a, d)
    return surf
CORNER = 0.794                                                      # where the floor's corner sits (8 sides, round_under 3)


def floor_row(a, d):
    """The hull's underside at (a, d): a nearly flat floor out to its corner, then the low wall up to the side fold."""
    w, zk = at(t.HALF, a), at(t.KEEL, a); rc = t.CHINE_ROW + CORNER * (zk - t.CHINE_ROW)
    return zk + (rc - zk) * d / (CORNER * w) if d <= CORNER * w else rc + (t.CHINE_ROW - rc) * min((d - CORNER * w) / ((1 - CORNER) * w), 1.0)


def floor(a, d):
    w, zk = at(t.HALF, a), at(t.KEEL, a); rc = t.CHINE_ROW + CORNER * (zk - t.CHINE_ROW)
    slope = (rc - zk) / (CORNER * w) if d <= CORNER * w else (t.CHINE_ROW - rc) / ((1 - CORNER) * w)       # rows per pixel out (negative: rising)
    n = np.array((0.0, -slope, -1.0)); return P3(a, d, floor_row(a, d)), (n / np.linalg.norm(n)).tolist()


# ---- 10 back block: as tall as the rails, the fins stand on it
parts.append({"name": "block", "map": 10, "kind": "sheet", "mirror": False, "smooth": False, "color": C("hull"),
              "points": [[mx(a), 0.0, mz(r)] for a, r in t.BLOCK], "thick": 2 * t.BLOCK_HALF / L})

# ---- 2 wing: ONE solid blue piece, thicker at the root, carried into the body; its panels and seams are paint
(rf, d0), (tf, d1), (tb, d2), (rb, _) = t.WING; IN = 9
k1, k2 = (tf - rf) / (d1 - d0), (tb - rb) / (d2 - d0)
wing_pts = [(rf - IN * k1, d0 - IN), (tf, d1), (tb, d2), (rb - IN * k2, d0 - IN)]
wt = lambda d: float(np.interp(d, [d0 - IN, d1], t.WING_T))                     # the skin's thickness d out
wing_top = lambda a, d: (P3(a, d, t.WING_ROW - wt(d) / 2), [0.0, 0.0, 1.0])
wing_bot = lambda a, d: (P3(a, d, t.WING_ROW + wt(d) / 2), [0.0, 0.0, -1.0])
parts.append({"name": "wing", "map": 2, "kind": "sheet", "mirror": True, "smooth": False, "texel": 1.3, **HOOK,
              "points": [P3(a, d, t.WING_ROW) for a, d in wing_pts], "thick": [wt(d) / L for a, d in wing_pts]})
FLUSH = LIP = offset(wing_pts, -0.3)                               # every plate stops at the wing's own edge
# 12 the plates lying on its top
stack = []
for name in t.WING_STACK["low"]:
    mat, P = t.WING_PLATES[name]; P = clip(P, FLUSH); lay("wing_" + name, 12, P, wing_top, mat, LOW); stack.append((P, LOW))
for name in t.WING_STACK["high"]:
    mat, P = t.WING_PLATES[name]; P = clip(offset(P, LAP), LIP); hgt = HIGH - (t.STEP if name in t.STEPPED["wing"] else 0)
    lay("wing_" + name, 12, P, wing_top, mat, hgt); stack.append((P, hgt))
studs("wing_bolt", t.WING_BOLTS, wing_top, top_of(stack), *BIG)
studs("wing_rivet", t.WING_BOLTS_SMALL, wing_top, top_of(stack), *SMALL)
# 12 and on its underside, as the bottom view draws them
stack = []
for name, (mat, lvl, P) in t.WING_UNDER.items():
    high = lvl == "high"; P = clip(offset(P, LAP), LIP) if high else clip(P, FLUSH); hgt = (t.UNDER_HIGH - (t.STEP if name in t.STEPPED["wing_under"] else 0)) if high else t.UNDER_LOW
    lay("wing_u_" + name, 12, P, wing_bot, mat, hgt); stack.append((P, hgt))
studs("wing_u_bolt", t.WING_UNDER_BOLTS, wing_bot, top_of(stack), *BIG)
studs("wing_u_rivet", t.WING_UNDER_BOLTS_SMALL, wing_bot, top_of(stack), *SMALL)

# ---- 3 deck rails: square beams with a sloped front, sunk into the ledge
R = t.RAIL; ry = (R["inner"] + R["outer"]) / 2; hw = (R["outer"] - R["inner"]) / 2; q = 2 ** 0.5
parts.append({"name": "rail", "map": 3, "sides": 4, "phase": 45, "mirror": True, "smooth": False, **HOOK,
              "spine": [P3(a, ry, (r + f) / 2) for (a, r), f in zip(R["top"], R["feet"])], "radius": [[hw * q / L, (f - r) / 2 * q / L] for (a, r), f in zip(R["top"], R["feet"])]})
# 15 the vent: the rail's outer wall is a skin with the opening left out (four pieces round it), so the pocket is real;
# its floor (the rail's own wall) is the light; slats cross the opening flush with the wall's face
Vi = [tuple(p) for p in t.vent_open()]; FR, BK = t.CLAD_SPAN; FOOT = 284.0
rail_top = lambda a: at(R["top"], a) + 0.5
bf, tf_, tb_, bb = Vi
clad = {"front": [(FR, FOOT), (FR, rail_top(FR)), (205, rail_top(205)), tf_, bf, (bf[0] - 2, FOOT)],
        "top": [(205, rail_top(205)), (230, rail_top(230)), (tb_[0] + 6, rail_top(300)), tb_, tf_],
        "back": [(tb_[0] + 6, rail_top(300)), (BK, rail_top(BK)), (BK, FOOT), (bb[0] + 2, FOOT), bb, tb_],
        "under": [bf, bb, (bb[0] + 2, FOOT), (bf[0] - 2, FOOT)]}
for name, P in clad.items():
    parts.append({"name": "clad_" + name, "map": 15, "kind": "sheet", "mirror": True, "smooth": False, **HOOK,
                  "points": [P3(a, R["outer"] + (t.CLAD - 1) / 2, r) for a, r in P], "thick": (t.CLAD + 1) / L})
e1, e2 = np.array(bb) - np.array(bf), np.array(tf_) - np.array(bf)
for i, (u0, u1) in enumerate(t.VENT_SLATS):
    P = [np.array(bf) + u * e1 + v * e2 for u, v in ((u0, -0.07), (u0, 1.07), (u1, 1.07), (u1, -0.07))]
    parts.append({"name": "vent_slat%d" % (i + 1), "map": 15, "kind": "sheet", "mirror": True, "smooth": False, "color": C("slat"),
                  "points": [P3(a, R["outer"] + t.CLAD - t.SLAT_T / 2, r) for a, r in P], "thick": t.SLAT_T / L})

# ---- 4 tail fins: ONE solid blue piece each, leaning out, its foot sunk into the block; 13 the plates lying on both faces
lean = math.tan(math.radians(t.FIN_LEAN)); fy = lambda r: t.FIN_OUT + (t.FIN_FOOT_ROW - r) * lean
F3 = lambda a, r, off=0.0: [mx(a), my(fy(r) + off * math.cos(math.radians(t.FIN_LEAN))), mz(r + off * math.sin(math.radians(t.FIN_LEAN)))]
fn = [0.0, math.cos(math.radians(t.FIN_LEAN)), -math.sin(math.radians(t.FIN_LEAN))]
fin_pts = [(a, r + (5 if r > t.FIN_FOOT_ROW - 2 else 0)) for a, r in t.FIN]
ft = lambda r: float(np.interp(r, [min(r for _, r in t.FIN), t.FIN_FOOT_ROW], t.FIN_T[::-1]))      # the skin's thickness at row r
parts.append({"name": "fin", "map": 4, "kind": "sheet", "mirror": True, "smooth": False, **HOOK,
              "points": [F3(a, r) for a, r in fin_pts], "thick": [ft(r) / L for a, r in fin_pts]})
FLUSH = LIP = offset(t.FIN, -0.3)
for face, sgn in (("o", 1.0), ("i", -1.0)):                         # the outer face, the inner face
    surf = lambda a, r, s=sgn: (F3(a, r, s * ft(r) / 2), [s * v for v in fn]); stack = []
    for name in t.FIN_STACK["low"]:
        mat, P = t.FIN_PLATES[name]; P = clip(P, FLUSH); lay("fin_%s_%s" % (face, name), 13, P, surf, mat, LOW); stack.append((P, LOW))
    for name in t.FIN_STACK["high"]:
        mat, P = t.FIN_PLATES[name]; P = clip(offset(P, LAP), LIP); hgt = HIGH - (t.STEP if name in t.STEPPED["fin"] else 0)
        lay("fin_%s_%s" % (face, name), 13, P, surf, mat, hgt); stack.append((P, hgt))
    studs("fin_%s_bolt" % face, t.FIN_BOLTS, surf, top_of(stack), *BIG)
    studs("fin_%s_rivet" % face, t.FIN_BOLTS_SMALL, surf, top_of(stack), *SMALL)

# ---- 5 side pods: a silver ball right behind the vent, against the rail, its back end in the housing; 17 its gold band
p = t.POD; a0, a1 = p["a"]; r = p["r"]; z = p["row"]
prof = [(a0, r * 0.33), (a0 + 5, r * 0.72), (a0 + 14, r), (a1 - 14, r), (a1 - 5, r * 0.72), (a1, r * 0.33)]
# (no plain colour: paint.py paints both as polished metal, lit from above)
parts.append({"name": "pod", "map": 5, "sides": 12, "mirror": True, "smooth": True, **HOOK,
              "spine": [P3(a, p["d"], z) for a, _ in prof], "radius": [rr / L for _, rr in prof]})
parts.append({"name": "pod_band", "map": 17, "sides": 12, "mirror": True, "smooth": True, **HOOK,
              "spine": [P3(a, p["d"], z) for a in p["band"]], "radius": [p["band_r"] / L] * 2})

# ---- 11 shoulder housing: a dark block whose top follows the plates; 6 the silver plates: two lower ones on it, the upper one lying on both
h = t.HOUSING; ha = sum(h["a"]) / 2
parts.append({"name": "housing", "map": 11, "kind": "sheet", "mirror": True, "smooth": False, "color": C("hull"),
              "points": [P3(ha, d, r) for d, r in h["section"]], "thick": (h["a"][1] - h["a"][0]) / L})


def sh_top(name, d):
    r0, s = t.SHOULDER_TOP[name]; return r0 + (d - 45) * s          # the plate's top row at d out: tilted outward and down


for name, P in t.SHOULDER.items():
    th = t.SHOULDER_THICK[name]; P = [(a, d - (t.SHOULDER_LAP if i in t.SHOULDER_UNDER.get(name, ()) else 0)) for i, (a, d) in enumerate(P)]
    parts.append({"name": "shoulder_" + name, "map": 6, "kind": "sheet", "mirror": True, "smooth": False, "color": C("silver"),
                  "points": [P3(a, d, sh_top(name, d) + th / 2) for a, d in P], "thick": th / L})
for name, pts in t.SHOULDER_BOLTS.items():
    s = t.SHOULDER_TOP[name][1]; n = np.array((0.0, s, 1.0)); n = (n / np.linalg.norm(n)).tolist()
    studs("shoulder_bolt_" + name, pts, lambda a, d, nm=name, n=n: (P3(a, d, sh_top(nm, d)), n), lambda u, v: 0.0, 3.8, 2.5)
for d in (50.0, 58.0):                                             # the upper plate's underside must be IN the lower plates' tops (touching, not hovering)
    assert sh_top("main", d) + t.SHOULDER_THICK["main"] > sh_top("low", d) + 0.8, ("the upper shoulder plate hovers over the lower at", d)

# ---- 14 nose plates: hood, panel and jaw lie on the nose's slope (the visor's glow is the bare hull between them, set back);
# brow and cheek lie over their edges; the fairing is a shelf out of the hull's side at the wing's level
stack = []
for name in t.NOSE_STACK["low"]:
    mat, P = t.NOSE_PLATES[name]; lay("nose_" + name, 14, P, roof(t.NOSE_ON[name]), mat, t.NOSE_LOW, sink=1.5); stack.append((P, t.NOSE_LOW))
for name in t.NOSE_STACK["high"]:
    mat, P = t.NOSE_PLATES[name]; P = offset(P, t.NOSE_LAP); lay("nose_" + name, 14, P, roof(t.NOSE_ON[name]), mat, t.NOSE_HIGH, sink=1.5); stack.append((P, t.NOSE_HIGH))
studs("nose_bolt", t.NOSE_BOLTS, roof("wall"), top_of(stack), *BIG)
studs("nose_rivet", t.NOSE_BOLTS_SMALL, roof("top"), top_of(stack), *SMALL, sunk=2.2)       # the brow is one flat slab over a gently peaked top: sink the foot well in
studs("nose_bolt_mid", [(t.NOSE_BOLT_MID[0], 0.0)], lambda a, d: (P3(a, 0.0, roof_row(a, 0.0)), [0.0, 0.0, 1.0]), lambda u, v: 2.0, 4.2, 2.6, mirror=False, sunk=2.0)       # in the V between the two brow plates: its foot inside both
# the second silver strip (cheek_rear): on top it is the front end of the wing's root band; the bottom view draws its twin underneath
rear = clip(t.NOSE_PLATES["cheek_rear"][1], offset(wing_pts, -0.3))
lay("cheek_rear_u", 18, rear, wing_bot, "silver", t.UNDER_HIGH)
studs("cheek_rear_u_bolt", [t.CHEEK_REAR_BOLT], wing_bot, lambda u, v: t.UNDER_HIGH, *SMALL)

# ---- 18 the belly, from the bottom view: three centre plates (the middle one over the other two's ends), a silver cheek
# under each side of the nose, a silver plate under each wing root lying across the floor and the wing
both = lambda P: [(a, d) for a, d in P] + [(a, -d) for a, d in P[::-1] if d > 0.01]            # a half outline -> the whole plate
centre = lambda a, d: (P3(a, d, floor_row(a, abs(d))), [0.0, 0.0, -1.0])
stack = []
for name, lvl in (("front", LOW), ("rear", LOW), ("mid", HIGH)):
    P = both(t.BELLY[name]); P = offset(P, LAP) if lvl == HIGH else P
    lay("belly_" + name, 18, P, centre, "belly", lvl, mirror=False); stack.append((P, lvl))
studs("belly_bolt", t.BELLY_BOLTS, centre, top_of(stack), *BIG)
studs("belly_rivet", t.BELLY_BOLTS_SMALL, centre, top_of(stack), *SMALL)
under = lambda a, d: floor(a, min(d, CORNER * at(t.HALF, a) - 0.5))        # on the floor, never up the wall: the plate stays flat
lay("cheek_u", 18, t.CHEEK_UNDER["plate"], under, "silver", t.UNDER_HIGH)
studs("cheek_u_bolt", t.CHEEK_UNDER["bolts"], under, lambda u, v: t.UNDER_HIGH, *BIG)
(da, ra), (db, rb_) = t.ROOT_UNDER["rows"]; tilt = (rb_ - ra) / (db - da); n = np.array((0.0, -tilt, -1.0)); n = (n / np.linalg.norm(n)).tolist()
root_u = lambda a, d: (P3(a, d, ra + (d - da) * tilt), n)
lay("root_u", 18, t.ROOT_UNDER["plate"], root_u, "silver", t.UNDER_HIGH)
studs("root_u_bolt", t.ROOT_UNDER["bolts"], root_u, lambda u, v: t.UNDER_HIGH, *BIG)

rnd = sys.argv[1]; only = [int(a) for a in sys.argv[2:]]
spec = {"sheet": ".planning/skins/model-sheets/legendary/mech/mech-sheet.png", "out": REL + "/" + rnd,
        "views": {"side": [8, 124, 576, 338], "front": [586, 88, 1094, 350], "three_quarter": [1092, 30, 1670, 428], "top": [40, 432, 612, 880], "bottom": [1008, 432, 1566, 880]},
        "body": body, "parts": parts, "paint": ["top"],                # the body and rails are painted plainly by paint.py; the sheet's side view is drawn oblique
        "facets": {"dark": 0.56, "line": 0.8, "width": 1.5, "highlight": 0.3},
        "uv": {"angle": 66, "margin": 0.004, "upright": True}, "glow": [[252, 160, 18, 110], [253, 214, 40, 110]], "tex": 1024, "sun": 0.25, "ambient": 1.18, "bump": 3.0,
        "ao": {"distance": 0.07, "strength": 0.95, "tint": [0.03, 0.03, 0.06], "samples": 32},     # a deep baked shadow under every plate's edge, between the rails and in the vent's pocket (0.03 and 0.6 read flat: Alan, round 16)
        "paint_script": REL + "/paint.py", "paint_script_pieces": True, "paint_script_all": True, "camera": {"yaw": 55, "pitch": 38}}
if only: spec["only"] = only
os.makedirs(os.path.join(HERE, rnd), exist_ok=True)
json.dump(spec, open(os.path.join(HERE, rnd, "spec.json"), "w"), indent=1); print(os.path.join(HERE, rnd, "spec.json"), len(parts), "parts")
