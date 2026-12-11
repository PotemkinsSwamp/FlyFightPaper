"""Spirit Wake's escaping soul, built to numbers read off soul-choices.png (right-hand column, "the runaway").

Run: blender -b --factory-startup -P build_soul.py -- ROUND_FOLDER
Writes soul.fbx, soul.blend and view-*.png (see page.py for the page beside the sheet).

Units: the head is 1 wide. Face looks along -X, up is +Z, the tail trails to +X and down.
One closed body lofted through the side view's outline (front/lower point, back/upper point per ring), with the
eyes and mouth cut INTO it (never stuck on). Colour is vertex colour only: no texture.
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

OUT = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
OUT.mkdir(parents=True, exist_ok=True)

PX, CX, CY = 215.0, 1287.0, 612.0          # sheet pixels per head width; head centre in the side view
SEG = 16


def P(px, py):
    return Vector(((px - CX) / PX, 0.0, (CY - py) / PX))


# Side view, sheet pixels: (front or lower outline point, back or upper outline point), head top to tail.
# The back of the head bulges (to x 1388); the tail's first half is the painting's lit mass, not just its core.
PAIRS = [((1282, 510), (1330, 510)), ((1250, 520), (1350, 520)), ((1213, 545), (1369, 545)),
         ((1194, 580), (1383, 580)), ((1188, 620), (1388, 620)), ((1192, 662), (1386, 656)),
         ((1208, 696), (1384, 682)), ((1236, 730), (1392, 704)), ((1280, 762), (1408, 718)),
         ((1332, 782), (1430, 728)), ((1384, 788), (1452, 738)), ((1430, 790), (1476, 751)),
         ((1466, 794), (1494, 768)), ((1489, 803), (1508, 789))]
# Sideways half-size. Head: 1.13 x the side view's (215 wide, 190 deep). Tail: a wide flat ribbon that leaves the
# whole underside of the head (the front view: about half the head's width under the chin), never a thin stalk.
WIDE = [1.13, 1.13, 1.13, 1.13, 1.11]                 # the taper starts at mouth level, so no shoulder where the tail leaves
TAIL_HALF = [.455, .41, .365, .32, .28, .24, .195, .15, .105]
SWING = [0, 0, 0, 0, 0, -.01, -.03, -.06, -.10, -.14, -.18, -.22, -.26, -.29]                   # swings one way only (-Y: viewer's right)
TOP = (1305, 506)
CURL = [(1509, 823, 9.5), (1497, 851, 7.5), (1471, 860, 5.6), (1450, 848, 4), (1449, 828, 2.6)]  # centre, radius (pixels): an open spiral thinning to a wisp
CURL_HALF = [.08, .06, .045, .03, .018]
CURL_SWING = [-.34, -.37, -.38, -.36, -.34]
TIP, TIP_SWING = (1463, 817), -.34

# Face heights from the FRONT view (eyes 37% down the head, mouth 55% to 83%); the side view draws them higher.
EYE_Y, EYE_Z, EYE_R = .22, .13, (.12, .107, .135)      # centre off the middle, height, radii (deep, wide, tall)
MOUTH_HALF, MOUTH_CORNER_Z, MOUTH_TOP_Z, MOUTH_BOTTOM_Z, MOUTH_BACK_X = .29, -.05, -.11, -.35, -.21

BODY_RAMP = [(.49, (.96, 1.0, .96)), (.25, (.76, .98, .80)), (-.10, (.47, .92, .60)), (-.40, (.45, .93, .50)),
             (-.65, (.28, .85, .47)), (-.90, (.18, .72, .50)), (-1.10, (.14, .62, .48))]  # height -> sRGB; lime under the mouth
HOLLOW_RIM, HOLLOW_DEEP = (.075, .50, .34), (.06, .40, .30)

Y = Vector((0, 1, 0))


def rings():
    out = []
    for i, ((f, b), swing) in enumerate(zip(PAIRS, SWING)):
        F, B = P(*f), P(*b)
        a = (F - B).length / 2
        out.append(((F + B) / 2 + Y * swing, (F - B).normalized(), a, a * WIDE[i] if i < len(WIDE) else TAIL_HALF[i - len(WIDE)]))
    # One smooth in-between ring in every gap of the head and tail root, so no outline has straight runs.
    fine = []
    for i, ring in enumerate(out):
        fine.append(ring)
        if i < 10:
            p0, p1, p2, p3 = out[max(i - 1, 0)], ring, out[i + 1], out[min(i + 2, len(out) - 1)]
            mid = [(-p0[k] + 9 * p1[k] + 9 * p2[k] - p3[k]) / 16 for k in range(4)]
            if i == 0:                                                           # no ring before the first: keep the dome round
                mid[2], mid[3] = (p1[2] + p2[2]) / 2 * 1.06, (p1[3] + p2[3]) / 2 * 1.06
            fine.append((mid[0], mid[1].normalized(), mid[2], mid[3]))
    out = fine
    # The curl: its drawn centres plus one smooth in-between point each (Catmull-Rom), so it reads round.
    knots = [(out[-1][0], out[-1][2], out[-1][3])] + [(P(x, y) + Y * s, r / PX, h) for (x, y, r), s, h in zip(CURL, CURL_SWING, CURL_HALF)]
    knots.append((P(*TIP) + Y * TIP_SWING, 0, 0))
    path = [knots[0]]
    for i in range(1, len(knots) - 1):
        p0, p1, p2, p3 = knots[i - 1], knots[i], knots[i + 1], knots[min(i + 2, len(knots) - 1)]
        path.append(p1)
        path.append(((-p0[0] + 9 * p1[0] + 9 * p2[0] - p3[0]) / 16, (p1[1] + p2[1]) / 2, (p1[2] + p2[2]) / 2))
    path.append(knots[-1])
    for i in range(1, len(path) - 1):
        t = path[i + 1][0] - path[i - 1][0]
        t.y = 0
        t.normalize()
        out.append((path[i][0], Vector((t.z, 0, -t.x)), path[i][1], path[i][2]))
    return out


def body():
    bm = bmesh.new()
    top = bm.verts.new(P(*TOP))
    loops = []
    for centre, n, a, b in rings():
        loops.append([bm.verts.new(centre + n * (a * math.cos(2 * math.pi * j / SEG)) + Y * (b * math.sin(2 * math.pi * j / SEG)))
                      for j in range(SEG)])
    tip = bm.verts.new(P(*TIP) + Y * TIP_SWING)
    for j in range(SEG):
        k = (j + 1) % SEG
        bm.faces.new((top, loops[0][j], loops[0][k]))
        for lo, hi in zip(loops, loops[1:]):
            bm.faces.new((lo[j], hi[j], hi[k], lo[k]))
        bm.faces.new((loops[-1][j], tip, loops[-1][k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def cutters(surface):
    bm = bmesh.new()
    tree = BVHTree.FromBMesh(surface)
    for side in (-1, 1):
        hit = tree.ray_cast(Vector((-3, side * EYE_Y, EYE_Z)), Vector((1, 0, 0)))[0]
        made = bmesh.ops.create_uvsphere(bm, u_segments=14, v_segments=6, radius=1)["verts"]
        for v in made:
            v.co = Vector((v.co.x * EYE_R[0], v.co.y * EYE_R[1], v.co.z * EYE_R[2])) + hit
    n = 14
    outline = []
    for i in range(n + 1):                                                        # the smile line, corner to corner
        y = MOUTH_HALF * (2 * i / n - 1)
        outline.append((y, MOUTH_TOP_Z + (MOUTH_CORNER_Z - MOUTH_TOP_Z) * (y / MOUTH_HALF) ** 2))
    for i in range(1, n):                                                         # the round bottom, back again
        y = MOUTH_HALF * math.cos(math.pi * i / n)
        outline.append((y, MOUTH_CORNER_Z - (MOUTH_CORNER_Z - MOUTH_BOTTOM_Z) * math.sin(math.pi * i / n)))
    front = [bm.verts.new((-.9, y, z)) for y, z in outline]
    back = [bm.verts.new((MOUTH_BACK_X, y, z)) for y, z in outline]
    bm.faces.new(front)
    bm.faces.new(back[::-1])
    for i in range(len(outline)):
        k = (i + 1) % len(outline)
        bm.faces.new((front[i], front[k], back[k], back[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.material_index = 1
    return bm


def obj(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    return o


def ramp(z):
    for (z0, c0), (z1, c1) in zip(BODY_RAMP, BODY_RAMP[1:]):
        if z >= z1:
            t = min(1, max(0, (z0 - z) / (z0 - z1)))
            return [c0[i] + (c1[i] - c0[i]) * t for i in range(3)]
    return list(BODY_RAMP[-1][1])


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete()
skin, hollow = bpy.data.materials.new("soul"), bpy.data.materials.new("hollow")
shape = body()
soul = obj("soul", shape)
cut = obj("cut", cutters(shape))
for o in (soul, cut):
    o.data.materials.append(skin)
    o.data.materials.append(hollow)
mod = soul.modifiers.new("cut", "BOOLEAN")
mod.operation, mod.object, mod.solver = "DIFFERENCE", cut, "EXACT"
bpy.context.view_layer.objects.active = soul
bpy.ops.object.modifier_apply(modifier=mod.name)
bpy.data.objects.remove(cut)

bm = bmesh.new()
bm.from_mesh(soul.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.002)
bmesh.ops.triangulate(bm, faces=bm.faces)
paint = bm.loops.layers.color.new("Color")
for f in bm.faces:
    f.smooth = True
    for loop in f.loops:
        co = loop.vert.co
        if f.material_index == 1:
            t = min(1, max(0, (co.x + .44) / .2))                                  # deeper in = darker
            rgb = [HOLLOW_RIM[i] + (HOLLOW_DEEP[i] - HOLLOW_RIM[i]) * t for i in range(3)]
        else:
            rgb = ramp(co.z)
        loop[paint] = (*rgb, 1)
for e in bm.edges:
    e.smooth = len({f.material_index for f in e.link_faces}) == 1                  # a crisp rim round each hollow
open_edges = sum(1 for e in bm.edges if len(e.link_faces) != 2)
tris = len(bm.faces)
bm.to_mesh(soul.data)
soul.data.color_attributes.active_color_name = "Color"
soul.data.color_attributes.render_color_index = soul.data.color_attributes.find("Color")
soul.data.materials.clear()
soul.data.materials.append(skin)
for p in soul.data.polygons:
    p.material_index = 0
lo = [min(v.co[i] for v in soul.data.vertices) for i in range(3)]
hi = [max(v.co[i] for v in soul.data.vertices) for i in range(3)]
print("SOUL triangles", tris, "open edges", open_edges, "size", [round(h - l, 3) for l, h in zip(lo, hi)],
      "low", [round(v, 3) for v in lo])

bpy.ops.object.select_all(action="DESELECT")
soul.select_set(True)
bpy.ops.export_scene.fbx(filepath=str(OUT / "soul.fbx"), use_selection=True, object_types={"MESH"},
                         mesh_smooth_type="EDGE", colors_type="SRGB")

# Views: plain studio light with the model's own vertex colours, see-through background (page.py lays them out).
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sh = sc.display.shading
sh.light, sh.color_type, sh.show_cavity, sh.show_shadows, sh.show_object_outline = "STUDIO", "VERTEX", True, False, False
sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"                                     # colours as painted, not toned down
sc.render.resolution_x = sc.render.resolution_y = 800
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
bpy.context.collection.objects.link(cam)
cam.data.type, cam.data.ortho_scale = "ORTHO", 2.0
sc.camera = cam
LOOK = Vector((.35, .1, -.3))
VIEWS = {"front": (-1, 0, 0), "side": (0, -1, 0), "back": (1, 0, 0), "top": (0, 0, 1), "under": (0, 0, -1),
         "quarter": (-.75, -.55, .35), "behind": (.8, .35, .45)}
for name, d in VIEWS.items():
    d = Vector(d).normalized()
    cam.location = LOOK + d * 6
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    for look in ("view", "flat"):                                                # flat: no shading, as a glowing part draws
        sh.light, sh.show_cavity = ("STUDIO", True) if look == "view" else ("FLAT", False)
        sc.render.filepath = str(OUT / f"{look}-{name}.png")
        bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "soul.blend"))
