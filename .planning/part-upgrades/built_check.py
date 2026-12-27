"""The upgrades as built (config/catalog.json), in the fight simulator: py -3.11 .planning/part-upgrades/built_check.py"""
import sys, random, math, json
from pathlib import Path
from collections import defaultdict
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))
import numpy as np, balance_sim as b
rnd, M = random.Random(7), 900
def plane(level):
    p = {"body": rnd.choice(b.BODIES), **{s: rnd.choice(b.SLOTS[s]) for s in b.SLOTS}}
    p["weapon_mounts"] = rnd.choice(b.gunsets(p["body"], level)); p["utility"] = rnd.choice(b.options(level)[2]); return p
def up(p, n):  # n upgrades on every part, each a free choice
    out = {}
    for s in ("body", "nose", "wings", "tail"):
        a = n if len(b.PART[p[s]]["upgrades"]) == 1 else rnd.randint(0, n)
        out[p[s]] = (a, n - a)
    return dict(p, up=out)
def duel(x, y, level):
    rooms = []
    for _ in range(M):
        row = []
        for _ in range(6): p = plane(level); row += [up(p, x), up(p, y)]
        rooms.append(row)
    v = b.fly(rooms, [["person"] * 12] * M, rnd.randrange(10**6))[2]; w, l = v[:, 0::2, 1::2].sum(), v[:, 1::2, 0::2].sum()
    return f"{100*w/(w+l):.1f} of 100 (+-{50/math.sqrt(w+l):.1f}, {w+l:.0f} fights)"
def field(level, n):
    rooms = [[up(plane(level), n) for _ in range(12)] for _ in range(M)]
    v = b.fly(rooms, [["person"] * 12] * M, rnd.randrange(10**6))[2]
    a, l, flat = v.sum(2).ravel(), v.sum(1).ravel(), [p for r in rooms for p in r]
    for s in ("body", "nose", "wings", "tail"):
        t = defaultdict(lambda: [0, 0])
        for p, x, y in zip(flat, a, l): t[p[s]][0] += x; t[p[s]][1] += y
        print("  ", s, {b.PART[k]["name"]: round(100 * x / (x + y)) for k, (x, y) in sorted(t.items())}, flush=True)
if __name__ == "__main__":
    start = {"body": "body_standard", "nose": "nose_0", "wings": "wings_0", "tail": "tail_0", "weapon_mounts": ["pellet", "pellet", False, False], "utility": None}
    for n in (0, 3): print("starter", ["Crumpled", 0, 0, "Mint"][n], [round(float(x), 1) for x in b.stats(up(start, n))])
    print("Mint v Crumpled, level 12", duel(3, 0, 12), flush=True)
    print("Mint v Crumpled, level 1", duel(3, 0, 1), flush=True)
    print("Mint v half, level 12", duel(3, 1, 12), flush=True)
    print("level 1, all Crumpled"); field(1, 0)
    print("level 12, all Mint"); field(12, 3)
