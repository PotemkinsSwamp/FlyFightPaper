# UFO round 6 (Claude, on Codex's recipe)

Alan on round 5: "those two green bands that run on the side are one continuous line that reach to the back. You have 4
lines ... there's no dividing band between them ... one continuous hull." "The lights are inset into the wing, and
there's a ring around them, like it's a holder ... holding the ball ... similar to the weapon system. They just are in
the back, and they're not weapons." "We're also missing the metal sleek in the shaders." Review only: no Studio, no upload.

## What changed from round 5
- **One green slot a side, no joint:** the silver plates and the slot run unbroken from the frame (240) into the fork
  (464). The four leaves and the angled joint are gone. The fork is untouched.
- **Back lights:** each is now a round holder (eight-sided, dark green with a silver front ring) set into the wing's
  underside at the trailing edge, 126 from the middle, with a green dome seated in it. Part of the skin, not a gun.
- **Metal:** the silver's creased-foil pattern is replaced by smooth brushed metal, and the skin has two more maps,
  `skin-metal.png` and `skin-rough.png` (silver is metal and smooth, paint is not), which Roblox takes as its
  MetalnessMap and RoughnessMap. The preview now gives the metal a sky to reflect (dark below, a bright band above);
  final shine and glow are set in Roblox.

## Checks
3,998 triangles of 4,000, 53 of 53 closed shells, one mesh, nothing disconnected, wings and fork equal to round 2.
Render against his picture, same filter as before: silver 184/187/206 against 185/185/197, wing green 20/116/73
against 1/104/59. No independent reviewer ran (Alan is saving usage); Claude's own look only.

## Still short of the picture
The body is boxier from behind than the picture's small rear drawing; the silver reads as brushed metal, not the
picture's polished gradients; the gem's facets are simpler than the painting's; 2 triangles are left.

## Run
`python -B make.py`, Blender in the background with `blender.py -- <absolute r06>`, then `python -B check.py`,
`python -B dimensions.py` and `hot_rod/build/roblox_check.py r06`.
