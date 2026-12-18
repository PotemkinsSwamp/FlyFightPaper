# The hangar boards in Play: move them forward, hide the hangar's back, and make the hangar's things real for everyone

## What was tried
Alan, 2026-12-18, in Studio (First Fold, 16:9 window): the two wall boards after the plane was parked 10 more studs back
(25 behind the hangar's middle), flat on the walls. He launched, flew round and landed.

## What he found
1. **The boards can come a few studs forward:** "it just needs to be barely behind the line of those red and white
   squares" that line the hangar's edge.
2. **You can see the bottom back of the hangar:** the camera is "essentially inside the back of the hangar, and you can
   see the bottom of the cardboard". "There's tricks we can use to conceal these things."
3. **Flying back in, you see the character's lap** ("the crotch of the character model, not actually a child ...
   because they're sitting down") where the hangar's back should be. To be concealed too.
4. **The boards don't exist outside your own parked view:** "the boards are not in the animation", and "if you fly out
   and you come to fly back in, the hangar is empty". They must be "actual parts of the hangar itself that show up in
   the animation and show up when you're outside of the hangar".
5. **The camera does not look around:** "my mouse should be moving, and the camera should be slightly turning left and
   right to see more of the hangar".
6. **Why it matters (Update 2):** the walls will be "lined with benches and stuff", posters and decorations; you look
   around to see them, and they exist outside your hangar. "We might need to overhaul the hangar in the way it's built,
   instead of just concealing it." He asked for **a plan for the hangar overhaul** before more fixes.

## What the code shows
- Points 2 and 3 are one cause: with the plane 25 back the desk camera is 14 studs behind the back wall, and
  `HangarWalls` swaps your hangar for a shell without its back only while you are parked. From behind, the floor's
  cardboard edge shows; on the way in, the real hangar's back is hidden late or the seated character is in the way.
- Point 4: `HangarWalls` builds the boards on your own screen only, while your plane's state is DESK, and takes them
  away otherwise (the 2026-12-18 decision said "each player sees only their own hangar's boards"). The launch throw
  draws its own cut hangar without them.
- Point 5: the look-around camera was planned but not built yet.

## What changed
Nothing yet: he asked for a handoff and a plan first. His notes replace "only the owner sees the boards" in the
[hangar decision](../decisions/2026-12-18-hangar-you-can-look-around.md).

Back to [playtests](README.md)
