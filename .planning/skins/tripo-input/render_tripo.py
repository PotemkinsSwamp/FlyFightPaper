"""A Tripo reference model seen the way its model sheet is drawn, to lay beside the sheet. It is looked at, never built on.

    D:/Blender/blender.exe -b --factory-startup --python render_tripo.py -- IN.glb OUT_DIR

Finds the plane's own directions from the shape (longest = nose to tail, the narrow end is the nose; the thinnest way is
up, the side with the tall fins), then renders left, front, top, bottom, the sheet's three-quarter view and the chase
view (behind and above), each once with Tripo's paint and once as plain clay, see-through background. Prints the sizes.
"""
import json
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

src, out = sys.argv[sys.argv.index("--") + 1:][:2]
src, out = os.path.abspath(src), os.path.abspath(out)
os.makedirs(out, exist_ok=True)
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=src)
obs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
tris = sum(len(p.vertices) - 2 for o in obs for p in o.data.polygons)

pts = np.concatenate([
    (np.array(o.matrix_world) @ np.c_[np.array([v.co for v in o.data.vertices]), np.ones(len(o.data.vertices))].T).T[:, :3]
    for o in obs])
lo, hi = pts.min(axis=0), pts.max(axis=0)
ctr, dims = (lo + hi) / 2, hi - lo
order = np.argsort(dims)                       # thinnest .. longest
up_i, span_i, len_i = int(order[0]), int(order[1]), int(order[2])


def axis(i, sign):
    v = np.zeros(3)
    v[i] = sign
    return v


along = pts[:, len_i]
ends = [pts[along < lo[len_i] + dims[len_i] * 0.12], pts[along > hi[len_i] - dims[len_i] * 0.12]]
widths = [np.ptp(e[:, span_i]) for e in ends]
F = axis(len_i, -1 if widths[0] < widths[1] else 1)          # the nose is the narrow end
# up: the tail fins stand on top, so at the tail the shape reaches further from the body's middle on that side
tail = ends[1] if widths[0] < widths[1] else ends[0]
mid = np.median(pts[:, up_i])
U = axis(up_i, 1 if tail[:, up_i].max() - mid > mid - tail[:, up_i].min() else -1)
R = np.cross(F, U)
size = float(dims.max())

sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.render.film_transparent = True
sc.render.resolution_x = sc.render.resolution_y = 900
sh = sc.display.shading
sh.light = "STUDIO"
sh.show_cavity = True
sh.cavity_type = "BOTH"
sh.show_shadows = False
sc.view_settings.view_transform = "Standard"
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam


def aim(pos, up, ortho=True):
    look = Vector(ctr) - Vector(pos)
    look.normalize()
    right = look.cross(Vector(up)).normalized()
    upv = right.cross(look)
    m = Matrix((right, upv, -look)).transposed().to_4x4()
    m.translation = Vector(pos)
    cam.matrix_world = m
    cam.data.type = "ORTHO" if ortho else "PERSP"
    cam.data.ortho_scale = size * 1.12
    cam.data.lens = 50
    cam.data.clip_end = size * 20


D = size * 4
views = {
    "left": (ctr - R * D, U, True),
    "front": (ctr + F * D, U, True),
    "top": (ctr + U * D, R, True),
    "bottom": (ctr - U * D, -R, True),
    "threequarter": (ctr + (F * 0.72 - R * 0.6 + U * 0.52) * D, U, True),
    "chase": (ctr + (-F * 0.9 + U * 0.42) * size * 2.1, U, False),
}
for look in ("paint", "clay"):
    sh.color_type = "TEXTURE" if look == "paint" else "SINGLE"
    sh.single_color = (0.78, 0.76, 0.72)
    for name, (pos, up, ortho) in views.items():
        aim(pos, up, ortho)
        sc.render.filepath = os.path.join(out, f"{look}-{name}.png")
        bpy.ops.render.render(write_still=True)

info = {"triangles": tris, "length": float(dims[len_i]), "span": float(dims[span_i]), "height": float(dims[up_i]),
        "span_over_length": float(dims[span_i] / dims[len_i]), "height_over_length": float(dims[up_i] / dims[len_i]),
        "nose_axis": F.tolist(), "up_axis": U.tolist(), "objects": len(obs)}
json.dump(info, open(os.path.join(out, "sizes.json"), "w"), indent=1)
print("TRIPO", json.dumps(info))
