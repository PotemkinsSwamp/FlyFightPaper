# Codex job: the UFO's two back lights (and the metal finish), round 8

You built this UFO's rounds 1 to 3. Claude then edited your recipe for rounds 4 to 7 and got the back lights wrong three
times. Alan wants you to finish it. He is not an engineer: plain words, pictures, bad news first. Claude will not touch
`.planning/skins/ufo/` while you work.

## Read first
- `AGENTS.md`, then `.planning/skins/codex-mythical-prompt.md` sections 3, 5 and 7 (his standing rules, where you may
  work, checking your own work). They still apply.
- The recipe as it stands: `.planning/skins/ufo/build/` (`make.py`, `shape.py`, `deck.py`, `rim.py`, `blender.py`,
  `check.py`, `dimensions.py`, `review.py`). Latest round: `build/r07/` (its `notes.md` lists every change since your r03).
- His picture: `.planning/skins/next-round/short-fins/ufo/ufo.png`. The small drawing in its lower right corner is the
  view from behind (crop 1130,605 to 1640,910); `review.py` already puts it on the page beside the model.

## What is settled: do not change it
Alan, on round 6: "the front view was good, the bottom view was good, the top view is good. Now it's just the lights."
So keep the body, the cockpit (gem 117 by 44 in a slim frame), the one unbroken green slot down each side, the fork, the
wings' outline and bands, the four gun sockets in the front lip, and the underside exactly as `build/r07` has them.

## The job: the two green lights on the back of the wings
His words, in order:
- Round 4: "you got rid of the lights on the back of the wings" (he circled the two green glows in the picture's rear
  drawing, one a wing, below the silver band).
- Round 5 (Claude put a glowing gem on the trailing edge): "you just put like a glowing orb ... The lights are part of
  the wing ... The lights are inset into the wing, and there's a ring around them, like it's a holder, and it's holding
  the light. It's holding the ball. You can even see a close up of it ... they look similar to the weapon system. They
  just are in the back, and they're not weapons. They're just lights." The close-up he means is the dome at the top
  left of the page's rear-detail crop (one of the picture's own domes, seen large). He also said "the lights were
  better on Codex's model": your front sockets and domes are the look he wants.
- Round 6 (Claude hung a ring holder under the wing): "The light is in the wing. You just attach it to the bottom of it.
  The light is part of the back of the wing ... inset into the wing, not below it, not above it, not to the side of it,
  not behind it, inset into the wing."
- Round 7 (Claude cut a ring, recess and dome into the wing's rear top face, 93 from the middle; `rim.py` `backlight`,
  `build/r07/back-light-closeup.jpg`): "Nope. The light is completely wrong."

**Before you build anything:** Claude never checked with him what the light is, and that is why three rounds failed.
Mark up ONE picture for him (the rear drawing and the dome close-up, with arrows) and write back in two or three plain
sentences what you will build: where on the wing it sits, what holds it, how far it is sunk, how big it is, and what it
looks like from straight behind and from the chase camera. Get his yes. Then build.

Facts that will help:
- Where there is room. The silver band runs almost to the wing's back edge further out. Free top surface behind the
  band, by distance from the middle (the wing's thickness there in brackets): 70: 40 (19); 82: 33 (18); 97: 24 (16);
  112: 13 (13); 132: 6 (9); 150: 5 (8). The picture has the lights at about 125 from the middle, where the top has no
  room, and it draws them in the dark strip BELOW the silver band as seen from behind: the wing's rear face or lower
  lip, not its top. Your front sockets sit in the dark front lip; the back of the wing has no such thick lip today
  (thickness falls to nothing at the back edge). Giving the back edge a thick dark lip near the lights, like the
  front, may be the honest way to get "inset into the back of the wing". Tell him if you do, and what it changes.
- Size: your front sockets are 6.1 in radius; the picture's back lights are about 4% of the span across (radius about 8).
- They are part of the skin (always there, in the glow map), not guns. Glow strength is set later in Roblox; do not
  tune halos.
- Budget: 3,982 of 4,000 triangles now. Claude's `backlight` uses 136 of them; remove it and you have about 150.

## The finish
His words on round 6: "the texture is bad ... It's supposed to be like a sleek stainless steel metal, where it's like
gray. Even the green is supposed to be like that. It's just colored green." Round 7 made every painted surface brushed
metal (`skin-metal.png`, `skin-rough.png`, a sky for the metal to reflect in `blender.py`). He has not judged it. Show
him the round 7 finish beside his picture and ask once whether it is right; change it only on his word.

## Done
A new round `build/r08` with the same page as r07 plus a close-up of one back light beside the picture's dome. All checks
passing (`check.py`, `dimensions.py`, `hot_rod/build/roblox_check.py`): one mesh, at most 4,000 triangles, every piece
closed, nothing disconnected. Notes in `build/r08/notes.md`, his words added to
`docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, committed by exact path. No upload, no Studio, no place save.
