"""A new booster on a real plane, before any upload: the starter plane put together the way the game builds it
(plane_assembly.py) in free-for-all colours (left half red, right half blue), with the booster's Blender build hung
under it where the game will put it.

    D:/Blender/blender.exe -b --factory-startup --python tools/art/booster_preview.py -- OUT ROUND scale=2.64 anchor=1.0516 behind=0.15 top=strap [spin=hub,blade rest=45]

ROUND: the booster's build folder (propeller_booster.py): model.blend with one mesh in model units (x from its front end
backwards, y across, z up; its "paint-team" material is the piece the game tints to the team colour) and mesh.npz naming
its parts. scale: studs per model unit on this plane. anchor: the model x of the point that sits `behind` studs behind
the body's back end. top: the part whose top meets the plane's belly (found by casting rays up at the belly, sunk in
0.012 studs). spin, rest: the parts that turn together (the first one's middle is the axle, along the model's x) and
the angle in degrees they stand still at.
Writes OUT/chase.png (the game's chase camera: 24 studs behind, 6 above, 70 degrees), OUT/chase-zoom.png (the same
eye, 4x closer), OUT/close.png, OUT/under.png and OUT/side.png, and prints where the booster sits. Nothing is uploaded.
"""
import sys, os, math, bpy
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import plane_assembly as pa
a = sys.argv[sys.argv.index("--") + 1:]; OUT, ROUND = os.path.abspath(a[0]), os.path.abspath(a[1]); os.makedirs(OUT, exist_ok=True)
K = dict(v.split("=") for v in a[2:]); SCALE, ANCHOR, BEHIND, TOP = float(K["scale"]), float(K["anchor"]), float(K["behind"]), K["top"]
BUILD = dict(body="body_standard", nose="nose_0", wings="wings_0", tail="tail_0", weapon_mounts=["pellet", "thumbtack"])
lin = lambda c: tuple((v / 255) ** 2.2 for v in c)
RED, BLUE, WHITE, YELLOW, DARK = lin((214, 78, 72)), lin((70, 128, 214)), lin((252, 252, 255)), lin((255, 212, 20)), lin((80, 80, 90))   # Aircraft.luau
def to_bl(p): return Vector((p[0], -p[2], p[1]))                              # Roblox (x right, y up, nose -z) -> Blender
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene


def material(name, color=None, tint=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = 0.8; b.inputs["Specular IOR Level"].default_value = 0.0      # paper: no shine
    if color and os.path.exists(color):
        x = nt.nodes.new("ShaderNodeTexImage"); x.image = bpy.data.images.load(color, check_existing=True); out = x.outputs[0]
        if tint:
            mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs["Factor"].default_value = 1.0
            nt.links.new(out, mix.inputs["A"]); mix.inputs["B"].default_value = (*tint, 1); out = mix.outputs["Result"]
        nt.links.new(out, b.inputs["Base Color"])
    else: b.inputs["Base Color"].default_value = (*(tint or (0.7, 0.7, 0.7)), 1)
    return m


def import_piece(piece):                                                      # as skin_preview.py: the FBX fitted to its box on the plane
    before = set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=piece["fbx"])
    new = [o for o in bpy.data.objects if o not in before]; meshes = [o for o in new if o.type == "MESH"]
    for o in bpy.data.objects: o.select_set(o in meshes)
    bpy.context.view_layer.objects.active = meshes[0]; bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    for o in new:
        if o.type != "MESH": bpy.data.objects.remove(o)
    if len(meshes) > 1: bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    raw = np.array([(v.co.x, v.co.z, -v.co.y) for v in ob.data.vertices]); lo, hi = raw.min(0), raw.max(0)
    world = np.array(piece["centre"]) + (raw - (lo + hi) / 2) * np.array(piece["size"]) / np.maximum(hi - lo, 1e-6)
    for v, w in zip(ob.data.vertices, world): v.co = to_bl(w)
    ob.name = piece["name"]; return ob, world


hull_v, hull_f, body_end = [], [], -1e9                                       # what a booster can touch: body, nose, wings, tail
for p in pa.assemble(BUILD):
    if not p["fbx"] or not os.path.exists(p["fbx"]) or "sticker" in p["name"]: continue
    ob, world = import_piece(p); ob.data.materials.clear(); nm = p["name"]; pic = os.path.splitext(p["fbx"])[0] + "-color.png"
    if p["slot"] == "weapon":
        folder = os.path.dirname(os.path.dirname(p["fbx"]))
        img = next((os.path.join(folder, f) for f in ("color.png", "meshy-base_color.png") if os.path.exists(os.path.join(folder, f))), None)
        m = material(nm, img if ob.data.uv_layers else None)
    else:
        tint = YELLOW if "tape" in nm else WHITE if "accent" in nm else DARK if "cardboard" in nm or "tube" in nm else RED if nm.endswith("-L") else BLUE if nm.endswith("-R") else WHITE
        m = material(nm, pic, tint)
        n0 = len(hull_v); hull_v += [v.co.copy() for v in ob.data.vertices]; hull_f += [[n0 + i for i in f.vertices] for f in ob.data.polygons]
        if p["slot"] == "body": body_end = max(body_end, float(world[:, 2].max()))
    ob.data.materials.append(m)
belly = BVHTree.FromPolygons(hull_v, hull_f)

# ---- the booster: its front end forward, anchored behind the body's end, its top against the belly
with bpy.data.libraries.load(os.path.join(ROUND, "model.blend")) as (src, dst): dst.objects = list(src.objects)
boost = next(o for o in dst.objects if o.type == "MESH"); sc.collection.objects.link(boost)
for o in dst.objects:
    if o is not boost: bpy.data.objects.remove(o)
m = np.load(os.path.join(ROUND, "mesh.npz")); V = m["V"][np.unique(m["T"][m["part"] == list(m["names"]).index(TOP)])]
top = V[V[:, 2] > V[:, 2].max() - 1e-4]; turn = Matrix.Rotation(-math.pi / 2, 4, "Z")   # model x (backwards) -> Blender -y, model y -> right
ty = -(body_end + BEHIND) + SCALE * ANCHOR
hits = []
for x in np.linspace(top[:, 1].min(), top[:, 1].max(), 9):
    for y in np.linspace(top[:, 0].min(), top[:, 0].max(), 9):
        h = belly.ray_cast(Vector((x * SCALE, ty - y * SCALE, -50)), Vector((0, 0, 1)))[0]
        if h: hits.append(h.z)
tz = min(hits) - SCALE * float(top[:, 2].max()) + 0.012
boost.matrix_world = Matrix.Translation((0, ty, tz)) @ turn @ Matrix.Scale(SCALE, 4)
if K.get("spin"):                                                             # the turning pieces at their resting angle
    names = list(m["names"]); ids = [names.index(n) for n in K["spin"].split(",")]
    axle = Vector(m["V"][np.unique(m["T"][m["part"] == ids[0]])].mean(0)); rot = Matrix.Rotation(math.radians(float(K.get("rest", 0))), 3, "X")
    for i in np.unique(m["T"][np.isin(m["part"], ids)]): v = boost.data.vertices[int(i)]; v.co = axle + rot @ (v.co - axle)
print("BOOSTER on the starter: body ends at z=%.2f studs; hub line %.2f behind it; the %s's top at y=%.2f (belly there %.2f to %.2f); model origin at Roblox (0, %.3f, %.3f)"
      % (body_end, BEHIND, TOP, min(hits) + 0.012, min(hits), max(hits), tz, -ty))
for mt in boost.data.materials:                                               # the game's look: no shine; the team piece red on the left half, blue on the right
    nt = mt.node_tree; nt.nodes["Principled BSDF"].inputs["Specular IOR Level"].default_value = 0.0
    tex = next(n for n in nt.nodes if n.type == "TEX_IMAGE"); tex.image.filepath = os.path.join(ROUND, os.path.basename(tex.image.filepath)); tex.image.reload()
    if mt.name.startswith("paint-team"):
        mix = next(n for n in nt.nodes if n.type == "MIX"); tc = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ")
        gt = nt.nodes.new("ShaderNodeMath"); gt.operation = "GREATER_THAN"; gt.inputs[1].default_value = 0.0
        half = nt.nodes.new("ShaderNodeMix"); half.data_type = "RGBA"; half.inputs["A"].default_value = (*RED, 1); half.inputs["B"].default_value = (*BLUE, 1)
        nt.links.new(tc.outputs["Object"], sep.inputs[0]); nt.links.new(sep.outputs["Y"], gt.inputs[0]); nt.links.new(gt.outputs[0], half.inputs["Factor"])
        nt.links.new(half.outputs["Result"], mix.inputs["B"])

# ---- light: even light from all round like Roblox's ambient, plus a sun (skin_preview.py's set-up); then the shots
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"; sc.render.resolution_x, sc.render.resolution_y = 1280, 720
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; wn = w.node_tree; bg = wn.nodes["Background"]; bg.inputs[0].default_value = (0.72, 0.76, 0.84, 1)
s2 = wn.nodes.new("ShaderNodeBackground"); s2.inputs[1].default_value = 0.85; s2.inputs[0].default_value = (1, 1, 1, 1)   # more all-round light, less sun than
                                                                                # skin_preview: a booster hangs in the plane's shade, and at 0.55 / 1.4 its paint showed 25-30% dark
lp = wn.nodes.new("ShaderNodeLightPath"); wm = wn.nodes.new("ShaderNodeMixShader"); wn.links.new(lp.outputs["Is Camera Ray"], wm.inputs[0])
wn.links.new(s2.outputs[0], wm.inputs[1]); wn.links.new(bg.outputs[0], wm.inputs[2]); wn.links.new(wm.outputs[0], wn.nodes["World Output"].inputs[0])
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 0.8; sun.rotation_euler = (0.70, 0, 0.44); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 500; cam.data.sensor_fit = "VERTICAL"
tg = bpy.data.objects.new("T", None); sc.collection.objects.link(tg); con = cam.constraints.new("TRACK_TO"); con.target = tg; con.track_axis = "TRACK_NEGATIVE_Z"; con.up_axis = "UP_Y"
bpy.context.view_layer.update()
box = [boost.matrix_world @ Vector(c) for c in boost.bound_box]; mid = sum(box, Vector()) / 8
for name, eye, look, fov in (("chase", Vector((0, -24, 6)), Vector((0, 60, 0)), 70), ("chase-zoom", Vector((0, -24, 6)), mid + Vector((0, 0, 0.8)), 17.5),
                             ("close", mid + Vector((-3.4, -4.6, 0.3)), mid + Vector((0, 0.3, 0.3)), 30), ("under", mid + Vector((-2.6, -3.6, -1.9)), mid, 30),
                             ("side", mid + Vector((-7, 0, 0)), mid + Vector((0, 0, 0.3)), 30)):
    cam.location, tg.location, cam.data.angle = eye, look, math.radians(fov)
    sc.render.filepath = os.path.join(OUT, name + ".png"); bpy.ops.render.render(write_still=True)
print("done")
