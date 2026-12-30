"""Looks for places for the tall buildings, the desks and what hangs, so that nobody sees the other hangar's way out (Alan 2026-12-30).
Works on the buildings' real shapes in 10-stud cells (vox.txt, measured in Studio).   python search.py MAP SECONDS [seed]"""
import json, math, random, sys, time
from pathlib import Path
import numpy as np
from shapely.geometry import shape, box, Point
from shapely.ops import unary_union
from shapely.prepared import prep
HERE = Path(__file__).parent; PLAN = json.loads((HERE.parents[1] / "assets/rug/replan-v4.json").read_text()); C = 10
V = {}
for l in (HERE / "vox.txt").read_text().splitlines():
    if l.count("|") < 3: continue
    n, b, s, r = l.strip().split("|"); nx, nz = map(int, s.split(",")); r = r.split("/")
    a = np.array([[c == "1" for h in q for c in f"{int(h, 16):04b}"][:nx * nz] for q in r]).reshape(len(r), nx, nz); up = np.maximum.accumulate
    V[n] = ([float(v) for v in b.split(",")], a | (up(a, 1) & up(a[:, ::-1], 1)[:, ::-1] & up(a, 2) & up(a[:, :, ::-1], 2)[:, :, ::-1]))
HANG = {"Jupiter": (160, 160, 150, "ball"), "Earth": (130, 124, 130, "ball"), "saturn": (90, 71, 90, "ball"), "cardboard-tube": (60, 66, 196, "box")}
ROAD = unary_union([shape(r["line"]).buffer(r["half_width"] + 4) for r in PLAN["roads"]]); LOTS = unary_union([shape(l) for l in PLAN["lots"]])
MAPS = {
 "townSquare": dict(rug=(-400, -300, 400, 300), keep="bell-tower gateway-towers book-apartments notebook-tower pencil-pillar-tower tissue-box-tower juice-carton-tower".split(), move=[],
                    fans=[(227, -126), (-212, 221)], train=-278, desks=(1, 1), hang="Jupiter Earth saturn cardboard-tube cardboard-tube cardboard-tube".split()),
 "riverRun": dict(wet=True, end=160, rug=(-600, 100, 600, 600), keep="gateway-towers monorail-station-south sticky-note-tower log-cabin-tower pencil-case-bridge".split(), move="brick-water-tower jenga-tower book-stack-spire stacking-cup-tower pencil-pillar-tower tape-roll-tower".split(),
                  fans=[(192, 250), (-212, 226)], train=450, desks=(2, 2), hang="Jupiter Jupiter Earth saturn saturn cardboard-tube cardboard-tube cardboard-tube cardboard-tube".split()),
 "theGates": dict(end=160, rug=(100, -600, 1000, -100), keep="block-arch ruler-stilt-tower porthole-book-tower clock-tower sharpener-tower".split(), move="monorail-station-north brick-water-tower juice-carton-tower tissue-box-tower book-stack-spire tape-roll-tower".split(),
                  fans=[(612, -435)], train=-320, desks=(2, 2), hang="Jupiter Jupiter Earth saturn saturn cardboard-tube cardboard-tube cardboard-tube cardboard-tube".split()),
 "fanCircle": dict(rug=(-1000, -400, -100, 400), keep="stapler-offices tape-roll-tower cereal-box-tower ring-binder-tower pencil-case-bridge book-apartments juice-carton-tower".split(), move=[], put=[("pencil-pillar-tower", -869, -75, 0), ("tissue-box-tower", -870, 98, 0)],
                  fans=[(-600, 0)], train=-335, desks=(1, 1), hang="Jupiter Earth saturn cardboard-tube cardboard-tube cardboard-tube".split()),
}
STEP = np.linspace(0, 1, 140, dtype=np.float32)[None, :]
def clear(g, P, Q, x0, z0):
    P, D = P.astype(np.float32), (Q - P).astype(np.float32); X, Y, Z = g.shape
    a = ((P[:, :1] + D[:, :1] * STEP - x0) / C).astype(np.int32); b = ((P[:, 1:2] + D[:, 1:2] * STEP) / C).astype(np.int32); c = ((P[:, 2:] + D[:, 2:] * STEP - z0) / C).astype(np.int32)
    inside = (a >= 0) & (a < X) & (b < Y) & (c >= 0) & (c < Z)
    return int((~((g[a.clip(0, X - 1), b.clip(0, Y - 1), c.clip(0, Z - 1)].astype(bool) & inside).any(1))).sum())
def way(edge, side, z): # as sight.lua: at each half second up to 5, where the pilot can be
    o = []
    for i in range(11):
        s = i / 2; far = 40 * min(s, 1) + 95 * max(0, s - 1); d = max(0, s - 1) * 45; r = max(0, s - 1) * 35
        o.append(np.array([(edge + side * 244 - side * far, 116 + y * r, z + x * d) for x in (-1, 0, 1) for y in (0, 1, 2)]))
    return o
class Town:
    def __init__(t, m):
        t.m = m; t.x0, t.z0, t.x1, t.z1 = m["rug"]; t.gx, t.gz = t.x0 - 100, t.z0 - 100
        t.base = np.zeros(((t.x1 - t.x0 + 200) // C, 52, (t.z1 - t.z0 + 200) // C), np.uint8); t.solid = []
        for n in m["keep"]: b = V[n][0]; t.stamp(t.base, n, (b[0] + b[2]) / 2, (b[1] + b[3]) / 2, 0); t.solid.append(box(*b))
        for n, x, z, q in m.get("put", ()): t.stamp(t.base, n, x, z, q); t.solid.append(box(*t.foot(n, x, z, q)))
        t.bad = unary_union([ROAD] + ([] if m.get("wet") else [shape(PLAN["river"])]) + [s.buffer(28, join_style=2) for s in t.solid] + [box(-2000, m["train"] - 24, 2000, m["train"] + 24)]); t.badp = prep(t.bad); t.sol = prep(unary_union([s.buffer(14, join_style=2) for s in t.solid]))
        R = random.Random(5); t.pairs = []
        for lo, hi in ((60, 200), (200, 320), (320, 480)):
            f = lambda: (R.uniform(t.x0 - 300, t.x1 + 300), R.uniform(lo, hi), R.uniform(t.z0 - 30, t.z1 + 30)); t.pairs.append((np.array([f() for _ in range(300)]), np.array([f() for _ in range(300)])))
    def foot(t, n, x, z, q):
        b = V[n][0]; w, d = (b[2] - b[0]) / 2, (b[3] - b[1]) / 2; w, d = (d, w) if q % 2 else (w, d); return x - w, z - d, x + w, z + d
    def stamp(t, g, n, x, z, q):
        a = V[n][1]; a = np.rot90(a, q, (1, 2)) if q else a; x0, z0, x1, z1 = t.foot(n, x, z, q); _, nx, nz = a.shape
        gi = np.arange(max(0, math.ceil((x0 - t.gx) / C - .5)), min(g.shape[0], math.ceil((x1 - t.gx) / C - .5))); gk = np.arange(max(0, math.ceil((z0 - t.gz) / C - .5)), min(g.shape[2], math.ceil((z1 - t.gz) / C - .5)))
        if not len(gi) or not len(gk): return
        i = (((gi + .5) * C + t.gx - x0) / (x1 - x0) * nx).astype(int).clip(0, nx - 1); k = (((gk + .5) * C + t.gz - z0) / (z1 - z0) * nz).astype(int).clip(0, nz - 1); h = min(52, len(a))
        g[gi[0]:gi[-1] + 1, :h, gk[0]:gk[-1] + 1] |= a[:h][:, i][:, :, k].transpose(1, 0, 2).astype(np.uint8)
    def score(t, s, full=False):
        g = t.base.copy(); bad = 0; F = []
        for n, x, z, q in s["b"]:
            f = t.foot(n, x, z, q); B = box(*f); F.append(B)
            if f[0] < t.x0 + 6 or f[1] < t.z0 + 2 or f[2] > t.x1 - 6 or f[3] > t.z1 - 2: bad += 1
            if "station" in n: bad += .5 * t.sol.intersects(B); continue
            if t.badp.intersects(B): bad += .3 + t.bad.intersection(B).area / B.area
            bad += .12 * LOTS.intersection(B).area / B.area
        fans = s["f"]; G = [Point(f).buffer(84) for f in fans]
        for f, p in zip(fans, G):
            if f[0] - 84 < t.x0 or f[0] + 84 > t.x1 or f[1] - 84 < t.z0 or f[1] + 84 > t.z1: bad += .6
            bad += sum(p.intersection(b).area / 9000 + .2 for b in F + t.solid if p.intersects(b)) + (p.intersection(ROAD).area / 6000 + .1 if p.intersects(ROAD) else 0) + (.6 if abs(f[1] - t.m["train"]) < 98 else 0)
            bad += sum(math.dist(f, o) < 260 for o in fans if o is not f) * .5
        for i in range(len(F)):
            for j in range(i):
                if F[i].distance(F[j]) < 28: bad += 1
        low = V
        for side, zs in ((-1, s["l"]), (1, s["r"])):
            e = t.x0 if side < 0 else t.x1
            for z in zs: # room to take off
                lane = box(min(e, e - side * 150), z - 32, max(e, e - side * 150), z + 32)
                bad += sum(lane.intersection(B).area / 3000 + .2 for B in F + t.solid if lane.intersects(B))
        for b in s["b"]: t.stamp(g, *b)
        H = []
        for n, x, y, z, q in s["h"]:
            w, h, d, kind = HANG[n]; w, d = (d, w) if q else (w, d); a = [slice(int((x - w / 2 - t.gx) // C), int((x + w / 2 - t.gx) // C) + 1), slice(int((y - h / 2) // C), int((y + h / 2) // C) + 1), slice(int((z - d / 2 - t.gz) // C), int((z + d / 2 - t.gz) // C) + 1)]
            if x - w / 2 < t.x0 - 60 or x + w / 2 > t.x1 + 60 or z - d / 2 < t.z0 - 60 or z + d / 2 > t.z1 + 60: bad += 1; continue
            for side, zs in ((-1, s["l"]), (1, s["r"])): # not where planes climb out
                e = t.x0 if side < 0 else t.x1; out = (x - e) * -side
                if out - w / 2 < 130 and y - h / 2 < 330: bad += .4 * sum(abs(z - q) < d / 2 + 70 for q in zs)
            c = g[a[0], a[1], a[2]]; bad += .5 * bool(c.any())
            if kind == "ball":
                I = np.indices(c.shape); X = (I[0] + a[0].start + .5) * C + t.gx - x; Y = (I[1] + a[1].start + .5) * C - y; Z = (I[2] + a[2].start + .5) * C + t.gz - z; c |= ((X / (w / 2)) ** 2 + (Y / (h / 2)) ** 2 + (Z / (d / 2)) ** 2 <= 1).astype(np.uint8)
            else: I = np.indices(c.shape); c |= ((abs((I[0] + a[0].start + .5) * C + t.gx - x) < w / 2) & (abs((I[1] + a[1].start + .5) * C - y) < h / 2) & (abs((I[2] + a[2].start + .5) * C + t.gz - z) < d / 2)).astype(np.uint8)
            bad += sum(math.dist((x, z), f) < 85 + max(w, d) / 2 for f in fans) + sum(math.dist((x, z), (a, b)) < 170 for a, b in H) * .5; H.append((x, z))
        S = np.zeros((11,)); worst = np.zeros((11,)); k = 0
        for a in s["l"]:
            for b in s["r"]:
                A, B = way(t.x0, -1, a), way(t.x1, 1, b); k += 1
                for i in range(2, 11):
                    v = clear(g, np.repeat(A[i], 9, 0), np.tile(B[i], (9, 1)), t.gx, t.gz) / 81; S[i] += v; worst[i] = max(worst[i], v)
        S /= k; O = [clear(g, *p, t.gx, t.gz) / len(p[0]) for p in t.pairs]
        v = 12 * bad + 14 * worst[2:7].max() + 2.5 * worst[7] + 1.2 * worst[8] + .7 * worst[9:].mean() + 8 * S[2:7].mean() + .8 * O[0] + 1.2 * O[1] + 1.6 * O[2]
        return (v, bad, worst, S, O) if full else v
def run(name, secs, seed, start=None):
    m = MAPS[name]; t = Town(m); R = random.Random(seed); e = m.get("end", 110) - 175; lo, hi = t.z0 - e, t.z1 + e
    def rb(n):
        if "station" in n: return n, R.uniform(t.x0 + 60, t.x1 - 60), m["train"], 0
        for _ in range(4000):
            q = R.randrange(4); x, z = R.uniform(t.x0, t.x1), R.uniform(t.z0, t.z1); B = box(*t.foot(n, x, z, q))
            if not t.badp.intersects(B): return (n, x, z, q)
        return (n, x, z, q)
    rz = lambda k: [R.uniform(lo, hi)] if k == 1 else (lambda a: [a, R.uniform(a + 350, hi)])(R.uniform(lo, hi - 350))
    rh = lambda n: (n, R.uniform(t.x0, t.x1), R.uniform(218, 430), R.uniform(t.z0, t.z1), R.randrange(2))
    new = lambda: dict(b=[rb(n) for n in m["move"]], h=[rh(n) for n in m["hang"]], l=rz(m["desks"][0]), r=rz(m["desks"][1]), f=list(m["fans"])) if name != "fanCircle" else dict(b=[], h=[rh(n) for n in m["hang"]], l=[-145], r=[-145], f=list(m["fans"]))
    best = None; end = time.time() + secs; runs = 1 if start else 3
    for k in range(runs):
        s = start or min((new() for _ in range(40)), key=t.score); v = t.score(s); T0 = time.time(); T1 = T0 + (end - T0) / (runs - k)
        while time.time() < T1:
            T = (.4 if start else 1.2) * (1 - (time.time() - T0) / (T1 - T0)) ** 2 + .01; c = {a: list(b) for a, b in s.items()}; w = R.random() if c["b"] else R.uniform(.45, 1); big = R.random() < .3
            if w < .45 and c["b"]:
                i = R.randrange(len(c["b"])); n, x, z, q = c["b"][i]; c["b"][i] = rb(n) if big else (n, x + R.gauss(0, 18), z + (0 if "station" in n else R.gauss(0, 18)), q)
            elif w < .82:
                i = R.randrange(len(c["h"])); n, x, y, z, q = c["h"][i]; c["h"][i] = rh(n) if big else (n, x + R.gauss(0, 30), min(430, max(218, y + R.gauss(0, 15))), z + R.gauss(0, 30), q)
            elif w < .9 and c["f"] and name != "fanCircle" and name != "townSquare":
                i = R.randrange(len(c["f"])); x, z = c["f"][i]; c["f"][i] = (R.uniform(t.x0 + 85, t.x1 - 85), R.uniform(t.z0 + 85, t.z1 - 85)) if big else (x + R.gauss(0, 20), z + R.gauss(0, 20))
            elif name != "fanCircle":
                a = R.choice("lr"); c[a] = rz(len(c[a])) if big else [min(hi, max(lo, z + R.gauss(0, 15))) for z in c[a]]
                if len(c[a]) == 2 and c[a][1] - c[a][0] < 350: continue
            u = t.score(c)
            if u < v or R.random() < math.exp((v - u) / T / .15): s, v = c, u
            if best is None or v < best[0]: best = (v, s)
    v, bad, worst, S, O = t.score(best[1], True); s = best[1]
    print(json.dumps(dict(map=name, seed=seed, v=round(v, 2), bad=round(bad, 2), worst=[f"{i/2}s {x:.0%}" for i, x in enumerate(worst) if i > 1], open=[f"{o:.0%}" for o in O], l=[round(z) for z in s["l"]], r=[round(z) for z in s["r"]],
          f=[(round(x), round(z)) for x, z in s["f"]], b=[(n, round(x), round(z), q) for n, x, z, q in s["b"]], h=[(n, round(x), round(y), round(z), q) for n, x, y, z, q in s["h"]])))
if __name__ == "__main__":
    a = json.loads(Path(sys.argv[4]).read_text()) if len(sys.argv) > 4 else None # (go on from an earlier answer)
    if a: k = MAPS[a["map"]]["move"]; a = dict(b=[(n, *next((q[1:] for q in a["b"] if q[0] == n), (k and MAPS[sys.argv[1]]["rug"][0] + 100, MAPS[sys.argv[1]]["rug"][3] - 80, 0))) for n in k], h=[tuple(q) for q in a["h"]], l=a["l"], r=a["r"], f=[tuple(q) for q in a.get("f", MAPS[sys.argv[1]]["fans"])])
    run(sys.argv[1], float(sys.argv[2]), int(sys.argv[3]) if len(sys.argv) > 3 else 1, a)
