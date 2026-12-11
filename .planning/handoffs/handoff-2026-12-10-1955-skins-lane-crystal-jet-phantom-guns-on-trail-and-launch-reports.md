# HANDOFF — 2026-12-10 — Skins: the Crystal Jet's and the Phantom's guns and shots are on and flown by Alan; he reports the Phantom's trail is poor and the launch sometimes cancels

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/MythicalMotion.luau, src/client/SkinShapes.luau, src/client/CombatEffects.luau, src/client/Audio.luau, src/client/DevTools.luau, config/skin-shapes.json, tools/upload_mythical_guns.py, .planning/skins/export_hung_guns.py
**Time:** 2026-12-10 19:55 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. Five of six
are done to his word (Dragon, Crane, Pixel Invader, UFO closed today; Crystal Jet and Phantom flown: "the weapons look
fine"). First look at the Phantom's trail in Play beside the preview he approved (he says it is "really, really,
really poor ... not what we created before"), say what differs, and fix or route it. Done = his yes on the trail.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (last three
> bullets before "## Why") and `docs/systems/planes-and-hangar.md` (the Mythical gun paragraph). Memories:
> look-before-explaining, ask-what-his-problem-is, themed-shots-stay-on-theme, audio-picks-links-and-studio,
> mute-studio-tests, studio-play-is-shared, ask-alan-for-his-one-click, work-from-first-fold-place.

## STATE (verify before acting)
- HEAD `80c10d3ac` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other
  lanes (beta skin) commit to main in the same folder: commit by exact path.
- Tests: **932 pass, 0 fail** in the First Fold place with both guns in the config, before the last two edits (jewel
  sizes, plasma hit; no unit test covers either). Re-run in Play on the Server:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in Edit, `DevMute` cleared, **nothing saved by me**. Its Studio id changed
  during the session (list the studios again).
- **Rojo is not running** (no `rojo` process at 19:30; Studio's link was dead). The last three changed files were put
  in with `python tools/studio_push.py` (FireShot, CombatEffects, generated SkinShapes: byte-equal). Other lanes'
  later commits are NOT in Studio. Ask Alan for his one click (start `rojo serve serve.project.json`, Connect) or
  push what the step needs.
- Uploaded today (Alan's "Yes, upload"): the jewel and the lantern, one model and two pictures each; records in
  `assets/models/skins/guns/`. Models Approved; the four pictures said "Reviewing" at upload and drew in Play.
  Their final `moderationResult` was not read.
- Cost: this session only; no Codex, no agents. Eight Play runs, about 30 minutes of Studio time. Primary past 50%
  of its context.

## NEXT ACTION + PLAN
1. **The Phantom's trail.** Not edited by this lane. Known: the Dev skin button changes the skin only (the plane
   keeps its equipped trail); the game's Spirit Wake (`src/client/MythicalTrailEffects.luau`, `spirit`, added by the
   trails lane 2026-12-09 16:28) is a port of the preview he approved at 03:43
   (`.planning/skins/trails/mythical-review/live/phantom.lua`, pictures `phantom-chase.png` beside it). Look first:
   Phantom with Spirit Wake equipped, in Play, beside `phantom-chase.png`. Check: his yes.
2. **The launch sometimes cancels** ("the character begins to pick it up, and then I'm back at the hangar"). Not
   looked into. Last change near it: 78c187cd6 "Room life, pass 1" (2026-12-09 15:16; `LaunchThrow.luau`,
   `Bootstrap.client.luau`, `FlightService.luau`), a guess only. A side-session card was offered to Alan for it.
3. **Alan has not seen:** the plasma hit, the jewel at 1.2 / 1.56 / 1.92, medium and heavy lanterns, the outer gun
   pair on either plane. Ask after he flies. The lantern's sizes (0.6, 0.8, 1) are Claude's and smaller than the
   jewels now.
4. **Sounds for every Mythical** (his rule, 2026-12-10): each gets its own shot sound at the UFO zap's loudness
   (`Audio.loud.zap`, 1.5 on top of the weapon's weight). `Audio.shot` swaps the sound only for look `laser` today.
   Three licensed candidates on a Dev button per skin, his pick each (the UFO's way).
5. Fly the Crane once in the First Fold place and ask him for the save; check Rocket Smoke in Play.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- **UFO closed** ("we're done with the UFO"): loudness light 0.4, medium 0.8, heavy 1, zap 1.5; Dev rows deleted.
- **Jewel sizes are his numbers**: 0.5–1 was "way too small", 1–2.4 "a little too large"; now 1.2, 1.56, 1.92.
- **The wisp's body is the Spirit Wake trail's model**, not balls: green glow balls read as generic. The shard is
  the Shard Dust chip drawn long and thin. Neither shot needed an upload.
- **Path marks glow a quarter as much** (`lit = 0.25`): at full glow cyan and green went white over the town.
- **The wisp's wall hit skips the game's paper burst**: `FireShot.smoke` returns true for it and `CombatEffects`
  then draws no burst. Other looks still get the burst (he has not objected to those).
- **Lantern spots are the ones farther out** (`gun/lantern/fit.json`): shown to him, not objected to; his to change.
- **A hung gun swings, it does not slide** (`gun.swing`): it turns about its top; no bob.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- **Not seen by Claude:** the lantern firing or swinging in flight; any medium or heavy themed gun; a wisp or shard
  fired by a real plane at a wall (the plasma and both shots were staged in front of the camera).
- The Studio tools' test plane crashes within seconds of Return unless `DevAutopilot` is set to nil then "loop"
  straight after; the autopilot also drives `DevFire` itself.
- A full match of Crystal Jets held about 800 shard pieces at once (five splinters a shot, as petals do). No frame
  number was read.
- `get_console_output` returned some 200 lines of asset warnings: do not call it for a quick check.
- `state/STATE.md` is still far over its 60-line rule. This lane added no line to it.

## WHAT SHIPPED / OTHER QUEUED
- 1b0563188 UFO done: loudness kept, Dev rows removed, beats approved · 3a81eaeaf shard and wisp shots, guns
  exported · d7bb03df2 swing, fading glow, flicker, upload list · e54303e0b guns uploaded and on the planes, jewels
  bigger · 80c10d3ac jewel sizes to his numbers, plasma hit (+ this handoff). Other lanes' commits in between:
  c244315ab, 70b1dfc42, 4f1314be2, 0f3b063b6, 6e33354a3, 31932ed6a, 8640e345f.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: UFO closed, both sets of beats, the upload, both size
  rulings, the plasma ruling, the two reports. `docs/systems/planes-and-hangar.md`: where both guns and shots stand,
  what was and was not seen. `docs/systems/sound-and-effects.md`: loudness kept, the Mythical sound rule.
  `docs/workshop/lessons.md`: three lessons (staged shots, glow going white, the tools' own copy of a module).
  Memory `themed-shots-stay-on-theme`: the hit is part of the theme; his gun size range. Checker: docs OK.

## POINTERS
- `src/client/FireShot.luau` (looks `shard`, `wisp`; `FireShot.smoke`), `src/client/MythicalMotion.luau` (`swing`,
  `fade`, `flicker`), `src/client/CombatEffects.luau` (wall hits, lines near `event.wall` and `hitAfter`),
  `.planning/skins/export_hung_guns.py`, `tools/studio_push.py`.
- Previous handoff: `handoff-2026-12-10-0020-skins-lane-ufo-shot-built-zap-picked-sound-cutoff-fixed.md`.
