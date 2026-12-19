# Desk hangar overhaul plan: a real room you look around in, and a toy mechanic in place of a button

**Status:** the direction is agreed (Alan 2026-12-18, evening): a workshop built inside a longer hangar, walls only a little closer; Astra 6.3 does the visual design from plain parts, Claude the back end. Built so far: the 12 numbered hangars 25 studs longer with the camera inside ([pictures](../../.planning/hangar-look/longer-hangar-camera-inside.jpg)), furniture kept once built, Astra's peg-doll mechanic. Also built, in the editor only: every pilot's hangar furnished for everyone, looking around, Astra's aged mechanic with its motion, and Astra's workshop ([its design beside the built one](../../.planning/hangar-look/workshop-design-vs-built.jpg)). **2026-12-18 night:** Astra rebuilt the workshop in the real game and Alan played it three times ([notes](../playtests/2026-12-18-hangar-workshop-night-plays.md)): walls closed in, the layout staggered, the desk camera 77 degrees and 22.8 back, the back as two flaps, the Pit stop button gone; looking around (Part 3) was built and scrapped. Next: his Play of the last changes; Rewards bottom left and the friends tag as an Invite friends button bottom right; the phone sheen; the first minutes (Part 5, agreed) with four tips for a lost player; the tutorial audit; every screen at an average window; the four small shared hangars; a place save. First written as a draft for Alan's OK (written 2026-12-18, after [his first Play of the wall boards](../playtests/2026-12-18-hangar-boards-first-play.md)
and his mechanic idea the same evening). Nothing in it is built. It follows the
[hangar you can look around](../decisions/2026-12-18-hangar-you-can-look-around.md) decision and changes two of its points:
the boards are for everyone, and the Pit stop button becomes a toy mechanic.

## The idea in one line
The desk hangar becomes a real little garage: longer, closed at the back, with the camera inside it; what hangs or
stands in it is there for everyone, all the time; you look around it with the mouse; and a toy mechanic by the plane's
board is how you open the pit stop.

## Why the faults Alan saw are one fault
Measured in Play, 2026-12-18. The hangar is a 110 x 50 x 70 paper tunnel at the back of the desk; the desk ends 1 stud
behind it, and the giant seated character's lap is right there. To show both boards I parked the plane 25 studs back,
which put the camera **14 studs behind the hangar, hanging in the air over the lap**, and I swapped your hangar for a
copy with its back cut off so the camera could see in. So:
- the bottom of the screen shows the desk's cardboard edge (the camera is behind it);
- flying back in, you look through the cut-off back at the character's lap;
- a camera out there cannot turn: 40 degrees left or right would show the classroom and the character, not the hangar.

The boards vanishing outside your parked view is the second fault: I built them on the owner's screen only.

## Part 1: a longer hangar with the camera inside (fixes the cardboard edge, the lap, and makes looking around possible)
- **The hangar grows 25 studs toward the room** (70 long becomes 95). Its back stays where it is. The plane parks where
  it used to (the old middle), which is now 35 studs from the back wall and **60 from the mouth: the same view you
  picked today**, boards the same size, but with 11 studs of real back wall behind the camera.
- The cut-off-back copy is deleted. Parked, launching, flying in and seen from outside, it is one hangar.
- **The boards move forward** to end 2 studs behind the red and white squares.
- The runway in front stays 114 studs long (139 today). The first pair of runway lights ends up 4 studs in front of
  the new mouth; they stay unless they look crowded.
- **How the longer hangar is made, cheapest first:** (1) stretch the 16 hangars we have (no upload). Risk: the big
  crayon desk number painted on the outside stretches by a third. I look at that in the editor first, from the desk and
  from the room, and show you. (2) If the stretch looks wrong: a longer hangar made in Blender from the hangar's own
  file, a plain new section added at the mouth, the same pictures (4 uploads: the hangar and its three launch-throw
  pieces; your go).
- **No-rebuild fallback**, if you don't want the hangar longer: the hangar stays 70, the plane sits 6 behind its
  middle, and the boards shrink by a quarter (their words too). Not recommended: the words are already small.
- Either way the place changes (16 hangars), so it ships with a place save: your go.

## Part 1b: Alan's answer to Part 1, and the second proposal (2026-12-18, evening)
His answer: the mechanic belongs **beside the loadout board, to its right**, his sign **down by his waist** so it covers
nothing, and my first build of him was "very poorly generated" (Astra 6.3 rebuilt him from plain parts:
[pictures](../../.planning/hangar-look/mechanic/mechanic-astra.jpg), in the code, not yet seen in Studio). A narrower
hangar "does not give us more space ... we need like 40" studs; he wants "a mixture of camera effects, maybe like
optical illusions", a somewhat longer hangar ("we can only make the hangar so much longer"), the inside to "appear
bigger", and everything to exist for real, seen from outside.

**The rule that limits us (measured):** how big a thing on a side wall looks from the desk is set by one number: how far
that wall is from the middle of the room. A wider lens that keeps the plane the same size gains at most 7 studs of wall;
a longer hangar adds wall only at the far end, where a board would be a third of today's size.

**Second proposal: a workshop built inside the hangar.** Not built, not agreed.
- The hangar grows 25 studs toward the room; the camera sits inside; the back is closed.
- Two card workshop walls (plain parts) stand inside the paper tunnel, about 15 studs in from each side and turned about
  10 degrees toward the camera, from behind the plane to about 10 studs short of the mouth. The tunnel still arches over
  them and its mouth is unchanged.
- At rest (16:9): about 45 studs of each wall, everything on it about a third bigger than today. Right wall, from the
  screen's edge inward: the mechanic (about a quarter of the screen's height), the pegboard at today's size, a small
  spare. The town window gets about a third narrower.
- Looking around (Part 3) shows the 37 studs of each wall beside and behind the plane, at the biggest size of all:
  that is where the 40 extra studs come from (82 a side against 42 today).
- Unchecked: the launch throw's giant hand passing between the walls; how the walls look from the room.

## Part 2: what is in the hangar is real, for everyone
- The boards (and the mechanic, and later benches, posters and decorations) are built **once per hangar and stay**:
  parked, in the launch throw, flying back in, from outside, on every player's screen. Checked from those four places
  before you see it.
- **What other players see on your boards (recommended):** your plane's name with its Health and Lift, and your three
  goals. Nothing on them is secret, and Update 2's decorations are for showing off. A bot's hangar: its plane's page;
  a cork board with no slips (bots have no goals).
- Far hangars: the board objects are always there; the written words are drawn for your own hangar and for hangars
  near your plane, so 12 hangars' worth of writing never costs frame rate.
- Update 2 builds on this with nothing extra made now: a bench or poster is one more thing hung with the same
  "put this on that wall, this far along" step the boards use.

## Part 3: looking around
As agreed in the decision: PC, the view turns gently toward the mouse pointer, no click, about 40 degrees left and
right and 15 up and down, pointer in the middle = today's view; phone, drag anywhere but the plane, the view drifts
back 1.5 s after you let go; controller, the right stick. A tap or flick that starts on the plane is still the launch.
The view goes back to the middle under a pop-up and for the launch. With the camera inside the longer hangar, turning
shows the whole side wall from beside the plane to the mouth: about 80 studs a side for decorations later. A 4:3
tablet sees only the far half of each board at rest; looking around is how it reads them.

## Part 4: the toy mechanic (Alan's idea, 2026-12-18)
**Built first, at Alan's word the same evening** ([picture](../../.planning/hangar-look/mechanic/mechanic-built.jpg)): a wooden
peg doll made of plain Roblox parts ("we don't want to upload any more things"), about 2.5 times the concept's size
("he needs to be very visible on the phone"), off to the side and turned partly toward the camera. His sign is a
torn paper on a craft stick. Seen in the editor preview only; the tap, the wave and the Pit stop button's removal wait
on his look. The notes below are the plan as first written.

"Buttons without actually having buttons."
- **Who:** a small toy figure, obviously a toy and not a child: a mechanic in overalls and a cap with a wrench. He
  stands on the floor by the plane's pegboard, on the mouth side, about a third of the board's height. Three looks to
  pick from, drawn over the real view: a wooden peg doll, a clothespin craft figure, a cardboard-tube craft figure.
  The Creator Store has no usable toy figure (searched 2026-12-18), so he is a small Blender model (uploads: your go).
- **What he does:** tapping him, or his speech bubble, opens the Pit stop sheet. **The Pit stop button goes.** The tap
  area is bigger than he looks, so a phone thumb can't miss. A controller can't tap a toy, so one
  controller button opens the pit stop too, and his bubble names it ("Press Y to change your plane").
- **His speech bubble** is a real piece of cut paper on a craft stick beside him, one short line at a time, changing
  every 8 seconds or so with a soft paper sound. It always says what tapping does, so he is a labelled button:
  - at rest: "Tap me to change your plane." / "Want to try another plane?" / "New weapons? Tap me."
  - plane hurt: "That needs tape. Hit Repair." (the Repair button stays; it sits beside him)
  - back after being folded: "Folded? Try a different plane."
  - ("Click" on a PC, "Tap" on a phone, as everywhere.) These are our own fixed lines, not player chat, so Roblox's
    chat rules don't apply.
- **How you know he's a button:** he waves his wrench until you've tapped him once that visit; on PC he lifts a little
  under the pointer. This replaces the Pit stop wiggle I had half-built.
- **Everyone sees each hangar's mechanic; only yours talks.**
- **Counted** like every new button: seen, tapped, and how that compares with the Pit stop button's taps today. If
  strangers tap him less than they tapped the button, we will know in the first days.
- **The risk, plainly:** an object is easier to miss than a button with a word on it, most of all on a phone. The
  always-on bubble, the wave and the count are there for that. He is checked at phone, 4:3 tablet, 16:9 and wide.

## Part 5: the first minutes, redone around him
Today a new player is led through Pit stop, Presets, Fighter and Fly this **before** the first flight
([first minutes plan](FIRST-MINUTES-PLAN.md), piece 3). New order:
1. First time at the desk: only "Click or flick your plane to fly". Fly first.
2. **The first time you are back at your desk after a fight** (folded, or landed after folding someone): everything
   dims except the mechanic, and his bubble says "Tap me to see your plane." Then the notes we already have lead on:
   Presets, Fighter, Fly this. A small "Skip" stays on screen; launching also ends it. It fits inside the hangar's
   safe time.
3. This is the one place a help note dims the screen (the rule so far was that notes never dim or move anything):
   Alan's call for this moment.

## Build order and time (my estimate, from the real work)
| Step | What you get | Time | Needs from you |
|---|---|---|---|
| 1 | Longer hangar tried in the editor: two pictures (from the desk, from the room) | 30 min | your pick: stretch, Blender, or the fallback |
| 2 | Camera inside, cut-off copy gone, boards forward; launch, throw and landing checked | 1.5 h | a Play go |
| 3 | Looking around: mouse, phone drag, controller | 1.5 to 2 h (camera work, on Fable) | your feel check |
| 4 | Boards real for everyone, others' boards filled in | 2 to 3 h | a two-player check |
| 5 | Mechanic: your pick of a look, Blender model, bubble, lines, tap, counts | 3 to 4 h | pick a look; upload go |
| 6 | First minutes redone around him | 2 h | a new-player run by you |
| 7 | Place save | | your go |

About two working sessions. Steps 1 to 3 fix what you saw today; 4 to 6 are the new building.

## Open choices for Alan
1. Hangar longer by 25 studs (recommended) or the no-rebuild fallback?
2. Others see your real goals and plane page (recommended), or blank boards?
3. Repair stays a button beside the mechanic (recommended), or moves into his sheet?
4. All six steps before the beta, or steps 1 to 3 now and the mechanic after?
5. The mechanic's look: from the three pictures.

Back to [docs home](../HOME.md)
