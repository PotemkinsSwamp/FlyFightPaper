# HANDOFF — 2026-12-10 — Skins: Spirit Wake's real 3D plume draws in the game now; Alan wants modeled 3D souls in it

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/MythicalTrailEffects.luau, assets/models/trails/spirit-looks.rbxmx, default.project.json, serve.project.json, .planning/skins/trails/mythical-review/live/, docs/workshop/lessons.md
**Time:** 2026-12-10 21:46 -05:00

★ START HERE: Goal: Spirit Wake looks like its concept (bright green core, darker teal smoke, souls escaping) and
Alan says the trail is right. The plume is fixed and flying; "it's almost good. It's just missing something ...
souls are escaping". His ruling: **modeled 3D souls** (a small ghost made in Blender, drifting round the plume).
First: ask him for the place save (below), then show him a soul design before any build. Done = his yes on the
trail, watched live.

> Read on demand: AGENTS.md → this file → `.planning/skins/trails/mythical-review/live/README.md` (last section, the
> live workshop) and `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (last two bullets before "## Why").
> Memories: trail-live-workshop, prove-with-the-real-thing, edit-tests-have-plugin-rights, studio-play-is-shared,
> busy-pc-breaks-play-tests, mythical-reads-from-behind, effect-beats-before-building.

## STATE (verify before acting)
- HEAD `9e2f1c6f8` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other
  lanes (beta skin, launch fix 116c196dc) commit to main in the same folder: commit by exact path.
- Tests: **not run this session.** 932 pass / 0 fail was before the previous handoff's last edits; this session
  changed only `MythicalTrailEffects.luau` (no unit test covers it). Re-run in Play on the Server:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in **Edit**, `DevMute` cleared, **not saved**. It holds, unsaved:
  `ReplicatedStorage.FlyFightPaper.Assets.TrailSpirit` (4 looks, made by script exactly as the rbxmx) and the fixed
  `MythicalTrailEffects` (21677 characters, equal to the repo). Rojo is not running. Without a save or a Rojo sync
  the open place loses the looks and the game falls back to the puffs again.
- Studio tools: the session's own Studio link listed no tools; everything ran through
  `python tools/studio_cli.py TOOL '{json}'` (needs `PYTHONIOENCODING=utf-8` for `--schema`).
- Cost: this session only; no Codex, no agents. Three Play starts, about 40 minutes of Studio time. Primary past
  half its context.

## NEXT ACTION + PLAN
1. **Ask Alan for the place save** (his go). Check first that `Assets.TrailSpirit` and the code are still in the open
   place; a save keeps the launch session's unsaved `LaunchThrow` fix too.
2. **The souls.** Design first (his go on each design): what a soul looks like from the chase camera, how many, how
   faint ("barely visible", "swirling around"). Then a Blender model, his go for the upload, then tune it live in
   the workshop. Check: his yes, watching it fly.
3. **Memory room for trails** (found, not fixed): the client fits about 7 growable editable meshes; Spirit Wake
   takes 4, Tie-Dye, doodles and Rocket Smoke take more, so in a room of bots a trail or the Phantom's cloth can
   still fall back. Fix and measurements: `docs/workshop/lessons.md` ("about seven growable editable meshes").
   Check: a full room with Tie-Dye and Spirit Wake both drawing, no fallback warning in the output.
4. **Red plane through the Phantom** in a team match (seen in three pictures; the first free-for-all flight was
   clean). Not looked into; Alan has not answered whether he sees it. Ask, then look.
5. From the previous handoff, untouched: ask about the plasma hit and the jewel sizes after he flies; a shot sound
   for each of the five Mythicals without one (shortlists exist, unmeasured: measure in Play before linking); fly
   the Crane and ask for the save; check Rocket Smoke.
- **HOLDS (Alan's go, each):** a place save; any upload; any new Robux product; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- **The plume's looks are made ahead** (`spirit-looks.rbxmx` → `Assets.TrailSpirit`, cloned): a game script may not
  set a SurfaceAppearance's pictures; the old code was refused and its `pcall` drew the fallback every flight.
- **Souls are modeled 3D souls**, chosen by Alan over faces drawn into the smoke. Two tries from spheres were
  removed ("a ball attached to an oval it looks horrible"): never assemble a face from balls again.
- **Trails are worked out live** (his words, in the decision note): safe rectangle, no bots, endless lift, J views,
  changes while the game runs; when he says good, that goes into the game.
- **The approved-preview side-by-side was dropped:** Codex's preview cannot load in a room with bots (no editable
  memory), and the game now draws the same plume.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- **Not seen by Claude:** the side view with a full-length plume at a normal frame rate (the PC ran at 14 frames a
  second); `views.lua`'s side camera distance is a first guess. Alan used J and did not object.
- A Play already running may be another session's: list the sessions first. A CreatureTycoon batch
  (`Get-Process luau`, up to 16 jobs) left the client 30 to 90 s behind the server; steering runs on the client, so
  the plane flew into walls.
- Return on the desk launched only once the client had caught up; the menu's "chest waiting" note blocks the Play
  button (click `RewardNotice...Note.OK` first).
- `long_match.lua` only lengthens matches that start after it runs.
- The Studio's `DevSkin` route (RoundAction "devSkin") works from the tool; `PlaneLooks.setDevSkin` was not needed.

## WHAT SHIPPED / OTHER QUEUED
- 0fbefed0b Spirit Wake draws its real 3D plume; live-editing tools (hot.py, views, route, endless_lift,
  long_match) · 9e2f1c6f8 rulings: modeled souls, trails worked out live (+ this handoff).
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/workshop/lessons.md`: three lessons (tool-run preview rights, the seven-mesh room, a second session's Play
  and the busy PC). `docs/systems/planes-and-hangar.md`: where Spirit Wake's looks come from.
  `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: his words on the puffs and the souls, both rulings.
  `live/README.md`: "Edit a trail while it flies". Memories: trail-live-workshop (new), prove-with-the-real-thing,
  edit-tests-have-plugin-rights, studio-play-is-shared. Checker: docs OK.

## POINTERS
- `src/client/MythicalTrailEffects.luau` (`spirit`), `assets/models/trails/spirit-looks.rbxmx`,
  `.planning/skins/trails/mythical-review/live/` (hot.py, views.lua, route.lua, solo.lua, endless_lift.lua,
  long_match.lua), the concept `.planning/skins/trails/mythical-concepts/` (Spirit Wake), `tools/studio_cli.py`.
- Previous handoff: `handoff-2026-12-10-1955-skins-lane-crystal-jet-phantom-guns-on-trail-and-launch-reports.md`.
