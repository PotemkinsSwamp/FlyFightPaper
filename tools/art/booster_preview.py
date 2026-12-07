"""A new booster's Roblox pieces on real planes, before any upload: each plane put together the way the game builds it
(plane_assembly.py) in free-for-all colours (left half red, right half blue), with the booster's piece files hung under
it at that body's spot, fitted to their boxes the way Roblox places a MeshPart.

    D:/Blender/blender.exe -b --factory-startup --python tools/art/booster_preview.py -- OUT FOLDER spots
    D:/Blender/blender.exe -b --factory-startup --python tools/art/booster_preview.py -- OUT FOLDER [builds=starter,heavy2] [band=tight] [tank=0.5] [skin=SHEET.png]

FOLDER: the booster's pieces (propeller_booster.py --roblox): one FBX a piece, color.png and pieces.json (each piece's
box in the booster's own frame, studs before the body's scale; its hub, the disc its blades sweep, the strap's top).
`spots` measures where the booster sits on each of the six bodies and writes it into pieces.json ("spots": the booster
frame's origin in the plane's frame, studs before scale): the hub BEHIND studs behind the body's back end, or as far
back as the sticks stay out of the belly (rays cast up at the body with every tail and every wing set); the strap's top
sunk into the belly until its back edge touches too, but never so far that the sticks touch the belly or the blades'
disc comes within GAP of the belly or a tail. It prints each body's numbers in studs at game size.
Without `spots` it renders each named build (plane_assembly.PREVIEW_BUILDS): OUT/<build>-chase.png (the game's chase
camera: 24 studs behind, 6 above, 70 degrees), -chase-zoom (the same eye, 4x closer), -close, -under and -side.
`tank=`: the Balloon Booster at that share of its tank (the balloon thinner and shorter, its knot and clip riding up;
the Twin Bottle Rockets' soda at that level);
0.15 or less: the limp balloon); files end in -tank<share>. `skin=`: a printed skin sheet (planes/skins/<id>.png): the plane's pieces and the booster's pieces that have a skin
copy (planes/skin-sheet/) wear it; files end in -skin. Nothing is uploaded.
"""
import sys, os, math, json, bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import plane_assembly as pa
a = sys.argv[sys.argv.index("--") + 1:]; OUT, FOLDER = os.path.abspath(a[0]), os.path.abspath(a[1]); os.makedirs(OUT, exist_ok=True)
K = dict(v.split("=") for v in a[2:] if "=" in v); MAN = json.load(open(os.path.join(FOLDER, "pieces.json")))
BEHIND, GAP, TOUCH, STEP = 0.15 / 1.1, 0.08, 0.012, 0.16                      # studs before scale: the hub behind the body's end (0.15 on the starter);
                                                                              # room kept round the turning blades; how far a touching top sinks in;
                                                                              # the most the belly may rise along the strap's top
SKIN = K.get("skin") and os.path.abspath(K["skin"]); SHEETS = str(pa.PLANES / "skin-sheet")   # a printed skin sheet: every piece with a skin copy wears it
COPIES = json.load(open(pa.ROOT / "config" / "skin-pieces.json"))["pieces"]
if SKIN: pa.FBX_DIRS = [pa.PLANES / "skin-sheet"] + pa.FBX_DIRS
BODIES = ["body_standard", "body_slim", "body_heavy", "body_standard_mk2", "body_slim_mk2", "body_heavy_mk2"]
lin = lambda c: tuple((v / 255) ** 2.2 for v in c)
RED, BLUE, WHITE, YELLOW, DARK = lin((214, 78, 72)), lin((70, 128, 214)), lin((252, 252, 255)), lin((255, 212, 20)), lin((80, 80, 90))   # Aircraft.luau
def to_bl(p): return Vector((p[0], -p[2], p[1]))                              # Roblox (x right, y up, nose -z) -> Blender
RAW = {}                                                                      # fbx -> its points (Roblox axes) and faces, read once


def material(name, color=None, tint=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = 0.8; b.inputs["Specular IOR Level"].default_value = 0.0      # paper: no shine
    if color and os.path.exists(color):
        x = nt.nodes.new("ShaderNodeTexImage"); x.image = bpy.data.images.load(color, check_existing=True); out = x.outputs[0]
        if tint:
            mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs["Factor"].default_value = 1.0
            nt.links.new(out, mix.inputs["A"]); mix.inputs["B"].default_value = (*tint, 1); out = mix.outputs["Result"]
        nt.links.new(out, b.inputs["Base Color"])
    else: b.inputs["Base Color"].default_value = (*(tint or (0.7, 0.7, 0.7)), 1)
    return m


def piece(fbx, centre, size, keep=None):
    """An FBX fitted to its box (Roblox axes), as a MeshPart sits: (points, faces), and its Blender object when `keep`
    names it (left at the origin: the caller moves its points)."""
    ob = None
    if fbx not in RAW or keep:
        before = set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=fbx)
        new = [o for o in bpy.data.objects if o not in before]; meshes = [o for o in new if o.type == "MESH"]
        for o in bpy.data.objects: o.select_set(o in meshes)
        bpy.context.view_layer.objects.active = meshes[0]; bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
        for o in new:
            if o.type != "MESH": bpy.data.objects.remove(o)
        if len(meshes) > 1: bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        RAW[fbx] = (np.array([(v.co.x, v.co.z, -v.co.y) for v in ob.data.vertices]), [list(p.vertices) for p in ob.data.polygons])
        if keep: ob.name = keep
        else: bpy.data.objects.remove(ob); ob = None
    raw, faces = RAW[fbx]; lo, hi = raw.min(0), raw.max(0)
    return np.array(centre) + (raw - (lo + hi) / 2) * np.array(size) / np.maximum(hi - lo, 1e-6), faces, ob


def tree(parts):
    v, f = [], []
    for pts, faces in parts: n = len(v); v += [to_bl(p) for p in pts]; f += [[n + i for i in face] for face in faces]
    return BVHTree.FromPolygons(v, f)


def plane(build, keep=False):
    """The built plane's pieces a booster can touch, in studs before the body's scale: {slot: [(points, faces)]}, the
    body's factor and its back end. `keep`: the Blender objects stay, dressed in the game's free-for-all colours."""
    info = {}; pieces = pa.assemble(build, info); f = info["factor"]; hull = {}
    for p in pieces:
        if not p["fbx"] or not os.path.exists(p["fbx"]) or "sticker" in p["name"] or p["slot"] == "booster": continue
        world, faces, ob = piece(p["fbx"], p["centre"], p["size"], keep and p["name"])
        if p["slot"] != "weapon": hull.setdefault(p["slot"], []).append((world / f, faces))
        if not ob: continue
        for v, w in zip(ob.data.vertices, world): v.co = to_bl(w)
        ob.data.materials.clear(); nm = p["name"]; pic = os.path.splitext(p["fbx"])[0] + "-color.png"
        if p["slot"] == "weapon":
            folder = os.path.dirname(os.path.dirname(p["fbx"]))
            img = next((os.path.join(folder, n) for n in ("color.png", "meshy-base_color.png") if os.path.exists(os.path.join(folder, n))), None)
            ob.data.materials.append(material(nm, img if ob.data.uv_layers else None))
        else:
            tint = YELLOW if "tape" in nm else WHITE if "accent" in nm else DARK if "cardboard" in nm or "tube" in nm else RED if nm.endswith("-L") else BLUE if nm.endswith("-R") else WHITE
            ob.data.materials.append(material(nm, SKIN) if SKIN and nm in COPIES else material(nm, pic, tint))
    return hull, f, max(float(pts[:, 2].max()) for pts, _ in hull["body"])


def booster(keep=False):
    return {r["piece"]: piece(os.path.join(SHEETS if SKIN and r["skin"] else FOLDER, r["piece"] + ".fbx"), r["centre"], r["size"], keep and r["piece"]) for r in MAN["pieces"]}


def measure(body):
    """This body's spot and how much room it leaves, over every tail and every wing set."""
    builds = [dict(body=body, nose="nose_0", wings="wings_0", tail="tail_%d" % t) for t in range(6)] + \
             [dict(body=body, nose="nose_0", wings="wings_%d" % w, tail="tail_0") for w in range(1, 6)]
    hulls = []
    for b in builds:
        hull, f, end = plane(b); hulls.append((b["tail"] + "/" + b["wings"], tree([g for s in hull.values() for g in s])))
    belly = tree(hull["body"]); B = booster(); hub = np.array(MAN["hub"]) if "hub" in MAN else None   # only the propeller has a hub and blades
    R, half = MAN.get("disc_radius"), MAN.get("disc_half_thick"); spare = {r["piece"] for r in MAN["pieces"] if r.get("Role") == "limp"}
    strap = np.vstack([B[n][0] for n in B if "-strap" in n]); top = strap[strap[:, 1] > MAN["strap_top"] - 1e-3]
    if hub is not None: solid = np.vstack([B[n][0] for n in B if n.endswith(("-stick", "-tape"))]); solid = solid[solid[:, 1] > 0]   # what must stay out of the belly
    else: solid = np.vstack([B[n][0] for n in B if "-strap" not in n and n not in spare])
    up = Vector((0, 0, 1))
    def under(bvh, x, z):                                                     # the lowest surface above the ground there (None: open sky)
        h = bvh.ray_cast(Vector((x, -z, -50)), up)[0]; return h.z if h else None
    def room(spot):
        """(the sticks' least room under any hull, the blade disc's least room to any hull and where; below 0: it cuts in)."""
        s = np.array(spot); stick = min((h - p[1] for _, bvh in hulls for p in solid + s for h in [under(bvh, p[0], p[2])] if h is not None and (hub is not None or h > p[1] - 0.6)), default=9.0)
        if hub is None: return stick, (9.0, "no blades")
        c = hub + s; ring = [(c[0] + r * R * math.cos(t), c[1] + r * R * math.sin(t), c[2] + k * half) for r in (1, 0.8, 0.55) for t in np.linspace(0, 2 * math.pi, 48, endpoint=False) for k in (-1, 1)]
        disc = tree([(np.array(ring[:96]), [list(range(0, 96, 2)), list(range(1, 96, 2))] + [[2 * i, 2 * i + 1, (2 * i + 3) % 96, (2 * i + 2) % 96] for i in range(48)])])
        best = (9.0, "")
        for name, bvh in hulls:
            d = -1.0 if bvh.overlap(disc) else min(bvh.find_nearest(to_bl(p))[3] for p in ring)
            if d < best[0]: best = (d, name)
        return stick, best
    # the propeller: as far back as the sticks stay out of the belly. Any other booster: at today's booster spot
    # ("place_z": its strap's middle in the plane's frame), nudged along the body only if it does not fit there
    for back in (np.arange(BEHIND, -3.0, -0.02) if hub is not None else [d * k for d in np.arange(0, 1.5, 0.05) for k in (1, -1)]):
        z = end + back - hub[2] if hub is not None else MAN["place_z"] - MAN["strap_z"] + back
        hits = [h for x in np.linspace(top[:, 0].min(), top[:, 0].max(), 9) for q in np.linspace(top[:, 2].min(), top[:, 2].max(), 9) for h in [under(belly, x, q + z)] if h is not None]
        if len(hits) < 81: continue                                           # the strap's top must be under the body all over
        y = min(hits) - MAN["strap_top"] + TOUCH; slope = max(hits) - min(hits)
        if slope > STEP: continue                                             # not half under a step in the belly (the standard body's slope: 0.13)
        stick, disc = room((0, y, z))
        if stick >= 0 and disc[0] >= 0: break
    sink = 0.0
    for more in np.arange(0.0, slope + 0.005, 0.01):                         # sink the strap in until its back edge touches too, while there is room
        s2, d2 = room((0, y + more, z))
        if s2 < 0.01 or d2[0] < GAP: break
        sink, stick, disc = more, s2, d2
    spot = [0.0, round(y + sink, 4), round(z, 4)]
    print("SPOT %-18s scale %.3f  %+.2f studs from its place (propeller: its hub from the body's end)  strap sunk %.2f (gap left at its back %.2f)  sticks to belly %.2f  blades' disc to hull %.2f (%s)"
          % (body, f, back * f, (sink + TOUCH) * f, max(0, slope - sink) * f, stick * f, disc[0] * f, disc[1]))
    return spot


if "spots" in a:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MAN["spots"] = {b: measure(b) for b in BODIES}
    json.dump(MAN, open(os.path.join(FOLDER, "pieces.json"), "w"), indent=1); sys.exit()

for build in K.get("builds", "starter").split(","):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; RAW.clear()
    loadout = dict(pa.PREVIEW_BUILDS[build]); loadout.pop("utility", None); hull, f, end = plane(loadout, keep=True)
    spot = np.array(MAN["spots"][loadout["body"]]); pic = os.path.join(FOLDER, MAN["picture"]); pts = []
    for name, (local, faces, ob) in booster(keep=True).items():
        if "-band-" in name and not name.endswith(K.get("band", "tight")): bpy.data.objects.remove(ob); continue
        row = next(r for r in MAN["pieces"] if r["piece"] == name); air = float(K.get("tank", 1)); limp = air <= 0.15
        if row.get("Role") == ("tank" if limp else "limp"): bpy.data.objects.remove(ob); continue   # near empty the limp balloon takes the full one's place
        fat, long = max(air, 0.15) ** (5 / 12), max(air, 0.15) ** (1 / 6)     # the balloon thins faster than it shortens (decision note), about its top-back point
        if row.get("Role") == "tank" and "soda" in MAN:                      # the bottles' soda: squashed toward the bottle's bottom, and narrowed about its
            so = MAN["soda"]; ax = math.copysign(so["axis"], row["centre"][0])    # bottle's middle line just enough to stay inside the plastic
            wide = min(1.0, math.sqrt(max(0.0, so["inside"] ** 2 - (so["bottom"] * (1 - air)) ** 2)) / so["radius"])
            back = so["neck_z"] + (local[:, 2] - so["neck_z"]) * air if row.get("Neck") else local[:, 2]   # the shoulder's soda also draws back toward the body
            local = np.column_stack([ax + (local[:, 0] - ax) * wide, so["bottom"] + (local[:, 1] - so["bottom"]) * air, back])
        elif row.get("Role") == "tank": local = np.array(MAN["anchor"]) + (local - MAN["anchor"]) * (fat, fat, long)
        if row.get("Role") == "rider": local = local + (0, MAN["neck_drop"] * (1 - fat), 0)   # the knot and the clip ride up with the balloon's neck
        if row.get("Role") == "spin":                                         # the propeller at its resting angle, about its own middle
            c, t = np.array(row["centre"]), math.radians(MAN["rest_degrees"]); d = local - c
            local = c + np.column_stack([d[:, 0] * math.cos(t) - d[:, 1] * math.sin(t), d[:, 0] * math.sin(t) + d[:, 1] * math.cos(t), d[:, 2]])
        world = (local + spot) * f; pts += list(world)
        for v, w in zip(ob.data.vertices, world): v.co = to_bl(w)
        ob.data.materials.clear()
        tint = RED if name.endswith("-L") and row.get("Region") else BLUE if name.endswith("-R") and row.get("Region") else None   # the team's halves
        ob.data.materials.append(material(name, SKIN) if SKIN and row["skin"] else material(name, pic, tint))
        if row.get("Clear"):                                                  # a see-through piece: one plain colour, as the game draws it
            m = material(name + "-clear", None, lin((178, 245, 135))); m.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = 1 - float(row["Clear"])
            m.surface_render_method = "BLENDED"; ob.data.materials.clear(); ob.data.materials.append(m)
        for p in ob.data.polygons: p.use_smooth = True
    # light: even light from all round like Roblox's ambient, plus a sun; more all-round light and less sun than
    # skin_preview.py: a booster hangs in the plane's shade, and at 0.55 / 1.4 its paint showed 25-30% dark
    sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"; sc.render.resolution_x, sc.render.resolution_y = 1280, 720
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; wn = w.node_tree; bg = wn.nodes["Background"]; bg.inputs[0].default_value = (0.72, 0.76, 0.84, 1)
    s2 = wn.nodes.new("ShaderNodeBackground"); s2.inputs[1].default_value = 0.85; s2.inputs[0].default_value = (1, 1, 1, 1)
    lp = wn.nodes.new("ShaderNodeLightPath"); wm = wn.nodes.new("ShaderNodeMixShader"); wn.links.new(lp.outputs["Is Camera Ray"], wm.inputs[0])
    wn.links.new(s2.outputs[0], wm.inputs[1]); wn.links.new(bg.outputs[0], wm.inputs[2]); wn.links.new(wm.outputs[0], wn.nodes["World Output"].inputs[0])
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 0.8; sun.rotation_euler = (0.70, 0, 0.44); sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 500; cam.data.sensor_fit = "VERTICAL"
    tg = bpy.data.objects.new("T", None); sc.collection.objects.link(tg); con = cam.constraints.new("TRACK_TO"); con.target = tg; con.track_axis = "TRACK_NEGATIVE_Z"; con.up_axis = "UP_Y"
    pts = np.array(pts); mid = to_bl((pts.min(0) + pts.max(0)) / 2); k = f / 1.1                         # close views keep the booster the same size in the frame
    for name, eye, look, fov in (("chase", Vector((0, -24, 6)), Vector((0, 60, 0)), 70), ("chase-zoom", Vector((0, -24, 6)), mid + Vector((0, 0, 0.8 * k)), 17.5),
                                 ("close", mid + Vector((-3.4, -4.6, 0.3)) * k, mid + Vector((0, 0.3, 0.3)) * k, 30), ("under", mid + Vector((-2.6, -3.6, -1.9)) * k, mid, 30),
                                 ("side", mid + Vector((-7, 0, 0)) * k, mid + Vector((0, 0, 0.3)) * k, 30)):
        cam.location, tg.location, cam.data.angle = eye, look, math.radians(fov)
        sc.render.filepath = os.path.join(OUT, "%s-%s%s%s.png" % (build, name, "-skin" if SKIN else "", "-tank%s" % K["tank"] if "tank" in K else "")); bpy.ops.render.render(write_still=True)
    print("PREVIEW", build, "booster origin at", [round(float(v), 3) for v in spot * f], "studs")
