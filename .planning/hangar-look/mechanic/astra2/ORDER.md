# Order: age the toy mechanic. Carved wood, painted, scuffed, an old loved toy

You built this peg-doll mechanic (`mechanic.luau`, your preview `before-threequarter.png`). The owner likes him:
"looks good". `in-roblox-now.jpg` is him in the real game. Now the owner wants the finish:

> "He needs to look like wood ... like he's been carved out of wood and then painted. Maybe give him some scuffs, like a
> toy that's been chewed and thrown around ... dropped, maybe chewed on a couple times, like it's older."

Work only in this folder. Background only: no windows, no computer control, no Roblox Studio. Use Blender in the
background to preview and judge before you hand over, as last time.

## Limits (unchanged): Roblox parts only, no uploads
- Only `Part` (Block, Ball, Cylinder, Wedge, CornerWedge) and `SpecialMesh` Sphere or Cylinder inside a Part. No
  MeshPart, unions, decals, textures, images or asset ids.
- **Roblox's built-in materials are allowed now.** `roblox-materials.jpg` is a real photo from the game: the same wood
  colour (balls and plaques) and denim blue (cylinders) in ten built-in materials, each about the mechanic's size, in
  the hangar's own light. `Wood` shows a fine grain through the colour, which is what painted carved wood needs;
  `WoodPlanks` draws plank lines and is wrong for a turned toy. Choose per part and say why.
- At most 110 parts in all. Fine detail under 0.15 studs is lost at his real size (13 studs tall, seen from 35 studs),
  so wear must be bold enough to read: think chips the size of a thumbnail on a real toy, not hairline scratches.
- Keep the function's shape, the arm models and `armAt` exactly as they are (the game already calls them). Keep his
  design, proportions and colours; this pass changes finish and wear only.

## The wear, as real old painted wooden toys wear
- Paint chipped off to bare wood where a toy gets knocked: the foot's rim, the cap's peak and crown edge, the hands, the
  pocket's corner, the wrench's jaw tips.
- A few scuffs and dulled patches on the overalls and the cap (a lighter or darker patch lying on the surface).
- One or two tooth-mark dents: small paired pits, on the cap's peak or a hand, where a child would chew.
- Asymmetry: not the same chip mirrored on both sides.
- Still charming and clean: a loved toy, not a dirty or creepy one. The face stays friendly and fully readable.
- Every wear piece sits ON the surface it marks (follow the radius), offset at least 0.02 studs, never floating.

## Movement (the game's code animates; you design)
The owner wants him to "move his arm up and down". In `NOTES.md` give a short motion sheet the game can follow with what
exists (the wrench arm swings about the shoulder with `armAt(degrees)`; the whole figure can also be moved or tilted as
one piece): the waiting wave (angles, speed, any small body rock), a calmer idle after he has been tapped, and a quick
happy reaction when tapped. Numbers, not adjectives. If a better motion needs one more separately moving piece (for
example the head), build it as its own Model with a WorldPivot at its joint, return it too, and say so.

## Hand over
1. `mechanic.luau` (replace it): same function, same return values first.
2. `preview-front.png`, `preview-threequarter.png`, `preview-back.png`, `preview-phone.png` (three-quarter view with him
   110 pixels tall), and `preview-wear-closeups.png` (the chips and tooth marks close up).
3. `NOTES.md`: part count, the material of each group of parts and why, where each wear mark is, the motion sheet.
