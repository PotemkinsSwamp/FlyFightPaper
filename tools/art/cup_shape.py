"""The one sloped cup shape for the stacking-cup tower pilot (tools/art/cup_tower_parts.luau): outside of today's cup
3 (blocks.py profile, main radius 37, top 30, height 46) with its rolled lip, flat closed top and bottom; Roblox
stretches it to each of the five cups. Run: blender -b --python tools/art/cup_shape.py
Writes assets/models/stacking-cup-tower/cup-shape.fbx (Y up, centred like the in-memory preview)."""
import math
import bpy

R0, T0, H0, N = 37, 30, 46, 72
OUT = r"D:\FlyFightPaper\assets\models\stacking-cup-tower\cup-shape.fbx"

prof = [(R0 - 1, 0)] + [(R0 - 1 + 2.2 * math.cos(a), 2.7 + 2.2 * math.sin(a))
                        for a in (-math.pi / 2 + i * math.pi / 12 for i in range(13))]
prof += [(R0 - 1.6, 5.2), (T0 + 0.3, H0 - 1), (T0, H0)]

verts, faces, smooth = [], [], []
def ring(r, z):
    start = len(verts)
    verts.extend((r * math.cos(i * 2 * math.pi / N), r * math.sin(i * 2 * math.pi / N), z - H0 / 2) for i in range(N))
    return start
rings = [ring(r, z) for r, z in prof]
rings.insert(14, ring(*prof[13]))  # the wall starts on its own copy of the lip's last ring: a hard edge, no dark crease
for j, (a, b) in enumerate(zip(rings, rings[1:])):  # smooth sides
    if j == 13:
        continue
    for i in range(N):
        k = (i + 1) % N
        faces.append((a + i, a + k, b + k, b + i)); smooth.append(True)
for (r, z), up in ((prof[-1], True), (prof[0], False)):  # flat caps on their own vertices
    s = ring(r, z)
    faces.append(tuple(s + i for i in (range(N) if up else reversed(range(N))))); smooth.append(False)

bpy.ops.wm.read_factory_settings(use_empty=True)
me = bpy.data.meshes.new("cup")
me.from_pydata(verts, [], faces)
me.update()
for f, s in zip(me.polygons, smooth):
    f.use_smooth = s
obj = bpy.data.objects.new("cup", me)
bpy.context.collection.objects.link(obj)
# faces are already wound outward (rings run anticlockwise seen from above); Blender's "recalculate" flips the
# separate wall/lip/cap pieces the wrong way, so it is not used
bpy.context.view_layer.objects.active = obj; obj.select_set(True)
bpy.ops.export_scene.fbx(filepath=OUT, use_selection=True, object_types={"MESH"}, apply_unit_scale=False,
                         global_scale=1, axis_forward="-Z", axis_up="Y", bake_space_transform=False,
                         mesh_smooth_type="OFF", add_leaf_bones=False, bake_anim=False)
out = sum(1 for f in me.polygons if abs(f.normal.z) < .9 and f.normal.x * f.center.x + f.normal.y * f.center.y > 0)
side = sum(1 for f in me.polygons if abs(f.normal.z) < .9)
up = [f.normal.z for f in me.polygons if abs(f.normal.z) > .9]
print("outward side faces", out, "of", side, "| cap normals z", [round(z) for z in up])
print("cup shape", len(verts), "vertices,", len(faces), "faces ->", OUT)
