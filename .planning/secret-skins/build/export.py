"""The Noob Blade as Roblox uploads: one mesh wearing one 1024 picture, and the glow pieces as a second mesh.

    blender -b ROUND/model.blend --python export.py

Writes ../roblox/noob-blade.fbx, noob-blade.png (the paint with soft crevice shadows baked in), noob-blade-glow.fbx,
check.png (the baked mesh through the round's last camera) and fit.json. Same units, nose direction and Open Cloud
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
is_glow = lambda o: o.data.materials[0].name == "glow"


def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]; bpy.ops.object.join(); ob = bpy.context.view_layer.objects.active; ob.name = name
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    return ob


glow_bits, body_bits = [o for o in meshes if is_glow(o)], [o for o in meshes if not is_glow(o)]
glow, body = join(glow_bits, "Noob Blade glow"), join(body_bits, "Noob Blade")

# ---- one picture: unwrap (few, big islands: lessons.md, Dragon 2026-11-15), bake the paint, bake the crevice shadows flat
bpy.context.view_layer.objects.active = body; body.select_set(True); glow.select_set(False)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=np.radians(66), island_margin=0.004); bpy.ops.object.mode_set(mode="OBJECT")


def bake(kind, name, **kw):
    img = bpy.data.images.new(name, SIZE, SIZE, alpha=False)
    for m in body.data.materials:
        n = m.node_tree.nodes.get("bake") or m.node_tree.nodes.new("ShaderNodeTexImage"); n.name = "bake"; n.image = img; m.node_tree.nodes.active = n
    # The whole gap between islands is filled with the nearest island's colour: Roblox's image check reads the flat
    # picture, and small shapes on black have been read as symbols (lessons.md, "Look at every texture before uploading").
    bpy.ops.object.bake(type=kind, margin=SIZE, margin_type="EXTEND", **kw)
    return np.array(img.pixels[:]).reshape(SIZE, SIZE, 4)[..., :3]


sc.render.engine = "CYCLES"; sc.cycles.samples = 64; glow.hide_render = True
paint = bake("DIFFUSE", "paint", pass_filter={"COLOR"})
smooth = [p.use_smooth for p in body.data.polygons]
for p in body.data.polygons: p.use_smooth = False
sc.world.light_settings.distance = 0.05
shade = bake("AO", "shade")
for p, s in zip(body.data.polygons, smooth): p.use_smooth = s
final = paint * (1 - SHADOW * (1 - shade))        # both linear
pic = bpy.data.images.new("noob-blade", SIZE, SIZE, alpha=False)
pic.pixels = np.dstack([final, np.ones((SIZE, SIZE))]).ravel(); pic.filepath_raw = str(OUT / "noob-blade.png"); pic.file_format = "PNG"; pic.save()

# ---- the check: the mesh wearing only that picture, through the round's last camera
m = bpy.data.materials.new("picture"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = pic; m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
b.inputs["Roughness"].default_value = 0.7; b.inputs["Specular IOR Level"].default_value = 0
body.data.materials.clear(); body.data.materials.append(m); glow.hide_render = False
sc.cycles.samples = 48; sc.render.filepath = str(OUT / "check.png"); bpy.ops.render.render(write_still=True)

# ---- the uploads: this build's frame (+y nose, +x right, +z up) to the skins' (x nose to tail in lengths, y right, z up), then theirs to FBX
pts = np.array([v.co[:] for v in body.data.vertices]); lo, hi = pts.min(0), pts.max(0); length = hi[1] - lo[1]
to_skin = Matrix(((0, -1 / length, 0, hi[1] / length), (1 / length, 0, 0, 0), (0, 0, 1 / length, 0), (0, 0, 0, 1)))
to_fbx = Matrix(((0, -L, 0, 0), (L, 0, 0, -L / 2), (0, 0, L, 0), (0, 0, 0, 1)))
for ob, name in ((body, "noob-blade"), (glow, "noob-blade-glow")):
    ob.data.materials.clear(); ob.data.transform(to_fbx @ to_skin)
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True)
    bpy.ops.export_scene.fbx(filepath=str(OUT / (name + ".fbx")), use_selection=True, object_types={"MESH"}, global_scale=.01,
        apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y",
        use_mesh_modifiers=False, use_triangles=True, mesh_smooth_type="EDGE", bake_anim=False, path_mode="STRIP", embed_textures=False)
size = lambda ob: [round(float(k), 4) for k in (np.array([v.co[:] for v in ob.data.vertices]).max(0) - np.array([v.co[:] for v in ob.data.vertices]).min(0))]
fit = {"triangles": {"noob-blade": len(body.data.polygons), "noob-blade-glow": len(glow.data.polygons)}, "size_studs": {"noob-blade": size(body), "noob-blade-glow": size(glow)}}
(OUT / "fit.json").write_text(json.dumps(fit, indent=1)); print("FIT", json.dumps(fit))
