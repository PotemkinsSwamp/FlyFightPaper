"""The day modes' small things for the upload (Alan 2026-12-31): blender -b --factory-startup -P export.py -- small.blend TEXTURES OUT
ball: its creases as corner colours, so there is no crease picture to upload; slice1..6: the homework; splat1..3: on one sheet."""
import bpy, sys, os
src, tex, out = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.open_mainfile(filepath=src)
import numpy as np
keep = ["ball"] + [f"slice{i}" for i in range(1, 7)] + [f"splat{i}" for i in range(1, 4)]
for o in list(bpy.data.objects):
    if o.name not in keep: bpy.data.objects.remove(o)
img = bpy.data.images.load(tex + "/ball.png"); w, h = img.size; px = np.array(img.pixels[:]).reshape(h, w, 4)
ball = bpy.data.objects["ball"]; me = ball.data; uv = me.uv_layers.active.data
paint = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER"); me.color_attributes.active_color = paint
for poly in me.polygons:
    mid = np.mean([uv[l].uv for l in poly.loop_indices], axis=0)
    for l in poly.loop_indices:
        u, v = np.array(uv[l].uv) * .8 + mid * .2  # a little inside its own face
        x, y = int(np.clip(u, 0, .999) * w), int(np.clip(v, 0, .999) * h)
        k = float(px[max(0, y - 6):y + 7, max(0, x - 6):x + 7, 0].mean()); k = .45 + .55 * k
        paint.data[l].color_srgb = (k, k, k, 1)
sheet = np.ones((1024, 1024, 4), np.float32); sheet[:, :, :3] = (.02, .03, .12)
for i in range(3):
    im = bpy.data.images.load(f"{tex}/splat{i + 1}.png"); a = np.array(im.pixels[:]).reshape(im.size[1], im.size[0], 4); assert a.shape[0] == 512
    x, y = i % 2 * 512, i // 2 * 512; sheet[y:y + 512, x:x + 512] = a
    for d in bpy.data.objects[f"splat{i + 1}"].data.uv_layers.active.data: d.uv = (d.uv[0] / 2 + x / 1024, d.uv[1] / 2 + y / 1024)
new = bpy.data.images.new("splats", 1024, 1024); new.pixels = sheet.ravel().tolist(); new.filepath_raw = out + "/splats.png"; new.file_format = "PNG"; new.save()
for i, n in enumerate(keep):
    o = bpy.data.objects[n]; o.hide_render = o.hide_viewport = False; o.hide_set(False); o.location = (i * 14, 0, 0); o.data.materials.clear(); o.select_set(True)
bpy.ops.export_scene.fbx(filepath=out + "/day-things.fbx", use_selection=True, object_types={"MESH"}, colors_type="SRGB", bake_anim=False, path_mode="STRIP", mesh_smooth_type="FACE")
m = bpy.data.materials.new("v"); m.use_nodes = True; n = m.node_tree.nodes; c = n.new("ShaderNodeVertexColor"); c.layer_name = "Col"
mix = n.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs[0].default_value = 1; mix.inputs[7].default_value = (.05, .16, .8, 1)
m.node_tree.links.new(c.outputs[0], mix.inputs[6]); m.node_tree.links.new(mix.outputs[2], n["Principled BSDF"].inputs["Base Color"]); ball.data.materials.append(m)
s = bpy.context.scene; cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera = cam; cam.location = (0, -40, 12); cam.rotation_euler = (1.28, 0, 0); cam.data.type = "ORTHO"; cam.data.ortho_scale = 11
sun = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); sun.data.energy = 3; sun.rotation_euler = (.7, .4, 0); s.collection.objects.link(sun)
s.world = s.world or bpy.data.worlds.new("w"); s.world.use_nodes = True; s.world.node_tree.nodes["Background"].inputs[0].default_value = (.7, .75, .8, 1)
s.render.film_transparent = False; s.render.resolution_x = s.render.resolution_y = 500; s.render.filepath = sys.argv[-1] + "/ball-check.png"; bpy.ops.render.render(write_still=True)
