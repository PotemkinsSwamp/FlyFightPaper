"""Propeller Booster (the Spool Booster's new look; Alan, 2026-12-06), built in Blender from its measured piece map
(.planning/boosters/propeller/map.json, sheet .planning/boosters/sheet-propeller.png). Every number is read off the
sheet in pixels (side view for lengths and heights, top view for widths, back view for the blade outline) and placed in
model units: 1 = the stick's length (611 px), x from the stick's front tip backwards, y across, z up from the stick's
middle height. The strap is 15 px (0.06 studs at model scale) taller than drawn: Alan OK'd it so tails 1-5 clear the top
blade with the propeller just behind the body.

    D:/Blender/blender.exe -b --factory-startup --python tools/art/propeller_booster.py -- OUT [--only=2,3] [--band=tight|medium|slack]

Writes OUT/mesh.npz and OUT/model.blend for the concept-to-blender checks (sheet_tools.py numbers, match_views.py) and
renders OUT/render-*.png. The sticks are the model's body (part 0): every close-up keeps them. `--only` builds just
those map pieces on the sticks (one module at a time); `--band` picks which of the three rubber bands is built.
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

bm = bmesh.new()
def want(name): return name == "body" or ONLY is None or MAP[name] in ONLY


def add_shell(verts, faces, name):
    """A closed shell (its own vertices) whose faces belong to part `name`."""
    vs = [bm.verts.new(v) for v in verts]
    for f in faces:
        face = bm.faces.new([vs[i] for i in f]); face.material_index = PARTS.index(name)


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
    verts, faces = [], []
    for p, n, b, r in zip(P, N, B, R):
        for k in range(sides):
            a = 2 * math.pi * k / sides; verts.append(p + (n * math.cos(a) + b * math.sin(a)) * r)
    for i in range(len(P) - 1):
        for k in range(sides):
            j = (k + 1) % sides; faces.append((i * sides + k, i * sides + j, (i + 1) * sides + j, (i + 1) * sides + k))
    faces.append(tuple(range(sides - 1, -1, -1))); last = (len(P) - 1) * sides; faces.append(tuple(last + k for k in range(sides)))
    add_shell(verts, faces, name)


def strip(path, half_w, half_t, name):
    """A flat strip (rectangular section, `half_w` across in y, `half_t` thick) along a path in the x-z plane; sharp
    folds keep their thickness (mitred)."""
    P = [Vector(p) for p in path]; verts = []
    for i, p in enumerate(P):
        d0 = (p - P[i - 1]).normalized() if i else None; d1 = (P[i + 1] - p).normalized() if i < len(P) - 1 else None
        t = ((d0 or d1) + (d1 or d0)).normalized()
        n = Vector((0, 1, 0)).cross(t).normalized()          # in the x-z plane, square to the path
        miter = 1.0 / max(0.3, n.dot(Vector((0, 1, 0)).cross(d0 or d1).normalized()))
        for sy, sn in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            verts.append(p + Vector((0, sy * half_w[i], 0)) + n * sn * half_t[i] * miter)
    faces = []
    for i in range(len(P) - 1):
        for k in range(4):
            j = (k + 1) % 4; faces.append((i * 4 + k, i * 4 + j, (i + 1) * 4 + j, (i + 1) * 4 + k))
    faces.append((3, 2, 1, 0)); e = (len(P) - 1) * 4; faces.append((e, e + 1, e + 2, e + 3))
    add_shell(verts, faces, name)


def prism(outline, z0, z1, name, bevel=0.0, segments=1):
    """An upright prism over a convex outline in the x-y plane, top and bottom edges rounded by `bevel`."""
    tmp = bmesh.new(); lo = [tmp.verts.new((x, y, z0)) for x, y in outline]; hi = [tmp.verts.new((x, y, z1)) for x, y in outline]
    n = len(outline); tmp.faces.new(lo[::-1]); tmp.faces.new(hi)
    for i in range(n):
        j = (i + 1) % n; tmp.faces.new((lo[i], lo[j], hi[j], hi[i]))
    if bevel:
        tmp.edges.ensure_lookup_table()
        ring = [e for e in tmp.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-9]
        bmesh.ops.bevel(tmp, geom=ring, offset=bevel, segments=segments, profile=0.5, affect="EDGES", clamp_overlap=True)
    verts = [v.co.copy() for v in tmp.verts]; tmp.verts.index_update()
    faces = [tuple(v.index for v in f.verts) for f in tmp.faces]; tmp.free()
    add_shell(verts, faces, name)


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
HALF_W, SEAM, THICK = 82.5, 0.6, 52.0
for side in (1, -1):
    pts = []
    for a in np.linspace(math.pi, math.pi / 2, 9):            # front quarter circle: tip on the seam -> outer edge
        pts.append((HALF_W + HALF_W * math.cos(a), max(SEAM, HALF_W * math.sin(a))))
    for a in np.linspace(math.pi / 2, 0, 9):                   # back quarter circle
        pts.append((L - HALF_W + HALF_W * math.cos(a), max(SEAM, HALF_W * math.sin(a))))
    pts = [(U(x), side * U(y)) for x, y in pts]
    if side < 0: pts = pts[::-1]
    prism(pts, Z(NY + THICK / 2), Z(NY - THICK / 2), "body", bevel=U(17), segments=3)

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
#      at the stick's back end. Tight: 9 coils as drawn (one every 60 px), straight. Medium: 5 coils, sags 14 px (0.06
#      studs). Slack: 2 coils, sags 35 px (0.15 studs).
if want("band"):
    coils, sag = {"tight": (9, 0.0), "medium": (5, 14.0), "slack": (2, 35.0)}[BAND]
    line = [(234, 253), (300, 248), (500, 248), (700, 247), (748, 240), (770, 222)]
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

# 6 -- the wire shaft: out of the stick's back end low down (14 px under the middle line), through the bead, ending in
#      a nail head 30 px across set into the bead's back (the grey disc of the back view; the side view shows none of it)
SHAFT_Z = Z(216)
if want("shaft"):
    xs, rs = (770, 790, 810, 836, 840, 845, 846.5, 847.5), (10.5, 10.5, 10.5, 10.5, 15, 15, 15, 12)
    tube([(X(x), 0, SHAFT_Z) for x in xs], [U(r) for r in rs], 12, "shaft")

# 7 -- the red bead hub: 59 px along, 60 across and up, on the shaft
HUB_X = X(820.0)
if want("hub"):
    tmp = bmesh.new(); bmesh.ops.create_uvsphere(tmp, u_segments=18, v_segments=10, radius=1.0)
    for v in tmp.verts: v.co = Vector((HUB_X + v.co.x * U(29.5), v.co.y * U(30), SHAFT_Z + v.co.z * U(30)))
    tmp.verts.index_update(); verts = [v.co.copy() for v in tmp.verts]; faces = [tuple(v.index for v in f.verts) for f in tmp.faces]; tmp.free()
    add_shell(verts, faces, "hub")

# 8 -- the blades: red paddles straight up and down, narrow at the hub, widest near the round tip (back view's outline),
#      10 px thick, turned 10 degrees; roots sunk into the bead
if want("blade"):
    tip = [(122 + 38.5 * math.cos(math.radians(a)), max(0.01, 38.5 * math.sin(math.radians(a)))) for a in (75, 60, 45, 30, 15, 0)]
    R = [20, 45, 70, 95, 115, 122] + [p[0] for p in tip]        # widest at 122 px, then a round tip (radius 38.5)
    HW = [19, 20, 25, 33, 38, 38.5] + [p[1] for p in tip]
    r = np.array([p[0] for p in catmull(list(zip(R, HW)), 4)]); hw = np.array([p[1] for p in catmull(list(zip(R, HW)), 4)])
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
        add_shell(verts, faces, "blade")

# ---------------------------------------------------------------------------------------- one mesh, the checks' files
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=bm.faces)
me = bpy.data.meshes.new("propeller"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True                       # sharp folds and plate edges stay sharp: edge split below
for nm in PARTS:
    m = bpy.data.materials.new(nm); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*[(c / 255) ** 2.2 for c in COLOURS[nm]], 1)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.7; me.materials.append(m)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
ob = bpy.data.objects.new("propeller", me); bpy.context.scene.collection.objects.link(ob)
split = ob.modifiers.new("split", "EDGE_SPLIT"); split.split_angle = math.radians(40)
V = np.array([v.co[:] for v in me.vertices]); T = np.array([p.vertices[:] for p in me.polygons])
np.savez(os.path.join(OUT, "mesh.npz"), V=V, T=T, part=np.array([p.material_index for p in me.polygons]),
         names=np.array(PARTS), map=np.array([MAP[n] for n in PARTS]))

sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = False
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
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
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "model.blend"))
print("triangles", len(T), "by part", {nm: int((np.array([p.material_index for p in me.polygons]) == i).sum()) for i, nm in enumerate(PARTS)})
