"""The Noob Blade's bare shape from a side-top angle, for the hangar's "Secret, not yours" crayon drawing.

    blender -b ROUND/model.blend --python shape.py

Writes ../mystery/shape.png: the craft alone (no noob), white on clear, 1024 square. crayon.py turns it into the drawing.
"""
from pathlib import Path

import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parent.parent / "mystery"; OUT.mkdir(exist_ok=True)
TOWARD, WIDTH = Vector((1.25, -0.55, 1.05)), 1.18   # the eye: off to the right, behind and above; the view = this times the craft's length
sc = bpy.context.scene
for o in [o for o in sc.objects if o.type == "MESH" and o.name.startswith("noob_")]: bpy.data.objects.remove(o)
white = bpy.data.materials.new("white"); white.use_nodes = True; white.node_tree.nodes.clear()
em, out = white.node_tree.nodes.new("ShaderNodeEmission"), white.node_tree.nodes.new("ShaderNodeOutputMaterial")
white.node_tree.links.new(em.outputs[0], out.inputs["Surface"])
for o in sc.objects:
    if o.type == "MESH": o.data.materials.clear(); o.data.materials.append(white)
cam = bpy.data.objects.new("shape_cam", bpy.data.cameras.new("shape_cam")); sc.collection.objects.link(cam)
pts = [o.matrix_world @ v.co for o in sc.objects if o.type == "MESH" for v in o.data.vertices]
lo, hi = Vector(map(min, zip(*pts))), Vector(map(max, zip(*pts))); AT = (lo + hi) / 2; EYE = AT + TOWARD * 3
cam.data.type, cam.data.ortho_scale = "ORTHO", WIDTH * (hi.y - lo.y)
cam.location = EYE; cam.rotation_euler = (AT - EYE).to_track_quat("-Z", "Y").to_euler()
sc.camera = cam; sc.render.engine = "CYCLES"; sc.cycles.samples = 8; sc.render.film_transparent = True
sc.render.resolution_x = sc.render.resolution_y = 1024; sc.render.resolution_percentage = 100
sc.render.image_settings.file_format, sc.render.image_settings.color_mode = "PNG", "RGBA"
sc.render.filepath = str(OUT / "shape.png"); bpy.ops.render.render(write_still=True)
