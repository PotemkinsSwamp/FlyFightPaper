# HANDOFF — 2026-12-10 — Skins: Spirit Wake's souls approved ("It's right"); trails no longer run out of mesh room; place saved

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/MythicalTrailEffects.luau, src/client/CompactMesh.luau, src/client/LegendaryTrailEffects.luau, src/client/RocketSmoke.luau, config/trails.json, assets/models/trails/spirit_soul.fbx, .planning/skins/trails/souls/, .planning/skins/trails/mythical-review/live/, docs/workshop/lessons.md
**Time:** 2026-12-10 22:50 -05:00

★ START HERE: Goal: the Mythical skins and their trails are finished to Alan's eye. Spirit Wake is done (his "It's
right", watching it fly) and the trail memory limit is fixed, both saved in the place. First: ask Alan whether he sees
the **red plane through the Phantom** in team matches, then look. Done = he says it is gone, or the cause is named.

> Read on demand: AGENTS.md → this file → `.planning/skins/trails/mythical-review/live/README.md` (last two sections:
> the live workshop and its tools). Memories: trail-live-workshop, studio-play-is-shared, busy-pc-breaks-play-tests,
> effect-beats-before-building, themed-shots-stay-on-theme, mute-studio-tests.

## STATE (verify before acting)
- HEAD `9007791d6` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other lanes
  (beta skin: Noob Blade) commit to main in the same folder: commit by exact path.
- Tests: **932 pass / 0 fail**, run twice tonight in Play on the Server (after the souls, after the memory fix):
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in **Edit**, `DevMute` cleared, **saved as Roblox version 1695** (not published;
  1693 was the souls, 1695 adds the memory fix; 1694 was not mine). Its trail scripts equal the repo (checked by
  fingerprint before each save). Rojo is not running: code went in with `push_edit.py`.
- Uploaded (Alan's go): soul model 101612501662849 (Approved), inner mesh 110363538456818 (`meshes.spirit_soul`).
- Cost: Codex 2 pictures, about 63,000 tokens (his ChatGPT plan). Two reviewer agents on the soul page, about 124,000
  and 118,000 tokens. Five Play starts, about 25 minutes of Studio time. Primary at 40% of its context.

## NEXT ACTION + PLAN
1. **Red plane through the Phantom** in a team match (seen in three pictures two sessions ago; the first
   free-for-all flight was clean; never looked into; Alan has not said whether he sees it). Ask, then look.
   Check: his word, or a picture of a team match with the Phantom clean.
2. Ask about the **plasma hit** and the **jewel sizes** after he flies (untouched for two sessions).
3. **A shot sound for each of the five Mythicals without one** (shortlists exist, unmeasured: measure in Play before
   linking; memory audio-picks-links-and-studio).
4. **Fly the Crane** and ask for the save. 5. **Check Rocket Smoke.**
6. Small, found tonight: the souls in the **hangar's trail picture** were never looked at (same code, so they should
   show); the Phantom's **cloth** in a full room was not looked at (no cloth warning in the log).
- **HOLDS (Alan's go, each):** a place save; any upload; any new Robux product; publishing; each design.

## DECISIONS & WHY (rulings are in the decision note)
- **The right-hand soul** (round eyes, wide grin) of three designs; the left one looked too much like the Scream film
  mask. Alan: "the pictures look good go ahead and build".
- **The souls swirl, they do not escape.** My first movement (break out and drift away) lasted one look. His notes,
  in order: "come out too fast ... swirling around the plume like they are trapped in a vortex"; "their faces should
  still be facing the player's pov"; "a little too large and should be more transparent". The `SOUL_` numbers in
  `MythicalTrailEffects.luau` are what he approved: do not retune them without him.
- **Faces turn to the real camera**, not to "behind the plane": every watcher sees faces, not only the pilot.
- **The part is tinted green** (96, 240, 128): left white, the pale head glowed out to a white blob.
- **Memory fix = fixed-size copies** (`CompactMesh.luau`), swapped in just before the part is made. It keeps the
  growable mesh if the copy's ids ever differ, so a Roblox change cannot scramble a trail.
- **No third review of the soul model**: two reviews asked for shape fixes no one can see at 1.1 studs (lesson added).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- In a match something other than trails takes 3 of the 8 growable mesh places (8 free in the menu, 5 in a match,
  trail on or off). Not found. Dragon Embers on ten planes leaves 2.
- The log shows 47 "Asset type does not match requested type" warnings for sound ids (9113075143 and others) on
  every Play. Not from this lane; not looked into.
- A Python write to `MythicalTrailEffects.luau` failed once with "Invalid argument" while Play ran (the file was
  untouched); the Edit tool worked. `hot.py` then pushes whatever is on disk: check its edit landed first.
- `DevTrail` puts one trail on EVERY plane in the room: that is the full-room test (`room.lua`).
- Alan answered the last save with the button only; I had also asked for playtest notes beyond his three and got
  none. Treat "no further notes" as unconfirmed.
- `state/STATE.md` was not touched by this lane tonight.

## WHAT SHIPPED / OTHER QUEUED
- 44cb30ace three soul designs and the souls-in-the-plume picture · 810728b25 the Blender soul (round 6) ·
  cf7d48fef souls in the game, mesh uploaded · 2100428f0 faces turn to the viewer · 9fbf64d87 smaller, more
  see-through · ec648c5b5 approved: docs, his notes, two lessons · 9007791d6 trail memory fix, proven in a full room ·
  this handoff (live tools kept, one lesson).
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: how the souls work; `CompactMesh.luau` in the Code table.
  `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the design picked, his three notes, his yes.
  `docs/workshop/lessons.md`: the memory limit fixed with its measurements; a pale mesh on Neon and the mirrored FBX;
  one review for a one-stud piece. `live/README.md`: five more tools. Checker: docs OK.

## POINTERS
- `src/client/MythicalTrailEffects.luau` (`spirit`: `escape()` and the `SOUL_` numbers), `src/client/CompactMesh.luau`,
  `.planning/skins/trails/souls/` (pictures, `build_soul.py`, `page.py`, `round-06/`),
  `.planning/skins/trails/mythical-review/live/` (hot.py, push_edit.py, run_lua.py, room.lua, join.lua, launch.lua,
  solo.lua, route.lua, views.lua), `tools/upload_texture.py --model`, `tools/studio_cli.py`.
- Previous handoff: `handoff-2026-12-10-2146-skins-lane-spirit-wake-plume-fixed-modeled-souls-next.md`.
