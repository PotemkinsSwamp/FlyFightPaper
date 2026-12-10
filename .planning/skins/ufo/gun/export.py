"""The UFO's ray gun as Roblox uploads (one model a weapon weight), plus the numbers config/skin-shapes.json needs.
Run: blender -b --factory-startup --python-exit-code 1 -P <this file's absolute path>
Writes roblox/ray-gun-<size>.fbx and roblox/fit.json. Same units, nose direction and Open Cloud half-turn
compensation as .planning/skins/pixel-invader/roblox/export.py (the skin is 8.4 long, nose to -z once in Roblox).
Smooth shading with the model's crisp edges kept (normals are exported as they are)."""
from pathlib import Path
import json

import bpy
import numpy as np
from mathutils import Matrix

HERE = Path(__file__).resolve().parent
OUT = HERE / "roblox"
OUT.mkdir(exist_ok=True)
L = 8.4
to_fbx = Matrix(((0, -L, 0, 0), (L, 0, 0, 0), (0, 0, L, 0), (0, 0, 0, 1)))


def game(p):  # a point in the model's own frame (x nose to tail, y right, z up; 1 = the skin's length) in the upload's frame
    return [round(L * p[1], 5), round(L * p[2], 5), round(L * p[0], 5)]


fit = {"models": {}}
for size in ("light", "medium", "heavy"):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with bpy.data.libraries.load(str(HERE / "model.blend")) as (available, selected):
        selected.objects = ["UFO ray gun " + size]
    obj = selected.objects[0]
    mesh = obj.data
    points = np.array([v.co[:] for v in mesh.vertices])
    lo, hi = points.min(0), points.max(0)
    mesh.materials.clear()
    mesh.transform(to_fbx)
    bpy.context.scene.collection.objects.link(obj)
    bpy.ops.export_scene.fbx(filepath=str(OUT / f"ray-gun-{size}.fbx"), object_types={"MESH"}, global_scale=.01,
        apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y",
        use_mesh_modifiers=False, use_triangles=True, mesh_smooth_type="OFF", bake_anim=False,
        path_mode="STRIP", embed_textures=False)
    fit["models"][size] = {
        "triangles": len(mesh.polygons),
        "size": [round(L * (hi[1] - lo[1]), 5), round(L * (hi[2] - lo[2]), 5), round(L * (hi[0] - lo[0]), 5)],
        "centre": game((hi + lo) / 2),           # the model's middle, from the gun mark (the socket's mouth)
        "muzzle": [0, 0, round(L * lo[0], 5)],   # the tip ball's front
    }
# The four gun marks on the skin (.planning/skins/ufo/build/r08/spec.json, the 478 ruler), in the body's own frame:
# 1 left inner, 2 right inner, 3 left outer, 4 right outer (the model's -y is the pilot's left).
marks = json.loads((HERE.parent / "build/r08/spec.json").read_text())["mounts"]
fit["spots"] = [{"piece": "body", "at": [round(L * y / 478, 5), round(L * z / 478, 5), round(L * (x / 478 - .5), 5)]} for x, y, z in marks]
(OUT / "fit.json").write_text(json.dumps(fit, indent=1))
print("FIT", json.dumps(fit))
