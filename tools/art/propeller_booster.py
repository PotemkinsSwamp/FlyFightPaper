"""Propeller Booster (the Spool Booster's new look; Alan, 2026-12-06), built in Blender from its measured piece map
(.planning/boosters/propeller/map.json, sheet .planning/boosters/sheet-propeller.png). Every number is read off the
sheet in pixels (side view for lengths and heights, top view for widths, back view for the blade outline) and placed in
model units: 1 = the stick's length (611 px), x from the stick's front tip backwards, y across, z up from the stick's
middle height. The strap is 15 px (0.06 studs at model scale) taller than drawn: Alan OK'd it so tails 1-5 clear the top
blade with the propeller just behind the body.

    D:/Blender/blender.exe -b --factory-startup --python tools/art/propeller_booster.py -- OUT [--only=2,3] [--band=tight|medium|slack]

Writes OUT/mesh.npz and OUT/model.blend for the concept-to-blender checks (sheet_tools.py numbers, match_views.py),
OUT/propeller-color.png (the one 1024 picture every piece wears) and renders OUT/render-*.png. The sticks are the
model's body (part 0): every close-up keeps them. `--only` builds just those map pieces on the sticks (one module at a
time); `--band` picks which of the three rubber bands stays on the model (all three are on the picture).

The picture: each piece's colour as sampled off the sheet (the wood paler: Alan), wood grain along the sticks, soft
edge shading on the tape, the strap and the blades (not on the round wires and band: their facets would stripe; no hard
outlines: Alan), a light streak down each blade, and crevice shadows baked in Cycles (each band's without the other two). The strap is painted near-white: the
game tints it to the team colour, and the renders here tint it the sheet's blue.
"""
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Vector, Matrix

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(ARGS[0] if ARGS else "propeller-out"); os.makedirs(OUT, exist_ok=True)
ONLY = next(([int(v) for v in a[7:].split(",")] for a in ARGS if a.startswith("--only=")), None)
BAND = next((a[7:] for a in ARGS if a.startswith("--band=")), "tight")

L = 611.0                       # stick length in sheet px = 1 model unit
NX, NY = 177.5, 202.0           # side view: the stick's front tip and middle height
def X(px): return (px - NX) / L
def Z(py): return (NY - py) / L
def U(px): return px / L        # a length in sheet px

COLOURS = {  # sampled off the sheet (sRGB 0-255)
    "body": (250, 186, 78), "tape": (252, 227, 166), "strap": (92, 152, 236), "hook": (200, 206, 212),
    "band": (248, 138, 28), "shaft": (200, 206, 212), "hub": (236, 38, 30), "blade": (236, 38, 30)}
PARTS = ["body", "tape", "strap", "hook", "band", "shaft", "hub", "blade"]
MAP = {"body": 0, "tape": 2, "strap": 3, "hook": 4, "band": 5, "shaft": 6, "hub": 7, "blade": 8}

TEX = 1024
bm = bmesh.new(); UVL = bm.loops.layers.uv.new("uv"); AUTO = bm.faces.layers.int.new("auto"); VAR = bm.faces.layers.int.new("variant")
BANDS = ["tight", "medium", "slack"]; VARIANT = 0               # which rubber band a shell is (1-3; 0: not a band)
def want(name): return name == "body" or ONLY is None or MAP[name] in ONLY


def add_shell(verts, faces, name, uvs=None):
    """A closed shell (its own vertices) whose faces belong to part `name`. `uvs`: for each face, its corners' places
    on the picture in model units (islands are packed later); without, Blender unwraps the shell."""
    vs = [bm.verts.new(v) for v in verts]
    for i, f in enumerate(faces):
        face = bm.faces.new([vs[j] for j in f]); face.material_index = PARTS.index(name); face[VAR] = VARIANT; face[AUTO] = not uvs
        if uvs:
            for loop, q in zip(face.loops, uvs[i]): loop[UVL].uv = q


def frames(path):
    """Parallel-transport frames along a 3D polyline: tangent, normal, binormal at each point."""
    P = [Vector(p) for p in path]; T = []
    for i in range(len(P)):
        a, b = P[max(i - 1, 0)], P[min(i + 1, len(P) - 1)]; T.append((b - a).normalized())
    n = T[0].cross(Vector((0, 0, 1))) if abs(T[0].z) < 0.9 else T[0].cross(Vector((1, 0, 0)))
    n = T[0].cross(n).normalized(); N = []
    for i, t in enumerate(T):
        if i: n = (n - t * n.dot(t)).normalized()
        N.append(n.copy())
    return P, T, N, [t.cross(n) for t, n in zip(T, N)]


def tube(path, radius, sides, name):
    """A round tube along `path` (one radius, or one per point), closed with flat caps."""
    P, T, N, B = frames(path); R = radius if isinstance(radius, (list, tuple)) else [radius] * len(P)
    verts, faces, uvs = [], [], []
    for p, n, b, r in zip(P, N, B, R):
        for k in range(sides):
            a = 2 * math.pi * k / sides; verts.append(p + (n * math.cos(a) + b * math.sin(a)) * r)
    s = [0.0]; c = 2 * math.pi * max(R) / sides               # on the picture: its length along, its girth across
    for a, b in zip(P, P[1:]): s.append(s[-1] + (b - a).length)
    for i in range(len(P) - 1):
        for k in range(sides):
            j = (k + 1) % sides; faces.append((i * sides + k, i * sides + j, (i + 1) * sides + j, (i + 1) * sides + k))
            uvs.append(((s[i], k * c), (s[i], (k + 1) * c), (s[i + 1], (k + 1) * c), (s[i + 1], k * c)))
    cap = lambda r, off: [(off + r * math.cos(2 * math.pi * k / sides), -1 + r * math.sin(2 * math.pi * k / sides)) for k in range(sides)]
    faces.append(tuple(range(sides - 1, -1, -1))); last = (len(P) - 1) * sides; faces.append(tuple(last + k for k in range(sides)))
    uvs.append(cap(R[0], -1)[::-1]); uvs.append(cap(R[-1], -2))
    add_shell(verts, faces, name, uvs)


def strip(path, half_w, half_t, name):
    """A flat strip (rectangular section, `half_w` across in y, `half_t` thick) along a path in the x-z plane; sharp
    folds keep their thickness (mitred)."""
    P = [Vector(p) for p in path]; verts = []; s = [0.0]
    for a, b in zip(P, P[1:]): s.append(s[-1] + (b - a).length)
    ring = [(-w, w, w + 2 * t, 3 * w + 2 * t, 3 * w + 4 * t) for w, t in zip(half_w, half_t)]   # round the section, unrolled
    for i, p in enumerate(P):
        d0 = (p - P[i - 1]).normalized() if i else None; d1 = (P[i + 1] - p).normalized() if i < len(P) - 1 else None
        t = ((d0 or d1) + (d1 or d0)).normalized()
        n = Vector((0, 1, 0)).cross(t).normalized()          # in the x-z plane, square to the path
        miter = 1.0 / max(0.3, n.dot(Vector((0, 1, 0)).cross(d0 or d1).normalized()))
        for sy, sn in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            verts.append(p + Vector((0, sy * half_w[i], 0)) + n * sn * half_t[i] * miter)
    faces, uvs = [], []
    for i in range(len(P) - 1):
        for k in range(4):
            j = (k + 1) % 4; faces.append((i * 4 + k, i * 4 + j, (i + 1) * 4 + j, (i + 1) * 4 + k))
            uvs.append(((s[i], ring[i][k]), (s[i], ring[i][k + 1]), (s[i + 1], ring[i + 1][k + 1]), (s[i + 1], ring[i + 1][k])))
    cap = lambda i, off: [(off, 0), (off + 2 * half_w[i], 0), (off + 2 * half_w[i], 2 * half_t[i]), (off, 2 * half_t[i])]
    faces.append((3, 2, 1, 0)); e = (len(P) - 1) * 4; faces.append((e, e + 1, e + 2, e + 3))
    uvs.append(cap(0, -1)[::-1]); uvs.append(cap(-1, -2))
    add_shell(verts, faces, name, uvs)


def prism(outline, z0, z1, name, bevel=0.0, segments=1, uv=None):
    """An upright prism over a convex outline in the x-y plane, top and bottom edges rounded by `bevel`. `uv(normal,
    point)`: where a face's corner goes on the picture."""
    tmp = bmesh.new(); lo = [tmp.verts.new((x, y, z0)) for x, y in outline]; hi = [tmp.verts.new((x, y, z1)) for x, y in outline]
    n = len(outline); tmp.faces.new(lo[::-1]); tmp.faces.new(hi)
    for i in range(n):
        j = (i + 1) % n; tmp.faces.new((lo[i], lo[j], hi[j], hi[i]))
    if bevel:
        tmp.edges.ensure_lookup_table()
        ring = [e for e in tmp.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-9]
        bmesh.ops.bevel(tmp, geom=ring, offset=bevel, segments=segments, profile=0.5, affect="EDGES", clamp_overlap=True)
    bmesh.ops.recalc_face_normals(tmp, faces=tmp.faces); tmp.normal_update()
    verts = [v.co.copy() for v in tmp.verts]; tmp.verts.index_update()
    faces = [tuple(v.index for v in f.verts) for f in tmp.faces]
    uvs = [[uv(f.normal, l.vert.co) for l in f.loops] for f in tmp.faces] if uv else None; tmp.free()
    add_shell(verts, faces, name, uvs)


def catmull(points, n):
    """A smooth open curve through the points, n samples per span."""
    P = [np.array(p, float) for p in points]; out = []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(P[-1]); return out


# 1 -- the two craft sticks (the body): together a stadium from above (ends a half circle across both), 52 px thick,
#      every edge rounded (the side view draws the ends round)
HALF_W, SEAM, THICK = 82.5, -0.5, 52.0                       # the sticks overlap by 1 px: no daylight between them
def stick_uv(n, p, side):
    """A stick on the picture: its top and its bottom flat (with the rounded edges that mostly face up or down), the
    wall facing the other stick flat, the outer wall unrolled round the ends. (Blender's own unwrap folded the round
    ends' edges over each other: two spots of wood on one spot of picture.)"""
    if abs(n.z) > 0.5: return (p.x, p.y + 3 * (1 if n.z > 0 else -1))
    if n.y * side < -0.7: return (p.x, p.z + 6)
    x, y = p.x * L, abs(p.y) * L
    if x < HALF_W: along = HALF_W * math.atan2(y, HALF_W - x)
    elif x > L - HALF_W: along = HALF_W * math.pi / 2 + L - 2 * HALF_W + HALF_W * math.atan2(x - (L - HALF_W), y)
    else: along = HALF_W * math.pi / 2 + x - HALF_W
    return (U(along), p.z + 9)
for side in (1, -1):
    pts = []
    for a in np.linspace(math.pi, math.pi / 2, 9):            # front quarter circle: tip on the seam -> outer edge
        pts.append((HALF_W + HALF_W * math.cos(a), max(SEAM, HALF_W * math.sin(a))))
    for a in np.linspace(math.pi / 2, 0, 9):                   # back quarter circle
        pts.append((L - HALF_W + HALF_W * math.cos(a), max(SEAM, HALF_W * math.sin(a))))
    pts = [(U(x), side * U(y)) for x, y in pts]
    if side < 0: pts = pts[::-1]
    prism(pts, Z(NY + THICK / 2), Z(NY - THICK / 2), "body", bevel=U(17), segments=3, uv=lambda n, p, side=side: stick_uv(n, p, side))

STICK_TOP = THICK / 2                                           # px above the middle line
SINK = 3.0                                                      # roots go this far into what they sit on (px)

# 2 -- masking tape: two strips across both sticks, 15 px thick, ends chamfered 4 px as the side view draws them
if want("tape"):
    for x0, x1 in ((380.0, 436.5), (619.0, 675.0)):
        lo, hi = U(STICK_TOP - 2), U(STICK_TOP + 15)
        side = [(X(x0), lo), (X(x1), lo), (X(x1) - U(4), hi), (X(x0) + U(4), hi)]
        hw = U(61.25); verts = [(x, -hw, z) for x, z in side] + [(x, hw, z) for x, z in side]
        add_shell(verts, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], "tape")

# 3 -- the blue paper strap: one folded strip, 25 px paper, flat top 101 px wide, legs leaning out to feet 122 px wide;
#      its top 15 px higher than drawn (Alan); the feet stand on the stick between the tapes, sunk in
if want("strap"):
    top_out = 202 - 94 + 15                                     # the top's outer face, px above the middle line
    # centreline corners, worked out from the outer edges (top 470/584 px, feet 437.5/616.5 px) moved 12.5 px inwards
    def centre(x_top_out, x_foot_out):
        a, b = Vector((x_top_out, 0, top_out)), Vector((x_foot_out, 0, STICK_TOP))
        d = (b - a).normalized(); n = Vector((-d.z, 0, d.x)) if x_foot_out < x_top_out else Vector((d.z, 0, -d.x))   # inwards
        a2 = a + n * 12.5; corner = a2 + d * ((a2.z - (top_out - 12.5)) / -d.z) if d.z else a2
        foot = a2 + d * ((a2.z - (STICK_TOP - 7)) / -d.z)   # deep enough that the slanted end's top corner is under the stick's top
        return corner, foot
    c0, f0 = centre(470.0, 437.5); c1, f1 = centre(584.0, 616.5)
    path = [(X(p.x), 0, U(p.z)) for p in (f0, c0, c1, f1)]
    strip(path, [U(61.25), U(50.75), U(50.75), U(61.25)], [U(12.5)] * 4, "strap")

# 4 -- the front wire hook: a C under the stick's front end, opening back, wire 15 px; its top end goes up into the stick
if want("hook"):
    trace = [(256, 222), (247, 232), (236, 236), (228, 244), (226, 255), (230, 264), (240, 268), (252, 266)]
    tube([(X(x), 0, Z(y)) for x, y in catmull(trace, 2)], U(8.5), 8, "hook")

# 5 -- the rubber band: two strands twisted round each other (45 px across), from the hook's lower curl to the shaft
#      just behind the stick's back end. Tight: 9 coils as drawn (one every 60 px), straight. Medium: 5 coils, sags 14 px (0.06
#      studs). Slack: 2 coils, sags 35 px (0.15 studs).
for VARIANT, (coils, sag) in enumerate(((9, 0.0), (5, 14.0), (2, 35.0)), 1):   # all three: they share the picture
    if not want("band"): break
    line = [(234, 253), (300, 248), (500, 248), (700, 247), (765, 245), (796, 228)]   # under the stick's back end and into the bead's front, by the shaft
    C = [np.array(p, float) for p in catmull(line, 12)]
    seg = np.r_[0, np.cumsum([np.linalg.norm(b - a) for a, b in zip(C, C[1:])])]; total = seg[-1]
    pitch = 2 * total / coils                                   # one strand turn = two coils seen from the side
    s = np.linspace(0, total, max(24, int(total / (pitch / 12)) + 1))   # 12 steps per strand turn, at least 24
    cx, cy = np.interp(s, seg, [p[0] for p in C]), np.interp(s, seg, [p[1] for p in C])
    span = (cx - 260) / (760 - 260); cy = cy + sag * np.where((span > 0) & (span < 1), 4 * span * (1 - span), 0)
    centre = [Vector((X(a), 0, Z(b))) for a, b in zip(cx, cy)]
    _, T, N, B = frames(centre)
    rh = [10.5 * (0.6 + 0.4 * min(1, v / 18, (total - v) / 18)) for v in s]   # the strands close in a little at the ends
    for k in (0, 1):
        pts = []
        for c, n, b, v, r in zip(centre, N, B, s, rh):
            a = 2 * math.pi * v / pitch + k * math.pi; pts.append(c + (n * math.cos(a) + b * math.sin(a)) * U(r))
        tube(pts, [U(12.0 * (0.45 + 0.55 * min(1, v / 14, (total - v) / 14) ** 0.5)) for v in s], 8, "band")   # rounded ends
VARIANT = 0

# 6 -- the wire shaft: out of the stick's back end low down (14 px under the middle line), through the bead, ending in
#      a nail head 30 px across set into the bead's back (the grey disc of the back view; the side view shows none of it)
SHAFT_Z = Z(216)
if want("shaft"):
    xs, rs = (770, 790, 810, 836, 842, 846.2, 848.2, 849.6, 850.1), (10.5, 10.5, 10.5, 10.5, 15, 15, 11, 6, 2)   # the head a shallow dome under 1 px proud of the bead all over: no red shows through it, no stub from the side
    tube([(X(x), 0, SHAFT_Z) for x in xs], [U(r) for r in rs], 12, "shaft")

# 7 -- the red bead hub: 59 px along, 60 across and up, on the shaft
HUB_X = X(820.0)
if want("hub"):
    tmp = bmesh.new(); tl = tmp.loops.layers.uv.new("uv"); bmesh.ops.create_uvsphere(tmp, u_segments=18, v_segments=10, radius=1.0, calc_uvs=True)
    for v in tmp.verts: v.co = Vector((HUB_X + v.co.x * U(29.5), v.co.y * U(30), SHAFT_Z + v.co.z * U(30)))
    tmp.verts.index_update(); verts = [v.co.copy() for v in tmp.verts]; faces = [tuple(v.index for v in f.verts) for f in tmp.faces]
    uvs = [[(l[tl].uv.x * 2 * math.pi * U(30), l[tl].uv.y * math.pi * U(30)) for l in f.loops] for f in tmp.faces]; tmp.free()
    add_shell(verts, faces, "hub", uvs)

# 8 -- the blades: red paddles straight up and down, narrow at the hub, widest near the round tip (back view's outline),
#      10 px thick, turned 10 degrees; roots sunk into the bead
if want("blade"):
    tip = [(112 + 48.5 * math.sin(math.radians(a)), max(0.01, 39 * math.cos(math.radians(a)))) for a in (0, 15, 30, 45, 60, 72, 82, 90)]
    R = [20, 45, 58, 70, 82, 95, 105] + [p[0] for p in tip]     # px from the hub's middle, and the half width there: read off the back
    HW = [19, 26, 29.5, 33, 35, 37, 38.6] + [p[1] for p in tip] # view row by row (the outline's middle); under the hub (r < 50) carried on;
                                                                # the round tip an ellipse through the rows at 122, 135 and 148 (37.5, 33.5, 25)
    r = np.array([p[0] for p in catmull(list(zip(R, HW)), 3)]); hw = np.array([p[1] for p in catmull(list(zip(R, HW)), 3)])
    outline = [(a, b) for a, b in zip(r, hw)] + [(a, -b) for a, b in zip(r[::-1], hw[::-1])]
    twist = math.radians(10)
    for up in (1, -1):
        verts = []
        for t in (-5.0, 5.0):
            for a, b in outline:
                y, x = b * math.cos(twist) - t * math.sin(twist), b * math.sin(twist) + t * math.cos(twist)
                verts.append(Vector((HUB_X + U(x), up * U(y), SHAFT_Z + up * U(a))))
        n = len(outline)
        faces = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        flat = [(U(a), U(b)) for a, b in outline]; per = np.r_[0, np.cumsum([math.dist(outline[i], outline[(i + 1) % n]) for i in range(n)])]
        uvs = [[(a, b - 1) for a, b in flat[::-1]], [(a, b - 2) for a, b in flat]]          # the two faces, then the rim unrolled
        uvs += [((U(per[i]), 0), (U(per[i + 1]), 0), (U(per[i + 1]), U(10)), (U(per[i]), U(10))) for i in range(n)]
        add_shell(verts, faces, "blade", uvs)

# ------------------------------------------------------------------------------------------ one mesh, its unwrap
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=bm.faces); bm.faces.ensure_lookup_table()
auto = np.array([f[AUTO] for f in bm.faces], bool); variant = np.array([f[VAR] for f in bm.faces])
me = bpy.data.meshes.new("propeller"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True                       # sharp folds and plate edges stay sharp: edge split below
PART = np.array([p.material_index for p in me.polygons])
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
ob = bpy.data.objects.new("propeller", me); bpy.context.scene.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bpy.ops.object.mode_set(mode="EDIT"); bpy.context.tool_settings.mesh_select_mode = (False, False, True)
eb = bmesh.from_edit_mesh(me); eb.faces.ensure_lookup_table()
for f in eb.faces: f.select_set(bool(auto[f.index]))           # the tape: Blender unwraps it
eb.select_flush_mode(); bmesh.update_edit_mesh(me)
bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0, area_weight=0.0, correct_aspect=True)
bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale()
bpy.ops.object.mode_set(mode="OBJECT"); uvl = me.uv_layers.active.data
for poly in me.polygons:                                        # the bands are plain orange, and there are three: less picture each
    if variant[poly.index]:
        for li in poly.loop_indices: uvl[li].uv = uvl[li].uv * 0.6
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(margin=0.006, rotate=True); bpy.ops.object.mode_set(mode="OBJECT")
V = np.array([v.co[:] for v in me.vertices]); T = np.array([p.vertices[:] for p in me.polygons])
UV = np.array([[me.uv_layers.active.data[li].uv[:] for li in p.loop_indices] for p in me.polygons])

# ------------------------------------------------------------------------------------------------- the picture
def raster(tri2, W, H):
    """Pixels inside triangle tri2 (3, 2) on a W x H grid: (ys, xs, barycentric (n, 3))."""
    x0, y0 = np.maximum(np.floor(tri2.min(0) - 1).astype(int), 0); x1, y1 = np.minimum(np.ceil(tri2.max(0) + 1).astype(int), (W, H))
    if x1 <= x0 or y1 <= y0: return None
    xs, ys = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
    a, b, c = tri2; den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-12: return None
    l0 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / den
    l1 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / den
    h = abs(den) / np.maximum(np.linalg.norm(tri2[[1, 2, 0]] - tri2[[2, 0, 1]], axis=1), 1e-9)   # each corner's height, in pixels
    Lb = np.stack([l0, l1, 1 - l0 - l1], -1); k = np.all(Lb >= -0.75 / h, -1)   # under a pixel past its edges: nothing lands on a neighbour island
    if not k.any(): return None
    return (ys[k] - 0.5).astype(int), (xs[k] - 0.5).astype(int), Lb[k]

def grow(img, done, steps):
    """Spread colours from the done pixels into their empty neighbours, one pixel per step (in place)."""
    for _ in range(steps):
        acc = np.zeros_like(img); cnt = np.zeros(done.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sd = np.roll(done, (dy, dx), (0, 1)); acc += np.roll(img, (dy, dx), (0, 1)) * sd[..., None]; cnt += sd
        g = (~done) & (cnt > 0); img[g] = acc[g] / cnt[g, None]; done |= g

LINED = {"tape", "strap", "blade"}                              # flat pieces: a dark line on every edge and fold, as drawn
LINE, LINE_W, LINE_SOFT = {"tape": (0.74, 0.68, 0.60)}, 0.0, U(6)    # soft edge shading, not the sheet's hard dark outline (Alan 2026-12-06: "soften the hard
                                                                # black lines", the planes have none: their creases are about 10% darker than the paper): 0.7 of the
                                                                # piece's colour right at the edge (tape: a warm shade), gone 6 px in
FN = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); FN /= np.maximum(np.linalg.norm(FN, axis=1, keepdims=True), 1e-12)
edge = {}
for fi, t in enumerate(T):
    for k in range(3): edge.setdefault(tuple(sorted((int(t[(k + 1) % 3]), int(t[(k + 2) % 3])))), []).append((fi, k))   # the edge facing corner k
SEGS = {PARTS.index(nm): [] for nm in LINED}                    # each lined part's edges and folds, as 3D segments
for (v0, v1), fs in edge.items():
    if len(fs) != 2 or PART[fs[0][0]] not in SEGS or FN[fs[0][0]] @ FN[fs[1][0]] > math.cos(math.radians(35)): continue
    if PARTS[PART[fs[0][0]]] == "tape" and max(FN[fs[0][0]][2], FN[fs[1][0]][2]) < 0.9: continue   # tape: only round its top (lines on its low walls too read as a doubled line from above)
    SEGS[PART[fs[0][0]]].append((V[v0], V[v1]))
SEGS = {k: (np.array([a for a, _ in v]), np.array([b for _, b in v])) for k, v in SEGS.items() if v}
def edge_distance(P, part):
    """How far each point is from the part's nearest edge or fold (a face's own triangles don't know: a paddle's face
    is a fan of slivers, and lines drawn per triangle came out dashed)."""
    A, B = SEGS[part]; AB = B - A; t = np.clip(((P[:, None] - A) * AB).sum(-1) / (AB * AB).sum(-1), 0, 1)
    return np.linalg.norm(P[:, None] - (A + t[..., None] * AB), axis=-1).min(1)
PAINT = dict(COLOURS, strap=(250, 250, 250), body=(230, 194, 136))   # the strap near-white: the game tints it to the team colour; the wood a paler
                                                                # craft-stick tan than the sheet's gold (Alan 2026-12-06: it blurred into the orange band)
hits = np.zeros((TEX, TEX), int)
col = np.zeros((TEX, TEX, 3)); done = np.zeros((TEX, TEX), bool); own = np.zeros((TEX, TEX), int); prt = np.zeros((TEX, TEX), int)
for fi, t in enumerate(T):
    r = raster(np.column_stack([UV[fi][:, 0], 1 - UV[fi][:, 1]]) * TEX, TEX, TEX)   # picture rows run down, UV v runs up
    if r is None: continue
    ys, xs, Lb = r; Pt = V[t]; x, y, z = (Lb @ Pt).T; nm = PARTS[PART[fi]]
    c = np.repeat([np.array(PAINT[nm]) / 255.0], len(Lb), 0)
    if nm == "body":                                            # wood: long streaks down the stick, each a shade apart, most with a thin dark line
        q = (y + 0.8 * z) / U(9) + 0.5 * np.sin(x * 7 + y * 31); i = np.floor(q); h = np.modf(np.abs(np.sin(i * 12.9898)) * 43758.5453)[0]
        c *= (1 + 0.07 * (h - 0.5))[:, None]
        c *= (1 - 0.14 * (h > 0.45) * (0.6 + 0.4 * np.sin(x * 5 + h * 40)) * np.exp(-((q - i - 0.5) / 0.16) ** 2))[:, None]
        c *= 1 + 0.06 * FN[fi][2]                              # the sheet's lighter top edge and darker underside, a little
        if FN[fi][1] * np.sign(Pt[:, 1].mean()) < -0.3:         # faces turned to the other stick: the dark line where the two meet
            c *= (0.55 + 0.45 * np.clip((np.abs(y) - U(0.5)) / U(3.5), 0, 1))[:, None]
    if nm == "blade":                                           # shiny plastic: a soft light streak down each blade, off its middle
        a, b = np.abs(z - SHAFT_Z) * L, y * L
        g = np.exp(-((b - 11) / 8) ** 2) * np.clip((a - 35) / 30, 0, 1) * np.clip((150 - a) / 25, 0, 1) * (abs(FN[fi][0]) > 0.7)
        c += 0.22 * g[:, None] * (1 - c)
    if nm == "strap" and abs(FN[fi][2]) < 0.6: c *= 0.84         # the legs and the paper's edge a darker blue than the flat top, as drawn
    if nm == "hub":                                             # the dark ring the back view draws round the nail head
        rad = np.hypot(y, z - SHAFT_Z) * L; c *= (1 - 0.25 * (x > HUB_X) * np.clip(1 - np.abs(rad - 17.5) / 2.5, 0, 1))[:, None]
    if nm == "blade" and abs(FN[fi][0]) < 0.7: c *= 0.78         # a blade's thin rim: a darker red, no lines (they read as black stripes from the side)
    elif PART[fi] in SEGS:
        ln = np.array(LINE.get(nm, (0.7, 0.7, 0.7))); d = edge_distance(Lb @ Pt, PART[fi])
        c *= ln + (1 - ln) * np.clip((d - LINE_W) / LINE_SOFT, 0, 1)[:, None]
    col[ys, xs] = c; done[ys, xs] = True; own[ys, xs] = variant[fi]; prt[ys, xs] = PART[fi]
    inside = (Lb > 0.05).all(1); hits[ys[inside], xs[inside]] += 1
print("picture used", round(float(done.mean()) * 100), "%; spots two triangles share:", int((hits > 1).sum()), "(0: no island lies over another)")

# crevice shadows, baked: how hidden each spot is from open sky within 28 px (45 left wide smudges round the tape). Each band is baked without the other two
# (they lie through each other); everything else is baked with the tight band, the one a full tank shows.
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 64
sc.world = bpy.data.worlds.new("w"); sc.world.light_settings.distance = U(28)
ao = np.ones((TEX, TEX)); ob.hide_render = True
for k in (1, 2, 3):
    o = ob.copy(); o.data = me.copy(); sc.collection.objects.link(o); o.hide_render = False
    b2 = bmesh.new(); b2.from_mesh(o.data); b2.faces.ensure_lookup_table()
    bmesh.ops.delete(b2, geom=[f for f in b2.faces if variant[f.index] not in (0, k)], context="FACES"); b2.to_mesh(o.data); b2.free()
    img = bpy.data.images.new("ao%d" % k, TEX, TEX, alpha=False, float_buffer=True, is_data=True)
    m0 = bpy.data.materials.new("bake"); m0.use_nodes = True; n0 = m0.node_tree.nodes.new("ShaderNodeTexImage"); n0.image = img
    m0.node_tree.nodes.active = n0; o.data.materials.append(m0)
    for p in o.data.polygons: p.material_index = 0; p.use_smooth = False   # flat: smoothed corners tilt a big flat face's shadows into wedges
    for other in bpy.data.objects: other.select_set(other is o)
    bpy.context.view_layer.objects.active = o; bpy.ops.object.bake(type="AO", margin=3)   # 3 px past each island: its rim pixels get a shadow value too (unbaked ones are black: dark dashes on every seam)
    px = np.empty(TEX * TEX * 4, np.float32); img.pixels.foreach_get(px); got = px.reshape(TEX, TEX, 4)[::-1, :, 0].astype(float)
    pick = (own == k) if k > 1 else (own <= 1); ao[pick] = got[pick]; bpy.data.objects.remove(o)
ob.hide_render = False
for i in range(len(PARTS)):                                     # per part, its open surfaces stay untouched: only what is more hidden darkens
    m = done & (prt == i)
    if m.any(): ao[m] = np.clip(ao[m] / max(float(np.percentile(ao[m], 85)), 1e-6), 0, 1)
print("crevice shadows: mean", round(float(ao[done].mean()), 3), "darkest 5%", round(float(np.percentile(ao[done], 5)), 3))
strength = np.array([0.45 if nm == "band" else 0.7 for nm in PARTS])[prt]   # the band lies in its own shadow all along: lighter there, or it turns brown
shade = (1 - strength * (1 - np.clip(ao, 0, 1)))[..., None]
tint = np.where((prt == PARTS.index("strap"))[..., None], (0.25, 0.25, 0.25), (0.3, 0.24, 0.18))   # warm in the shadows; grey on the strap (it gets tinted)
col = col * (tint + (1 - tint) * shade)
print("paint against the sheet's colour, per piece:", {nm: round(float((col[done & (prt == i)].mean(0) / (np.array(PAINT[nm]) / 255)).mean()), 2) for i, nm in enumerate(PARTS)})
grow(col, done, 8); col[~done] = col[done].mean(0)             # pad the islands so no edge shows the background
pic = bpy.data.images.new("propeller-color", TEX, TEX, alpha=False); pic.colorspace_settings.name = "sRGB"
pic.pixels.foreach_set(np.concatenate([col[::-1], np.ones((TEX, TEX, 1))], -1).astype(np.float32).ravel())
pic.filepath_raw = os.path.join(OUT, "propeller-color.png"); pic.file_format = "PNG"; pic.save()

# two materials wearing the one picture: plain, and tinted the sheet's blue for the strap (the game's team tint)
for nm in ("paint", "paint-team"):
    m = bpy.data.materials.new(nm); m.use_nodes = True; nt = m.node_tree; bsdf = nt.nodes["Principled BSDF"]
    tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = pic; out = tx.outputs[0]
    if nm == "paint-team":
        mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "MULTIPLY"; mx.inputs[0].default_value = 1.0
        nt.links.new(out, mx.inputs[6]); mx.inputs[7].default_value = (*[(v / 255) ** 2.2 for v in COLOURS["strap"]], 1); out = mx.outputs[2]
    nt.links.new(out, bsdf.inputs["Base Color"]); bsdf.inputs["Roughness"].default_value = 0.7; me.materials.append(m)

# ------------------------------------------------------------------------------------------- the Roblox pieces
# --roblox=DIR: the model cut into the pieces the game moves or tints apart, each an FBX centred on its own box in
# Roblox's axes like every plane piece (tools/art/weapons.py), all wearing color.png. DIR/pieces.json says where each sits
# in the booster's own frame (studs before the body's scale; x right, y up, z back; origin the sticks' front tip).
# Once booster_preview.py has measured the spots, a second run also writes the printed-sheet skin copies of the sticks,
# strap and propeller into planes/skin-sheet/ (the skin's pattern laid on from above, the side or the back).
ROBLOX = next((a[9:] for a in ARGS if a.startswith("--roblox=")), None)
if ROBLOX and ONLY is None:
    import json, shutil
    ROBLOX = os.path.abspath(ROBLOX); os.makedirs(ROBLOX, exist_ok=True); STUDS = 2.40; ID = "boost_spool"
    FBX = dict(use_selection=True, object_types={"MESH"}, global_scale=.01, apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE",
               axis_forward="-Z", axis_up="Y", bake_space_transform=True, use_mesh_modifiers=True, use_triangles=True,
               mesh_smooth_type="FACE", add_leaf_bones=False, bake_anim=False, path_mode="STRIP", embed_textures=False)
    is_ = lambda *names: np.isin(PART, [PARTS.index(n) for n in names])
    CUTS = [("stick", is_("body") & (variant == 0), 0, {}, True), ("tape", is_("tape"), 0, {}, False),
            ("strap-L", is_("strap"), 1, dict(Region="paper"), True), ("strap-R", is_("strap"), -1, dict(Region="paper"), True),
            ("wire", is_("hook", "shaft"), 0, {}, False), ("propeller", is_("hub", "blade"), 0, dict(Role="spin"), True)]
    CUTS += [("band-" + b, variant == i, 0, dict(Role="band"), False) for i, b in enumerate(BANDS, 1)]
    old = os.path.join(ROBLOX, "pieces.json"); spots = json.load(open(old)).get("spots") if os.path.exists(old) else None
    layout = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/models/planes/skin-sheet/layout.json")))
    def sheet_uv(p, n):
        """Where a point of the plane (studs before scale) lies on a printed skin sheet, as skin_sheet.py lays it."""
        lo, hi, k = layout["bounds"]["min"], layout["bounds"]["max"], layout["k"]; axis = (1, 0, 2)[int(np.argmax(np.abs(n[[1, 0, 2]])))]
        x, y, w, h = layout["regions"][("SIDE", "TOP", "FRONT")[axis]]["rect_pixels"]
        px, py = ((x + k * (p[0] - lo[0]), y + k * (p[2] - lo[2])) if axis == 1 else (x + k * (p[1] - lo[1]), y + k * (p[2] - lo[2])) if axis == 0
                  else (x + k * (p[0] - lo[0]), y + k * (hi[1] - p[1])))
        assert 0 <= px <= 1024 and 0 <= py <= 1024, ("off the skin sheet", p); return px / 1024, 1 - py / 1024
    rows = []
    for name, keep, cut, attrs, skin in CUTS:
        b2 = bmesh.new(); b2.from_mesh(me); b2.faces.ensure_lookup_table()
        bmesh.ops.delete(b2, geom=[f for f in b2.faces if not keep[f.index]], context="FACES")
        if cut:                                                     # the strap's left or right half (free-for-all: red left, blue right)
            bmesh.ops.bisect_plane(b2, geom=b2.verts[:] + b2.edges[:] + b2.faces[:], plane_co=(0, 0, 0), plane_no=(0, cut, 0), clear_outer=True)
        for v in b2.verts: v.co = Vector((v.co.y, -v.co.x, v.co.z)) * STUDS   # Blender's plane frame: x right, y to the nose, z up
        lo = Vector([min(v.co[i] for v in b2.verts) for i in range(3)]); hi = Vector([max(v.co[i] for v in b2.verts) for i in range(3)]); c = (lo + hi) / 2
        for v in b2.verts: v.co -= c
        centre, size = [round(c.x, 4), round(c.z, 4), round(-c.y, 4)], [round(hi.x - lo.x, 4), round(hi.z - lo.z, 4), round(hi.y - lo.y, 4)]
        for copy in ([False, True] if skin and spots else [False]):
            if copy:                                                # the skin copy: the same shape, laid on the sheet where it sits on the standard body
                at = np.array(spots["body_standard"]) + centre; uvl2 = b2.loops.layers.uv.active; b2.normal_update()
                for f in b2.faces:
                    n = np.array((f.normal.x, f.normal.z, -f.normal.y))
                    for l in f.loops: l[uvl2].uv = sheet_uv(at + (l.vert.co.x, l.vert.co.z, -l.vert.co.y), n)
            m2 = bpy.data.meshes.new(name); b2.to_mesh(m2); o = bpy.data.objects.new("%s-%s" % (ID, name), m2); sc2 = bpy.context.scene; sc2.collection.objects.link(o)
            for p in m2.polygons: p.use_smooth = True
            o.modifiers.new("split", "EDGE_SPLIT").split_angle = math.radians(40)
            for other in bpy.data.objects: other.select_set(other is o)
            bpy.context.view_layer.objects.active = o
            folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/models/planes/skin-sheet") if copy else ROBLOX
            bpy.ops.export_scene.fbx(filepath=os.path.join(folder, o.name + ".fbx"), **FBX); tris = sum(len(p.vertices) - 2 for p in m2.polygons)
            bpy.data.objects.remove(o)
        row = dict(piece="%s-%s" % (ID, name), centre=centre, size=size, triangles=tris, skin=skin, **attrs)
        if name == "propeller": row.update(Pivot=centre, Axis=[0, 0, 1])   # its box is centred on the shaft: it turns about its own middle
        rows.append(row); b2.free()
    shutil.copyfile(os.path.join(OUT, "propeller-color.png"), os.path.join(ROBLOX, "color.png"))
    top = float(V[T[PART == PARTS.index("strap")]][..., 2].max()) * STUDS
    json.dump(dict(booster=ID, from_="tools/art/propeller_booster.py", studs_per_unit=STUDS, picture="color.png", top="strap", strap_top=round(top, 4),
                   hub=[0, round(SHAFT_Z * STUDS, 4), round(HUB_X * STUDS, 4)], disc_radius=round(U(160.5) * STUDS, 4), disc_half_thick=round(U(12) * STUDS, 4),
                   rest_degrees=45, pieces=rows, **({"spots": spots} if spots else {})), open(old, "w"), indent=1)
    print("ROBLOX pieces:", {r["piece"]: r["triangles"] for r in rows}, "skin copies written" if spots else "no skin copies yet (run booster_preview.py spots first)")

# ------------------------------------------------------------------------- the checks' files: one band on the model
keep =(variant == 0) | (variant == BANDS.index(BAND) + 1)
b2 = bmesh.new(); b2.from_mesh(me); b2.faces.ensure_lookup_table()
tag = b2.faces.layers.int.new("part")
for f in b2.faces: f[tag] = int(PART[f.index])
bmesh.ops.delete(b2, geom=[f for f in b2.faces if not keep[f.index]], context="FACES"); b2.faces.ensure_lookup_table()
PART = np.array([f[tag] for f in b2.faces]); b2.to_mesh(me); b2.free()
for p, k in zip(me.polygons, PART): p.material_index = int(k == PARTS.index("strap")); p.use_smooth = True
split = ob.modifiers.new("split", "EDGE_SPLIT"); split.split_angle = math.radians(40)
V = np.array([v.co[:] for v in me.vertices]); T = np.array([p.vertices[:] for p in me.polygons])
np.savez(os.path.join(OUT, "mesh.npz"), V=V, T=T, part=PART, names=np.array(PARTS), map=np.array([MAP[n] for n in PARTS]))

sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = False
sc.view_settings.view_transform = "Standard"
w = sc.world; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.75, 0.75, 1)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 2.0
sun.data.use_shadow = False                                     # the sheets are lit evenly: shadows would hide shape
sun.rotation_euler = (math.radians(35), 0, math.radians(30)); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
lo, hi = V.min(0), V.max(0); ctr = (lo + hi) / 2; size = float(max(hi - lo))
def shoot(name, d, euler):
    cam.location = Vector(ctr) + Vector(d) * size * 4; cam.rotation_euler = euler
    cam.data.type = "ORTHO"; cam.data.ortho_scale = size * 1.15
    sc.render.resolution_x, sc.render.resolution_y = 1200, 700; sc.render.filepath = os.path.join(OUT, "render-%s.png" % name)
    bpy.ops.render.render(write_still=True)
h = math.pi / 2
shoot("side", (0, -1, 0), (h, 0, 0)); shoot("top", (0, 0, 1), (0, 0, 0)); shoot("back", (1, 0, 0), (h, 0, h))
bpy.context.preferences.filepaths.save_version = 0             # no model.blend1 beside it
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "model.blend"))
print("triangles", len(T), "by part", {nm: int((PART == i).sum()) for i, nm in enumerate(PARTS)})
