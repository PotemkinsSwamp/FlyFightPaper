"""Write assets/models/planes/pieces.rbxmx: every plane part and booster, the weapons and the team stickers.

Run: python tools/art/plane_pieces.py
Reads planes/classic/parts.json + planes/set/parts.json (sizes, slot pivots), planes/stickers/stickers.json and
planes/uploads.json (MeshIds), planes/paper-sample + paper-set/uploads.json (paper meshes and maps).
Models are named after the catalog part id; children are MeshParts named after their FBX stem, positioned in the
assembled plane frame. Weapons (launcher_<catalog id>) come from tools/art/weapons.py (assets/models/toys/weapon-*/
pieces.json + upload.json), placed relative to the left slot's centre; each piece carries a Role attribute (and Pivot/
Axis for moving parts) for the firing animations. Boosters rebuilt as their own models (BOOSTERS) come from their
folder's pieces.json + uploads.json, pieces in the booster's own frame, with one Spot_<body> attribute per body.
Aircraft.luau clones them.
"""
import base64
import json
import math
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PLANES = ROOT / "assets/models/planes"
OUT = PLANES / "pieces.rbxmx"

PARTS = {"body_standard": ["body-paper"], "nose_0": ["nose-paper", "nose-accent"],
         "wings_0": ["wings-paper", "wings-accent", "wings-sticker-left", "wings-sticker-right"],
         "tail_0": ["tail-paper", "tail-accent"]}
# catalog weapon id -> assets/models/toys/weapon-<folder>
WEAPONS = {"pellet": "pellet", "staple": "staple", "rubber": "gatling-b", "paperclip": "paperclip",
           "eraser": "eraser", "pencil": "pencil-b", "popper": "popper", "thumbtack": "thumbtack", "crayon": "crayon",
           "spitball": "spitball"}
# Boosters rebuilt as their own models (tools/art/propeller_booster.py): catalog id -> folder under assets/models/planes.
BOOSTERS = {"boost_spool": "booster-propeller", "boost_band": "booster-balloon", "boost_twin": "booster-bottles"}
BOTTLE = (178, 245, 135)  # a booster piece with "Clear" (the bottles): plain plastic this colour, that share see-through, no picture
CLEAR = .55        # a weapon piece named "clear" (the popper's tube, the pin tub, the cup lid) is see-through plastic
TUBE_TOP = .41     # a hanging weapon's top sits where plane A's pellet tube top was, just under the wing
WING_TOP = .63     # a weapon mounted on top (the paperclip rails) sits on the wing's upper face
BODY_EDGE = 1.32   # body half-width + a little: weapons on the body-side slot (x 1.76) are pushed out past it
MATERIALS = {"SmoothPlastic": 272, "Metal": 1088}
# Weapons turned upside down (rolled about their barrel) so they hang by their flat clip side: the pellet gun's paper
# cradle was modelled sitting on a desk, straw on top; under the wing it hangs by the cradle's flat bottom (Alan 2026-11-19).
FLIP = {"pellet"}

parts = json.loads((PLANES / "classic/parts.json").read_text(encoding="utf-8"))
stickers = json.loads((PLANES / "stickers/stickers.json").read_text(encoding="utf-8"))
meshes = json.loads((PLANES / "uploads.json").read_text(encoding="utf-8"))["meshes"]
# The slimmed copies in the same boxes (tools/art/part_conditions.py, @2 = Crisp) take the place of the paper pieces' first meshes.
SLIM = {k[:-2]: v["mesh"] for k, v in json.loads((PLANES / "conditions/uploads.json").read_text(encoding="utf-8")).items() if k.endswith("@2") and "mesh" in v}
SLIM_BOX = {r["piece"][:-2]: r for r in json.loads((PLANES / "conditions/pieces.json").read_text(encoding="utf-8"))["pieces"] if r["piece"].startswith("body_heavy_mk2") and r["piece"].endswith("@2")}  # (the roll's own: its stuck-on pieces stand out a hair further)
exports = {e["object"]: e for e in parts["exports"]}
# The other parts and boosters (tools/art/plane_set.py): same frame and slot pivots; added once their meshes are read.
SET = json.loads((PLANES / "set/parts.json").read_text(encoding="utf-8"))
BOOSTER_DROP = {b: str(round(v[1] - SET["booster_body_pivots"]["body_standard"][1], 6)) for b, v in SET["booster_body_pivots"].items()}
for e in SET["exports"]:
    exports[e["object"]] = e
    if e["object"] in meshes and e["part"] not in BOOSTERS: PARTS.setdefault(e["part"], []).append(e["object"])
# Left/right halves (tools/art/split_halves.py, named <stem>-L/-R): wings so a wide body slides them out to its sides;
# body, nose, tail and booster so a free-for-all plane is red on the left and blue on the right.
for e in json.loads((PLANES / "halves.json").read_text(encoding="utf-8"))["exports"]:
    exports[e["object"]] = e
for part, stems in PARTS.items():
    PARTS[part] = [h for s in stems for h in ((s + "-L", s + "-R") if s + "-L" in exports else (s,))]
# Team sticker spots on the other wings (Alan, 2026-10-13: every plane shows its team mark). Each is a flat, clear
# patch of paper on the wing's top, found by casting rays down onto the wing meshes in Blender (the same search put
# Classic's spot within .04 studs of its modelled one). Swept Wings' band is too narrow for a full sticker: 75%.
# They reuse Classic's placeholder meshes; Aircraft.paint swaps in the team's square/circle at the placeholder's size.
STICKER_SPOTS = {"wings_1": (2.5, .0345, -.6, .75), "wings_2": (3.2, .0424, 1.2, 1), "wings_3": (3.2, .0493, 1.2, 1),
                 "wings_4": (3.2, .0526, 1.2, 1), "wings_5": (2.9, .0447, .1, 1)}
for wing, (x, y, z, scale) in STICKER_SPOTS.items():
    for side, sign in (("left", -1), ("right", 1)):
        model = exports[f"wings-sticker-{side}"]
        exports[f"{wing}-sticker-{side}"] = dict(model, center_offset_from_slot=[sign * x, y, z], mesh=meshes[model["object"]],
                                                 size=[round(model["size"][0] * scale, 4), model["size"][1], round(model["size"][2] * scale, 4)])
        PARTS[wing].append(f"{wing}-sticker-{side}")


def attributes(**values):
    """Roblox AttributesSerialize blob for string attributes."""
    blob = struct.pack("<I", len(values))
    for key, value in values.items():
        k, v = key.encode(), value.encode()
        blob += struct.pack("<I", len(k)) + k + b"\x02" + struct.pack("<I", len(v)) + v
    return base64.b64encode(blob).decode()


def mesh_part(name, size, position, color, region=None, mesh=None, attrs=None, material="SmoothPlastic", paint="", transparency=0,
              flip=False, turn=0):
    """`turn`: degrees about the plane's front-to-back line, seen from behind (a propeller's resting angle)."""
    r, g, b = color
    c, s = (round(math.cos(math.radians(turn)), 6), round(math.sin(math.radians(turn)), 6)) if turn else (1, 0)
    x, y, z = position
    sx, sy, sz = size
    xml = f"""    <Item class="MeshPart" referent="{name}">
      <Properties>
        <string name="Name">{name}</string>
"""
    if region or attrs:
        xml += f'        <BinaryString name="AttributesSerialize">{attributes(**(attrs or dict(Region=region)))}</BinaryString>\n'
    xml += f"""        <bool name="Anchored">true</bool>
        <bool name="CanCollide">false</bool>
        <bool name="CanTouch">false</bool>
        <bool name="CanQuery">false</bool>
        <bool name="CastShadow">{str(not transparency).lower()}</bool>
        <float name="Transparency">{transparency}</float>
        <token name="CollisionFidelity">2</token>
        <token name="RenderFidelity">0</token>
        <token name="Material">{MATERIALS[material]}</token>
        <Color3uint8 name="Color3uint8">{0xFF000000 | r << 16 | g << 8 | b}</Color3uint8>
        <Content name="MeshId">
          <url>rbxassetid://{mesh or meshes[name]}</url>
        </Content>
        <Vector3 name="size">
          <X>{sx}</X>
          <Y>{sy}</Y>
          <Z>{sz}</Z>
        </Vector3>
        <CoordinateFrame name="CFrame">
          <X>{x}</X>
          <Y>{y}</Y>
          <Z>{z}</Z>
          <R00>{(1 if flip else -1) * c}</R00>
          <R01>{(1 if flip else -1) * s}</R01>
          <R02>0</R02>
          <R10>{(1 if flip else -1) * s}</R10>
          <R11>{(-1 if flip else 1) * c}</R11>
          <R12>0</R12>
          <R20>0</R20>
          <R21>0</R21>
          <R22>-1</R22>
        </CoordinateFrame>
        <Vector3 name="InitialSize">
          <X>{sx}</X>
          <Y>{sy}</Y>
          <Z>{sz}</Z>
        </Vector3>
      </Properties>{paint}
    </Item>
"""
    return xml


def container(cls, name, children, attrs=None):
    blob = f'\n      <BinaryString name="AttributesSerialize">{attributes(**attrs)}</BinaryString>' if attrs else ""
    return f"""  <Item class="{cls}" referent="{name}">
    <Properties>
      <string name="Name">{name}</string>{blob}
    </Properties>
{children}  </Item>
"""


# Paper look (Alan, 2026-10-18): pieces uploaded with a UV layout + paper maps (tools/art/plane_paper.py,
# tools/art/upload_paper.py) use that mesh and get a SurfaceAppearance; Aircraft.paint tints it by team.
PAPER = {}
for folder in ("paper-sample", "paper-set"):
    record = PLANES / folder / "uploads.json"
    if record.exists():
        PAPER.update({k: v for k, v in json.loads(record.read_text(encoding="utf-8")).items() if "mesh" in v})


def surface(up):
    return f"""<Item class="SurfaceAppearance"><Properties><string name="Name">Paper</string>
        <Content name="ColorMap"><url>rbxassetid://{up['color']}</url></Content>
        <Content name="NormalMap"><url>rbxassetid://{up['normal']}</url></Content>
        <Content name="RoughnessMap"><url>rbxassetid://{up['roughness']}</url></Content></Properties></Item>"""


def piece(stem):
    e = exports[stem]
    position = [round(e["slot_pivot"][i] + e["center_offset_from_slot"][i], 6) for i in range(3)]
    up, box = PAPER.get(stem), SLIM_BOX.get(stem)
    return mesh_part(stem, box["size"] if box else e["size"], box["centre"] if box else position, e["suggested_color3_255"], e["region"],
                     mesh=SLIM.get(stem) or (up["mesh"] if up else e.get("mesh")), paint=surface(up) if up else "")


def weapon(folder):
    d = ROOT / "assets/models/toys" / f"weapon-{folder}"
    man = json.loads((d / "pieces.json").read_text(encoding="utf-8"))
    up = json.loads((d / "upload.json").read_text(encoding="utf-8"))
    flip = folder in FLIP
    if flip:
        roll = lambda v: [-v[0], -v[1], v[2]]
        man["mount"] = dict(side="top" if man["mount"]["side"] == "bottom" else "bottom", point=roll(man["mount"]["point"]))
        for row in man["pieces"]:
            row["centre"] = roll(row["centre"])
            for key in ("pivot", "axis"):
                if key in row: row[key] = roll(row[key])
    mount = man["mount"]["point"]
    top = man["mount"]["side"] == "top"
    lift = (TUBE_TOP if top else WING_TOP) - mount[1]
    out = -max(0, BODY_EDGE - (1.76 - man["size"][0] / 2))      # left slot: outward is -X
    shift = [out - mount[0], lift, -mount[2]]
    paint = surface(up).replace(">Paper<", ">Paint<") if "color" in up else ""
    xml = ""
    for row in man["pieces"]:
        at = lambda v: [round(v[i] + shift[i], 4) for i in range(3)]
        attrs = dict(Role=row["role"])
        for key in ("pivot", "axis"):
            if key in row: attrs[key.title()] = ",".join(str(v) for v in (at(row[key]) if key == "pivot" else row[key]))
        xml += mesh_part(row["piece"], row["size"], at(row["centre"]), row.get("color", [255, 255, 255]), attrs=attrs,
                         mesh=up["meshes"][row["piece"]]["mesh"], material=row.get("material", "SmoothPlastic"),
                         paint=paint if row["textured"] else "", transparency=CLEAR if row["piece"] == "clear" else 0, flip=flip)
    # Shots leave from the front of what the weapon fires (or spins), in the left slot's frame.
    shot = next((r for r in man["pieces"] if r["role"] in ("fire", "drop", "spin")), None)
    muzzle = at([shot["centre"][0], shot["centre"][1], -man["size"][2] / 2] if shot else [0, 0, -man["size"][2] / 2])
    return xml, ",".join(str(v) for v in muzzle)


def booster(cid, folder):
    """A booster model from its own pieces: every piece wears the one picture and sits in the booster's own frame (x right,
    y up, z back; Aircraft.build adds the body's Spot). The propeller rests turned. Only the first band is fitted, so
    only it can be hit or crash (Alan 2026-12-06); the others wait in the Spare folder for the client to swap in, and so
    does the Balloon's limp balloon. The Balloon's model also says where its balloon shrinks to (Anchor) and how far
    under that its neck hangs (NeckDrop), for BoosterMotion; the Bottles' model says where its soda sinks to (Soda: its
    lowest point under the bottle's middle line, its radius, the plastic's inner radius, where the shoulder's soda draws
    back to), and their shoulder pieces are marked Neck."""
    d = PLANES / folder
    man = json.loads((d / "pieces.json").read_text(encoding="utf-8"))
    up = json.loads((d / "uploads.json").read_text(encoding="utf-8"))
    paint = f"""<Item class="SurfaceAppearance"><Properties><string name="Name">Paint</string>
        <Content name="ColorMap"><url>rbxassetid://{up['picture']['color']}</url></Content></Properties></Item>"""
    fitted, spare, band = "", "", False
    for row in man["pieces"]:
        attrs = {k: ",".join(str(v) for v in row[k]) if isinstance(row[k], list) else row[k]
                 for k in ("Region", "Role", "Pivot", "Axis", "Neck") if k in row}
        clear = float(row.get("Clear", 0))
        xml = mesh_part(row["piece"], row["size"], row["centre"], BOTTLE if clear else [255, 255, 255], attrs=attrs,
                        mesh=up[row["piece"]]["mesh"], paint="" if clear else paint, transparency=clear,
                        turn=man["rest_degrees"] if row.get("Role") == "spin" else 0)
        if row.get("Role") == "limp" or row.get("Role") == "band" and band: spare += xml
        else: fitted += xml
        band = band or row.get("Role") == "band"
    if spare: fitted += container("Folder", cid + "-spare", spare)
    tank = dict(Anchor=point(man["anchor"]), NeckDrop=str(man["neck_drop"])) if "anchor" in man else {}
    if "soda" in man: tank["Soda"] = point(man["soda"][k] for k in ("bottom", "radius", "inside", "neck_z"))
    return container("Model", cid, fitted, {"Spot_" + b: point(v) for b, v in man["spots"].items()} | tank)


# Wing attachment points (Alan, 2026-10-13; Aircraft.wingFit), right side, assembled frame before scale. Measured in
# Blender by casting rays at the meshes: a body's points are the front and back ends of its flat side wall at mid
# height; a wing's are its root's front and back corners just outside the centre saddle (x 1.32, root middle y .83).
# Only the cardboard box has points so far (Alan: the other bodies attach fine as they are).
# Swept Wings' root is only 3.4 long, so its back point sits 5.6 behind the front (the box wall's length): it keeps its
# size instead of growing 1.6x.
WING_WALLS = {"body_heavy": ((2.6, .62, -1.92), (2.6, .62, 3.68))}
ROOTS = {"wings_0": 4.56, "wings_1": 3.42, "wings_2": 4.15, "wings_3": 5.12, "wings_4": 4.35, "wings_5": 4.46}
point = lambda v: ",".join(str(n) for n in v)
ATTACH = {model: dict(WingFront=point(front), WingBack=point(back)) for model, (front, back) in WING_WALLS.items()}
# Under-wing gun pairs (Alan, 2026-10-13: same spot on every wing): 0.8 behind the wing's own leading edge at x 3.7
# and 5.2 (one fixed spot left swept wings' guns in mid-air). A gun's top (TUBE_TOP above the spot) touches the wing:
# the lowest underside under any gun's footprint there (Alan 2026-11-11: guns hung below; measured in Studio on exact
# shapes, x -0.6..+1.2 and z +-2.3 around the spot). Swept Wings (wings_5) use their main underside: their thicker
# trailing lip hangs lower, and long guns' backs tuck into it. Per wing: (leading edge z, underside y) at x 3.7 and 5.2.
EDGES = {"wings_0": ((.29, .808), (1.85, .831)), "wings_1": ((.67, .807), (2.47, .829)), "wings_2": ((-2.03, .804), (-1.92, .823)),
         "wings_3": ((.66, .808), (2.44, .831)), "wings_4": ((-1.78, .700), (-1.52, .725)), "wings_5": ((-1.85, .839), (-1.65, .862))}
for model, back in ROOTS.items():
    ATTACH[model] = dict(RootFront=point((1.32, .83, -2.18)), RootBack=point((1.32, .83, back)))
    for pair, (x, (edge, under)) in enumerate(zip((3.7, 5.2), EDGES[model]), 1):
        ATTACH[model][f"Mount{pair}"] = point((x, round(under - TUBE_TOP, 3), round(edge + .8, 3)))
for model, drop in BOOSTER_DROP.items(): ATTACH.setdefault(model, {})["BoosterDrop"] = drop
# Body models also carry how far below the standard spot their booster hangs (boosters are placed for the standard body).
body = "".join(container("Model", model, "".join(piece(s) for s in stems), ATTACH.get(model)) for model, stems in PARTS.items())
for cid, folder in BOOSTERS.items(): body += booster(cid, folder)
for cid, folder in WEAPONS.items():
    xml, muzzle = weapon(folder)
    body += container("Model", f"launcher_{cid}", xml, dict(Muzzle=muzzle))
sticker_parts = "".join(mesh_part(e["object"], e["size"], (0, 0, 0), e["default_color3_255"]) for e in stickers["exports"])
body += container("Folder", "Stickers", sticker_parts)

xml = "<?xml version='1.0' encoding='utf-8'?>\n<roblox version=\"4\">\n" + container("Folder", "AircraftPieces", body) + "</roblox>\n"
with open(OUT, "w", encoding="utf-8", newline="\r\n") as f:
    f.write(xml)
print(f"wrote {OUT.relative_to(ROOT)}: models {', '.join(list(PARTS) + list(BOOSTERS) + ['launcher_' + w for w in WEAPONS])}, stickers {', '.join(e['object'] for e in stickers['exports'])}")
