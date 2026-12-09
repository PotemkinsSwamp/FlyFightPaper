"""The Pixel Invader and its gun cube as Roblox uploads, plus the numbers config/skin-shapes.json needs.
Run: blender -b --factory-startup --python .planning/skins/pixel-invader/roblox/export.py
Writes pixel-invader.fbx, cube.fbx and fit.json beside this file. Same units, nose direction and Open Cloud
half-turn compensation as tools/art/export_legendary_hulls.py (mesh 8.4 long, nose to -z once in Roblox)."""
from pathlib import Path
import json

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

HERE = Path(__file__).resolve().parent
SKIN = HERE.parent / "build/r03/model.blend"
CUBE = HERE.parent / "gun/model.blend"
L = 8.4
to_fbx = Matrix(((0, -L, 0, 0), (L, 0, 0, -L / 2), (0, 0, L, 0), (0, 0, 0, 1)))


def game(p):  # a point in the model's own frame (lengths: x nose to tail, y right, z up) in the uploaded mesh's frame
    return [round(L * p[1], 5), round(L * p[2], 5), round(L * (p[0] - 0.5), 5)]


def export(blend, name, out, material_free=True):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with bpy.data.libraries.load(str(blend)) as (available, selected):
        selected.objects = [name] + [n for n in available.objects if n.startswith("Gun")]
    obj = selected.objects[0]
    guns = {o.name: tuple(o.location) for o in selected.objects[1:]}
    mesh = obj.data
    points = np.array([v.co[:] for v in mesh.vertices])
    tris = [p.vertices[:] for p in mesh.polygons]
    assert all(len(t) == 3 for t in tris)
    tree = BVHTree.FromPolygons([Vector(p) for p in points], tris)
    mesh.materials.clear()
    mesh.transform(to_fbx)
    bpy.context.scene.collection.objects.link(obj)
    bpy.ops.export_scene.fbx(filepath=str(out), object_types={"MESH"}, global_scale=.01,
        apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y",
        use_mesh_modifiers=False, use_triangles=True, mesh_smooth_type="FACE", bake_anim=False,
        path_mode="STRIP", embed_textures=False)
    return points, tree, guns, len(tris)


points, tree, guns, count = export(SKIN, "Pixel Invader", HERE / "pixel-invader.fbx")
lo, hi = points.min(0), points.max(0)


def under(x, y):  # the skin's lowest point over (x, y), None off the skin
    hit = tree.ray_cast(Vector((x, y, -1)), Vector((0, 0, 1)))
    return hit[0].z if hit[0] else None


def top(x, y):
    hit = tree.ray_cast(Vector((x, y, 1)), Vector((0, 0, -1)))
    return hit[0].z if hit[0] else None


# Seen from above on a fine grid: where is the skin, and how wide is the body (the tall middle part)?
xs, ys = np.linspace(lo[0], hi[0], 241), np.linspace(0, hi[1], 121)
tops = np.array([[top(x, y) if top(x, y) is not None else np.nan for y in ys] for x in xs])
gun = guns["Gun1"]
wing_under = under(gun[0], abs(gun[1]))
wing_top = top(gun[0], abs(gun[1]))
# The wing: the part beyond the body's side. The body's side: the last y, at the guns' x, still taller than the wing.
row = tops[np.abs(xs - gun[0]).argmin()]
body_y = max(y for y, t in zip(ys, row) if not np.isnan(t) and t > wing_top + 0.01)
cover = ~np.isnan(tops)
root = ys.searchsorted(body_y) + 1
front = xs[cover[:, root].argmax()]
back = xs[len(xs) - 1 - cover[::-1, root].argmax()]
tip_col = np.where(cover.any(0))[0].max()
tip_rows = np.where(cover[:, tip_col])[0]
tip_x = xs[tip_rows].mean()
keel = []
for x in np.linspace(lo[0] + 0.002, hi[0] - 0.002, 21):
    z = under(x, 0.0)
    if z is not None:
        keel.append([round(L * z, 5), round(L * (x - 0.5), 5)])
fit = {
    "triangles": count,
    "pieces": {"whole": {"min": game((lo[0], lo[1], lo[2])), "max": game((hi[0], hi[1], hi[2]))}},
    "even": {
        "wing_y": round(L * (wing_under + wing_top) / 2, 5), "half_span": round(L * hi[1], 5), "body_x": round(L * body_y, 5),
        "wing": {"root_x": round(L * body_y, 5), "front_z": round(L * (front - 0.5), 5), "back_z": round(L * (back - 0.5), 5),
                 "tip_x": round(L * hi[1], 5), "tip_z": round(L * (tip_x - 0.5), 5), "under_y": round(L * wing_under, 5)},
        "keel": keel,
    },
    # By gun slot: 1 left inner, 2 right inner, 3 left outer, 4 right outer (the model's -y is the pilot's left).
    "spots": [{"piece": "whole", "at": game(guns[n])} for n in ("Gun1", "Gun2", "Gun3", "Gun4")],
}

points, tree, _, count = export(CUBE, "Pixel Invader cube", HERE / "cube.fbx")
lo, hi = points.min(0), points.max(0)
size = [round(L * (hi[1] - lo[1]), 5), round(L * (hi[2] - lo[2]), 5), round(L * (hi[0] - lo[0]), 5)]
centre = [round(L * (hi[1] + lo[1]) / 2, 5), round(L * (hi[2] + lo[2]) / 2, 5), round(L * (hi[0] + lo[0]) / 2, 5)]
fit["gun"] = {"triangles": count, "size": size, "centre": centre,
              "muzzle": [0, round(L * (hi[2] + lo[2]) / 2, 5), round(L * lo[0], 5)]}  # the screen's middle, at its face
(HERE / "fit.json").write_text(json.dumps(fit, indent=1))
print("FIT", json.dumps(fit))
