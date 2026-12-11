"""Noob Blade sword-craft, built from the numbers read off idea-4-noob-blade.png (map.json beside this file).

    blender -b --python build.py -- ROUND_FOLDER [--only blade|guard|horns|handle] [--noob] [--views three_quarter,rear,chase,under,from_tip]

Shape from the concept; colours from the real 2008 sword (refs/ref-4-sword.jpg): plain paint, no metal, soft smudges.

Units: 1 = the wing slab's span (tip to tip without the horns). Blender axes: +Y nose, +X the craft's right, +Z up;
origin where the blade's line crosses the wings' line, on the middle plane. Every piece is its own closed object named
after its map number. Writes ROUND/model.blend, ROUND/numbers.txt and one PNG per view (see-through background, the
concept's own frame and scale for three_quarter and rear, so picture and model line up pixel for pixel).
"""
import bpy, bmesh, sys, os, math, json
import numpy as np
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
ROUND = os.path.abspath(argv[0]); os.makedirs(ROUND, exist_ok=True)
opt = lambda k, d=None: argv[argv.index(k) + 1] if k in argv else d
ONLY, NOOB, VIEWS = opt("--only"), "--noob" in argv, opt("--views", "three_quarter,rear").split(",")
HERE = os.path.dirname(os.path.abspath(__file__))
MAP = json.load(open(os.path.join(HERE, "map.json"), encoding="utf-8"))
S_PX = 1542.0                                    # one unit in three_quarter pixels (cards are in these)

# ------------------------------------------------------------------ the numbers (shares of the slab span)
# Origin: on the blade's line, level with the middle of the two stud rows (the camera fit's origin), on the middle plane.
BLADE = dict(root=0.09, back=0.05, tip=0.805, half_w=0.128, half_t=0.03, shoulder=(0.5, 0.6))
EDGE = dict(start=0.325, inset=0.004, out=0.005, half_t=0.004)   # Alan, 2026-12-10: the sharpened edge is a thin steel line, not a white stripe
GUARD = dict(notch=0.09, spike_x=0.086, spike_y=0.32, lead=0.05, flare=((0.07, 0.035), (0.136, 0.25)), back=-0.058,
             t=0.012, lip=(0.05, 0.011, 0.003), lean=0.8, deck_front=(0.058, 0.05), back_face=0.005, bevel_f=0.022, bevel_b=0.008,
             stations=[0, 0.03, 0.06, 0.086, 0.105, 0.12, 0.14, 0.17, 0.21, 0.26, 0.32, 0.4, 0.445])
STUD = dict(side=0.031, high=0.007, sunk=0.0015, first=0.090, pitch=0.047, n=8, rows=(-0.019, 0.031))
HORN = dict(start=0.44, centre_z=0.068, radius=0.068, a0=-90, a1=64, rings=12, bulge=0.0, back=0.8, taper=1.25, thin=1.25)
BOSS = dict(front=0.045, side=0.07, back=-0.05, rise=0.03, sunk=0.003)
HANDLE = dict(collar=[(-0.02, 0.03), (-0.062, 0.054), (-0.105, 0.054)], grip_start=-0.10, ring=(0.028, 0.010, 0.050, 0.037), rings=5,
              pommel=[(0.004, 0.042), (-0.022, 0.072), (-0.075, 0.072), (-0.115, 0.046)], glow=(0.043, 0.011))   # pommel: from the grip's end
# Measured on ref-4-sword.jpg (dark / mid / light): yellow 146,97,9 / 189,139,9 / 251,208,11; grip 61,56,53 / 167,158,145;
# blade 34,37,42 / 60,55,49 / 91,81,65.
COL = dict(yellow=(255, 214, 12), blade=(90, 68, 58), blade_edge=(36, 39, 46), grip=(72, 68, 58), grip_ring=(172, 164, 152), edge=(128, 131, 138), glow=(255, 232, 186),
           noob_yellow=(245, 205, 48), noob_blue=(13, 105, 172), noob_green=(164, 189, 71))

lerp = lambda a, b, k: a + (b - a) * max(0.0, min(1.0, k))


# ------------------------------------------------------------------ mesh helpers
def make(name, verts, faces, mat):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces); me.validate(); me.update()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); me.materials.append(MATS[mat]); return ob


def soften(ob, degrees=32):
    """Smooth shading across gentle bends, hard edges kept: curved bevels read as one face, not as triangles."""
    bm = bmesh.new(); bm.from_mesh(ob.data)
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(degrees)
    bm.to_mesh(ob.data); bm.free(); return ob


def loft(rings, cap0=True, cap1=True):
    """Rings of equal point count -> verts, quads, and a flat cap (fan) on each open end."""
    n = len(rings[0]); V = [p for r in rings for p in r]; F = []
    for i in range(len(rings) - 1):
        for j in range(n): F.append((i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j))
    if cap0: F.append(tuple(range(n)))
    if cap1: F.append(tuple((len(rings) - 1) * n + j for j in range(n))[::-1])
    return V, F


def to_point(rings, point):
    """Loft that ends in one point."""
    V, F = loft(rings, True, False); n = len(rings[0]); b = (len(rings) - 1) * n; V.append(point)
    F += [(b + j, b + (j + 1) % n, len(V) - 1) for j in range(n)]; return V, F


def box(c, size):
    (cx, cy, cz), (sx, sy, sz) = c, size
    V = [(cx + i * sx / 2, cy + j * sy / 2, cz + k * sz / 2) for k in (-1, 1) for j in (-1, 1) for i in (-1, 1)]
    return V, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]


def lathe(profile, sides=8, phase=22.5):
    """Profile [(y, radius), ...] spun round the Y axis: flat on top at phase 22.5."""
    ring = lambda y, r: [(r * math.sin(math.radians(phase + 360 * k / sides)), y, r * math.cos(math.radians(phase + 360 * k / sides))) for k in range(sides)]
    return loft([ring(y, r) for y, r in profile])


# ------------------------------------------------------------------ shapes
def blade_wt(y):
    k = (BLADE["tip"] - y) / (BLADE["tip"] - BLADE["root"])
    return BLADE["half_w"] * k, BLADE["half_t"] * k


def blade():
    sx, sz = BLADE["shoulder"]
    def ring(y, ridge=1.0, shoulder=1.0, pinch=1.0):
        w, h = blade_wt(y); h = min(h, ridge); s = min(sz * h, shoulder); x = sx * w * pinch
        return [(-w, y, 0), (-x, y, s), (0, y, h), (x, y, s), (w, y, 0), (x, y, -s), (0, y, -h), (-x, y, -s)]
    # Inside the guard the blade stays lower than the deck: the ridge until the lip's notch covers it, the shoulders
    # (pulled in toward the ridge there) until the lip's arms do. So it never pokes through the guard, top or underneath.
    low = GUARD["t"] - 0.003
    return to_point([ring(BLADE["back"], ridge=low - 0.001), ring(BLADE["root"] - 0.008, ridge=low), ring(BLADE["root"] + 0.03, shoulder=low, pinch=0.6), ring(0.27)], (0, BLADE["tip"], 0))


def edge(side):
    def ring(y):
        w, _ = blade_wt(y); k = max(0.3, (BLADE["tip"] - y) / (BLADE["tip"] - BLADE["root"])) ** 0.5
        return [(side * (w - EDGE["inset"] * k), y, EDGE["half_t"] * k), (side * (w + EDGE["out"] * k), y, 0), (side * (w - EDGE["inset"] * k), y, -EDGE["half_t"] * k)]
    ys = [EDGE["start"], 0.45, 0.6, 0.72, 0.775]
    return to_point([ring(y) for y in ys], (0, BLADE["tip"] + 0.006, 0))


def guard_front(x):
    g = GUARD; x = abs(x)
    if x <= g["spike_x"]: return lerp(g["notch"], g["spike_y"], x / g["spike_x"])
    return g["lead"] + sum(a * math.exp(-(x - g["spike_x"]) / k) for a, k in g["flare"])


def guard_back(x): return GUARD["back"]
def guard_lip(x):
    a, b, c = GUARD["lip"]; x = abs(x)
    return lerp(a, b, x / GUARD["spike_x"]) if x <= GUARD["spike_x"] else lerp(b, c, (x - GUARD["spike_x"]) / 0.06)
def guard_crest(x): return guard_front(x) - GUARD["lean"] * max(guard_lip(x), 0.004)      # the lip's top edge, set back: its front face leans
def guard_top_front(x): a, k = GUARD["deck_front"]; return min(guard_crest(x) - GUARD["bevel_f"], a + k * max(0.0, 0.45 - abs(x)))


def slab_ring(x, scale=1.0, lift=(0, 0), tilt=0.0, about=0.5, thin=1.0):
    """The wing's six-sided section at span x. For the horn: scaled round its middle, lifted, and tilted (degrees)."""
    f, b, tf, t, lip, e, cr = guard_front(x), guard_back(x), guard_top_front(x), GUARD["t"], guard_lip(x), GUARD["back_face"], guard_crest(x)
    mid = lerp(f, b, about); n = 0.003
    pts = [(b, e), (b + GUARD["bevel_b"], t), (tf, t), (cr, lip), (f, n), (f, -n), (cr, -lip), (tf, -t), (b + GUARD["bevel_b"], -t), (b, -e)]
    c, s = math.cos(math.radians(tilt)), math.sin(math.radians(tilt)); sign = 1 if x >= 0 else -1; out = []
    for y, z in pts:
        y, z = mid + (y - mid) * scale, z * scale * thin
        out.append((x + lift[0] * sign - sign * z * s, y, lift[1] + z * c))
    return out


def guard():
    xs = GUARD["stations"]; xs = [-x for x in xs[:0:-1]] + xs
    return loft([slab_ring(x) for x in xs])


def boss(sign):
    """The raised faceted diamond on the guard's middle, behind the lip (one on top, one underneath)."""
    z0 = sign * (GUARD["t"] - BOSS["sunk"]); z1 = sign * (GUARD["t"] + BOSS["rise"]); mid = (BOSS["front"] + BOSS["back"]) / 2
    V = [(0, BOSS["front"], z0), (BOSS["side"], mid, z0), (0, BOSS["back"], z0), (-BOSS["side"], mid, z0), (0, mid + 0.012, z1), (0, mid - 0.012, z1)]
    return V, [(0, 1, 4), (1, 5, 4), (1, 2, 5), (2, 3, 5), (3, 4, 5), (3, 0, 4), (0, 3, 2, 1)]


def stud_spots():
    return [(side * (STUD["first"] + i * STUD["pitch"]), r, face) for side in (-1, 1) for face in (1, -1) for r in STUD["rows"] for i in range(STUD["n"])]


def horn(side):
    h = HORN; rings = []; x0 = h["start"]
    for i in range(h["rings"]):
        s = i / (h["rings"] - 1); a = math.radians(lerp(h["a0"], h["a1"], s))
        bulge = 1 + h["bulge"] * math.sin(math.pi * min(1.0, s / 0.55)) * (1 - s)
        scale = (1 - s ** h["taper"]) * bulge if i < h["rings"] - 1 else 0.0
        lift = (h["radius"] * math.cos(a), h["centre_z"] + h["radius"] * math.sin(a))
        rings.append(slab_ring(side * x0, scale=max(scale, 1e-4), lift=lift, tilt=math.degrees(a) + 90, about=lerp(0.5, h["back"], s), thin=lerp(1.0, h["thin"], s * 2.5)))
    tip = rings.pop(); V, F = to_point(rings, tip[0]); return V, F


def grip_profile():
    w_ring, w_gap, r_ring, r_gap = HANDLE["ring"]; y = HANDLE["grip_start"]; p = [(y, r_gap)]
    for _ in range(HANDLE["rings"]):
        p += [(y - w_gap * 0.5, r_ring), (y - w_gap * 0.5 - w_ring, r_ring), (y - w_gap - w_ring, r_gap)]; y -= w_gap + w_ring
    return p


def noob(parts):
    """Stand-in for Roblox's blocky body, lying on the guard as in the big view. Preview only: never exported."""
    u = 0.05; Y = Vector((0, 1, 0))
    def limb(name, start, d, size, mat, shape=None):
        d = Vector(d).normalized(); V, F = shape or box((0, 0, 0), [k * u for k in size]); ob = make(name, V, F, mat)
        ob.rotation_euler = Y.rotation_difference(d).to_euler(); ob.location = Vector(start) + d * size[1] * u / 2; parts.append(ob); return ob
    axis = Vector((0, 0.966, 0.259)); mid = Vector((0, -0.07, 0.088))
    limb("noob_torso", mid - axis * u, axis, (2, 2, 1), "noob_blue")
    n = 16; r, hgt = 0.62 * u, 1.15 * u
    ring = lambda y, k: [(k * r * math.cos(2 * math.pi * i / n), y, k * r * math.sin(2 * math.pi * i / n)) for i in range(n)]
    head = limb("noob_head", mid + axis * u * 0.95 + Vector((0, 0.004, 0.022)), (0, 0.64, 0.77), (1.2, 1.15, 1.2), "noob_yellow",
                loft([ring(-hgt / 2, 0.8), ring(-hgt / 2 + 0.12 * hgt, 1), ring(hgt / 2 - 0.12 * hgt, 1), ring(hgt / 2, 0.8)]))
    soften(head, 50)
    for sx in (-1, 1):
        limb("noob_arm", mid + axis * u * 0.75 + Vector((sx * 1.5 * u, 0, 0)), (sx * 0.12, 0.85, -0.5), (1, 2, 1), "noob_yellow")
        limb("noob_leg", mid - axis * u + Vector((sx * 0.55 * u, 0, -0.005)), (sx * 0.55, -0.6, -0.58), (1, 2, 1), "noob_green")


# ------------------------------------------------------------------ scene
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene; MATS = {}
srgb = lambda c: ((c / 255 + 0.055) / 1.055) ** 2.4 if c / 255 > 0.04045 else c / 255 / 12.92
GLOW = (1.6, 0.45)                                # strength, how solid. Alan, 2026-12-10: the glow is subtle (it was 6, fully solid)
SMUDGE = dict(yellow=((160, 90, 6), (1.7, 3.4, 3.4), (0.3, 0.74)), blade=((48, 45, 45), (5.5, 1.6, 5.5), (0.38, 0.7)))   # second colour, blotch size on X/Y/Z (small = stretched that way), how much
for name, rgb in COL.items():
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    lin = [srgb(c) for c in rgb] + [1]
    b.inputs["Base Color"].default_value = lin
    b.inputs["Metallic"].default_value = 0; b.inputs["Roughness"].default_value = 0.7; b.inputs["Specular IOR Level"].default_value = 0
    if name in SMUDGE:                              # the old sword's painted look: soft blotches of a second colour, stretched along the blade
        rgb2, scale, (lo, hi) = SMUDGE[name]; nt = m.node_tree
        tc, mp, no, rp, mx = (nt.nodes.new(k) for k in ("ShaderNodeTexCoord", "ShaderNodeMapping", "ShaderNodeTexNoise", "ShaderNodeValToRGB", "ShaderNodeMix"))
        mp.inputs["Scale"].default_value = scale; no.inputs["Detail"].default_value = 0.6
        rp.color_ramp.elements[0].position = lo; rp.color_ramp.elements[1].position = hi
        mx.data_type = "RGBA"; mx.inputs[6].default_value = lin; mx.inputs[7].default_value = [srgb(c) for c in rgb2] + [1]
        for a, c in [(tc.outputs["Object"], mp.inputs["Vector"]), (mp.outputs["Vector"], no.inputs["Vector"]), (no.outputs[0], rp.inputs["Fac"]),
                     (rp.outputs["Color"], mx.inputs[0]), (mx.outputs[2], b.inputs["Base Color"])]: nt.links.new(a, c)
        if name == "blade":                         # how far across the blade (0 ridge, 1 edge), wobbled by the same blotches
            def math_node(op, *ins):
                n = nt.nodes.new("ShaderNodeMath"); n.operation = op
                for i, v in enumerate(ins): nt.links.new(v, n.inputs[i]) if hasattr(v, "node") else setattr(n.inputs[i], "default_value", v)
                return n.outputs[0]
            xyz = nt.nodes.new("ShaderNodeSeparateXYZ"); nt.links.new(tc.outputs["Object"], xyz.inputs[0])
            half = math_node("MULTIPLY", math_node("SUBTRACT", BLADE["tip"], xyz.outputs["Y"]), BLADE["half_w"] / (BLADE["tip"] - BLADE["root"]))
            across = math_node("ADD", math_node("DIVIDE", math_node("ABSOLUTE", xyz.outputs["X"]), math_node("MAXIMUM", half, 0.004)), math_node("MULTIPLY_ADD", no.outputs[0], 0.7, -0.35))
            rp2, mx2 = nt.nodes.new("ShaderNodeValToRGB"), nt.nodes.new("ShaderNodeMix"); rp2.color_ramp.elements[0].position = 0.3; rp2.color_ramp.elements[1].position = 0.85
            mx2.data_type = "RGBA"; mx2.inputs[7].default_value = [srgb(c) for c in COL["blade_edge"]] + [1]
            for a, c in [(across, rp2.inputs["Fac"]), (rp2.outputs["Color"], mx2.inputs[0]), (mx.outputs[2], mx2.inputs[6]), (mx2.outputs[2], b.inputs["Base Color"])]: nt.links.new(a, c)
    if name == "glow": b.inputs["Emission Color"].default_value = lin; b.inputs["Emission Strength"].default_value = GLOW[0]; b.inputs["Alpha"].default_value = GLOW[1]; b.inputs["Base Color"].default_value = (0, 0, 0, 1)
    MATS[name] = m

PIECES = {}                                       # map id -> objects
def add(pid, name, shape, mat): ob = make("p%02d_%s" % (pid, name), shape[0], shape[1], mat); PIECES.setdefault(pid, []).append(ob); return ob

add(1, "blade", blade(), "blade")
for s in (-1, 1): add(2, "edge", edge(s), "edge")
soften(add(3, "guard_centre_and_wings", guard(), "yellow"), 9)
for sgn in (1, -1): add(3, "boss", boss(sgn), "yellow")
for x, y, face in stud_spots():
    z = face * (GUARD["t"] + STUD["high"] / 2 - STUD["sunk"] / 2)
    add(6, "stud", box((x, y, z), (STUD["side"], STUD["side"], STUD["high"] + STUD["sunk"])), "yellow")
for s in (-1, 1): soften(add(5, "horn", horn(s), "yellow"))
add(7, "collar", lathe(HANDLE["collar"]), "grip")
gr = add(8, "grip", lathe(grip_profile()), "grip"); gr.data.materials.append(MATS["grip_ring"])
for i in range(3 * HANDLE["rings"]):             # the real grip: dark rings with a thin light line in each groove
    if i % 3 != 1:
        for k in range(8): gr.data.polygons[i * 8 + k].material_index = 1
grip_end = grip_profile()[-1][0]; pommel = [(grip_end + y, r) for y, r in HANDLE["pommel"]]
add(9, "pommel", lathe(pommel), "yellow")
gy, gr = pommel[-1][0], HANDLE["glow"][0]
add(10, "glow_face", lathe([(gy + 0.004, gr), (gy - 0.002, gr), (gy - HANDLE["glow"][1], gr * 0.45)]), "glow")
# Pieces 3 and 4 are one closed shell (centre block running into both wings): the map's wing slab is measured on it.
PIECES[4] = PIECES[3][:1]

extras = []
if NOOB: noob(extras)

# ------------------------------------------------------------------ numbers against the cards
lines = []; tris = 0
for pid in sorted(PIECES):
    obs = PIECES[pid]; ob = obs[0]; co = [ob.matrix_world @ v.co for v in ob.data.vertices]
    if pid == 4: co = [c for c in co if c.x > 0.16]
    P = np.array(co); P = P - P.mean(0); ax = np.linalg.eigh(P.T @ P)[1]; Q = P @ ax
    d = sorted((Q.max(0) - Q.min(0)).tolist(), reverse=True)
    card = next(p for p in MAP["pieces"] if p["id"] == pid); want = sorted([k / S_PX for k in card["size"]], reverse=True)
    if pid != 4: tris += sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in obs)
    off = ["%s %.0f%%" % (n, 100 * (a / b - 1)) for n, a, b in zip(("long", "wide", "thick"), d, want) if abs(a / b - 1) > 0.20]
    lines.append("piece %2d x%-2d built %.3f %.3f %.3f  card %.3f %.3f %.3f  %s" % (pid, len(obs) if pid not in (3, 4) else (1 if pid == 3 else 2), *d, *want, "OFF: " + ", ".join(off) if off else "ok"))
allco = [o.matrix_world @ v.co for obs in PIECES.values() for o in obs for v in o.data.vertices]
lines.append("whole: span %.3f  length %.3f  height %.3f  triangles %d" % tuple([max(c[i] for c in allco) - min(c[i] for c in allco) for i in range(3)] + [tris]))
open(os.path.join(ROUND, "numbers.txt"), "w").write("\n".join(lines)); print("\n".join(lines))

if ONLY:
    keep = set(MAP["modules"][ONLY]["pieces"])
    for pid, obs in PIECES.items():
        for o in obs: o.hide_render = pid not in keep and not (pid == 4 and 3 in keep)

# ------------------------------------------------------------------ light and cameras
sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.cycles.glossy_bounces = 2
sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"
sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"
w = bpy.data.worlds.new("sky"); sc.world = w; w.use_nodes = True; nt = w.node_tree; bg = nt.nodes["Background"]
bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.45
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.data.energy = 2.2; sun.data.angle = 0.3
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_start = 0.01; cam.data.clip_end = 100


def ortho(right, up, at_px, px_per_unit, size):
    """Orthographic camera whose picture has the origin at at_px and px_per_unit pixels a unit."""
    R, U = Vector(right).normalized(), Vector(up).normalized(); B = R.cross(U); W, H = size
    cam.data.shift_x = cam.data.shift_y = 0; cam.data.type = "ORTHO"; cam.data.ortho_scale = max(W, H) / px_per_unit; sc.render.resolution_x, sc.render.resolution_y = W, H
    centre = R * ((W / 2 - at_px[0]) / px_per_unit) + U * ((at_px[1] - H / 2) / px_per_unit)
    m = Matrix((R, U, B)).transposed().to_4x4(); m.translation = centre + B * 20; cam.matrix_world = m
    sun.rotation_euler = (m.to_3x3() @ Matrix.Rotation(math.radians(-38), 3, "X") @ Matrix.Rotation(math.radians(-30), 3, "Y")).to_euler()


def fitted(size):
    """The big view's own camera (measure/camera_fit.py): the fit's ground is the stud deck, so lift it by the deck's height."""
    c = json.load(open(os.path.join(HERE, "measure", "camera.json"))); from mathutils import Vector as V
    rv = V(c["rotvec"]); rot = Matrix.Rotation(rv.length, 3, rv.normalized())          # world -> camera
    m = rot.transposed().to_4x4(); m.translation = V(c["at"]) + V((0, 0, GUARD["t"])); cam.matrix_world = m
    cam.data.type = "PERSP"; cam.data.sensor_fit = "HORIZONTAL"; cam.data.sensor_width = 36; cam.data.lens = c["focal_px"] * 36 / size[0]; cam.data.shift_x = cam.data.shift_y = 0
    sc.render.resolution_x, sc.render.resolution_y = size
    sun.rotation_euler = (m.to_3x3() @ Matrix.Rotation(math.radians(-38), 3, "X") @ Matrix.Rotation(math.radians(-30), 3, "Y")).to_euler()


def persp(eye, target, lens, size, shift=(0, 0)):
    cam.data.type = "PERSP"; cam.data.sensor_fit = "HORIZONTAL"; cam.data.lens = lens; sc.render.resolution_x, sc.render.resolution_y = size
    cam.data.shift_x, cam.data.shift_y = shift
    d = Vector(target) - Vector(eye); cam.matrix_world = Matrix.Translation(eye) @ d.to_track_quat("-Z", "Y").to_matrix().to_4x4()
    sun.rotation_euler = (math.radians(40), 0, math.radians(150))


CAMS = {
    "three_quarter": lambda: fitted((1672, 941)),
    "rear": lambda: persp((0, -2.03, 0.96), (0, -0.05, 0), 25.6, (1672, 941), (-0.2805, 0.107)),
    "chase": lambda: persp((0, -1.75, 0.82), (0, 0.25, 0.02), 50, (1280, 720)),
    "under": lambda: (persp((0.9, 1.3, -0.75), (0, 0.2, 0), 50, (1280, 720)), setattr(sun, "rotation_euler", (math.radians(215), 0, math.radians(150)))),   # lit from below: a look at the paint
    "from_tip": lambda: persp((0.55, 1.25, 0.85), (0.02, 0.22, 0), 42, (1280, 1170)),      # the angle of ref-4-sword.jpg: past the tip, looking back at the hilt
    "side": lambda: ortho((0, -1, 0), (0, 0, 1), (300, 360), 800, (1280, 720)),
    "top": lambda: ortho((1, 0, 0), (0, 1, 0), (640, 560), 560, (1280, 720)),
}
for v in VIEWS:
    CAMS[v](); sc.render.filepath = os.path.join(ROUND, "view-%s%s.png" % (v, "-" + ONLY if ONLY else "")); bpy.ops.render.render(write_still=True)
    if not ONLY:                          # the glow pieces alone, everything else masking them: compose.py makes the halo from it
        solid = [o for o in sc.objects if o.type == "MESH" and o.data.materials[0].name != "glow"]
        for o in solid: o.is_holdout = True
        sc.cycles.samples = 8; sc.render.filepath = os.path.join(ROUND, "glow-%s.png" % v); bpy.ops.render.render(write_still=True); sc.cycles.samples = 48
        for o in solid: o.is_holdout = False
if not ONLY: bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROUND, "model.blend"))
print("DONE", ROUND)
