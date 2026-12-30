"""How much of the other side's way out can a pilot see while flying out of their own hangar? (Alan 2026-12-30: "I shouldn't be able to leave my
hangar and see the other hangar.") Buildings as plain boxes; the real check is made with rays on the built map.
  python .planning/mini-town/sight.py"""
import itertools, json, random
from pathlib import Path
from shapely.geometry import shape
ROOT = Path(__file__).parents[2]; PLAN = json.loads((ROOT / "assets/rug/replan-v4.json").read_text())
BOX = {b["name"]: (*shape(b["footprint"]).bounds, b["height"]) for b in PLAN["buildings"]}; BOX["bell-tower"] = (-82, -82, 82, 82, 430)
OUT = 175 + 69 # the parked plane from the rug edge: a desk stands 175 out, its hangar 69 behind
def way(side, edge, z): # where a pilot can be in the 4 seconds after launch: forward, drifting sideways, climbing
    for s in (0, .5, 1, 1.5, 2, 2.5, 3, 3.5, 4):
        far = 40 * min(s, 1) + 95 * max(0, s - 1); drift = max(0, s - 1) * 45; rise = max(0, s - 1) * 35
        for a, b in itertools.product((-1, 0, 1), (0, 1)): yield s, (edge + side * OUT - side * far, 115 + b * rise, z + a * drift)
def blocked(p, q, boxes):
    for x0, z0, x1, z1, h in boxes:
        t0, t1 = 0, 1
        for a, b, lo, hi in ((p[0], q[0], x0, x1), (p[1], q[1], 0, h), (p[2], q[2], z0, z1)):
            if abs(b - a) < 1e-9:
                if not lo <= a <= hi: t0 = 2
            else:
                u, v = sorted(((lo - a) / (b - a), (hi - a) / (b - a))); t0, t1 = max(t0, u), min(t1, v)
        if t0 < t1: return True
    return False
def seen(rug, left, right, boxes, upto=4): # share of pairs (same moment for both) that see each other
    A = {}; B = {}
    for s, p in way(-1, rug[0] - left[1], left[0]): A.setdefault(s, []).append(p)
    for s, p in way(1, rug[2] + right[1], right[0]): B.setdefault(s, []).append(p)
    n = c = 0
    for s in A:
        if s > upto: continue
        for p, q in itertools.product(A[s], B[s]): n += 1; c += not blocked(p, q, boxes)
    return c / n
if __name__ == "__main__":
    import four
    for m in four.MAPS:
        names = m["keep"].split(); boxes = [BOX[n] for n in names]
        for n, x, z, t in m.get("move", ()):
            b = BOX[n]; w, d = (b[2] - b[0]) / 2, (b[3] - b[1]) / 2; w, d = (d, w) if t % 2 else (w, d); boxes.append((x - w, z - d, x + w, z + d, b[4]))
        L = [(q[1], sum(q[2:])) for q in m["desks"] if q[0] < 0]; R = [(q[1], sum(q[2:])) for q in m["desks"] if q[0] > 0]
        print(m["title"], "today:", ", ".join(f"{a[0]}/{b[0]} {seen(m['rug'], a, b, boxes):.0%}" for a in L for b in R))
        zs = range(m["rug"][1] + 100, m["rug"][3] - 90, 20); best = sorted((seen(m["rug"], (a, L[0][1]), (b, R[0][1]), boxes), a, b) for a in zs for b in zs)
        print("   best desk places:", [(f"{s:.0%}", a, b) for s, a, b in best[:12]])
