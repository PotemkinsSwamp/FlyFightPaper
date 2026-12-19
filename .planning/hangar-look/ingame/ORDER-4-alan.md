# The back of the hangar must read as two flaps

Alan accepted the new left side. Since your last pass I changed three things in `HangarWalls.luau` (your goals
slips no longer redraw unless their words change; a `glow()` helper lights the mechanic and the cork under the mouse
pointer; `self.mechanic()`), and looking around is gone for good: the desk view is fixed. Read the file fresh.

**His note, in his words:** "I think the back of the hanger, because you can see the back of the hanger, should have
like a connection point. Because remember, its back flips open. Like it's two flaps. It's like a door essentially.
Its back flaps open when the character grabs it. So obviously it must be, you know, they must be flaps."

**What is true in the game** (read `src/client/LaunchThrow.luau`, the lines around `Throw.HANGAR_PIECES`,
`DOOR_SWING` and `doors[side]`): when a player launches, the hangar is swapped for three cut pieces, the shell and
the back's left and right halves. Each half is hinged on the hangar's outer side edge at the back (hangar-local
x = -Size.X/2 for the left half, +Size.X/2 for the right, at z = +Size.Z/2) and swings outward 112 degrees; a giant
hand comes in through the opening, grabs the plane and throws it out the mouth. So the back wall is a pair of doors
that meet in the middle. Parked, today, it is one blank cream wall with nothing that says "door".

**What to build, from plain parts, in `HangarWalls.luau`:** make the closed back read as two flaps that meet: the
join down the middle, and whatever a kid would have used to hang and hold them (paper hinges or tape at the two side
edges, a tab, a paper fastener or a strip of tape where they meet; your call, hand-made, in the workshop's look).
It is seen from outside looking in through the mouth, from a plane landing back in, and in the throw when the lens
turns to face the back; if the outside of the back can be seen from the room, it needs the join too.

**So that I can make them swing with the doors in the throw:** every part that belongs to the left half is named
starting `FlapLeft`, every part of the right half `FlapRight` (the hangar's own -X is left), each a direct child of
the room's folder, built in the closed position, none crossing the middle line. A fastener that holds the two
together belongs to one half only. Nothing may stand in the doors' swing: your rear end folds and feet already
clear the back plate; keep that. Budget: about 20 parts per hangar.

**Check it in the real game** with `look.py`: `--shot` from outside the mouth looking at the back, from inside near
the plane looking back, and from behind the hangar in the room. Hand in `v4-back-inside.png`, `v4-back-from-mouth.png`,
`v4-back-outside.png` in this folder and a short "v4" section at the top of `NOTES.md` (what you built, part count,
where the middle line and hinges are in hangar-local studs). Same limits as before: only `look.py`, editor only, no
Play, no save, only your one file. About 15 minutes.
