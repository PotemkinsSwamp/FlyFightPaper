"""The Noob Blade as Roblox uploads: one mesh wearing one 1024 picture, and a second picture of which bits glow.

    blender -b ROUND/model.blend --python export.py

Writes ../roblox/noob-blade.fbx, noob-blade.png (the paint with soft crevice shadows baked in), noob-blade-glow.png
(white where it glows: the pommel's back face; the Dragon's way, config/skin-shapes.json `pictures.glow`), check.png
(the baked mesh through the round's last camera) and fit.json (its box and the wing and keel numbers, measured as
.planning/skins/catalog/export.py does). Same units, nose direction and Open Cloud
half-turn compensation as .planning/skins/pixel-invader/roblox/export.py (mesh 8.4 long, nose to -z once in Roblox).
The Blender noob is a stand-in and is left out. Nothing is uploaded here.
"""
from pathlib import Path
import json

import bpy
import numpy as np
from mathutils import Matrix

OUT = Path(__file__).resolve().parent.parent / "roblox"; OUT.mkdir(exist_ok=True)
SIZE, SHADOW = 1024, 0.5                          # picture size; how dark the deepest crevice gets (0 none, 1 black)
L = 8.4
sc = bpy.context.scene
meshes = [o for o in sc.objects if o.type == "MESH"]
for o in [o for o in meshes if o.name.startswith("noob_")]: bpy.data.objects.remove(o)
meshes = [o for o in sc.objects if o.type == "MESH"]


def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]; bpy.ops.object.join(); ob = bpy.context.view_layer.objects.active; ob.name = name
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    return ob


body = join(meshes, "Noob Blade")
slot = [m.name for m in body.data.materials].index("glow")
lit = bpy.data.materials.new("lit"); lit.use_nodes = True     # the glowing face's own paint: its light's colour, plain
lit.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (1.0, 0.807, 0.491, 1)   # 255, 232, 186
body.data.materials[slot] = lit

# ---- one picture: unwrap (few, big islands: lessons.md, Dragon 2026-11-15), bake the paint, bake the crevice shadows flat
bpy.context.view_layer.objects.active = body; body.select_set(True)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=np.radians(66), island_margin=0.004); bpy.ops.object.mode_set(mode="OBJECT")
# The glowing face is ONE island, seen straight on from behind (its thin rim folds under it): alone on the glow picture
# it is one plain octagon, never a scatter of small white shapes on black (lessons.md, the image check).
me = body.data; uv = me.uv_layers.active.data
def uv_area(q): a, b, c = (np.array(uv[i].uv) for i in q.loop_indices[:3]); return abs(np.cross(b - a, c - a)) / 2
plain = [q for q in me.polygons if q.material_index != slot]
k = np.sqrt(sum(uv_area(q) for q in plain) / sum(q.area for q in plain))          # the picture's scale: uv per unit of model
for q in me.polygons:
    if q.material_index == slot:
        for i in q.loop_indices: c = me.vertices[me.loops[i].vertex_index].co; uv[i].uv = (.5 + k * c.x, .5 + k * c.z)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(margin=0.004); bpy.ops.object.mode_set(mode="OBJECT")


def bake(kind, name, **kw):
    img = bpy.data.images.new(name, SIZE, SIZE, alpha=False)
    for m in body.data.materials:
        n = m.node_tree.nodes.get("bake") or m.node_tree.nodes.new("ShaderNodeTexImage"); n.name = "bake"; n.image = img; m.node_tree.nodes.active = n
    # The whole gap between islands is filled with the nearest island's colour: Roblox's image check reads the flat
    # picture, and small shapes on black have been read as symbols (lessons.md, "Look at every texture before uploading").
    bpy.ops.object.bake(type=kind, margin=SIZE, margin_type="EXTEND", **kw)
    return np.array(img.pixels[:]).reshape(SIZE, SIZE, 4)[..., :3]


sc.render.engine = "CYCLES"; sc.cycles.samples = 64
paint = bake("DIFFUSE", "paint", pass_filter={"COLOR"})
smooth = [p.use_smooth for p in body.data.polygons]
for p in body.data.polygons: p.use_smooth = False
sc.world.light_settings.distance = 0.05
shade = bake("AO", "shade")
for p, s in zip(body.data.polygons, smooth): p.use_smooth = s
final = paint * (1 - SHADOW * (1 - shade))        # both linear
pic = bpy.data.images.new("noob-blade", SIZE, SIZE, alpha=False)
pic.pixels = np.dstack([final, np.ones((SIZE, SIZE))]).ravel(); pic.filepath_raw = str(OUT / "noob-blade.png"); pic.file_format = "PNG"; pic.save()

# ---- which bits glow: white on the pommel's back face, black everywhere else
for i in range(len(body.data.materials)):
    e = bpy.data.materials.new("mask"); e.use_nodes = True; e.node_tree.nodes.clear()
    em, o = e.node_tree.nodes.new("ShaderNodeEmission"), e.node_tree.nodes.new("ShaderNodeOutputMaterial")
    em.inputs["Color"].default_value = (1, 1, 1, 1) if i == slot else (0, 0, 0, 1); e.node_tree.links.new(em.outputs[0], o.inputs["Surface"])
    body.data.materials[i] = e
mask = bake("EMIT", "mask")
mpic = bpy.data.images.new("noob-blade-glow", SIZE, SIZE, alpha=False)
mpic.pixels = np.dstack([mask, np.ones((SIZE, SIZE))]).ravel(); mpic.filepath_raw = str(OUT / "noob-blade-glow.png"); mpic.file_format = "PNG"; mpic.save()

# ---- the check: the mesh wearing only that picture, through the round's last camera
m = bpy.data.materials.new("picture"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = pic; m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
b.inputs["Roughness"].default_value = 0.7; b.inputs["Specular IOR Level"].default_value = 0
g = m.node_tree.nodes.new("ShaderNodeTexImage"); g.image = mpic; m.node_tree.links.new(g.outputs["Color"], b.inputs["Emission Color"])
b.inputs["Emission Strength"].default_value = 1.0
body.data.materials.clear(); body.data.materials.append(m)
sc.cycles.samples = 48; sc.render.filepath = str(OUT / "check.png"); bpy.ops.render.render(write_still=True)

# ---- the uploads: this build's frame (+y nose, +x right, +z up) to the skins' (x nose to tail in lengths, y right, z up), then theirs to FBX
pts = np.array([v.co[:] for v in body.data.vertices]); lo, hi = pts.min(0), pts.max(0); length = hi[1] - lo[1]
to_skin = Matrix(((0, -1 / length, 0, hi[1] / length), (1 / length, 0, 0, 0), (0, 0, 1 / length, 0), (0, 0, 0, 1)))
to_fbx = Matrix(((0, -L, 0, 0), (L, 0, 0, -L / 2), (0, 0, L, 0), (0, 0, 0, 1)))
body.data.materials.clear(); body.data.transform(to_fbx @ to_skin)
bpy.ops.object.select_all(action="DESELECT"); body.select_set(True)
bpy.ops.export_scene.fbx(filepath=str(OUT / "noob-blade.fbx"), use_selection=True, object_types={"MESH"}, global_scale=.01,
    apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y",
    use_mesh_modifiers=False, use_triangles=True, mesh_smooth_type="EDGE", bake_anim=False, path_mode="STRIP", embed_textures=False)

# ---- its numbers in the uploaded mesh's own frame (studs; x right, y up, nose to -z), measured as the catalog's skins are
v = np.array([w.co[:] for w in body.data.vertices])[:, [0, 2, 1]]; x, y, z = v.T
half = float(abs(x).max()); outer = abs(x) > .53 * half; wy = float(np.median(y[outer])); root = half * .26
chord = (abs(x) > .20 * half) & (abs(x) < .54 * half) & (abs(y - wy) < .45); tip = abs(x) > .95 * half
keel = []
for low in np.linspace(z.min(), z.max(), 14)[:-1]:
    band = (z >= low) & (z <= low + np.ptp(z) / 13 + .00001) & (abs(x) < root)
    if band.any():
        ix = np.flatnonzero(band)[y[band].argmin()]; keel.append([round(float(y[ix]), 4), round(float(z[ix]), 4)])
keel.sort(key=lambda p: p[1])
r = lambda k: round(float(k), 5)
even = dict(wing_y=r(wy), half_span=r(half), body_x=r(root), wing=dict(root_x=r(root), front_z=r(z[chord].min()), back_z=r(z[chord].max()),
    tip_x=r(half), tip_z=r(np.mean(z[tip])), under_y=r(np.percentile(y[outer], 15))), keel=keel)
fit = {"triangles": len(body.data.polygons), "min": [r(k) for k in v.min(0)], "max": [r(k) for k in v.max(0)], "even": even}
(OUT / "fit.json").write_text(json.dumps(fit, indent=1)); print("FIT", json.dumps(fit))
