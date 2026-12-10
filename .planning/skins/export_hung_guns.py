"""The Crystal Jet's jewel and the Phantom's lantern as Roblox uploads, plus the numbers config/skin-shapes.json needs.
Run: blender -b --factory-startup --python-exit-code 1 -P <this file's absolute path>
Writes <skin>/gun/roblox/<name>.fbx and fit.json for each. Same units, nose direction and Open Cloud half-turn
compensation as .planning/skins/ufo/gun/export.py (the skin is 8.4 long, nose to -z once in Roblox). Both guns hang by
their top: the model's origin is the gun mark under the wing. One model each; the game scales it by the weapon's weight."""
from pathlib import Path
import json

import bpy
import numpy as np
from mathutils import Matrix

HERE = Path(__file__).resolve().parent
L = 8.4
to_fbx = Matrix(((0, -L, 0, 0), (L, 0, 0, 0), (0, 0, L, 0), (0, 0, 0, 1)))


def game(p):  # a point in the model's own frame (x nose to tail, y right, z up; 1 = the skin's length) in the upload's frame
    return [round(L * p[1], 5), round(L * p[2], 5), round(L * p[0], 5)]


GUNS = [
    # folder, .blend, object, file name, lengths per model unit, the muzzle (None: front middle of the box's axis),
    # the skin's gun marks in model lengths (x from the nose), the skin's middle (catalog_data.py: the upload is centred there)
    # The jewel: 1 unit long in its own file; 0.075 of the skin's length at full size (as wide as the lantern's cage).
    ("crystal-jet/gun", "model.blend", "Crystal Jet jewel", "jewel", 0.075, None,
     [[x / 556, y / 556, z / 556] for x, y, z in json.loads((HERE / "crystal-jet/build/r09/spec.json").read_text())["mounts"]], 0.4028777),
    # The lantern: built in skin lengths. Muzzle: the middle of its front glass (z -29 to -54, face at x -15.7, of 1040).
    ("phantom/gun", "lantern/lantern.blend", "Phantom lantern", "lantern", 1, (-15.7 / 1040, 0, -41.5 / 1040),
     [[m["x"] / 1040, m["y"] / 1040, m["z"] / 1040] for m in json.loads((HERE / "phantom/gun/lantern/fit.json").read_text())], 0.5),
]
for folder, blend, name, out, unit, muzzle, marks, middle in GUNS:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with bpy.data.libraries.load(str(HERE / folder / blend)) as (available, selected):
        selected.objects = [name]
    obj = selected.objects[0]
    mesh = obj.data
    mesh.transform(Matrix.Scale(unit, 4))
    points = np.array([v.co[:] for v in mesh.vertices])
    lo, hi = points.min(0), points.max(0)
    mesh.materials.clear()
    mesh.transform(to_fbx)
    bpy.context.scene.collection.objects.link(obj)
    target = HERE / folder / "roblox"
    target.mkdir(exist_ok=True)
    bpy.ops.export_scene.fbx(filepath=str(target / f"{out}.fbx"), object_types={"MESH"}, global_scale=.01,
        apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y",
        use_mesh_modifiers=False, use_triangles=True, mesh_smooth_type="FACE", bake_anim=False,
        path_mode="STRIP", embed_textures=False)
    fit = {
        "triangles": sum(len(p.vertices) - 2 for p in mesh.polygons),
        "size": [round(L * (hi[1] - lo[1]), 5), round(L * (hi[2] - lo[2]), 5), round(L * (hi[0] - lo[0]), 5)],
        "centre": game((hi + lo) / 2),  # the model's middle, from the gun mark
        "muzzle": game(muzzle or (lo[0], 0, (hi[2] + lo[2]) / 2)),
        # By gun slot: 1 left inner, 2 right inner, 3 left outer, 4 right outer (the model's -y is the pilot's left).
        "spots": [{"piece": "body", "at": game((x - middle, y, z))} for x, y, z in marks],
    }
    (target / "fit.json").write_text(json.dumps(fit, indent=1))
    print("FIT", out, json.dumps(fit))
