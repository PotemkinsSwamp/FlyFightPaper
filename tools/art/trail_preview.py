"""A trail as a 3D video, before any upload:
    blender -b --factory-startup --python tools/art/trail_preview.py -- <id> [frame ...]
        -> .planning/skins/trails/<id>.mp4, or <id>-f<frame>.png stills when frames are given
Plays config/trails.json in a 3D scene: the real starter plane (plane_assembly.py) flies a weaving path over a floor
with boxes, at its normal speed, then boosting. First shot: the game's own chase camera (24 studs behind, 6 above,
70 degrees). Second shot: from another plane flying alongside. Pieces are the 3D models of trail_pieces.py (star, flake,
shard, spark, puff, bolt; soft is a smoke card facing the camera), scattered at random sizes round the path and tumbling; a
ribbon is a strip laid along the path, or several thin strands wound round each other.
Mythical drafts add a measured close chase and write to trails/mythical-review.
It imitates the game's drawing; the real look is confirmed in Studio after upload."""
import sys, os, json, math, random, subprocess, tempfile, shutil, bpy
import numpy as np
from mathutils import Vector, Matrix, Quaternion
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import plane_assembly as pa, trail_pieces
import trail_finishes
import trail_surf
import trail_cloak
import trail_spark_showers
import trail_skids

ARGS = sys.argv[sys.argv.index("--") + 1:]; TRAIL, _, option = ARGS[0].partition(":"); STILLS = [int(a) for a in ARGS[1:]]
CFG = json.load(open(pa.ROOT / "config/trails.json")); LIFE = CFG["life"]
with open(pa.ROOT / "tools/art/trail_drafts.json") as file:
    draft = json.load(file)["trails"].get(TRAIL, {})
SPEC = dict(CFG["trails"].get(TRAIL, draft))
if "preview_skin" in draft:
    SPEC["preview_skin"] = draft["preview_skin"]
CARDS = ("soft", "square")                                                    # flat cards that face the camera (particles in the game)
OUT = pa.ROOT / ".planning/skins/trails"; FPS, SECONDS, SUB, NORMAL, BOOST, CUT = 24, 8.0, 4, 105.0, 150.0, 4.4
if option:
    with open(pa.ROOT / "tools/art/legendary_trail_options.json") as file:
        review = json.load(file)[TRAIL]
    if option in ("A", "B"):
        overrides = review["alternate"] if option == "B" else {}
        pieces = [p | overrides.get(p.get("layer", p["model"]), {}) for p in review["pieces"]]
    else:
        pieces = review["revisions"][option]
        if isinstance(pieces, str):
            pieces = review["revisions"][pieces]  # Two spark treatments can use the same tire tracks.
    SPEC = dict(SPEC, pieces=pieces)
    OUT = OUT / "legendary-review"
    OUT.mkdir(exist_ok=True)
    TRAIL += "-" + option
elif SPEC.get("mythical_round"):
    OUT = OUT / "mythical-review"
    OUT.mkdir(exist_ok=True)
elif SPEC.get("preview_skin"):
    with open(pa.ROOT / "tools/art/legendary_trail_options.json") as file:
        option = json.load(file)[TRAIL]["approved"]
CARD_VIEW = os.environ.get("TRAIL_CARD")                                      # a folder: stills from behind and above, about 42 degrees down, close on the trail (the fold cam cards' reference)
if CARD_VIEW: OUT = type(pa.ROOT)(CARD_VIEW)
rng = random.Random(7)

def smooth(x): x = min(max(x, 0.0), 1.0); return x * x * (3 - 2 * x)
def speed(t): return NORMAL + (BOOST - NORMAL) * (smooth((t - 1.8) / 0.5) - smooth((t - 3.4) / 0.6) + smooth((t - 5.9) / 0.5) - smooth((t - 7.2) / 0.6))
def growth(v): return 1 + (CFG["fast_growth"] - 1) * min(max((v / NORMAL - 1) / (CFG["fast_at"] - 1), 0), 1)
def path(s): return Vector((16 * math.sin(s / 75), s, 46 + 6 * math.sin(s / 105 + 1)))
def frame_at(s, v):
    """The plane's place and its right, nose and up directions at distance s along the path, banked into its turn."""
    p, nose = path(s), (path(s + 1) - path(s - 1)).normalized()
    side = (path(s + 6) - 2 * p + path(s - 6)) / 36                          # how hard the path bends, a stud
    right = nose.cross(Vector((0, 0, 1))).normalized(); bank = math.atan(side.dot(right) * v * v / 196.2) * 2.2
    q = Quaternion(nose, bank); right = q @ right
    return p, right, nose, right.cross(nose).normalized()
def lin(c): return tuple(((x / 255 + 0.055) / 1.055) ** 2.4 if x > 10 else x / 255 / 12.92 for x in c) + (1.0,)

def look(kind):
    """A material that takes each piece's own colour and see-through share: crinkled foil, cotton, soft smoke or a light."""
    m = bpy.data.materials.new(kind); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]; own = nt.nodes.new("ShaderNodeObjectInfo")
    m.surface_render_method = "DITHERED"; nt.links.new(own.outputs["Alpha"], b.inputs["Alpha"])
    nt.links.new(own.outputs["Color"], b.inputs["Base Color"]); nt.links.new(own.outputs["Color"], b.inputs["Emission Color"])
    def bumpy(scale, strength):
        n, bump = nt.nodes.new("ShaderNodeTexNoise"), nt.nodes.new("ShaderNodeBump"); n.inputs["Scale"].default_value = scale; n.inputs["Detail"].default_value = 7; bump.inputs["Strength"].default_value = strength
        nt.links.new(n.outputs["Fac"], bump.inputs["Height"]); nt.links.new(bump.outputs["Normal"], b.inputs["Normal"])
    if kind == "foil":
        b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value, b.inputs["Emission Strength"].default_value = 0.4, 0.32, 0.1; bumpy(7, 0.7)
    elif kind == "glow": b.inputs["Emission Strength"].default_value = 9
    elif kind == "steel":
        b.inputs["Metallic"].default_value = 0.70
        b.inputs["Roughness"].default_value = 0.29
        b.inputs["Emission Strength"].default_value = 0.12
    elif kind == "incandescent":
        nt.links.remove(b.inputs["Base Color"].links[0])
        b.inputs["Base Color"].default_value = (0, 0, 0, 1)
        b.inputs["Emission Strength"].default_value = 1.0
    elif kind in ("soft", "fire"):                                           # a round patch, lumpy at its rim, fading to nothing
        b.inputs["Roughness"].default_value, b.inputs["Emission Strength"].default_value = 1.0, 0.35
        if kind == "fire":                                                   # fire is its own light: its exact colour, not shaded by the sun
            nt.links.remove(b.inputs["Base Color"].links[0]); b.inputs["Base Color"].default_value = (0, 0, 0, 1); b.inputs["Emission Strength"].default_value = 1.0
        tc, ln, n = nt.nodes.new("ShaderNodeTexCoord"), nt.nodes.new("ShaderNodeVectorMath"), nt.nodes.new("ShaderNodeTexNoise")   # the card's own -0.5..0.5
        ln.operation = "LENGTH"; n.noise_dimensions = "4D"; n.inputs["Scale"].default_value = 3.2; n.inputs["Detail"].default_value = 5
        w = nt.nodes.new("ShaderNodeMath"); w.operation = "MULTIPLY"; w.inputs[1].default_value = 40; nt.links.new(own.outputs["Random"], w.inputs[0]); nt.links.new(w.outputs[0], n.inputs["W"])
        nt.links.new(tc.outputs["Object"], ln.inputs[0]); nt.links.new(tc.outputs["Object"], n.inputs["Vector"])
        lump = nt.nodes.new("ShaderNodeMath"); lump.operation = "MULTIPLY_ADD"; lump.inputs[1].default_value = 0.3; nt.links.new(n.outputs["Fac"], lump.inputs[0]); nt.links.new(ln.outputs["Value"], lump.inputs[2])
        rim = nt.nodes.new("ShaderNodeMapRange"); rim.interpolation_type = "SMOOTHSTEP"; rim.inputs["From Min"].default_value, rim.inputs["From Max"].default_value = 0.2, 0.58
        rim.inputs["To Min"].default_value, rim.inputs["To Max"].default_value = 0.9, 0.0; nt.links.new(lump.outputs[0], rim.inputs["Value"])
        al = nt.nodes.new("ShaderNodeMath"); al.operation = "MULTIPLY"; nt.links.new(rim.outputs["Result"], al.inputs[0]); nt.links.new(own.outputs["Alpha"], al.inputs[1]); nt.links.new(al.outputs[0], b.inputs["Alpha"])
    elif kind == "paper": b.inputs["Roughness"].default_value, b.inputs["Emission Strength"].default_value = 0.85, 0.12   # crisp folds
    elif kind == "bright": b.inputs["Roughness"].default_value, b.inputs["Emission Strength"].default_value = 0.35, 0.9   # a lit block that still shades
    elif kind == "glass":                                                    # a goo bubble: shiny, partly see-through
        b.inputs["Roughness"].default_value, b.inputs["Emission Strength"].default_value = 0.06, 0.3
        al = nt.nodes.new("ShaderNodeMath"); al.operation = "MULTIPLY"; al.inputs[1].default_value = 0.62; nt.links.new(own.outputs["Alpha"], al.inputs[0]); nt.links.new(al.outputs[0], b.inputs["Alpha"])
    else: b.inputs["Roughness"].default_value, b.inputs["Emission Strength"].default_value = 1.0, 0.05; bumpy(5, 0.5)   # cotton
    return m

# ---- the scene -----------------------------------------------------------------------------------------------------
sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def to_bl(p): return Vector((p[0], -p[2], p[1]))                              # Roblox (x right, y up, nose -z) -> Blender (nose +y)
def paper(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = 0.8
    img = pa.PLANES / "paper-set" / (name + "-color.png")
    if img.exists():
        t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(str(img)); m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
    else:                                                                    # the starter's plain pieces: cream paper, a blue accent
        b.inputs["Base Color"].default_value = lin(next((c for word, c in (("accent", (70, 128, 214)), ("cardboard", (196, 160, 110)), ("elastic", (60, 60, 70))) if word in name), (238, 226, 205)))
    return m
rig = bpy.data.objects.new("plane", None); sc.collection.objects.link(rig); pts = []
for piece in pa.assemble(dict(body="body_standard", nose="nose_0", wings="wings_0", tail="tail_0", weapon_mounts=[], utility="boost_twin")):
    if not piece["fbx"] or not os.path.exists(piece["fbx"]) or "sticker" in piece["name"]: continue
    before = set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=piece["fbx"])
    new = [o for o in bpy.data.objects if o not in before]; meshes = [o for o in new if o.type == "MESH"]
    for o in bpy.data.objects: o.select_set(o in meshes)
    bpy.context.view_layer.objects.active = meshes[0]; bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    for o in new:
        if o.type != "MESH": bpy.data.objects.remove(o)
    if len(meshes) > 1: bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    raw = np.array([(v.co.x, v.co.z, -v.co.y) for v in ob.data.vertices]); lo, hi = raw.min(0), raw.max(0)
    world = np.array(piece["centre"]) + (raw - (lo + hi) / 2) * np.array(piece["size"]) / np.maximum(hi - lo, 1e-6)
    for v, w in zip(ob.data.vertices, world): v.co = to_bl(w)
    ob.data.materials.clear(); ob.data.materials.append(paper(piece["name"])); ob.parent = rig
    if piece["slot"] in ("body", "nose", "wings", "tail"): pts.append(world)
P = np.concatenate(pts); MID = to_bl((P.min(0) + P.max(0)) / 2); LENGTH = P[:, 2].max() - P[:, 2].min()
for ob in rig.children: ob.location = -MID                                    # the rig's origin is the plane's middle
TAIL = Vector((0, -LENGTH / 2, 0))

def matching_plane(skin):
    rounds = {"ninja": "tail-10", "hot_rod": "whole-06", "race_car": "whole-09",
              "shark": "chin-13", "stealth": "whole-06"}
    folder = pa.ROOT / ".planning/skins" / skin / "build" / rounds[skin]
    with bpy.data.libraries.load(str(folder / "model.blend")) as (src, dst):
        assert "skin" in src.objects, folder
        dst.objects = ["skin"]
    plane = dst.objects[0]
    sc.collection.objects.link(plane)
    for starter_piece in list(rig.children):
        bpy.data.objects.remove(starter_piece, do_unlink=True)
    plane.parent = rig
    plane.rotation_euler = (0, 0, -math.pi / 2)
    plane.scale = (LENGTH,) * 3
    plane.location = (0, LENGTH / 2, 0)
    # Use the same approved atlas as the skin build. Preserve the model's UVs.
    material = bpy.data.materials.new(skin)
    material.use_nodes = True
    shader = material.node_tree.nodes["Principled BSDF"]
    texture = material.node_tree.nodes.new("ShaderNodeTexImage")
    texture.image = bpy.data.images.load(str(pa.ROOT / ".planning/skins/safety/sheets" / (skin + "-color.png")))
    material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    shader.inputs["Roughness"].default_value = 0.62
    plane.data.materials.clear()
    plane.data.materials.append(material)
    # Locate the aft face of the fuselage or Hot Rod nozzle, clear of scarves and fins.
    with np.load(folder / "mesh.npz") as parts:
        index = list(parts["names"]).index("nozzle" if skin == "hot_rod" else "body")
        vertices = parts["V"][np.unique(parts["T"][parts["part"] == index])]
    aft = vertices[vertices[:, 0] > vertices[:, 0].max() - 0.012]
    return Vector((0, (0.5 - aft[:, 0].max()) * LENGTH, np.median(aft[:, 2]) * LENGTH))

if SPEC.get("mythical_round"):
    import trail_mythical as mythical
    TAIL = mythical.load_skin(pa.ROOT, rig, LENGTH, SPEC)
elif SPEC.get("preview_skin"):
    TAIL = matching_plane(SPEC["preview_skin"])

def flat(color, rough=0.9):
    m = bpy.data.materials.new("flat"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = lin(color); b.inputs["Roughness"].default_value = rough; return m
bpy.ops.mesh.primitive_plane_add(size=6000, location=(0, 1500, 0)); floor = bpy.context.object; fm = flat((150, 160, 150)); floor.data.materials.append(fm)
ck = fm.node_tree.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 150; ck.inputs["Color1"].default_value = lin((46, 58, 70) if CARD_VIEW else (132, 150, 140)); ck.inputs["Color2"].default_value = lin((54, 66, 78) if CARD_VIEW else (164, 176, 162))
fm.node_tree.links.new(ck.outputs["Color"], fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
r3 = random.Random(11)
for i in range(0 if CARD_VIEW else 46):                                                           # boxes each side of the path: something for the trail to pass
    w, d, h = r3.uniform(18, 42), r3.uniform(18, 42), r3.uniform(14, 62); side = 1 if i % 2 else -1
    bpy.ops.mesh.primitive_cube_add(size=1, location=(side * r3.uniform(46, 150), i * 34 - 200 + r3.uniform(-10, 10), h / 2))
    box = bpy.context.object; box.scale = (w, d, h)
    box.data.materials.append(flat(r3.choice([(214, 178, 128), (226, 196, 150), (70, 128, 214), (214, 78, 72), (240, 225, 208), (63, 160, 90), (52, 60, 96)])))
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"; sc.render.resolution_x, sc.render.resolution_y = 1280, 720; sc.eevee.taa_render_samples = 24
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = lin((150, 190, 228)); w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 2.6; sun.rotation_euler = (0.75, 0, 0.5); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 3000; cam.data.sensor_fit = "VERTICAL"
def aim(eye, target, fov):
    cam.matrix_world = Matrix.Translation(eye) @ (target - eye).to_track_quat("-Z", "Y").to_matrix().to_4x4(); cam.data.angle_y = math.radians(fov)

if SPEC.get("mythical_round"):
    mythical.preview(sc, rig, TAIL, SPEC, TRAIL, OUT, STILLS, FPS, LIFE, NORMAL, BOOST,
                     frame_at, growth, aim, look, lin)
    raise SystemExit(0)

# ---- the trail's parts ---------------------------------------------------------------------------------------------
N = 56
def mix(pair, k): return pair[0] + (pair[1] - pair[0]) * k
def ribbon_object(r, j):
    me = bpy.data.meshes.new("ribbon"); me.from_pydata([(0, 0, 0)] * (2 * N + 2), [], [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(N)])
    uv = me.uv_layers.new(); me.attributes.new("fade", "FLOAT", "POINT")
    m = bpy.data.materials.new("ribbon"); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]; m.surface_render_method = "BLENDED"; m.use_backface_culling = False
    fade = nt.nodes.new("ShaderNodeAttribute"); fade.attribute_name = "fade"
    if "picture" in r:
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(str(pa.ROOT / "assets/fx/trails" / (r["picture"] + ".png")))
        mul = nt.nodes.new("ShaderNodeMath"); mul.operation = "MULTIPLY"; nt.links.new(t.outputs["Alpha"], mul.inputs[0]); nt.links.new(fade.outputs["Fac"], mul.inputs[1]); nt.links.new(mul.outputs[0], b.inputs["Alpha"])
        nt.links.new(t.outputs["Color"], b.inputs["Base Color"]); nt.links.new(t.outputs["Color"], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 0.35
    else:                                                                    # a strand: one plain glowing colour
        b.inputs["Base Color"].default_value = b.inputs["Emission Color"].default_value = lin(r["colors"][j]); b.inputs["Emission Strength"].default_value = 1.6; nt.links.new(fade.outputs["Fac"], b.inputs["Alpha"])
    if r.get("look") == "foil": b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value = 0.55, 0.3
    me.materials.append(m); ob = bpy.data.objects.new("ribbon", me); sc.collection.objects.link(ob); return ob, uv
ribbons = [(r, j) + ribbon_object(r, j) for r in SPEC.get("ribbons", []) for j in range(r.get("strands", 1))]
pools, lamps = [], []
shower = None
cloak = None
filaments = None
stream = None
skids = trail_skids.SkidMarks(sc) if option == "skid" else None
spark_intervals = {"grind": None, "skid": (0.82, 1.78), "bursts": (0.52, 0.94)}
if option in spark_intervals:
    filaments = trail_spark_showers.GrindingFan(sc, burst_interval=spark_intervals[option])
if option in ("scrape","skip"):
    shower = trail_spark_showers.Shower(sc,trail_pieces.mesh("steel_fleck"),option=="skip")
if option in ("cloak", "stream"):
    cloak = trail_cloak.Cloak(sc)
    trail_cloak.paper_floor(fm)
    if option == "stream":
        stream = trail_cloak.Stream(cloak, look("paper"))
jaws = []
if option in ("breakers", "jet"):
    jaw_mats = [flat(rgb) for rgb in ((35,87,101),(174,106,105),(255,249,213),(202,174,130),(53,55,68))]
    trail_finishes.finish(jaw_mats[2], "enamel")
    for name in ("upper_jaw","lower_jaw"):
        mesh = trail_pieces.mesh(name)
        for mat in jaw_mats:
            mesh.materials.append(mat)
        obj = bpy.data.objects.new(name,mesh)
        sc.collection.objects.link(obj)
        jaws.append(obj)
for piece in SPEC.get("pieces", []):
    me = trail_pieces.mesh(piece["model"])
    me.materials.append(look(piece["look"])); pool = []
    collection = sc.collection
    if piece["model"] == "air_pocket":
        cloak.finish(me.materials[0])
        collection = cloak.collection
    if "accent" in piece:
        accent = look(piece["look"])
        shader = accent.node_tree.nodes["Principled BSDF"]
        for socket in ("Base Color", "Emission Color"):
            if shader.inputs[socket].is_linked:
                accent.node_tree.links.remove(shader.inputs[socket].links[0])
            shader.inputs[socket].default_value = lin(piece["accent"])
        me.materials.append(accent)
    if "finish" in piece:
        for index, material in enumerate(me.materials):
            trail_finishes.finish(material, piece["finish"], accent=index == 1)
    for _ in range(int(piece["rate"] * 1.6 * piece["life"][1]) + 6):
        ob = bpy.data.objects.new(piece["model"], me); collection.objects.link(ob); pool.append(ob)
    pools.append(pool); mine = []
    for _ in range(8 if piece.get("light") else 0):                          # lightning lights the cloud round it
        lamp = bpy.data.objects.new("flash", bpy.data.lights.new("flash", "POINT")); lamp.data.color = lin(piece["colors"][0])[:3]; lamp.data.use_shadow = False; lamp.data.shadow_soft_size = 1.5
        sc.collection.objects.link(lamp); mine.append(lamp)
    lamps.append(mine)

hist = []; alive = [[] for _ in pools]; owed = [0.0] * len(pools); s = 0.0
def past(t):
    """The tail's place, right and up directions and growth at an earlier moment."""
    i = min(max(int((t - hist[0][0]) * FPS * SUB), 0), len(hist) - 1); return hist[i]
def rnd(): return Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1))).normalized()
work = tempfile.mkdtemp(prefix="trail-")
for n in range(int((SECONDS + LIFE + 0.2) * FPS * SUB)):
    t = n / (FPS * SUB) - LIFE - 0.2; v = speed(t); s += v / (FPS * SUB); g = growth(v)
    p, right, nose, up = frame_at(s, v); tail = p + right * TAIL.x + nose * TAIL.y + up * TAIL.z
    hist.append((t, tail, right, up, g))
    if skids: skids.emit(t)
    if filaments: filaments.emit(t)
    if shower: shower.emit(t,tail,right,nose,up,v)
    for i, piece in enumerate(SPEC.get("pieces", [])):
        alive[i] = [q for q in alive[i] if t - q["born"] < q["life"]]
        pattern = piece.get("pattern")
        if pattern == "bite":
            # A cluster of ten independent teeth briefly shares a jaw shape every 0.77 seconds.
            owed[i] += 10 if n % 74 == 0 else 0
        else:
            owed[i] += piece["rate"] * v / NORMAL / (FPS * SUB)
        while owed[i] >= 1:
            owed[i] -= 1; a, rad = rng.uniform(0, math.tau), piece["spread"] * math.sqrt(rng.random()); ox, oy = math.cos(a) * rad, math.sin(a) * rad
            if pattern in ("bite", "rows"):
                ox = oy = 0
            if pattern == "tracks":
                ox = (1 if rng.random() < 0.5 else -1) * 1.23 + ox * 0.36
                oy = oy * 0.50 - 0.48
            if pattern == "spark_fan":
                ox = (1 if ox >= 0 else -1) * (1.38 + 0.42 * abs(ox))
                oy = -0.48 + 0.32 * oy
            if piece.get("lattice"): ox, oy = round(ox / piece["lattice"]) * piece["lattice"], round(oy / piece["lattice"]) * piece["lattice"]   # on a grid: pieces line up
            axes = rng.choices(((nose, up, right), (right, nose, up), (up, right, nose)), piece.get("axes", (5, 3, 2)))[0]   # a grid piece's long side: along the path, across, up (`axes`: how often each)
            alive[i].append(dict(born=t, life=rng.uniform(*piece["life"]), at=tail + right * ox + up * oy, right=right, nose=nose, grid=Matrix(axes).transposed().to_quaternion() @ Quaternion((1, 0, 0), rng.randrange(4) * math.pi / 2), vel=rnd() * rng.uniform(0, piece["drift"]), g=g, seed=rng.random(),
                                 size=piece["size"][0] + (piece["size"][1] - piece["size"][0]) * rng.random() ** 2, axis=rnd(), dir=(nose + rnd() * 0.45).normalized(),
                                 turn=rng.uniform(0, math.tau), spin=math.radians(piece.get("spin", 0)) * rng.uniform(0.5, 1) * rng.choice((-1, 1)), color=lin(rng.choice(piece["colors"]))))
            if pattern in ("bite", "rows"):
                alive[i][-1]["seat"] = int(owed[i]) if pattern == "bite" else n // 2 % 10
            if pattern == "spark_fan":
                spark = alive[i][-1]
                outward = right * (1 if ox >= 0 else -1)
                spark["vel"] = outward * rng.uniform(3.5,9.0) + up*rng.uniform(-1,4)
                spark["dir"] = (-nose + spark["vel"] * 0.073).normalized()
    f = n // SUB - int((LIFE + 0.2) * FPS)
    if n % SUB or f < 0 or (STILLS and f not in STILLS): continue
    for clock in trail_finishes.CLOCKS: clock.default_value = t
    rig.matrix_world = Matrix(((right.x, nose.x, up.x, p.x), (right.y, nose.y, up.y, p.y), (right.z, nose.z, up.z, p.z), (0, 0, 0, 1)))
    if CARD_VIEW: back = 7 if os.environ.get("TRAIL_CARD_NEAR") else 26; target = p - nose * back; eye, fov = target - nose * back * 0.7 + Vector((0, 0, back * 0.62)), 50   # NEAR: close on the tail (Water Spray's jaws)
    elif f / FPS < CUT: eye, target, fov = p - nose * 24 + Vector((0, 0, 6)), p + nose * 60, 70      # shot 1: the game's chase camera
    else:                                                                    # shot 2: another player flying alongside, looking across
        side = nose.cross(Vector((0, 0, 1))).normalized(); eye, target, fov = p + side * 40 + nose * 4 + Vector((0, 0, 7)), p - nose * 24, 50
        if SPEC.get("preview_skin"):
            eye += side * 9
    aim(eye, target, fov); facing = cam.matrix_world.to_quaternion()
    if filaments: filaments.pose(t, eye, past)
    if skids: skids.pose(t, past)
    if stream: stream.pose(t, past)
    if shower: shower.pose(t,facing)
    for jaw in jaws:
        trail_surf.pose_jaw(jaw,jaw.name=="upper_jaw",t,past,option)
    for r, j, ob, uv in ribbons:                                             # a strip: one cross-line for each moment of the last second
        co, fade, mids, wide = [], [], [], []; strands = r.get("strands", 1)
        for i in range(N + 1):
            k = i / N; te, c, rt, u_, gg = past(t - k * LIFE); ang = math.tau * (r.get("twist", 0) * te + j / strands); out = rt * math.cos(ang) + u_ * math.sin(ang)
            if strands > 1: mids.append(c + out * (r["radius"] * mix(r["taper"], k) * gg)); wide.append(r["width"] * mix(r["taper"], k) * gg / 2)
            else: edge = out * (CFG["width"] * r["width"] * mix(r["taper"], k) * gg / 2); co += [c + edge, c - edge]
            fade += [1 - mix(r["fade"], k)] * 2
        for i, c in enumerate(mids):                                         # a strand faces the camera, so it reads as a round cord
            edge = (mids[min(i + 1, N)] - mids[max(i - 1, 0)]).cross(c - eye).normalized() * wide[i]; co += [c + edge, c - edge]
        ob.data.vertices.foreach_set("co", [x for vv in co for x in vv]); ob.data.attributes["fade"].data.foreach_set("value", fade)
        for poly in ob.data.polygons:
            for li, vi in zip(poly.loop_indices, poly.vertices): uv.data[li].uv = (vi // 2 / N, vi % 2)
        ob.data.update()
    for piece, pool, live, mine in zip(SPEC.get("pieces", []), pools, alive, lamps):
        lit = 0
        for ob, q in zip(pool, live + [None] * len(pool)):
            if q is None: ob.scale = (0, 0, 0); continue
            age = t - q["born"]; k = age / q["life"]; grow = CFG["grow_in"]
            if piece["model"]=="wavelet":
                grow=0.055
            size = q["size"] * q["g"] * smooth(k / grow) * (1 + (piece["shrink"] - 1) * max(0, (k - grow) / (1 - grow)) ** 1.5)
            if piece.get("flash") and not (k < 0.3 or 0.42 < k < 0.7): size = 0   # lightning: on, off, on, gone
            if piece.get("twinkle"): size *= 0.3 + 0.7 * random.Random(int(q["seed"] * 1e6) + int(t * piece["twinkle"])).random()
            at = q["at"] + q["vel"] * age + Vector((0, 0, 0.5 * piece.get("rise", 0) * age * age))
            if piece.get("run"): at = at - q["nose"] * (piece["run"] * age)     # races back along the path, like a light along a wire
            if piece.get("jump"): at = at + q["right"] * (piece["jump"] * random.Random(int(q["seed"] * 1e6) + int(t * 8)).randint(-2, 2) / 2)   # snaps sideways 8 times a second
            if piece["model"] in CARDS: turn = facing @ Quaternion((0, 0, 1), (q["turn"] if piece.get("spin") else 0) + q["spin"] * age)
            elif piece["model"] == "air_pocket":
                local_up=q["right"].cross(q["nose"]).normalized()
                basis=Matrix((q["right"],q["nose"],local_up)).transposed().to_quaternion()
                roll=0.78*math.sin(q["turn"]+age*q["spin"])
                turn=basis @ Quaternion((0,1,0),roll) @ Quaternion((1,0,0),0.39+0.70*q["seed"])
            elif piece["model"] == "wavelet":
                local_up = q["right"].cross(q["nose"]).normalized()
                turn = Matrix((q["right"],q["nose"],local_up)).transposed().to_quaternion()
                bank = 0.30*math.sin(q["born"]*7+age*4)
                if option=="jet": bank += 2.1*math.sin(q["born"]*4-age*5)
                turn = turn @ Quaternion((0,1,0),bank)
            elif piece["model"] == "ninja_star":
                # A tumbling coin motion. Vary the initial lean so adjacent stars show different faces.
                tilt = 0.28 + 0.98 * math.sin(q["turn"] + q["spin"] * age)
                turn = q["nose"].to_track_quat("Z", "Y") @ Quaternion((0, 1, 0), tilt) @ Quaternion((0, 0, 1), q["turn"] + q["spin"] * age)
            elif piece.get("align") == "grid": turn = q["grid"]                 # square to the plane as it was when the piece left
            elif piece.get("upright"): turn = Quaternion((0, 0, 1), q["turn"] + q["spin"] * age) @ Quaternion((1, 0, 0), math.pi / 2 + (q["seed"] - 0.5) * 0.5)   # stands up, turning like a sign
            elif piece.get("level"): turn = q["dir"].to_track_quat("X", "Z") @ Quaternion((1, 0, 0), (q["seed"] - 0.5) * 1.2)   # flies nose-first, right way up, banked a little
            elif piece.get("align"):
                roll = q["turn"] + (q["spin"] * age if piece["model"] == "flame_tongue" else 0)
                turn = Vector((1, 0, 0)).rotation_difference(q["dir"]) @ Quaternion((1, 0, 0), roll)
            else: turn = Quaternion(q["axis"], q["turn"] + q["spin"] * age)
            if "seat" in q:
                upper = 1 if q["seat"] < 5 else -1
                across = (q["seat"] % 5 - 2) / 2
                local_up = q["right"].cross(q["nose"]).normalized()
                if piece["pattern"] == "bite":
                    gape = 1.35 - 1.03 * smooth((age - 0.11) / 0.14)
                    release = smooth((age - 0.27) / 0.28)
                    # Let the teeth form just behind the exhaust long enough to read from the pilot's seat.
                    delay = age * (0.32 + 0.68 * release)
                    _, center, _, _, _ = past(t - delay)
                    at = center + q["vel"] * age * release
                else:
                    gape, release = 1.05, smooth((age - 0.14) / 0.48)
                spread = 0.15 + 0.85 * smooth(age / 0.075)
                at += (q["right"] * (across * 1.75) + local_up * (upper * gape * (1-0.40*across**2))) * spread
                at += (q["axis"] + local_up * upper * 0.4) * release * 1.55
                jaw = Matrix((q["right"], q["nose"], local_up)).transposed().to_quaternion()
                turn = jaw @ Quaternion((0,1,0), (math.pi if upper < 0 else 0) + upper * across * 0.43)
                turn = turn @ Quaternion(q["axis"], q["spin"] * age * release)
            ob.matrix_world = Matrix.Translation(at) @ turn.to_matrix().to_4x4() @ Matrix.Diagonal((size, size, size, 1))
            color = q["color"]
            if piece.get("pulse"):
                phase = (t * 0.92 - age * 2.1) % 1
                wave = math.exp(-((phase - 0.46) / 0.12)**2)
                if piece["pulse"] == "double":
                    wave = max(wave, 0.88 * math.exp(-((phase - 0.73) / 0.059)**2))
                bright = (0.79, 0.32, 1.65) if piece["pulse"] == "single" else (0.48, 0.45, 1.72)
                color = tuple(base * (1-wave) + peak * wave for base, peak in zip(color, bright))
            if piece.get("rainbow"):                                         # the colour runs through the list along the stream, `rainbow` times over
                runs = float(piece["rainbow"]); cols = piece["colors"] + piece["colors"][:1] * (runs > 1); x = (k * runs % 1 if runs > 1 else min(k, 1)) * (len(cols) - 1)
                i = min(int(x), len(cols) - 2); c0, c1 = lin(cols[i]), lin(cols[i + 1]); color = tuple(a + (b - a) * (x - i) for a, b in zip(c0, c1))
            gone = piece.get("vanish", 0); ob.color = tuple(color[:3]) + ((1 - smooth((k - (1 - gone)) / gone)) if gone else 1.0,)
            if mine and size > 0 and lit < len(mine): mine[lit].location = at; mine[lit].data.energy = piece["light"]; lit += 1
        for lamp in mine[lit:]: lamp.data.energy = 0
    if cloak: cloak.capture(sc,os.path.join(work,"clean.png"),rig.children if stream else ())
    sc.render.filepath = os.path.join(work, "f%04d.png" % f) if not STILLS else str(OUT / ("%s-f%03d.png" % (TRAIL, f))); bpy.ops.render.render(write_still=True)
if not STILLS:
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(FPS), "-i", os.path.join(work, "f%04d.png"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", str(OUT / (TRAIL + ".mp4"))], check=True)
shutil.rmtree(work, ignore_errors=True); print("DONE", TRAIL)
