"""The condition looks of the plane's parts (docs/plan/PART-UPGRADES-PLAN.md, "The look"): bent copies of today's pieces.

    blender -b --factory-startup --python tools/art/part_conditions.py -- OUT_DIR [skin.png ...]
    blender -b --factory-startup --python tools/art/part_conditions.py -- export body_standard nose_0 wings_0 tail_0

Crumpled, Creased and Mint are the same pieces with the same pictures (the UVs are carried along), bent, with their
shadows painted into the corners' colours, which show through any skin. Crisp is today's piece; all four start from it slimmed
(`slimmed`; SLIM=0 leaves today's triangles). The bend is
worked out in the part's own frame and is nothing at the joints, so any part in any condition still meets its neighbours.
Renders whole planes in each condition (PLANES="body,nose,wings,tail;..."; the starter if not given); nothing is uploaded.
Env: ONLY=Crumpled,Mint (conditions), VIEWS=chase,top, SIZE=1100x620, TURN=30 (degrees each plane is turned), WIDE and GAP (studs between planes), SHIFT (camera, studs right), SEED.
"""
import json, math, os, sys
import bmesh, bpy
import numpy as np
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plane_assembly as pa

LIGHT = np.array((.45, .75, .48)); LIGHT /= np.linalg.norm(LIGHT)
CONDITIONS = ("Crumpled", "Creased", "Crisp", "Mint")
STICKERS, FOLD, TIP, BOXES = {}, {}, {}, {}                 # by part, filled as its pieces are read
SEED = int(os.environ.get("SEED", 7))
STEP = float(os.environ.get("STEP", 2.0))                    # studs between the corners of a Crumpled wing
TINY = {"body": .1, "nose": .05, "wings": .045, "tail": .05}   # studs: folds closer than this become one (more, and stripes tear loose)
FIXED = {"cardboard": (.381, .184, .065), "tube": (.479, .323, .181), "tape": (.672, .578, .352)}   # Aircraft.luau `fixed`, linear
SWEPT = (.76, .65)                                  # the way a swept wing runs (x, z)
JOIN = [float(v) for v in os.environ.get("JOIN", "6,.05").split(",")]   # facets this close in tilt (degrees) and shade become one
KEEN = .22             # studs a Mint body's spine stands up
SLIM = .03                                          # studs a slimmed piece may differ from today's: under a pixel in the chase view


def noise2(u, v, seed): return noise.noise(Vector((u, v, seed)))


# ---- a bend made of flat facets: triangles over the wing's plan (x, z), a height at each corner -------------------
def crumple_sheet(lo, hi, step, height, seed, still):
    """Flat facets like crumpled paper: scattered corners, each up or down. `still`: spots (x, z, radius) kept flat, for a sticker."""
    rng = np.random.default_rng(seed); pts = []
    nu, nv = max(2, round((hi[0] - lo[0]) / step)), max(2, round((hi[1] - lo[1]) / step))
    for x, z, r in still:
        tilt = rng.uniform(-.05, .05, 2)
        pts += [(x + r * math.cos(t), z + r * math.sin(t), r * (math.cos(t) * tilt[0] + math.sin(t) * tilt[1])) for t in np.arange(6) * math.pi / 3 + rng.uniform(0, 1)]
    for i in range(nu + 1):
        for j in range(nv + 1):
            u, v = lo[0] + (hi[0] - lo[0]) * i / nu, lo[1] + (hi[1] - lo[1]) * j / nv
            if 0 < i < nu: u += rng.uniform(-.38, .38) * step
            if 0 < j < nv: v += rng.uniform(-.38, .38) * step
            if any(math.hypot(u - x, v - z) < r * 1.25 for x, z, r in still): continue
            pts.append((u, v, height(u, v, (-1) ** (i + j) * rng.uniform(.45, 1))))
    flat, _, faces, *_ = delaunay_2d_cdt([Vector(p[:2]) for p in pts], [], [], 0, 1e-5)
    return [tuple(np.array(pts[k]) for k in f) for f in faces]


def fan_sheet(apex, angles, drops, far=30):
    """Folds that run out from one corner, up and down in turn, as a paper fan."""
    R = [np.array((apex[0] + math.cos(t) * far, apex[1] + math.sin(t) * far, h * far)) for t, h in zip(angles, drops)]
    A = np.array((apex[0], apex[1], 0.0))
    return [(A, a, b) for a, b in zip(R, R[1:])]


def clip(poly, side):                      # poly: corners (x, y, z, u, v); side(corner) >= 0 is kept
    out, d = [], [side(p) for p in poly]
    for k, p in enumerate(poly):
        q, a, b = poly[(k + 1) % len(poly)], d[k], d[(k + 1) % len(poly)]
        if a >= -1e-6: out.append(p)
        if (a > 1e-6 and b < -1e-6) or (a < -1e-6 and b > 1e-6): out.append(p + (q - p) * (a / (a - b)))
    return out


def by_sheet(tris, sheet, axes=(0, 2), up=1):
    """Cut every triangle along the sheet's folds and lift it: every piece over one spot moves the same, so nothing opens or pokes through."""
    out = []; i, j = axes
    for S in sheet:
        S = np.array(S); n = np.cross(S[1] - S[0], S[2] - S[0])
        if abs(n[2]) < 1e-9: continue
        if n[2] < 0: S = S[::-1]; n = np.cross(S[1] - S[0], S[2] - S[0])
        edges = [(a, b - a) for a, b in zip(S, np.roll(S, -1, 0))]
        lo, hi = S.min(0), S.max(0)
        for t in tris:
            q = np.array(t)
            if q[:, i].max() < lo[0] or q[:, i].min() > hi[0] or q[:, j].max() < lo[1] or q[:, j].min() > hi[1]: continue
            poly = list(q)
            for a, e in edges:
                poly = clip(poly, lambda p: e[0] * (p[j] - a[1]) - e[1] * (p[i] - a[0]))
                if len(poly) < 3: break
            if len(poly) < 3: continue
            flat = np.array(poly); bent = flat.copy()
            h = S[0][2] - (n[0] * (flat[:, i] - S[0][0]) + n[1] * (flat[:, j] - S[0][1])) / n[2]
            bent[:, up] += h
            for k in range(1, len(poly) - 1): out.append((flat[[0, k, k + 1]], bent[[0, k, k + 1]]))
    return out


# ---- a bend for the thick parts: long edges halved until short enough, corners moved -------------------------------
def by_points(tris, move, longest):
    """Each edge is halved by its own length alone, so two triangles sharing an edge always agree and nothing opens."""
    def key(p): return tuple(np.round(p[:3], 4))
    work = [np.array(t) for t in tris]
    for _ in range(6):
        nxt, cut = [], False
        for t in work:
            long = [np.linalg.norm(t[(k + 1) % 3][:3] - t[k][:3]) > longest for k in range(3)]
            mids = [(t[k] + t[(k + 1) % 3]) / 2 for k in range(3)]
            if not any(long): nxt.append(t); continue
            cut = True; ring = []
            for k in range(3):
                ring.append(t[k])
                if long[k]: ring.append(mids[k])
            if len(ring) == 6: nxt += [np.array((ring[0], ring[1], ring[5])), np.array((ring[1], ring[2], ring[3])), np.array((ring[3], ring[4], ring[5])), np.array((ring[1], ring[3], ring[5]))]
            else:
                s = next(k for k in range(len(ring)) if any(ring[k] is m for m in mids))
                ring = ring[s:] + ring[:s]; nxt += [np.array((ring[0], ring[k], ring[k + 1])) for k in range(1, len(ring) - 1)]
        work = nxt
        if not cut: break
    out = []
    for t in work:
        b = t.copy(); b[:, :3] = [p[:3] + move(p[:3]) for p in t]
        out.append((t, b))
    return out


def cut_at(tris, planes):
    """Cut along flat planes (normal, distance), so a fold is one straight line."""
    for n, v in planes:
        n = np.array(n, float); out = []
        for t in tris:
            for s in (1, -1):
                poly = clip(list(np.array(t)), lambda p: s * (p[:3] @ n - v))
                out += [np.array((poly[0], poly[k], poly[k + 1])) for k in range(1, len(poly) - 1)]
        tris = [t for t in out if np.linalg.norm(np.cross(t[1][:3] - t[0][:3], t[2][:3] - t[0][:3])) > 1e-5]
    return tris


def smooth(x): x = min(1, max(0, x)); return x * x * (3 - 2 * x)


# ---- the looks -------------------------------------------------------------------------------------------------------
def bend(part, slot, tris, box, condition):
    """tris: (3, 5) corners in the part's frame; box: the whole part's (low, high). Returns [(flat, bent)], shade, base, floor."""
    lo, hi = box; still = [(x, z, 1.35) for x, z in STICKERS.get(part, ())]
    if slot == "wings":
        root = .65
        if condition == "Crumpled":
            def height(u, v, jag): return jag * .3 * smooth((abs(u) - root) / 1.5)
            return by_sheet(tris, crumple_sheet((lo[0] - .1, lo[2] - .1), (hi[0] + .1, hi[2] + .1), STEP * (1.35 if part in ("wings_4", "wings_5") else 1), height, SEED, still)), 1.15, .97, .6
        if condition == "Creased":
            sheet = [((-root, lo[2] - 1, 0), (root, lo[2] - 1, 0), (root, hi[2] + 1, 0)), ((-root, lo[2] - 1, 0), (root, hi[2] + 1, 0), (-root, hi[2] + 1, 0))]
            x, z = next(p for p in STICKERS[part] if p[0] > 0)
            for s in (1, -1):                              # the wide middle fold carries the sticker
                if part == "wings_1":                      # swept: too narrow for a fan, so three folds across it
                    d, side_ = SWEPT; rows = [(x * d + z * side_ + u, h) for u, h in ((-30, 0), (1.15, 0), (2.5, .2), (3.7, -.16), (6.6, .06), (30, .06))]
                    line = [np.array((u * d - t * side_, u * side_ + t * d, h)) for u, h in rows for t in (-40, 40)]
                    for k in range(0, 10, 2):
                        strip = [p * (s, 1, 1) for p in clip([line[k], line[k + 1], line[k + 3], line[k + 2]], lambda p: p[0] - root)]
                        sheet += [(strip[0], strip[j], strip[j + 1]) for j in range(1, len(strip) - 1)]
                    continue
                rear = part == "wings_3"                   # delta: the fan opens from the back corner, or it would lie along the edge
                at = hi[2] + .05 if rear else lo[2] - .05
                mid = round(math.degrees(math.atan2(z - at, x - root)))
                off = round(math.degrees(math.asin(1.305 / math.hypot(z - at, x - root))))     # just past the sticker
                turns = (90, mid + 30, mid + 24, mid + 18, mid - 19, mid - 26, -91) if rear else (-90, mid - off - 11, mid - off - 5, mid - off, mid + 17, mid + 23, 91)
                ang = [math.radians(d if s > 0 else 180 - d) for d in turns]
                sheet += fan_sheet((s * root, at), ang, (0, 0, .032, -.024, .02, -.024, 0))
            return by_sheet(tris, sheet), 1.6, .97, .62
        fold = FOLD[part]                                  # Mint: the wingtips folded up, one clean fold
        def move(p):
            w = abs(p[0]) - fold
            return np.array((-math.copysign(w * .42, p[0]), w * .81, 0)) if w > 0 else np.zeros(3)
        return by_points(cut_at(tris, [((1, 0, 0), fold), ((1, 0, 0), -fold)]), move, 99), .7, 1, .72
    long = hi[2] - lo[2]
    if slot == "tail": ends = lambda p: smooth((p[1] - lo[1] - .5) / 1.2)
    elif slot == "nose": ends = lambda p: smooth((hi[2] - p[2]) / .9) * smooth((p[2] - TIP[part]) / .8)   # the tip's cap and the paper in it stay straight
    else: ends = lambda p: smooth((hi[2] - p[2]) / 1.2) * smooth((p[2] - lo[2]) / 1.2)
    side = lambda p, w: math.copysign(w * min(1, abs(p[0]) / .7), p[0])      # nothing at the middle, where the halves meet
    if condition == "Crumpled":
        rng = np.random.default_rng(SEED + 1); n = {"body": 2, "nose": 1, "tail": 1}[slot]
        planes = [((rng.uniform(-.45, .45), rng.uniform(-.45, .45), 1), lo[2] + long * (k + .6) / (n + .2)) for k in range(n)]
        def move(p):
            k = ends(p) * (1.2 if slot == "tail" else 1)
            return np.array((side(p, noise2(p[2] * .9, p[1] * .6, 3.3 + 5 * (p[0] > 0)) * .42), noise2(p[2] * .9, p[0] * .5, 9.1) * .42, 0)) * k
        return by_points(cut_at(tris, planes), move, 99), 1.15, .97, .6
    if condition == "Creased":
        n = 2 if slot == "body" else 1
        at = [lo[2] + long * (k + 1) / (n + 1) for k in range(n)]
        def move(p):
            w = np.interp(p[2], [lo[2]] + at + [hi[2]], [0] + [(-1) ** k * .13 for k in range(n)] + [0]) * (ends(p) if slot == "tail" else 1)
            return np.array((side(p, w), w * .8, 0))
        return by_points(cut_at(tris, [((0, 0, 1), v) for v in at]), move, 99), 1.5, .97, .62
    # Mint: the sharpest it can be, by moving the corners it has (Alan 2026-12-26: no dark lines): a finer nose, a fin swept back, a crisp spine
    if slot == "nose": return by_points(tris, lambda p: np.array((0, 0, -(hi[2] - p[2]) * .18)), 99), .6, 1, .8
    if slot == "tail": return by_points(tris, lambda p: np.array((0, 0, max(0, p[1] - lo[1] - 1.1) * .6)), 99), .6, 1, .8
    if part == "body_heavy_mk2": return [(t, t) for t in tris], 0, 1, 1        # a tube has no fold to sharpen
    at = [lo[2] + 1.2, hi[2] - 1.2]
    def move(p): return np.array((0, KEEN * max(0, 1 - abs(p[0]) / hi[0]) * np.interp(p[2], [lo[2], *at, hi[2]], [0, 1, 1, 0]) * (p[1] > (lo[1] + hi[1]) / 2), 0))
    return by_points(cut_at(tris, [((0, 0, 1), v) for v in at]), move, 99), 1.2, 1, .8


def sticker_move(part, spot, condition):
    """A sticker is never bent: it lies on the facet under it. Returns (lift, slope along x, slope along z) at its middle."""
    e = .3; got = []
    for dx, dz in ((0, 0), (e, 0), (0, e)):
        x, z = spot[0] + dx, spot[1] + dz; d = .02
        t = [np.array(((x - d, 0, z - d, 0, 0), (x + d, 0, z - d, 0, 0), (x, 0, z + d, 0, 0)))]
        pairs, *_ = bend(part, "wings", t, BOXES[part], condition); got.append(np.mean([b[:, 1].mean() for _, b in pairs]))
    return got[0], (got[1] - got[0]) / e, (got[2] - got[0]) / e


def on_top(name): return "nose" not in name and any(k in name for k in ("accent", "tape", "mk2-cardboard", "mk2-paper-")) and not name.startswith("body_s") or "accent" in name and "nose" not in name or name == "nose_5-tape"


def follow(tris, under, step, lift, rise):
    """Tape and panels stuck on a part: each corner moves as the spot of paper under it, so none lifts off or pokes through."""
    flat = [f[:, :3] for f, _ in under]; move = [b[:, :3] - f[:, :3] for f, b in under]
    def tree_of(P): return BVHTree.FromPolygons([Vector(c) for t in P for c in t], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(P))], epsilon=0)
    tree, own = tree_of(flat), tree_of([t[:, :3] for t in tris])
    def shift(p):
        at, _, i, _ = tree.find_nearest(Vector(p)); a, b, c = flat[i]
        w, *_ = np.linalg.lstsq(np.vstack((np.array((a, b, c)).T, (1, 1, 1))), np.array((*at, 1)), rcond=None)
        m = np.clip(w, 0, 1) @ move[i] + np.array(own.find_nearest(Vector(p))[1]) * lift     # (outwards by its own face: a thin fin has paper on both sides)
        return m if rise else np.minimum(m, (9, 0, 9))
    return by_points(tris, shift, step)


def paint(pairs, shade, base, floor):
    """One brightness per facet: how much its bend turns it from the light."""
    out = []
    for flat, bent in pairs:
        u, w = np.cross(flat[1][:3] - flat[0][:3], flat[2][:3] - flat[0][:3]), np.cross(bent[1][:3] - bent[0][:3], bent[2][:3] - bent[0][:3])
        a, b = np.linalg.norm(u), np.linalg.norm(w)
        if a < 1e-6 or b < 1e-6: continue
        out.append((bent, float(np.clip(base + (w / b - u / a) @ LIGHT * shade, floor, 1))))
    return out


def seen(pieces, sights=400_000):
    """Drop the facets no eye can reach: `pieces` is one part's {name: [(corners, shade)]}. Straight lines of sight from all round the part;
    what none of them meets first is hidden. (Four points a facet let the sky show through on all six planes, 2026-12-26.) Judged on the part
    alone, so a face that a neighbour hides stays (another nose or tail may leave it open)."""
    flat = [t for painted in pieces.values() for t, _ in painted]
    tree = BVHTree.FromPolygons([Vector(c[:3]) for t in flat for c in t], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(flat))], epsilon=0)
    C = np.array([t[:, :3] for t in flat]).reshape(-1, 3); mid = (C.min(0) + C.max(0)) / 2; half = (C.max(0) - C.min(0)) / 2; far = float(np.linalg.norm(half)) * 3
    rng = np.random.default_rng(1); D = rng.normal(size=(sights, 3)); D /= np.linalg.norm(D, axis=1)[:, None]
    P = mid + rng.uniform(-1, 1, (sights, 3)) * half - D * far; met = np.zeros(len(flat), int)
    for p, d in zip(P.tolist(), D.tolist()):
        k = tree.ray_cast(Vector(p), Vector(d))[2]
        if k is not None: met[k] += 1
    keep = iter(met > 1); return {name: [f for f in painted if next(keep)] for name, painted in pieces.items()}


def holes(tris, sights=40_000):
    """How much sky shows through a part, in ten-thousandths of what is seen of it: the game draws paper from the front only."""
    T = np.array([t[:, :3] for t in tris]); C = T.reshape(-1, 3); mid = (C.min(0) + C.max(0)) / 2; half = (C.max(0) - C.min(0)) / 2; far = np.linalg.norm(half) * 3
    tree = BVHTree.FromPolygons([Vector(c) for c in C], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(T))], epsilon=0); N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    rng = np.random.default_rng(3); D = rng.normal(size=(sights, 3)); D /= np.linalg.norm(D, axis=1)[:, None]; P = mid + rng.uniform(-1, 1, (sights, 3)) * half - D * far
    seen_, through = 0, 0
    for p, d in zip(P, D):
        at, v, met = Vector(p), Vector(d), False
        for _ in range(12):
            spot, _, k, _ = tree.ray_cast(at, v)
            if k is None: through += met; break
            met = True
            if N[k] @ d < 0: break
            at = spot + v * 1e-3
        seen_ += met
    return 1e4 * through / max(seen_, 1)


def joining(slot, ready, cond):
    """How far this part's folds may be joined without tearing paper open: (share of tiny_of, angle). Too much turned whole facets over (2026-12-26)."""
    painted = {n: v for n, v in ready.items() if "sticker" not in n}; most = holes([t for v in painted.values() for t, _ in v]) + 5; tried = []
    for share, flat in ((1, None), (.5, None), (.2, None), (0, None), (0, JOIN[0] / 2), (0, JOIN[0] / 5), (0, .1)):
        tris = []
        for n, v in painted.items():
            ob = build_mesh("try", v, lambda p: p[:3], share * tiny_of(slot, n, cond), flat); m = ob.data
            tris += [np.array([m.vertices[i].co for i in f.vertices]) for f in m.polygons]; bpy.data.objects.remove(ob)
        tried.append((holes(tris), share, flat))
        if tried[-1][0] <= most: return tried[-1]
    return min(tried, key=lambda x: x[0])


# ---- reading today's pieces, building the bent ones ----------------------------------------------------------------------
def read_piece(path, pos, size):
    """Triangles (3 corners of x, y, z, u, v) in the part's own frame: the FBX fitted to its box, as the game shows it."""
    before = set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=str(path))
    new = [o for o in bpy.data.objects if o not in before]; ob = next(o for o in new if o.type == "MESH")
    mesh = ob.data; mesh.transform(ob.matrix_world); mesh.calc_loop_triangles()
    V = np.array([(v.co.x, v.co.z, -v.co.y) for v in mesh.vertices]); lo, hi = V.min(0), V.max(0)
    V = np.array(pos) + (V - (lo + hi) / 2) * np.array(size) / np.maximum(hi - lo, 1e-9)
    uv = mesh.uv_layers.active.data
    tris = [np.array([(*V[mesh.loops[l].vertex_index], *uv[l].uv) for l in t.loops]) for t in mesh.loop_triangles]
    for o in new: bpy.data.objects.remove(o)
    return tris


def build_mesh(name, painted, place, tiny=0, flat=None):
    """A Blender mesh of the painted facets; `place` maps a point of the part's frame to the scene."""
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([place(c[:3]) for t, _ in painted for c in t], [], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(painted))])
    uv = mesh.uv_layers.new(name="SheetUV"); col = mesh.color_attributes.new("Shade", "BYTE_COLOR", "CORNER")
    for i, (t, g) in enumerate(painted):
        for k in range(3): uv.data[3 * i + k].uv = t[k][3:]; col.data[3 * i + k].color_srgb = (g, g, g, 1)
    # Weld, then join what lies flat and wears the same shade, so only real folds cost triangles.
    bm = bmesh.new(); bm.from_mesh(mesh); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-3)
    layer = bm.loops.layers.color.get("Shade")
    for e in bm.edges: e.seam = len(e.link_faces) == 2 and abs(e.link_faces[0].loops[0][layer][0] - e.link_faces[1].loops[0][layer][0]) > JOIN[1]
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(JOIN[0] if flat is None else flat), verts=bm.verts, edges=bm.edges, delimit={"UV", "SEAM"})
    if tiny: bmesh.ops.dissolve_degenerate(bm, dist=tiny, edges=bm.edges)   # folds that landed a hair apart become one
    bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(mesh); bm.free()
    ob = bpy.data.objects.new(name, mesh); bpy.context.scene.collection.objects.link(ob); return ob


def slimmed(part, pieces):
    """{name: triangles} of one part with what no eye can reach gone and corners joined while the shape stays within SLIM of today's."""
    if os.environ.get("SLIM") == "0": return pieces
    pieces = {n: [t for t, _ in v] for n, v in seen({n: [(t, 1.0) for t in tris] for n, tris in pieces.items()}).items()}
    def tree(P): return BVHTree.FromPolygons([Vector(c) for t in P for c in t], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(P))], epsilon=0)
    tol = SLIM * (1.7 if part in ("body_heavy_mk2", "nose_5", "wings_5", "tail_5") else .3 if part == "wings_0" else 1)     # (round and many-pieced: the dearest plane)
    def off(a, b): b = tree(b); return max(b.find_nearest(Vector(w))[3] for t in a for w in (*t, (t[0] + t[1]) / 2, (t[1] + t[2]) / 2, (t[2] + t[0]) / 2, t.mean(0)))
    out = {}
    for name, tris in pieces.items():
        ob = build_mesh("slim", [(t, 1.0) for t in tris], tuple); src = [t[:, :3] for t in tris]
        def read(mesh):
            uv = mesh.uv_layers[0].data; return [np.array([(*mesh.vertices[v].co, *uv[l].uv) for v, l in zip(f.vertices, f.loop_indices)]) for f in mesh.polygons]
        best = read(ob.data)
        for k in range(19, 1, -1):
            ob.modifiers.clear(); ob.modifiers.new("d", "DECIMATE").ratio = k / 20
            now = read(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()); flat = [t[:, :3] for t in now]
            if not now or max(off(src, flat), off(flat, src)) > tol: break
            best = now
        if part == "body_heavy_mk2" and "tube" not in name:       # what is stuck on the round tube stands a hair further out, or its flatter sides dip in
            for t in best:
                for c in t: q = c[:2] - (0, -.25); c[:2] += q / np.linalg.norm(q) * .035
        out[name] = best; bpy.data.objects.remove(ob)
    return out


def part_pieces(part, slot, folders):
    models, _ = pa._load(); got = []
    for name, pos, size in models[part][1]:
        file = "wings-" + name.split("-", 1)[1] if "sticker" in name else name     # one sticker for every wing
        path = next((d / f"{file}.fbx" for d in folders if (d / f"{file}.fbx").exists()), None)
        if path: got.append((name, pos, size, read_piece(path, pos, size)))
    P = np.concatenate([t[:, :3] for n, _, _, tris in got if "sticker" not in n for t in tris])
    BOXES[part] = (P.min(0), P.max(0))
    if slot == "nose":
        TIP[part] = max((t[:, 2].max() for n, _, _, tris in got if "accent" in n for t in tris), default=P[:, 2].min())
    slim = slimmed(part, {n: tris for n, _, _, tris in got if "sticker" not in n})
    got = [(n, pos, size, slim.get(n, tris)) for n, pos, size, tris in got]
    if slot == "wings":
        STICKERS[part] = [(pos[0], pos[2]) for n, pos, _, _ in got if "sticker" in n]
        tip = P[:, 0].max(); edge = min((abs(t[:, 0]).min() for n, _, _, tris in got if "accent" in n for t in tris), default=0) - .03
        FOLD[part] = edge if .7 * tip < edge < .9 * tip else .78 * tip       # just inside the tip's stripe, so the stripe folds with it
    return got, (P.min(0), P.max(0))


def look_of(part, slot, pieces, box, cond):
    """{piece: [(corners, shade)]} of one part in one condition, hidden facets gone."""
    ready = {}; under = []
    if cond in ("Crumpled", "Creased") and slot != "wings":
        under = [q for name, _, _, tris in pieces if not on_top(name) for q in bend(part, slot, tris, box, cond)[0]]
    for name, pos, size, tris in pieces:
        if "sticker" in name and cond in ("Crumpled", "Creased"):
            h, sx, sz = sticker_move(part, (pos[0], pos[2]), cond); painted = []
            for t in tris:
                t = t.copy(); t[:, 1] += h + .02 + (t[:, 0] - pos[0]) * sx + (t[:, 2] - pos[2]) * sz; painted.append((t, 1.0))
        elif cond == "Crisp" or "sticker" in name: painted = [(t, 1.0) for t in tris]
        elif under and on_top(name): painted = paint(follow([t for t, *_ in bend(part, slot, tris, box, cond)[0]], under, 1.6 if part == "body_slim_mk2" else .8, .03, part != "body_standard_mk2" or cond != "Crumpled"), *bend(part, slot, tris[:1], box, cond)[1:])
        else: painted = paint(*bend(part, slot, tris, box, cond))
        ready[name] = painted
    if cond != "Crisp":                                    # stickers are swapped in the game: they hide nothing for good
        ready.update(seen({k: v for k, v in ready.items() if "sticker" not in k}))
    return ready


def tiny_of(slot, name, cond): return 0 if cond == "Crisp" or any(k in name for k in ("accent", "tape", "mk2-cardboard", "sticker")) else .02 if cond == "Mint" else TINY[slot]


def export(parts):
    """planes/conditions/<piece>@<step>.fbx and pieces.json (where each sits, and where the stickers lie), for upload_paper.py conditions."""
    out = pa.PLANES / "conditions"; out.mkdir(exist_ok=True); bpy.ops.wm.read_factory_settings(use_empty=True); rows = []; stickers = {}
    for part in parts:
        slot = part.split("_")[0]; pieces, box = part_pieces(part, slot, [pa.PLANES / "paper-sample", pa.PLANES / "paper-set"])
        for step, cond in enumerate(CONDITIONS):          # Crisp (@2) takes the place of today's piece itself (plane_pieces.py)
            ready = look_of(part, slot, pieces, box, cond); torn, share, flat = joining(slot, ready, cond); print("HOLES", part, cond, round(torn, 1), share, flat, flush=True)
            for name, pos, size, _ in pieces:
                if "sticker" in name:
                    if step < 2: h, sx, sz = sticker_move(part, (pos[0], pos[2]), cond); stickers[f"{name}@{step}"] = [round(float(v), 5) for v in (h + .02, sx, sz)]
                    continue
                ob = build_mesh(f"{name}@{step}", ready[name], lambda p: (p[0], -p[2], p[1]), share * tiny_of(slot, name, cond), flat)
                bm = bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS"); bm.to_mesh(ob.data); bm.free()     # Roblox drops corners no paper uses: kept, they made the box wrong
                P = np.array([v.co for v in ob.data.vertices]); lo, hi = P.min(0), P.max(0); mid = (lo + hi) / 2; size2 = hi - lo
                ob.data.transform(Matrix.Translation(-Vector(mid)))
                if step == 2 and part != "body_heavy_mk2":                 # in exactly today's box, so only the mesh id changes (the roll's stuck-on pieces stand out a hair: squeezed back, the tube broke through)
                    assert abs(size2 - (size[0], size[2], size[1])).max() < .08, name
                    size2, mid = np.array((size[0], size[2], size[1])), np.array((pos[0], -pos[2], pos[1])); ob.data.transform(Matrix.Diagonal((*(size2 / (hi - lo)), 1)))
                for o in bpy.data.objects: o.select_set(o == ob)
                bpy.context.view_layer.objects.active = ob
                bpy.ops.export_scene.fbx(filepath=str(out / f"{name}@{step}.fbx"), use_selection=True, object_types={"MESH"}, global_scale=.01, apply_unit_scale=False,
                    apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y", bake_space_transform=True, use_mesh_modifiers=False, use_triangles=True,
                    mesh_smooth_type="FACE", add_leaf_bones=False, bake_anim=False, path_mode="STRIP", embed_textures=False, use_custom_props=False)
                rows.append(dict(piece=f"{name}@{step}", part=part, step=step, centre=[round(float(v), 5) for v in (mid[0], mid[2], -mid[1])],
                                 size=[round(float(v), 5) for v in (size2[0], size2[2], size2[1])], triangles=len(ob.data.polygons)))
    (out / "pieces.json").write_text(json.dumps(dict(from_="tools/art/part_conditions.py", pieces=rows, stickers=stickers), indent=1) + "\n", encoding="utf-8")
    print("EXPORT", len(rows), "pieces")


# ---- the picture ---------------------------------------------------------------------------------------------------------
def material(name, color, normal, tint=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; m.use_backface_culling = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .75
    def tex(path, data):
        x = nt.nodes.new("ShaderNodeTexImage"); x.image = bpy.data.images.load(str(path), check_existing=True)
        x.image.colorspace_settings.name = "Non-Color" if data else "sRGB"; return x.outputs[0]
    def times(a, b2):
        mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs["Factor"].default_value = 1
        nt.links.new(a, mix.inputs["A"])
        if isinstance(b2, tuple): mix.inputs["B"].default_value = (*b2, 1)
        else: nt.links.new(b2, mix.inputs["B"])
        return mix.outputs["Result"]
    out = tex(color, False)
    if tint: out = times(out, tint)
    shade = nt.nodes.new("ShaderNodeVertexColor"); shade.layer_name = "Shade"
    nt.links.new(times(out, shade.outputs["Color"]), b.inputs["Base Color"])
    if normal and os.path.exists(normal):
        nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(tex(normal, True), nm.inputs["Color"]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
    return m


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    if a[0] == "export": return export(a[1:])
    out, skins = os.path.abspath(a[0]), [os.path.abspath(p) for p in a[1:]]
    os.makedirs(out, exist_ok=True); bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
    planes = [dict(zip(("body", "nose", "wings", "tail"), p.split(","))) for p in os.environ.get("PLANES", "body_standard,nose_0,wings_0,tail_0").split(";")]
    names = [c for c in CONDITIONS if c in os.environ.get("ONLY", ",".join(CONDITIONS)).split(",")]
    looks = [(lo, look, s) for lo in planes for look, s in [("plain", None)] + [(os.path.splitext(os.path.basename(s))[0], s) for s in skins]]
    GX, GZ, TURN = float(os.environ.get("WIDE", 19)), float(os.environ.get("GAP", 23)), math.radians(float(os.environ.get("TURN", 0)))
    for r, (lo, look, sheet) in enumerate(looks):
        where = {p["name"]: p for p in pa.assemble(lo)}
        folders = ([pa.PLANES / "skin-sheet"] if sheet else []) + [pa.PLANES / "paper-sample", pa.PLANES / "paper-set"]
        parts = {slot: part_pieces(part, slot, folders) for slot, part in lo.items()}
        for c, cond in enumerate(names):
            total = before = 0; each = {}
            for slot, (pieces, box) in parts.items():
                ready = look_of(lo[slot], slot, pieces, box, cond); _, share, flat = joining(slot, ready, cond)
                for name, pos, size, tris in pieces:
                    w = where[name]; k = np.array(w["size"]) / np.array(size); at = np.array(w["centre"]); painted = ready[name]
                    def place(p):
                        q = at + (np.array(p) - np.array(pos)) * k
                        x, y = q[0] * math.cos(TURN) + q[2] * math.sin(TURN), -q[2] * math.cos(TURN) + q[0] * math.sin(TURN)
                        return (x + (c - (len(names) - 1) / 2) * GX, y - r * GZ, q[1])
                    ob = build_mesh(f"{r}-{look}-{cond}-{name}", painted, place, share * tiny_of(slot, name, cond), flat); n = len(tris) if cond == "Crisp" else len(ob.data.polygons)
                    if "sticker" not in name: before += len(tris); total += n; each[name] = each.get(name, 0) + n
                    if sheet and "sticker" in name: ob.hide_render = True
                    file = "wings-" + name.split("-", 1)[1] if "sticker" in name else name
                    d = next(f for f in (pa.PLANES / "paper-sample", pa.PLANES / "paper-set") if (f / f"{file}-color.png").exists())
                    tint = None if sheet or "accent" in name or "sticker" in name else next((c for k, c in FIXED.items() if k in name), (.02, .15, .55) if name.endswith("-L") else (.62, .02, .03))
                    ob.data.materials.append(material(ob.name, sheet or d / f"{file}-color.png", str((pa.PLANES / "skin-sheet" if sheet else d) / f"{file}-normal.png"), tint))
            print(f"LOOK {lo['body']} {look} {cond}: triangles {before} -> {total} {each}")
    sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x, sc.render.resolution_y = (int(v) for v in os.environ.get("SIZE", "1800x1000").split("x"))
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.62, .7, .8, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .75
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 2.2; sun.rotation_euler = (.6, 0, .5); sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = "ORTHO"; cam.data.sensor_fit = "HORIZONTAL"
    target = Vector((float(os.environ.get("SHIFT", 0)), -(len(looks) - 1) * GZ / 2, 0))
    views = {"none": (0, 0, 1), "chase": (.0, -1, .62), "top": (0, -.12, 1), "front": (-.35, 1, .55), "side": (-1, -.25, .3), "under": (0, -.12, -1)}
    for view in os.environ.get("VIEWS", "chase,top").split(","):
        d = Vector(views[view]).normalized(); cam.location = target + d * 200; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        cam.data.ortho_scale = len(names) * GX * 1.02; sc.render.filepath = os.path.join(out, view + ".png"); bpy.ops.render.render(write_still=True)


if __name__ == "__main__": main()
