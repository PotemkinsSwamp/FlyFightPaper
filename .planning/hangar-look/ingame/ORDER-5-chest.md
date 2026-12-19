# A toy treasure chest by Today's goals, with its own "!"

Alan accepted the back flaps' build for now (his Play of the throw is still owed). `HangarWalls.luau` has not changed
since your v4. New job, same room, same rules.

**His words (2026-12-18):** "I'm thinking we put a 3D model for the little treasure chest. Kind of by the today's
goals. Kind of a little bit spaced behind it. So you still see it on a regular window. You still see it on mobile. And
it kind of just like jumps and shakes a little bit every few seconds ... it highlights as well because you're able to
click on it and pulls up the rewards." "There needs to be like a little hovering exclamation point over it. Whenever
you do have a reward to collect." Then, on the concept picture: "the chest is on the opposite end of the toolbox. It's
closer to the character, to the plane. Yeah, it is a real object. So everything else is correct." And on the "!":
"I don't want it to use that exclamation point that we've been using because it's a really bad asset. It's really
ugly. And I want it to be like an actually dynamic ... above the treasure chest, I want it to be a 3D asset, like a
2.5D asset." "Use Astra to create the 3D model from Roblox parts."

**The pictures with this order:**
1. `concept-close.jpg` (attached first): the approved LOOK of the chest, standing and mid-hop with its lid bumped. It
   is the Treasure Map's own chest: yellow-tan card, darker bands and corners, a lock plate, a white paper plane and a
   gold star on the front, a map with a red X on the lid. The number on the lock is a drawing slip: leave it out.
   The flat red disc with "!" in that picture is the asset he calls ugly: do NOT build that.
2. `now-desk.png` (attached second): the real desk view today at 1366 x 768.
The concept's SPOT is wrong: it drew the chest at the far end, by the tote. Alan wants it at the other end.

**What to build, from plain parts, in `src/client/HangarWalls.luau`:**

1. **The chest**, in every hangar (a real object, like the mechanic). Where: on the floor at the NEAR end of the
   Today's goals board, the end nearest the plane and the desk camera, the opposite end from the tote, standing a
   little out from the wall and turned so its front shows from the desk. Size and exact spot are your call, judged in
   the real desk view: it must be seen whole at 1366 x 768, on a tablet and in the 780-wide phone view, big enough
   that a phone player reads it as a treasure chest, and it must not cover any goal slip's words or the board's frame
   more than a kid's toy on the floor would. Keep it well clear of the plane's path down the middle (your workshop
   keeps 32 studs from the centreline; the chest may come nearer the middle than the wall pieces if the view needs it,
   but nowhere near a landing plane) and out of the back doors' swing.
   The emblems (paper plane, star, the map and its red X): plain parts where they read at this size; leave out what
   would only be noise. No uploads. A picture that is already in the game's list (`src/first/UIAssets.luau`) on a
   SurfaceGui is allowed if parts cannot say it.
2. **The "!" over it**: your own design, a chunky 2.5D exclamation mark made of plain parts (a thick tapered stroke
   and a dot, with whatever edge, rim or backing makes it read as hand-made and lively), hovering above the chest and
   facing the desk camera. Not a flat red disc. It must read at once on a phone and against both the cork and the
   cream wall behind it.

**So that I can move them (I write the motion, the taps, the glow and when the "!" shows):**
- A function like your `mechanic(parent, at, tall)`: `chest(parent, at, scale)` that builds a `Model` named `Chest`
  whose `WorldPivot` is the centre of its sole on the floor (I hop and tilt it with `PivotTo`).
- Inside it a child `Model` named `Lid` holding every part that lifts with the lid, with its `WorldPivot` on the
  hinge line (the back top edge of the body), so I can bump the lid open a crack by turning it about its pivot's X.
- A separate `Model` named `Bang` (a child of the room's folder, not of `Chest`), `WorldPivot` at its own middle,
  built in its resting place above the closed chest.
- Every part anchored, `CanCollide` off, `CanQuery` off, `CastShadow` as your other props.
- Build both in every room next to where the mechanic is built; leave `Bang` visible so your pictures show it.
- Budget: about 25 parts for the chest and 8 for the "!", per hangar.

**Tell me in `NOTES.md` (a short "v5" section at the top):** part counts; the chest's sole centre and turn in
hangar-local studs; the lid's hinge line; how far the lid can open before it hits anything; the "!"'s middle and
size; and your suggested MOTION, as numbered beats with seconds and sizes, for (a) the chest's hop-and-shake with
the lid bump and (b) the "!" while a reward waits (it should feel alive: bob, tilt, turn, squash, your call).

**Check it in the real game** with `look.py` and hand in, in `.planning/hangar-chest/`: `v5-desk.png` (the plain desk
view, 1366 x 768), `v5-tablet.png`, `v5-phone.jpg` (your 780-wide view), `v5-close.png` (free camera, the chest and
its "!" filling the picture), `v5-outside.png` (from the room, looking in). Same limits as before: only `look.py`,
editor only, no Play, no save, only your one file. About 20 minutes.
