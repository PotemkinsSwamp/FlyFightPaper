"""New trail pieces for the Mech, Bumblebee and Leaves trails, built apart from tools/art/trail_pieces.py while Codex
works in that file (move them in when the trails go into the game).
    blender -b --factory-startup --python .planning/skins/trails/pieces/build.py
        -> <piece>.fbx beside this file and pieces-for-alan.png (close-ups, then the pieces at trail size)
Each piece is about 1 stud across like every trail piece. Bolt, nut and leaf are one plain shape: the game gives the
colour. The two flowers carry their petal and centre colours in the mesh (corner colours)."""
import math, bpy, bmesh
from pathlib import Path
from mathutils import Vector, Matrix

HERE = Path(__file__).resolve().parent

def prism(bm, pts, z0, z1):                       # a closed prism from a flat outline (counter-clockwise)
    lo = [bm.verts.new((x, y, z0)) for x, y in pts]; hi = [bm.verts.new((x, y, z1)) for x, y in pts]
    n = len(pts)
    for i in range(n): bm.faces.new((lo[i], lo[(i + 1) % n], hi[(i + 1) % n], hi[i]))
    bm.faces.new(list(reversed(lo))); bm.faces.new(hi)

def circle(r, n, turn=0.0):
    return [(r * math.cos(turn + i * math.tau / n), r * math.sin(turn + i * math.tau / n)) for i in range(n)]

def hex_pts(r, per_edge=1):                       # a hexagon, optionally with extra points along each edge
    corners = circle(r, 6, math.pi / 6); out = []
    for i in range(6):
        a, b = Vector(corners[i]), Vector(corners[(i + 1) % 6])
        out += [tuple(a.lerp(b, k / per_edge)) for k in range(per_edge)]
    return out

def screw_bolt(bm):                               # hex head, a round shaft with three thread ridges; lies along x
    prism(bm, hex_pts(0.21), 0.0, 0.14)                       # head
    z = 0.14
    for k, (r, h) in enumerate([(0.085, 0.16)] + [(0.105, 0.06), (0.085, 0.10)] * 2 + [(0.085, 0.12)]):
        prism(bm, circle(r, 6), z, z + h); z += h
    bmesh.ops.transform(bm, matrix=Matrix.Rotation(math.pi / 2, 4, "Y"), verts=bm.verts)
    bmesh.ops.translate(bm, vec=(-z / 2 + 0.07, 0, 0), verts=bm.verts)
    bmesh.ops.scale(bm, vec=(1 / z,) * 3, verts=bm.verts)     # 1 stud long

def nut(bm):                                      # a hex nut with a round hole, 1 stud across the corners
    outer, inner, t = hex_pts(0.5, 2), circle(0.26, 12, math.pi / 6), 0.18
    ring = {}
    for z in (-t, t):
        ring[z] = ([bm.verts.new((x, y, z)) for x, y in outer], [bm.verts.new((x, y, z)) for x, y in inner])
    n = 12
    for i in range(n):
        j = (i + 1) % n
        (oa, ia), (ob, ib) = ring[-t], ring[t]
        bm.faces.new((oa[i], oa[j], ob[j], ob[i]))            # outside walls
        bm.faces.new((ia[j], ia[i], ib[i], ib[j]))            # hole wall
        bm.faces.new((ob[i], ob[j], ib[j], ib[i]))            # top
        bm.faces.new((oa[j], oa[i], ia[i], ia[j]))            # bottom

def leaf(bm):                                     # a pointed leaf creased down its middle, gently curved, with a stalk
    xs = (-0.5, -0.36, -0.2, 0.0, 0.2, 0.36, 0.5); ws = (0, 0.13, 0.2, 0.22, 0.17, 0.09, 0)
    lift = lambda x: 0.22 * (x + 0.1) ** 2
    mid = [bm.verts.new((x, 0, lift(x))) for x in xs]
    for side in (1, -1):
        edge = [mid[i] if w == 0 else bm.verts.new((x, side * w, lift(x) + 0.35 * w)) for i, (x, w) in enumerate(zip(xs, ws))]
        for i in range(len(xs) - 1):
            f = list(dict.fromkeys((mid[i], mid[i + 1], edge[i + 1], edge[i])))
            bm.faces.new(f if side == 1 else list(reversed(f)))
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.025)
    s0, s1 = Vector((-0.5, 0, lift(-0.5))), Vector((-0.66, 0, lift(-0.5) - 0.03))    # stalk
    a = [bm.verts.new(s0 + Vector(o)) for o in ((0, .018, .018), (0, -.018, .018), (0, -.018, -.018), (0, .018, -.018))]
    b = [bm.verts.new(s1 + Vector(o)) for o in ((0, .014, .014), (0, -.014, .014), (0, -.014, -.014), (0, .014, -.014))]
    for i in range(4): bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    bm.faces.new(list(reversed(a))); bm.faces.new(b)
    bmesh.ops.translate(bm, vec=(0.08, 0, 0), verts=bm.verts)

def flower(bm, petals, length, width, cup):       # flat-faced flower facing +z: cupped petals round a domed centre
    for k in range(petals):
        a = k * math.tau / petals; d, s = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
        ts, ws = (0.08, 0.45, 0.85, 1.0), (0.3, 1.0, 0.8, 0.0)
        mid = [bm.verts.new(d * (length * t) + Vector((0, 0, cup * t * t))) for t in ts]
        rows = []
        for sgn in (1, -1):
            rows.append([mid[i] if w == 0 else bm.verts.new(d * (length * t) + s * (sgn * width * w / 2) + Vector((0, 0, cup * t * t + 0.03 * w)))
                         for i, (t, w) in enumerate(zip(ts, ws))])
        for sgn, row in zip((1, -1), rows):
            for i in range(len(ts) - 1):
                f = list(dict.fromkeys((mid[i], row[i], row[i + 1], mid[i + 1])))
                bm.faces.new(f if sgn == -1 else list(reversed(f)))
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.03)
    before = set(bm.faces)
    bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=4, radius=0.13)
    for v in {v for f in set(bm.faces) - before for v in f.verts}: v.co.z = v.co.z * 0.55 + 0.04
    for f in set(bm.faces) - before: f.material_index = 1

def coin(bm, n=20):                              # a gold coin: raised rim, sunken face, ridged edge; faces up z
    prof = [(0.36, 0.045), (0.37, 0.07), (0.455, 0.07), (0.5, 0.045)]          # (radius, height) from the face out
    rings = []
    for r, z in prof + [(r, -z) for r, z in reversed(prof)]:
        edge = r == 0.5
        rings.append([bm.verts.new(((r - (0.012 if edge and i % 2 else 0)) * math.cos(i * math.tau / n),
                                    (r - (0.012 if edge and i % 2 else 0)) * math.sin(i * math.tau / n), z)) for i in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for ring, z in ((rings[0], 0.045), (rings[-1], -0.045)):                 # the two sunken faces
        c = bm.verts.new((0, 0, z * 0.9))
        for i in range(n): bm.faces.new((c, ring[(i + 1) % n], ring[i]) if z > 0 else (c, ring[i], ring[(i + 1) % n]))

def x_mark(bm):                                  # the treasure map's red X: two flat painted strokes, lying flat
    for a in (math.pi / 4, -math.pi / 4):
        before = set(bm.verts)
        prism(bm, [(-0.5, -0.09), (0.5, -0.09), (0.5, 0.09), (-0.5, 0.09)], -0.02 if a > 0 else 0.0, 0.0 if a > 0 else 0.02)
        bmesh.ops.rotate(bm, verts=list(set(bm.verts) - before), cent=(0, 0, 0), matrix=Matrix.Rotation(a, 3, "Z"))

def heart(bm):                                    # the doodle heart: the game's own folded heart from trail_pieces.py
    import sys; sys.path.insert(0, str(HERE.parents[3] / "tools/art")); import trail_pieces
    trail_pieces.heart(bm)

def daisy(bm): flower(bm, 8, 0.5, 0.15, 0.10)
def blossom(bm): flower(bm, 5, 0.5, 0.36, 0.14)

PIECES = [  # name, builder, render colours (petal or plain, centre), plain shape?
    ("screw_bolt", screw_bolt, [(0.62, 0.64, 0.68)], True),
    ("nut", nut, [(0.62, 0.64, 0.68)], True),
    ("leaf", leaf, [(0.30, 0.62, 0.20)], True),
    ("coin", coin, [(1.0, 0.76, 0.22)], True),
    ("x_mark", x_mark, [(0.82, 0.16, 0.12)], True),
    ("heart", heart, [(0.33, 0.33, 0.36)], True),
    ("daisy", daisy, [(0.97, 0.97, 0.95), (1.0, 0.80, 0.15)], False),
    ("blossom", blossom, [(1.0, 0.62, 0.78), (1.0, 0.85, 0.25)], False),
]

def mat(rgb):
    m = bpy.data.materials.new("m"); m.diffuse_color = (*rgb, 1); return m

sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
meshes = {}
for name, build, cols, plain in PIECES:
    bm = bmesh.new(); build(bm); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    if not plain:                                  # colours in the mesh for the game
        paint = me.color_attributes.new(name="Color", type="BYTE_COLOR", domain="CORNER")
        for f in me.polygons:
            for li in f.loop_indices: paint.data[li].color_srgb = (*cols[min(f.material_index, len(cols) - 1)], 1)
    for c in cols: me.materials.append(mat(c))
    meshes[name] = me
    one = bpy.data.objects.new(name, me); sc.collection.objects.link(one)
    for o in bpy.data.objects: o.select_set(o is one)
    bpy.ops.export_scene.fbx(filepath=str(HERE / (name + ".fbx")), use_selection=True, object_types={"MESH"}, mesh_smooth_type="FACE")
    bpy.data.objects.remove(one)
    print(name, sum(len(p.vertices) - 2 for p in me.polygons), "triangles")

# Review sheet: each piece from four sides, then every piece small, as it shows in a trail.
views = [(0.0, 0.0, 0.0), (math.pi / 2, 0, 0), (0.9, 0.35, 0.6), (-2.1, 0.5, 2.0)]
for row, (name, *_rest) in enumerate(PIECES):
    for col, turn in enumerate(views):
        ob = bpy.data.objects.new(name, meshes[name]); ob.location = (1.4 * col, -1.4 * row, 0); ob.rotation_euler = turn
        sc.collection.objects.link(ob)
    for k in range(3):                             # the same piece small, at trail distance, in a little cluster
        ob = bpy.data.objects.new(name, meshes[name]); ob.scale = (0.22,) * 3
        ob.location = (5.9 + 0.32 * k, -1.4 * row + 0.12 * (k % 2), 0); ob.rotation_euler = views[2 + k % 2]
        sc.collection.objects.link(ob)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); cam.data.type = "ORTHO"; cam.data.ortho_scale = 15.5
cam.location = (3.2, -1.4 * (len(PIECES) - 1) / 2, 10); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading
sh.light, sh.color_type, sh.show_object_outline, sh.show_cavity, sh.show_shadows = "STUDIO", "MATERIAL", True, True, False
sc.world = bpy.data.worlds.new("w"); sc.world.color = (0.55, 0.75, 0.95); sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 1600, 1320
sc.render.filepath = str(HERE / "pieces-for-alan.png"); bpy.ops.render.render(write_still=True)

# The coin's shine: polished gold in a lit sky, tumbling in a little row, with a few star glints.
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
gold = bpy.data.materials.new("gold"); gold.use_nodes = True
p = gold.node_tree.nodes["Principled BSDF"]
p.inputs["Base Color"].default_value = (1.0, 0.55, 0.06, 1); p.inputs["Metallic"].default_value = 1.0
p.inputs["Roughness"].default_value = 0.16
coin_me = meshes["coin"].copy(); coin_me.materials.clear(); coin_me.materials.append(gold)
for k, (x, z, rot) in enumerate([(-2.4, 0.3, (0.3, 0.9, 0)), (-1.1, -0.2, (1.3, 0.2, 0.5)), (0.2, 0.25, (0.1, 0.1, 0)),
                                  (1.5, -0.15, (1.57, 0, 0.3)), (2.7, 0.2, (0.8, -0.6, 1.0))]):
    ob = bpy.data.objects.new("coin", coin_me); ob.location = (x, 0, z); ob.rotation_euler = rot; sc.collection.objects.link(ob)
glint = bpy.data.materials.new("glint"); glint.use_nodes = True
e = glint.node_tree.nodes["Principled BSDF"]; e.inputs["Emission Color"].default_value = (1, 0.95, 0.8, 1)
e.inputs["Emission Strength"].default_value = 40.0; e.inputs["Base Color"].default_value = (1, 1, 1, 1)
for x, z, s in ((-2.25, 0.62, 0.32), (0.45, 0.55, 0.26), (2.9, 0.45, 0.2)):     # four-point star glints on the rims
    bm = bmesh.new(); pts = []
    for i in range(8):
        r = s if i % 2 == 0 else s * 0.12; a = i * math.tau / 8
        pts.append(bm.verts.new((r * math.cos(a), 0, r * math.sin(a))))
    bm.faces.new(pts); me = bpy.data.meshes.new("g"); bm.to_mesh(me); bm.free(); me.materials.append(glint)
    ob = bpy.data.objects.new("glint", me); ob.location = (x, -0.6, z); sc.collection.objects.link(ob)
cam = bpy.data.objects.new("cam2", bpy.data.cameras.new("cam2")); cam.data.lens = 50
cam.location = (0, -10.5, 0.6); cam.rotation_euler = (math.radians(88), 0, 0); sc.collection.objects.link(cam); sc.camera = cam
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 4; sun.rotation_euler = (0.6, 0.3, 0.4)
sc.collection.objects.link(sun)
w = bpy.data.worlds.new("sky"); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes["Background"]
lp = w.node_tree.nodes.new("ShaderNodeLightPath"); mix = w.node_tree.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"
mix.inputs["B"].default_value = (0.45, 0.68, 0.98, 1)                                                     # backdrop sky blue
tc = w.node_tree.nodes.new("ShaderNodeTexCoord"); sep = w.node_tree.nodes.new("ShaderNodeSeparateXYZ"); rp = w.node_tree.nodes.new("ShaderNodeValToRGB")
w.node_tree.links.new(tc.outputs["Generated"], sep.inputs["Vector"]); w.node_tree.links.new(sep.outputs["Z"], rp.inputs["Fac"])
rp.color_ramp.elements[0].position = 0.35; rp.color_ramp.elements[0].color = (0.3, 0.17, 0.05, 1)          # reflections: dark below
rp.color_ramp.elements[1].position = 0.7; rp.color_ramp.elements[1].color = (1.6, 1.45, 1.2, 1)             # bright warm light above
w.node_tree.links.new(rp.outputs["Color"], mix.inputs["A"])
w.node_tree.links.new(lp.outputs["Is Camera Ray"], mix.inputs["Factor"]); w.node_tree.links.new(mix.outputs["Result"], bg.inputs["Color"])
bg.inputs["Strength"].default_value = 1.0
for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
    try: sc.render.engine = eng; break
    except TypeError: pass
sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = 0.0; sc.render.resolution_x, sc.render.resolution_y = 1600, 600
sc.render.filepath = str(HERE / "coin-shine.png"); bpy.ops.render.render(write_still=True); print("DONE")
