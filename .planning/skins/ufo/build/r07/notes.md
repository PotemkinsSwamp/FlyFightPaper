# UFO round 7 (Claude, on Codex's recipe)

Alan on round 6: "The light is in the wing. You just attach it to the bottom of it. The light is part of the back of the
wing ... inset into the wing, not below it, not above it, not to the side of it, not behind it." "The front view was good,
the bottom view was good, the top view is good. Now it's just the lights." "The texture is bad ... a sleek stainless
steel metal, where it's like gray. Even the green is supposed to be like that. It's just colored green." Review only.

## What changed from round 6
- **Back lights, cut into the wing** (`rim.py` `backlight`): the hung holder is gone. The wing's own rear top face,
  behind the silver band, is cut open and the hole filled with a silver ring, a dark recess and a green dome seated
  below the surface, the way Codex's gun sockets are cut into the front lip. Radius 8.6 (the picture's size; the front
  sockets are 6.1), centred 93 from the middle and 340 back. It sits there, further in than the picture's lights,
  because that is the only place behind the silver band with room: 33 to 13 free between 82 and 112, 6 further out.
- **Sleek metal everywhere:** the greens are metal too (metal map), with the same smooth brushed finish as the silver
  and no creased-paper pattern; only the lights, the gem and the dark lip are not metal. Greens lifted a step to keep
  their tone as metal.
- Body, cockpit, slots, fork, front sockets, underside: untouched.

## Checks
3,982 triangles of 4,000, 49 of 49 closed shells, one mesh, nothing disconnected; fork equal to round 2 (the wing's
shell is now changed on purpose, so `dimensions.py` compares parts 14 to 25 only). Render against his picture: silver
186/189/208 against 185/185/197, wing green 13/75/47 against 1/104/59 (darker: metal reflects its surroundings).
No independent reviewer ran (Alan is saving usage); Claude's own look only.

## Still short of the picture
The back lights sit further in along the wing than the picture's; final shine and glow are set in Roblox; the gem's
facets are simpler than the painting's; 18 triangles are left.

## Run
`python -B make.py`, Blender in the background with `blender.py -- <absolute r07>`, then `python -B check.py`,
`python -B dimensions.py` and `hot_rod/build/roblox_check.py r07`.
