# Order: the visual design of a workshop built inside the desk hangar

You are the visual designer. A programmer (not you) wires your design into the game. The game is a Roblox paper-plane
dogfight in a classroom, with a hand-made look: paper, card, wood, crayon; kid-made, never shiny or generic.

Between flights the player's paper plane is parked in a toy hangar on a school desk, and the camera looks out of the
hangar's mouth from behind the plane. The owner wants the hangar to become **a little pit garage you look around in**: a
workshop built inside the paper hangar, with his goals board on the left wall, his plane's board on the right wall, a toy
mechanic beside that board, and room for benches, posters and decorations later.

Work only in this folder. Background only: no windows, no computer control, no Roblox Studio. Build the scene in Blender
in the background from the numbers below and judge your own renders from the real camera before you hand over.

## Pictures and files here
- `desk-view-today-16x9.jpg`: the real view from the desk today on a 16:9 screen (the plane and buttons are not drawn).
- `desk-view-with-plane-and-buttons.jpg`: an older real screenshot with the plane and the buttons on (wider than 16:9).
- `hangar-from-the-room.jpg`: the real hangar from outside: a scalloped cream paper arch with red and white squares
  round its mouth, on a desk; the brown card runway in front.
- `boards-concept-owner-picked.jpg`: the look the owner picked for the two boards (cork board, pegboard with clipboard).
- `mechanic-in-roblox.jpg` and `mechanic.luau`: the toy mechanic you designed, in the game (13 studs tall).
- `roblox-materials.jpg`: a real photo of ten built-in Roblox materials in the hangar's light (wood colour and denim).

## The room, measured (studs). x: right as the desk camera sees it. y: up from the floor. z: ahead of the parked plane, toward the mouth
- The paper tunnel after the planned lengthening: back wall at z = -35, mouth at z = +60 (95 long). Its cross-section
  is a half ellipse: inside half-width 53.5 at the floor, about 48 high at the crown. The red and white squares ring the
  mouth; keep the tunnel and its mouth exactly as they are.
- The floor is flat brown card at y = 0. The plane (about 10 wide, 12 long, 2.5 up) sits at x = 0, z = 0.
- **The desk camera:** at x = 0, y = 10.5, z = -24, looking at the point x = 0, y = 4.5, z = +60. Vertical field of view
  72 degrees. Judge everything at 16:9 first, then 4:3 (a tablet) and a phone-sized 16:9 (about 780 pixels wide).
- **The rule that limits us:** on a 16:9 screen this camera sees a side wall 53.5 from the middle only from z = +17.5
  on. How big anything on a side wall looks is set by how far that wall is from the middle. A wider lens gains little.
- **Looking around:** the player can turn this camera up to 40 degrees left and right, 15 up and down, from the same
  spot. What is beside and behind the plane is seen that way.
- **Keep clear:** the plane rolls straight out down the middle: nothing within 16 studs of x = 0 from z = -12 to the
  mouth. For the launch, a giant hand about 40 studs wide reaches in through the back wall and takes the plane out
  backwards: nothing within 26 studs of x = 0 behind z = +5, floor to ceiling.

## What the owner has decided (his words where quoted)
- **A workshop built inside the hangar:** card workshop walls standing inside the paper tunnel. The tunnel still arches
  over them; from the room it is the same hangar with a garage built inside it.
- **The walls come in "a little closer to the plane, just a little bit. Not too much, or else it'll look weird, being
  very long and narrow. Not very much like a hangar."** Somewhere between 6 and 12 studs in from each tunnel side; you
  choose, and you may turn the walls a few degrees toward the camera. They are real walls that stand on the floor.
- **Right wall:** the loadout pegboard (29 wide, 21 tall, with its clipboard page and two crayons on hooks, as in the
  pictures). **The mechanic stands beside this board, to its right** (the camera's side of it), "turned like the
  pegboards are, but still turned a little bit towards us", "very visible on the phone" (13 to 16 studs tall).
  **His speech sign is low, "down by his waist", so it covers nothing** on the board. The sign is a paper piece about
  12 wide and 6 tall with two short lines of words ("Change planes? / Tap me."); you may redesign how it stands or
  hangs, as a real object.
- **Left wall:** the goals cork board (29 wide, 21 tall).
- Boards hang flat on their wall, never swung off it (he refused that: "hanging off of the hangar").
- Everything is a real object that every player sees: from inside, in the launch, flying back in, and **from outside
  through the mouth** ("you see the pin board, you see the little man inside of it").
- The inside should "appear bigger"; he suggested "camera effects, maybe like optical illusions". You may propose a
  change to the desk camera (field of view 60 to 85, distance behind the plane 20 to 30) as long as the plane keeps its
  size on screen within a tenth, and any staging trick that still looks right from the room.
- Later (not now) the walls get benches, posters and decorations that players collect. Leave clear, named spots for them:
  at rest the best spots are the screen's edges; the stretch beside and behind the plane is seen by looking around.

## Limits: Roblox parts only, no uploads
- Only `Part` (Block, Ball, Cylinder, Wedge, CornerWedge) and `SpecialMesh` Sphere or Cylinder. No MeshPart, unions,
  decals, textures, images, asset ids. Built-in materials only (`roblox-materials.jpg`); flat colours are fine.
- At most 150 parts for the walls and any light set dressing of your own (the boards and the mechanic are not counted).
  There are 16 hangars in the room, so every part costs 16.
- Hand-made: card and wood look like a kid built a garage inside a paper hangar. No plain identical panels; no noisy
  default look. Light set dressing is welcome if it makes it read as a workshop at a glance, but the plane, the two
  boards and the mechanic must stay the stars, and words on the boards must stay as readable as today or better.

## Hand over
1. `workshop.luau`: one Luau function, using the same `part(parent, name, size, cframe, colour, shape, material)` helper
   as `mechanic.luau` (assume it exists; it anchors the part and turns collisions off):
   ```lua
   -- `floor`: the floor point under the parked plane; its look (-Z) is toward the mouth, +X is the camera's right.
   -- Builds the workshop walls and dressing into `parent`. Returns a table of CFrames (same axes) for the things the
   -- game places: cork, pegboard, mechanic, sign, and slots = { name = CFrame, ... } for later benches and posters.
   local function workshop(parent, floor)
   ```
   Sizes in studs as local constants at the top. Plain Luau, tabs, no types.
2. Renders from Blender, same shapes and colours, with stand-ins for the boards, the plane and the mechanic:
   `view-desk-16x9.png`, `view-desk-4x3.png`, `view-desk-phone.png` (780 wide), `view-look-right.png` and
   `view-look-left.png` (camera turned 40 degrees), `view-from-the-room.png` (from in front of the mouth, as
   `hangar-from-the-room.jpg`), `view-top.png` (a plan with the camera's 16:9 edges drawn).
3. `NOTES.md`: how far in the walls are and why, their angle, the layout along each wall with z positions, how big the
   mechanic and the boards are on screen (share of the screen's height) at 16:9, any camera or staging change you
   propose and what it buys, the part count, the named slots, and anything that worries you.
