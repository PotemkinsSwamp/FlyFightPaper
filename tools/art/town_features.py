"""Town rebuild: one wall scan from tools/art/town_measure.luau -> wall depth, outline bands, windows and ledges.
u is measured along the face (left to right seen from outside), y up; both in studs from the building's origin."""
import sys
from collections import Counter

raw = open(sys.argv[1], encoding="utf-8").read().splitlines()
i = next(i for i, l in enumerate(raw) if l.startswith("face"))
_, name, umin, umax, ylo, yhi = raw[i].split()
umin, yhi = float(umin), float(yhi)
rows = [[-1 if ch == "~" else (ord(ch) - 33) / 2 for ch in l] for l in raw[i + 1:] if l.strip()]
Y = lambda r: yhi - 0.5 - r
U = lambda c: umin + 0.5 + c
TOL = float(sys.argv[2]) if len(sys.argv) > 2 else 0.6
# silhouette: first/last hit per row, merged into bands
print(f"== {name}")
bands, prev = [], None
for r, row in enumerate(rows):
    hits = [c for c, v in enumerate(row) if v >= 0]
    key = (U(hits[0]) - .5, U(hits[-1]) + .5, round(min(row[c] for c in hits) * 2) / 2) if hits else None
    if bands and key == prev: bands[-1][1] = Y(r)
    else: bands.append([Y(r), Y(r), key])
    prev = key
print("silhouette (y top..bottom: u from..to, nearest depth):")
for top, bot, k in bands:
    if top - bot >= 1 or k is None: print(f"  {top+.5:6.1f}..{bot-.5:6.1f}: {k}")
# wall depth = most common depth over the face
wall = Counter(v for row in rows for v in row if v >= 0).most_common(1)[0][0]
print("wall depth", wall)
# features: cells off the wall by more than TOL, grouped (4-connected) with similar sign
seen, feats = set(), []
for r in range(len(rows)):
    for c in range(len(rows[r])):
        v = rows[r][c]
        if v < 0 or abs(v - wall) <= TOL or (r, c) in seen: continue
        sign = v < wall
        stack, cells = [(r, c)], []
        seen.add((r, c))
        while stack:
            a, b = stack.pop(); cells.append((a, b))
            for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                x, y = a + da, b + db
                if 0 <= x < len(rows) and 0 <= y < len(rows[x]) and (x, y) not in seen:
                    w = rows[x][y]
                    if w >= 0 and abs(w - wall) > TOL and (w < wall) == sign:
                        seen.add((x, y)); stack.append((x, y))
        if len(cells) < 4: continue
        rs, cs = [a for a, _ in cells], [b for _, b in cells]
        ds = sorted(rows[a][b] for a, b in cells)
        feats.append((Y(max(rs)) - .5, Y(min(rs)) + .5, U(min(cs)) - .5, U(max(cs)) + .5, "out" if sign else "in", wall - ds[len(ds) // 2], len(cells)))
feats.sort(key=lambda f: (-f[1], f[2]))
print("features (y bottom..top, u left..right, out/in, median offset from wall, cells):")
for f in feats:
    print(f"  y {f[0]:6.1f}..{f[1]:6.1f}  u {f[2]:6.1f}..{f[3]:6.1f}  {f[4]:3} {f[5]:5.1f}  {f[6]}")
