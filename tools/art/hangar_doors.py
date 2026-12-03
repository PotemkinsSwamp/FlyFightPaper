"""The desk hangar cut in three for the launch throw (docs/workshop/launch-throw.md): the shell without its back
plate, and the plate's left and right halves, which swing open as doors. Run in Blender:
  blender --background --python tools/art/hangar_doors.py
Reads assets/models/toys/desk-hangar/doors/mesh-faces.txt (the uploaded hangar's own triangles as Roblox holds them:
position, picture spot and normal of each corner, read off the mesh in Studio's Edit) and writes desk-hangar-doors.fbx
beside it: three meshes named shell, left and right. Each keeps the hangar's picture spots, so the hangar's own
picture fits, and two pin-point triangles in opposite corners of the whole hangar's box, so in the game each piece
takes the hangar's own size and place (src/client/LaunchThrow.luau). No new picture.
"""
import bpy
from pathlib import Path

FOLDER = Path(__file__).resolve().parents[2] / "assets" / "models" / "toys" / "desk-hangar" / "doors"
PLATE = 22.35  # the back plate's thickness in the mesh's own units

faces = []
for line in (FOLDER / "mesh-faces.txt").read_text().splitlines():
    if line and not line.startswith("#"):
        faces.append([[float(n) for n in corner.split()] for corner in line.split(";")])
low = [min(c[i] for f in faces for c in f) for i in range(3)]
high = [max(c[i] for f in faces for c in f) for i in range(3)]
back = high[2]


def piece_of(face):
    (ax, ay, az), (bx, by, bz), (cx, cy, cz) = (c[:3] for c in face)
    ux, uy, uz, vx, vy, vz = bx - ax, by - ay, bz - az, cx - ax, cy - ay, cz - az
    nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    nz /= max((nx * nx + ny * ny + nz * nz) ** 0.5, 1e-9)
    zc, xc = (az + bz + cz) / 3, (ax + bx + cx) / 3
    plate = (abs(zc - back) < 0.5 and nz > 0.9) or (abs(zc - (back - PLATE)) < 0.5 and nz < -0.9)
    return "shell" if not plate else "left" if xc < 0 else "right"


def to_blender(x, y, z):
    # Roblox: X right, Y up, Z back. Blender: Z up. Turned half round as well: an FBX sent through Open Cloud arrives
    # turned 180 degrees (docs/workshop/lessons.md), so this lands the right way round.
    return (-x, z, y)


bpy.ops.wm.read_factory_settings(use_empty=True)
for name in ("shell", "left", "right"):
    mine = [f for f in faces if piece_of(f) == name]
    spot = mine[0][0]
    for corner in (low, high):  # the pin-point triangles that keep the whole hangar's box
        inward = [1 if corner is low else -1] * 3
        a = list(corner)
        b = [corner[0] + inward[0] * 0.02, corner[1], corner[2]]
        c = [corner[0], corner[1] + inward[1] * 0.02, corner[2]]
        mine.append([a + spot[3:], b + spot[3:], c + spot[3:]])
    verts, tris, uvs, normals = [], [], [], []
    for face in mine:
        tris.append([len(verts), len(verts) + 1, len(verts) + 2])
        for x, y, z, u, v, nx, ny, nz in face:
            verts.append(to_blender(x, y, z))
            uvs.append((u, 1 - v))
            normals.append(to_blender(nx, ny, nz))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], tris)
    layer = mesh.uv_layers.new(name="UVMap")
    for loop in mesh.loops:
        layer.data[loop.index].uv = uvs[loop.vertex_index]
    mesh.normals_split_custom_set_from_vertices(normals)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    obj.select_set(True)
    print(name, len(mine) - 2, "triangles")
bpy.ops.export_scene.fbx(filepath=str(FOLDER / "desk-hangar-doors.fbx"), use_selection=True, object_types={"MESH"},
                         apply_unit_scale=False, global_scale=1, axis_forward="-Z", axis_up="Y", bake_space_transform=False,
                         mesh_smooth_type="OFF")
