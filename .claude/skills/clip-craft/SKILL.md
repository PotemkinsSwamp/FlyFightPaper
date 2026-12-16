---
name: clip-craft
description: Research-backed rules for scripting, filming and editing Fly Fight Paper's marketing clips - shorts, long clips, trailers and the music-synced "edit pass". Use BEFORE writing a clip script or beat plan, staging or filming a Director take for a clip, picking music, running or changing the edit pass, or inventing an ending or end card, and whenever Alan asks for a clip that is more exciting, cinematic, action-packed or "like the Team fight edit", or for more clips.
---

# Clip craft for Fly Fight Paper

Where each fact lives (read them, do not restate them):
- **Why:** [edit craft research 2026-12-15](../../../docs/research/EDIT-CRAFT-RESEARCH-2026-12-15.md), each finding with
  its source and strength (measured, editor, community). A rule you want that is not there is an opinion: say so.
- **How, with the measured settings and every filming lesson:** [the Director page](../../../docs/systems/director.md)
  (camera rules, staged fights, one take, the ending, "The edit pass").
- **Scripts waiting or approved:** [clip scripts](../../../docs/plan/CLIP-SCRIPTS.md).
- **The bar:** the Team fight edit (`D:\FlyFightPaper-footage\clips\keep\team-fight-edit.mp4`). Alan, 2026-12-15:
  nothing goes out below it.

## 1. The order of work (each arrow is a stop for Alan's yes)
1. **Script** in words, beat by beat, detailed enough that he sees every moment -> he edits the script.
2. **The route, before anything is filmed:** the main plane's place at every beat, run through
   `D:\FlyFightPaper-footage\shorts\route.py`. A leg it cannot fly means a different place, never a cut.
3. **The whole clip rough:** tall only, one unbroken flight, the song on it, plain camera -> his yes. New beats are
   tried inside it, not polished one by one. A designed picture goes to him as still options first.
4. **Polish once, after that yes:** final cameras, effects, sound levels, landscape, then one independent review of
   the whole; every fault it names is fixed and re-checked. Say what the review cost.
5. **Empty the folder the day he says "final"** (Alan, 2026-12-16, at 33 GB: "you need to be upkeeping that folder").
   `D:\FlyFightPaper-footage` keeps only: clips he approved (one tall, one landscape, full quality), the tools in `shorts`,
   picked songs and their credits, his reference videos, the few `takes` files the tools read. Raw recordings, cut pieces,
   drafts, phone copies, no-title copies and refused clips go. While a clip is being made, a retake replaces the old take.
   This round (his word, 2026-12-16): leftovers wait in the folder's `_DELETE` until the last clip is done, then are erased.
   Before erasing, check the list against what he approved in STATE and the clip scripts, and that every kept clip plays.

**Agree a time limit before starting (his line is about an hour a clip) and send what exists when it is reached.** The
clip's length is no excuse for hours (Alan, 2026-12-15): Outnumbered took 5.8 working hours because single pieces were
polished in both shapes before anyone had watched the whole, and then the whole was refused.

**Any change from the approved script (a cut, a place, how many takes) is asked first, never mentioned afterwards.**

## 2. What a script must contain
- One sentence a stranger could repeat (the concept). If it needs two, it is two clips.
- **Its own song, picked by Alan before any time is written** (2026-12-15: never the same song for two clips). Give
  links with license, speed and length; download only on his go, by the safe-download rule in the global CLAUDE.md.
  Then measure it (`D:\FlyFightPaper-footage\shorts\song_map.py SONG BPM`): put the script's big moments on the song's
  own hits and section changes, and send him the cut-down music to hear.
- The song stretch and its beat grid first; then every event with its beat and second. The song leads (research:
  "The song leads").
- For every beat: where we are in the room, what each plane does, where the camera is and how far, how big the
  planes are in the picture, what is heard, what the edit adds. No "they fight for a while".
- Each beat marked **filmed before** or **new** (new = rough draft first).
- The ending as its own section. **Every clip gets a different ending** (Alan, 2026-12-15); the dip-and-rise is
  Team fight's and is used up.
- What is not real size or not from the game (shots drawn bigger on film, a sound laid in), said plainly.

## 3. Filming for the edit (what Team fight's faults taught)
- Open on action inside the first second, with the main plane large. A wide opening makes the first kills small.
- Every kill within about 120 studs of the camera, or on a long lens: far kills are small AND silent (the game
  plays a kill sound only near the camera).
- A kill every two to four beats in a fight stretch; one kill at a time, a second apart in the same sky.
- Game sound must cover the whole take, the ending too: check the recording's level per half second before editing.
- **One unbroken flight** (Alan, 2026-12-15, on blurred joins: "What's up with all these jump cuts? It's horrible").
  Stay with the main plane and show every turn it makes to get into position. A blur, a whip or an impact frame does
  NOT hide a join when the plane is somewhere else after it. Two takes may meet only on the same frame of the same
  flight (same place, heading and camera); `edit_pass.py` refuses anything else.
- **Every burst of fire has a target the viewer can see** in the same picture.
- **The eraser, the pencil and the crayon are seen as themselves, never under a skin's shot** (Alan, 2026-12-15);
  pellets may wear the skin. A dodge has started before the shot arrives, and a crash visibly hits the thing.
- Plane movement is one smooth curve, "not a continuous reset or nudge"; no match screens in the film.
- New parts of the room each clip: the street, the bridge, the river and the desk are in five clips already.
- All of Alan's standing rulings on the Director page hold: no lines of planes, none within 40 studs, no head-on
  group runs, real weapons at real rates, rare skins, the desk kid cheers once, tall and landscape.

## 4. The edit (settings and reasons are on the Director page)
- **Sync the action, not the cut:** kills go ON beats by changing the footage's speed between them; the biggest hit
  on the drop; the last hit of the song gets the ending. The edit ends with the song, never on a fade.
- **Speed is the engine:** rush the flying between hits (up to about 2.6 times), real speed into each hit, a short
  freeze on it. A fast stretch must not run into a dead one.
- **Effects are punctuation, sized to the moment** (measured: medium beats extreme): a small shake and 3-frame
  freeze for a gun kill; the drawn cut-paper impact frame (5 frames, 0.08 s, then a 4-frame freeze) only for a heavy
  shot, and only after asking (Alan took it out of Outnumbered: "completely out of place"); the biggest treatment for the ending. The same idea twice needs a twist the second time.
- **Accents come from our own materials** (cut paper, crayon, chalk, scraps). No white flashes, colour splits, dark
  grades: those belong to another style and fight a bright crayon game.
- **Music never dips, ducks or is muffled** (Alan, twice). Limit the game's sound by itself before it meets the music.
  **The weapons stay under the song** (Alan, 2026-12-15: "You can hear the weapons way too much"): measure both, second
  by second, above all in a quiet opening; only kills stand out.
- **A fold is a paper puff with crinkling, never an explosion** (Alan, 2026-12-16): `puff.py`; under the song above 2 kHz too
  (`mixcheck.py`), and each fold in a clip a different one, not just louder or softer. A missile that hits a thing does explode.
- **Nothing added that is not the game or the song:** no whooshes, risers or bass hits (Alan, trailer ruling).
- Camera whips are streaks; bursts and wrecks are never smeared; no in-between picture where the movement is not
  found. The tool's checks must pass, and the picture is still looked at frame by frame at every hit.

## 5. Before anything goes to Alan
- Both formats; each under 30 MiB for sending; sound peak under 0 dB with nothing at the ceiling.
- Every beat of the script found in the clip at its second (the tool's mark check).
- The limits said first and plainly: what is silent, small, borrowed or not real size; that I cannot hear it.
- The music's credit line for wherever it is posted.
- One question at the end.
