"""Give a one-piece winged skin model two bones a wing, so the game can flutter its wings (Alan 2026-12-09: "the
dragon needs a slight IK to make the wings just slightly flap like a bird's wings shake when they fly, same thing
needs to happen to the hatchlings"). The mesh, its pictures' layout and its frame do not change: only weights and
bones are added, so the uploaded model drops in where the old one was.

Run: blender -b --python tools/art/wing_bones.py -- dragon|hatchling [render]
Reads the model's game FBX, writes <name>-bones.fbx, <name>-bones.blend and <name>-bones.json (bone rest spots, in
the mesh's own frame as Roblox reads it: studs, x across, y up, nose to -z) into .planning/skins/dragon/wings/.
`render` also writes <name>-flutter.mp4: the proposed motion, from behind and from the side.

Bones: `body` (everything that is not wing), and per wing `wing_a1`/`wing_b1` at the shoulder and `wing_a2`/`wing_b2`
at mid-span (a: the wing on -x). A wing point's weight slides from the body to bone 1 over the first fifth of the
span and from bone 1 to bone 2 between 40% and 80%, so the wing bends, never creases.
"""
import json
import sys
from math import sin, pi, radians
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / ".planning/skins/dragon/wings"
MODELS = {
    # shoulder: where the wing leaves the body, as a share of the model's length; wing(): which points are wing
    "dragon": dict(fbx=ROOT / ".planning/skins/dragon/roblox/game/dragon.fbx", color=ROOT / ".planning/skins/dragon/roblox/game/dragon-color.png", shoulder=0.046),
    "hatchling": dict(fbx=ROOT / ".planning/skins/dragon/gun/hatchling/hatchling.fbx", color=ROOT / ".planning/skins/dragon/gun/hatchling/color.png", shoulder=0.05),
}
args = sys.argv[sys.argv.index("--") + 1:]
name, render = args[0], "render" in args
# The flap to film: degrees at the shoulder, more degrees past mid-span, beats a second (e.g. flap=2.5,2,1.3).
FLAP = next(([float(x) for x in a[5:].split(",")] for a in args if a.startswith("flap=")), [2.5, 2, 1.3])
TAG = next((a[4:] for a in args if a.startswith("tag=")), "")
spec = MODELS[name]
OUT.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(spec["fbx"]))
obj = next(o for o in bpy.data.objects if o.type == "MESH")
original = np.array([obj.matrix_world @ v.co for v in obj.data.vertices])  # metres: x across, y along, z up
# Author units from here on: studs, object at rest (the trail wake's proven recipe: armature and mesh both unscaled).
obj.data.transform(Matrix.Scale(100, 4) @ obj.matrix_world)
obj.matrix_world = Matrix.Identity(4)
mesh = obj.data
V = np.array([v.co[:] for v in mesh.vertices])
assert np.allclose(V, original * 100, atol=1e-4)
length = V[:, 1].max() - V[:, 1].min()
y0 = spec["shoulder"] * length
tip = np.abs(V[:, 0]).max()

# Which points are wing.
if name == "dragon":  # separate skins joined at the shoulder: a skin that reaches well past the body is wing
    parent = np.arange(len(V))
    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a
    for p in mesh.polygons:
        ids = [find(i) for i in p.vertices]
        for i in ids[1:]:
            parent[i] = ids[0]
    label = np.array([find(i) for i in range(len(V))])
    wing = np.zeros(len(V), bool)
    for l in np.unique(label):
        m = label == l
        if np.abs(V[m, 0]).max() > 0.15 * length:
            wing |= m
else:  # one closed skin: the wing is the thin slab that sticks out sideways (legs sit lower, horns higher)
    slab = V[np.abs(V[:, 0]) > 0.15 * length, 2]
    wing = (np.abs(V[:, 0]) > y0) & (V[:, 2] > slab.min() - 0.01 * length) & (V[:, 2] < slab.max() + 0.01 * length)

def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)

span = np.where(wing, (np.abs(V[:, 0]) - y0) / (tip - y0), 0)  # 0 at the shoulder, 1 at the tip
onto = smooth(span / 0.2)  # off the body, onto the wing
outer = smooth((span - 0.4) / 0.4)  # from bone 1 to bone 2
weights = {"body": 1 - onto}
for side, sign in (("a", -1), ("b", 1)):
    mine = wing & (V[:, 0] * sign > 0)
    weights[f"wing_{side}1"] = np.where(mine, onto * (1 - outer), 0)
    weights[f"wing_{side}2"] = np.where(mine, onto * outer, 0)
assert np.allclose(sum(weights.values()), 1)

# Bones: the shoulder sits mid-chord of the wing's root, at the wing's own height.
root = wing & (span < 0.15)
chord_y, wing_z = (V[root, 1].min() + V[root, 1].max()) / 2, np.median(V[wing & (span > 0.3), 2])
rig = bpy.data.objects.new("Wing bones", bpy.data.armatures.new("Wing bones"))
bpy.context.scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT")
rest = {}
def bone(label, head, tail, parent=None):
    b = rig.data.edit_bones.new(label)
    b.head, b.tail, b.roll = head, tail, 0
    b.parent = parent
    rest[label] = list(head)
    return b
mid = y0 + 0.5 * (tip - y0)
body = bone("body", (0, chord_y, wing_z), (0, chord_y + 0.1 * length, wing_z))
for side, sign in (("a", -1), ("b", 1)):
    first = bone(f"wing_{side}1", (sign * y0, chord_y, wing_z), (sign * mid, chord_y, wing_z), body)
    bone(f"wing_{side}2", (sign * mid, chord_y, wing_z), (sign * tip, chord_y, wing_z), first)
bpy.ops.object.mode_set(mode="OBJECT")
for label, w in weights.items():
    group = obj.vertex_groups.new(name=label)
    for i in np.flatnonzero(w > 1e-5):
        group.add([int(i)], float(w[i]), "REPLACE")
obj.parent = rig
obj.modifiers.new("Wing bones", "ARMATURE").object = rig

fbx = OUT / f"{name}-bones.fbx"
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.fbx(filepath=str(fbx), use_selection=True, object_types={"MESH", "ARMATURE"},
    global_scale=.01, apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE", axis_forward="-Z", axis_up="Y",
    bake_space_transform=False, use_mesh_modifiers=False, add_leaf_bones=False, bake_anim=False, path_mode="STRIP",
    embed_textures=False, use_custom_props=False)
# Blender (x, y, z) -> Roblox (-x, z, y), studs (the nose is at -y here; Roblox reads an FBX half a turn round).
# For the record only: the game takes each bone's rest spot from the uploaded mesh itself.
record = {"model": name, "length": float(length), "wingPoints": int(wing.sum()), "points": len(V),
    "bones": {k: [round(float(-v[0]), 5), round(float(v[2]), 5), round(float(v[1]), 5)] for k, v in rest.items()}}
(OUT / f"{name}-bones.json").write_text(json.dumps(record, indent=1) + "\n")
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / f"{name}-bones.blend"))

# The check: the new file read back is the old model, point for point, in the old frame.
bpy.ops.object.select_all(action="DESELECT")
bpy.ops.import_scene.fbx(filepath=str(fbx))
again = next(o for o in bpy.context.selected_objects if o.type == "MESH")
back = np.array([again.matrix_world @ v.co for v in again.data.vertices])
assert len(again.data.polygons) == len(mesh.polygons) and len(again.vertex_groups) == 5
off = np.abs(np.sort(back, 0) - np.sort(original, 0)).max()
assert off < 1e-5, off
for o in list(bpy.context.selected_objects):
    bpy.data.objects.remove(o, do_unlink=True)
print(f"WING_BONES {name}: {int(wing.sum())} of {len(V)} points are wing; read back within {off:.1e} m; bones {record['bones']}")

if render:
    # The proposed motion: one slow wingbeat, both wings together, swinging from the shoulder with the outer half a
    # moment behind (the tip's small whip is what reads as a flap). Alan on the first film (3 and 2.5 degrees, twice a
    # second, with a tremble): "very slightly up and down, very very slightly"; on the second (1 and 0.6 degrees): "it's
    # not moving up and down, the wings have to look like a slight flap". The same sums go into the game's code.
    FPS, SECONDS = 30, 4
    scene = bpy.context.scene
    scene.render.fps, scene.frame_start, scene.frame_end = FPS, 1, FPS * SECONDS
    for frame in range(1, FPS * SECONDS + 1):
        t = frame / FPS
        for side, sign in (("a", -1), ("b", 1)):
            beat = 2 * pi * FLAP[2] * t
            stroke = lambda at: sin(at + 0.35 * sin(at))  # down a little quicker than up
            for label, degrees in ((f"wing_{side}1", FLAP[0] * stroke(beat)), (f"wing_{side}2", FLAP[1] * stroke(beat - 0.8))):
                pb = rig.pose.bones[label]
                # Up and down means turning about the chord (the nose-to-tail line, y here), wherever the bone's own
                # axes happen to point: the first two films turned about the bone's z, which swept the wings fore and
                # aft instead (Alan: "it's not moving up and down").
                chord = pb.bone.matrix_local.to_3x3().inverted() @ Vector((0, 1, 0))
                pb.rotation_mode = "QUATERNION"
                pb.rotation_quaternion = Quaternion(chord, radians(degrees) * -sign)  # + lifts the tip on both sides
                pb.keyframe_insert("rotation_quaternion", frame=frame)
    material = bpy.data.materials.new("look")
    material.use_nodes = True
    image = material.node_tree.nodes.new("ShaderNodeTexImage")
    image.image = bpy.data.images.load(str(spec["color"]))
    shader = material.node_tree.nodes["Principled BSDF"]
    material.node_tree.links.new(image.outputs["Color"], shader.inputs["Base Color"])
    shader.inputs["Roughness"].default_value = 0.7
    mesh.materials.clear()
    mesh.materials.append(material)
    world = bpy.data.worlds.new("sky")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.74, 0.86, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 1.0
    scene.world = world
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 3
    sun.rotation_euler = (radians(50), 0, radians(30))
    scene.collection.objects.link(sun)
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x, scene.render.resolution_y = 960, 540
    if hasattr(scene.render.image_settings, "media_type"): scene.render.image_settings.media_type = "VIDEO"  # Blender 5
    scene.render.image_settings.file_format = "FFMPEG"
    scene.render.ffmpeg.format, scene.render.ffmpeg.codec = "MPEG4", "H264"
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    scene.collection.objects.link(camera)
    scene.camera = camera
    centre = Vector((0, (V[:, 1].min() + V[:, 1].max()) / 2, 0))
    # the nose is at -y: "level" is from straight behind (up and down reads plainly); "chase" is the game's view, above
    camera.data.lens = 50
    for view, at in (("level", Vector((0, 1.6 * length, 0.06 * length))), ("chase", Vector((0, 1.55 * length, 0.5 * length)))):
        camera.location = centre + at
        camera.rotation_euler = (centre - camera.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = str(OUT / f"{name}-flap{TAG}-{view}.mp4")
        bpy.ops.render.render(animation=True)
    print("WING_BONES rendered")
