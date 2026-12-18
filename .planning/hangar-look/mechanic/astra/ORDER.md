# Order: the hangar's toy mechanic, built from plain Roblox parts

You are building one small 3D figure for a Roblox game: a paper-plane dogfight with a hand-made classroom look (paper,
card, wood, crayon; kid-made, not shiny). The figure is a **wooden peg-doll toy mechanic** who stands in the player's toy
hangar. Players tap him to open the "Pit stop" screen, so he must read clearly, small on a phone.

Work only in this folder. Background only: no windows, no computer control, no Roblox Studio. You may run Blender in the
background (`blender --background --python yourscript.py`) to preview the same simple shapes and look at your renders:
please do, and judge the look before you hand over.

## Pictures and files here
- `goal-peg-doll.png`: the look the owner picked (a concept picture). Match its charm: the proportions, the round wooden
  head, the cap, the blue overalls, the friendly face, the wrench.
- `first-try-refused.jpg`: a first build the owner refused: "very poorly generated", "not visually consistent at all",
  "his overalls don't even go over his shoulders".
- `first-try.luau`: that build's code. It shows the coding conventions to keep (the `part` helper, sizes as shares of
  his height, the arm as its own model pivoted at the shoulder). Its design is what failed; do not keep its design.

## Hard limits (the owner's): Roblox parts only, no uploads
- Only `Part` (Shape Block, Ball, Cylinder, Wedge, CornerWedge) and `WedgePart` / `CornerWedgePart`. A `SpecialMesh` of
  MeshType Sphere or Cylinder inside a Part is allowed (a squashed ball or disc). No MeshPart, no unions, no decals, no
  textures, no images, no asset ids.
- Materials: `SmoothPlastic` (painted or varnished wood) for almost everything; `Wood` reads as sandpaper at this size.
- At most 70 parts. Every part anchored (the helper does it). No scripts inside him.
- He is seen from about 35 studs away, three-quarters on, standing 13 studs tall. Fine detail under 0.15 studs is lost;
  bold shapes win.

## What he must be
- A turned wooden peg body (wider at the foot), a round wooden head, a peaked mechanic's cap.
- **Blue overalls that read as overalls:** trouser part, a bib on his chest, and **two straps that go up from the bib,
  over the tops of his shoulders and down his back** to the trousers, lying on the body's surface with no gaps; a button
  where each strap meets the bib. A shirt colour under them that sets the overalls off (the owner has not chosen one:
  pick what looks best with the game's palette below and say why in your notes).
- A simple friendly face that reads at phone size: two dot eyes, a smile, pink cheeks. Features must sit ON the head's
  surface, never float or sink.
- Two small arms with round hands. His LEFT hand (his own left) holds a wrench up beside his head: an open-ended
  wrench cut from grey card, about as long as his arm and half again, chunky enough to read as a wrench in silhouette.
  The wrench arm is its own model pivoted at the shoulder so the game can wave it.
- One consistent style: the same roundness, the same level of detail and the same paint finish everywhere. Joins hidden
  (no visible seams, no pieces poking through others, no z-fighting: coplanar faces must be offset by at least 0.02
  studs at his real size).
- Obviously a toy, not a child and not any brand's figure (no LEGO or Playmobil look).

Palette already in the hangar: wood 233,192,140; denim blue 52,98,190; red 215,45,40; yellow 240,185,30; green
45,160,75; steel grey 142,148,160; ink 40,30,24; cheek pink 236,138,128; the floor is brown card, the walls cream paper.

## What to hand over
1. `mechanic.luau`: one Luau function with exactly this shape, self-contained apart from the `part` helper and `OUT`
   shown at the top of `first-try.luau` (assume both exist, plus `PaperUI.INK` = Color3.fromRGB(40, 30, 24)):
   ```lua
   -- `tall` studs to the top of his head (the cap may go above), his feet on `at`, facing its look (his front is -z,
   -- his own right is +x). Returns the wrench arm (a Model, WorldPivot at the shoulder) and armAt(degrees): the arm's
   -- place swung that many degrees up from hanging straight down.
   local function mechanic(parent, at, tall)
   ```
   Every size and offset a share of `tall`. Colours as local constants above the function. Plain Luau, tabs, no types.
2. `preview-front.png`, `preview-threequarter.png`, `preview-back.png`, `preview-phone.png` (the three-quarter view shrunk
   so he is 110 pixels tall): your Blender renders of the same shapes, same colours, on a brown floor with a cream wall.
3. `NOTES.md`: the part count, what you chose and why (shirt colour, proportions), and anything you could not make with
   plain parts.

Check before handing over: straps truly pass over the shoulders and meet the trousers at the back; nothing floats; the
back view is finished too; he still reads at 110 pixels tall.
