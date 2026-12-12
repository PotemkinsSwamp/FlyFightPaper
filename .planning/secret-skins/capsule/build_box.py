"""The beta time capsule (Alan 2026-12-12: the old gift box "3 but with a lock"), as plain Roblox parts.
Writes assets/models/capsule/time-capsule.rbxmx (Rojo: Assets.TimeCapsule) and preview.lua (the same parts made in
Studio's Edit for a look; never saved). Units: studs at the model's own size; the box's foot is at y = 0, its front
(the padlock) faces -z. Run: python .planning/secret-skins/capsule/build_box.py
"""
import math, os

YELLOW, BLUE, GREEN = (245, 205, 48), (13, 105, 172), (164, 189, 71)  # the noob's (NoobRider.luau)
GREY, DARK, CREAM, STRING = (163, 162, 165), (60, 60, 64), (240, 226, 190), (205, 190, 150)
I = (1, 0, 0, 0, 1, 0, 0, 0, 1)


def rz(deg):  # turn about z (seen from the front)
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return (c, -s, 0, s, c, 0, 0, 0, 1)


UP = rz(90)  # a cylinder's axis is its x: stood up
parts = []


def add(name, size, at, color, rot=I, shape="Block", mesh=None):
    parts.append(dict(name=name, size=size, at=at, color=color, rot=rot, shape=shape, mesh=mesh))


W, H, LID, LH, R = 4.0, 3.2, 4.4, 1.0, 0.9  # body width, body height, lid width, lid height, ribbon width
TOP = H + LH
add("Body", (W, H, W), (0, H / 2, 0), BLUE)
add("Lid", (LID, LH, LID), (0, H + LH / 2, 0), GREEN)
add("RibbonBodyA", (R, H - 0.02, W + 0.12), (0, H / 2, 0), YELLOW)
add("RibbonBodyB", (W + 0.12, H - 0.02, R), (0, H / 2, 0), YELLOW)
add("RibbonLidA", (R, LH + 0.06, LID + 0.12), (0, H + LH / 2 + 0.03, 0), YELLOW)
add("RibbonLidB", (LID + 0.12, LH + 0.06, R), (0, H + LH / 2 + 0.03, 0), YELLOW)
for x in (-1.75, -0.9, 0.9, 1.75):  # the lid's studs, clear of the ribbon
    for z in (-1.75, -0.9, 0.9, 1.75):
        add("Stud", (0.16, 0.5, 0.5), (x, TOP + 0.08, z), GREEN, UP, "Cylinder")
# The bow: a knot and two open loops (three bars each), old-Roblox blocky.
B = TOP + 0.06
add("BowKnot", (0.7, 0.62, R + 0.06), (0, B + 0.31, 0), YELLOW)
for side in (-1, 1):
    def bar(name, a, b):
        dx, dy = b[0] - a[0], b[1] - a[1]
        add(name, (math.hypot(dx, dy) + 0.2, 0.2, R), (side * (a[0] + b[0]) / 2, B + (a[1] + b[1]) / 2, 0), YELLOW,
            rz(side * math.degrees(math.atan2(dy, dx))))
    bar("BowTop", (0.3, 0.5), (1.65, 1.0))
    bar("BowBottom", (0.3, 0.14), (1.65, 0.1))
    bar("BowEnd", (1.65, 0.1), (1.65, 1.0))
# The padlock, on the front ribbon where the lid meets the body, on a hasp.
F = -(LID / 2 + 0.06)  # the lid ribbon's front face
add("HaspLid", (0.8, 0.5, 0.08), (0, H + 0.33, F - 0.04), GREY)
add("LockBody", (1.0, 0.85, 0.4), (0, H - 0.5, F - 0.28), GREY)
add("LockPostL", (0.16, 0.6, 0.16), (-0.28, H + 0.2, F - 0.28), GREY)
add("LockPostR", (0.16, 0.6, 0.16), (0.28, H + 0.2, F - 0.28), GREY)
add("LockBar", (0.72, 0.16, 0.16), (0, H + 0.5, F - 0.28), GREY)
add("Keyhole", (0.05, 0.24, 0.24), (0, H - 0.42, F - 0.49), DARK, (0, 0, 1, 0, 1, 0, -1, 0, 0), "Cylinder")
add("KeySlot", (0.1, 0.26, 0.05), (0, H - 0.62, F - 0.49), DARK)
# The paper tag on its string, hanging from the padlock.
add("TagString", (0.04, 0.7, 0.04), (0.62, H - 0.45, F - 0.3), STRING, rz(-28))
add("Tag", (0.62, 0.95, 0.04), (0.92, H - 1.2, F - 0.3), CREAM, rz(-14))
# The real old Roblox sword (Alan 2026-12-12: "the actual Roblox sword", not the craft): the Linked Sword's own mesh
# and picture, which Roblox still ships, leaning on the box's side: tip on the floor, its flat against the box's flat
# side. SWORD is its size against the mesh's own; LEAN is degrees off upright; SWORD_LONG the mesh's own length.
SWORD, LEAN, SWORD_LONG = 1.5, 22, 4.6
t = math.radians(LEAN)
edge = LID / 2 + 0.06 + 0.1  # the lid ribbon's side face, plus half the blade's thickness
half = SWORD * SWORD_LONG / 2
add("Sword", (1.0 * SWORD, 0.8 * SWORD, 4.0 * SWORD),
    (edge + TOP * math.tan(t) - math.sin(t) * half, math.cos(t) * half, 0.3), GREY,
    (0, -math.cos(t), math.sin(t), 0, -math.sin(t), -math.cos(t), 1, 0, 0),
    mesh=("rbxasset://fonts/sword.mesh", "rbxasset://textures/SwordTexture.png", SWORD))

SHAPE = {"Ball": 0, "Block": 1, "Cylinder": 2}
root = "D:/FlyFightPaper"
os.makedirs(root + "/assets/models/capsule", exist_ok=True)
out = ['<roblox version="4">', '  <Item class="Model" referent="Capsule">', "    <Properties>",
       '      <string name="Name">TimeCapsule</string>', "    </Properties>"]
for i, p in enumerate(parts):
    r, g, b = p["color"]
    out += [f'    <Item class="Part" referent="P{i}">', "      <Properties>",
            f'        <string name="Name">{p["name"]}</string>', '        <bool name="Anchored">true</bool>',
            '        <bool name="CanCollide">false</bool>', '        <bool name="CanQuery">false</bool>',
            '        <bool name="CanTouch">false</bool>',
            f'        <Color3uint8 name="Color3uint8">{0xFF000000 | r << 16 | g << 8 | b}</Color3uint8>',
            f'        <token name="shape">{SHAPE[p["shape"]]}</token>', '        <CoordinateFrame name="CFrame">']
    out += [f"          <{k}>{v:.5f}</{k}>" for k, v in zip("XYZ", p["at"])]
    out += [f"          <{k}>{v:.6f}</{k}>" for k, v in zip(("R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"), p["rot"])]
    out += ["        </CoordinateFrame>", '        <Vector3 name="size">']
    out += [f"          <{k}>{v:.5f}</{k}>" for k, v in zip("XYZ", p["size"])]
    out += ["        </Vector3>", "      </Properties>"]
    if p["mesh"]:
        out += [f'      <Item class="SpecialMesh" referent="M{i}">', "        <Properties>",
                '          <token name="MeshType">5</token>',
                f'          <Content name="MeshId"><url>{p["mesh"][0]}</url></Content>',
                f'          <Content name="TextureId"><url>{p["mesh"][1]}</url></Content>', '          <Vector3 name="Scale">']
        out += [f"            <{k}>{p['mesh'][2]:.5f}</{k}>" for k in "XYZ"]
        out += ["          </Vector3>", "        </Properties>", "      </Item>"]
    out += ["    </Item>"]
out += ["  </Item>", "</roblox>", ""]
open(root + "/assets/models/capsule/time-capsule.rbxmx", "w", newline="\n").write("\n".join(out))

lua = ["-- Made by build_box.py: the box in Studio's Edit, for a look. Returns the model (unparented).",
       "local m = Instance.new('Model') m.Name = 'TimeCapsulePreview'"]
for p in parts:
    lua.append("do local q = Instance.new('Part') q.Name = %r q.Anchored = true q.CanCollide = false q.Shape = Enum.PartType.%s "
               "q.Size = Vector3.new(%s) q.Color = Color3.fromRGB(%s) q.CFrame = CFrame.new(%s) q.TopSurface = Enum.SurfaceType.Smooth "
               "q.BottomSurface = Enum.SurfaceType.Smooth q.Parent = m %s end"
               % (p["name"], p["shape"], ",".join(f"{v:.4f}" for v in p["size"]), ",".join(map(str, p["color"])),
                  ",".join(f"{v:.5f}" for v in tuple(p["at"]) + tuple(p["rot"])),
                  p["mesh"] and ("local s = Instance.new('SpecialMesh') s.MeshType = Enum.MeshType.FileMesh s.MeshId = %r "
                                 "s.TextureId = %r s.Scale = Vector3.one * %s s.Parent = q" % p["mesh"]) or ""))
lua.append("return m")
open(root + "/.planning/secret-skins/capsule/preview.lua", "w", newline="\n").write("\n".join(lua) + "\n")
print(len(parts), "parts")
