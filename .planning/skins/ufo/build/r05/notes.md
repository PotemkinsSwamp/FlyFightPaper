# UFO round 5 (Claude, on Codex's recipe)

Alan on round 4, with red marks on the view from behind: "the cockpit is too large compared to the concept ... these just
look too different and you got rid of the lights on the back of the wings." Review only: no Studio, no upload.

## What changed from round 4
- **Cockpit:** back to round 2's gem size (117 long, 44 wide, peak 47 instead of 140, 52.8 and 52.5) with a slim frame
  (135 by 52). The bigger gem was Claude's own note to Codex for round 3, read off the angled picture; from behind it
  hid the nose. The nose now shows past the gem.
- **Green slots:** wider (up to 12 across instead of 10), parallel to the body and close to the spine, front pair open
  from 240 to 350 and back pair from 364 to 464, so from behind they read as two long slots with a short silver joint.
  The fork is untouched.
- **Lights on the back of the wings:** one fixed green light a wing, a small eight-sided gem on the trailing edge at 126
  from the middle, hanging mostly under the wing, part of the skin (glow map), 16 triangles each. They are NOT the guns:
  the four gun sockets stay in the wing's front edge. Claude's call, his to reverse.

## Checks
3,974 triangles of 4,000, 57 of 57 closed shells, one mesh, one 1024 picture set, nothing disconnected; wings and fork
equal to round 2 (`dimensions.py`). Silver 187/188/201 in the render against 185/185/197 in his picture. No independent
reviewer ran (Alan is saving usage); Claude's own look only.

## Still short of the picture
The body is boxier from behind than the picture's small rear drawing; the picture's rear view draws one long slot a side
with no joint (the big picture draws the joint); the gem's facets are simpler than the painting's; 26 triangles are left.

## Run
`python -B make.py`, Blender in the background with `blender.py -- <absolute r05>`, then `python -B check.py`,
`python -B dimensions.py` and `hot_rod/build/roblox_check.py r05`.
