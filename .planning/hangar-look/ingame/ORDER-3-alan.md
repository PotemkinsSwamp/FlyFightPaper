# Alan played it. One layout change, and the view now stays still.

He saw your workshop in a real Play (the attached picture is from it, with the real buttons on screen; the view in it
is turned a little left). The walls closing in and the edge are accepted. The desk camera you recommended is in the
game: 77 degrees, 22.8 back, widened on narrower screens by your formula. `look.py`'s defaults are now those numbers.

**1. The left side must not mirror the right.** His words: "I also think we should move the today's goal board kind of
closer in and then maybe put the little toolbox in the front. So kind of reverse the, like kind of break it up by
reversing the layout of the opposite side, how it has the loadout pin board and then it has the mechanic toy ... Right
now it's mirrored. Instead of having it mirrored, we kind of reverse it. So today's goals will be kind of closer up.
And then the toy toolbox will be kind of at the end."
So on the left wall the order from the camera outward becomes: the "Today's goals" board first, near the camera, then
the tool tote further on, toward the mouth. The right wall stays as it is: the mechanic near, the loadout board beyond
him. The two sides then read as a stagger, not a mirror.

**2. The view no longer follows the pointer.** He found it queasy and it made the plane hard to click, so the camera
now sits still at the straight desk view; looking around only happens when the player holds and drags. That makes the
straight view the one that counts: the whole goals board, its words, the tote, the loadout board, the mechanic and his
sign must all be inside the picture and readable without turning, at 16:9, on the tablet (middle 4:3 with your
widened lens) and at phone size (780 wide). A board nearer the camera is seen at a steeper angle and its near end can
slide off the screen's edge: judge that in the real picture and set its place, height and size so the three goals
still read. Turn or angle that stretch of wall toward the camera if that is what it takes and it still looks built by
the same kid. Everything else from the first two orders holds (closed room, nothing past the rim, 32 studs clear of
the centreline, plain parts, the frames `workshop()` returns, about the same part count). The later-use slots on the
left may move to wherever the new layout leaves room.

In the real Play the Pit stop button (bottom left, going away soon) and the "Click or flick your plane to fly" plate
(bottom middle) are on screen: the tote and the goals board should not depend on the bottom-left corner being free
of buttons while that button is still there, but do not design around it either.

**Hand in:** `src/client/HangarWalls.luau` compiling, the preview printing `ok true`; in this folder
`v3-desk.png`, `v3-tablet.png`, `v3-phone.jpg`, `v3-outside-front.png` (the left end from outside, still closed and
inside the rim), `v3-before-after.jpg` (your `final-desk.png` beside `v3-desk.png`); and a short "v3" section at the
top of `NOTES.md`: what moved, to where, and anything you could not make read. Same Studio limits as before: only
`look.py`, editor only, no Play, no save. About 15 minutes.
