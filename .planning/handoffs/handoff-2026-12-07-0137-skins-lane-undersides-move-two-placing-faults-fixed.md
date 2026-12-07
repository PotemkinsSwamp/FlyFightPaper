# HANDOFF — 2026-12-07 — Skins: every Rare moves underneath (Alan: "Looks good"); two old placing faults fixed; match cost still to measure

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/PlaneLooks.luau, src/shared/SkinMotion.luau, src/client/HangarCustomize.luau, tests/unit/SkinFit.spec.luau, tests/unit/SkinMotion.spec.luau, tools/looks_check, docs/playtests, docs/workshop/lessons.md
**Time:** 2026-12-07 01:37 -05:00

★ START HERE: Measure what the moving undersides cost in a 12-plane match. The one good reading is Lava on all 12
planes at 56 frames a second; every later step of that run read 15 because Alan was playing Roblox in front, so Studio
drew in the background. Done = with Studio in front and the PC left alone, plain planes, Chrome, Galaxy, Lava and
Graffiti on all 12 each have a frame rate from a few hundred counted frames, written into the playtest note and STATE.

> Read on demand: AGENTS.md → this file; `docs/playtests/2026-12-07-four-new-rares-first-play.md` (his notes and what
> the two Plays read); `docs/workshop/lessons.md` "Moving skin layers" (the last three bullets are this session's).
> Memories: studio-not-drawing (updated), effect-beats-before-building, playtest-notes-before-handoff.

## STATE (verify before acting)
- HEAD `1590a9f19` + this handoff's commit (main), pushed by the hook. Confirm: `git rev-parse --short HEAD`. The beta
  lane (boosters) commits to main too; `docs/decisions/2026-12-06-boosters-become-...md` is its uncommitted edit: leave it.
- Tests: 904 passed / 0 failed / 62 suites in muted Play, 2026-12-07 ~01:10, fixes in. Re-run in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper First Fold): in Edit, **saved to Roblox as version 1532** (Alan: "save the place when the
  measuring is done"; not published). It holds this session's five scripts (pushed with `tools/studio_push.py`, same
  as git) and the beta lane's boost_twin model and booster looks. DevMute cleared; no test models left. The beta lane
  left `DevAccountLevel` 12 on the workspace (Play starts on the level account; Studio only). Rojo not running.
- Cost: no agents, no Codex, no uploads, no pictures. Two muted Plays, about 35 minutes of Studio together; wall clock
  about one hour. Primary context at handoff about 45%.

## NEXT ACTION + PLAN
1. **Match cost** (above). `tools/looks_check`, workspace `ClaudePart` = `under` (each Rare, then three rounds of
   nothing, Chrome, Galaxy, Lava, Graffiti; about 7 minutes). Before and during: ask Windows which window is in front
   and how long the PC has been idle; a step reading 15 frames a second with plain planes at 15 too does not count.
2. **Graffiti on the heavy body:** one letter of the word shows a second time on the body beside the wing (the "t" of
   Fight, the "P" of Paper; `.planning/skins/undersides/graffiti-four-builds.jpg`, top right). Find the cause, fix,
   check the other heavy bodies. Done = no doubled letter on any body in Play pictures.
3. Cherry Blossom's glow on the desk (still not looked at).
4. Later, only when Alan says: Legendaries, Mythicals.
- **HOLDS (Alan's go):** any Legendary or Mythical build; any new Robux product; a further place save; publishing.
- **Stop rule:** the cost step is one run; if skins hold within a few frames of plain planes, note it and move on.

## DECISIONS & WHY (this session; his words are in the decision and playtest notes)
- Beats written back first; Alan: "Yes, build it". Words stay on top only (they would read backwards below); he was
  offered words underneath too and took the plain yes.
- The underside twin is flipped **across** the plane (scale x negated, offset x + scale x), not along it: measured on
  eight test tiles in Play. The old Holographic twin flipped along; it was wrong since 2026-11-18 and nobody saw it.
- A Decal's `Rotation` holds nothing below 0. `SkinMotion.decal` now gives 0 to 360. This was a fault on the **top** of
  every turned layer since 2026-11-16, and very likely the stray patch of Graffiti cloud Alan saw.
- Words are told from other layers by their kind (`slam`, `spray`) in `PlaneLooks.luau` (`WORDS`), not by a config
  mark: add one only if a wordless slam or spray layer ever comes.
- Help line shortened to "Yours. Wear puts it on every plane." (Alan: "fix the cramped help line too"): that tape holds
  about 37 letters at full size, as the line for a look you don't own already assumes.
- The slow load was closed as a one-off: the next join in the log was normal (10.7 s against 29.4 s).

## CONSTRAINTS / PRINCIPLES
- studio-play-is-shared, mute-studio-tests, no-surprise-desktop-control, look-before-explaining,
  fix-the-annoyance-only; AGENTS.md "How to check work". One writer per file; commit only your own files, by name.

## CARRY NOTES / GOTCHAS
- A test hook cannot override values the game sets each frame (the newest listener runs first): test a new placing on
  extra Decals of your own.
- `Decal.Rotation` clamps at 0 and 360; negative `UVScale` works and is linear.
- The other parts-page lines on the same tape are long too ("<part>: the numbers show what it changes. Select puts it
  on.", the unsaved-changes line): not looked at in Play, Alan has not complained. Only if he does.
- The sampler's MOTION row reads "no samples" for a step where the player's plane was not flying; run the step again.
- Studio's screen capture lands 3 to 5 seconds after the call; a relaunched plane starts bare (set its Skin again).
- Uploads still need the Norton bundle (unchanged from the last handoff); nothing was uploaded this session.

## WHAT SHIPPED / OTHER QUEUED
- 579b6c860 Slow load read again: the next join was normal, closed as a one-off
- 809290aa4 Rares move on the underside too, and turned layers stay on their spot
- 9d8cbaf3b Skin help line fits its tape on one line
- 13d923b82 Notes after the underside Plays: what was read, what is not measured, place saved as version 1532
- 1590a9f19 Playtest note: Alan on the undersides in Play ("Looks good")
- (+ this handoff's commit). Other commits in the span belong to the beta lane.
- Queued: steps 1 to 4 above.

## KNOWLEDGE UPDATED
- `docs/playtests/2026-12-07-four-new-rares-first-play.md`: what the two Plays read, the unmeasured cost, the heavy
  body's doubled letter, his "Looks good"; its line in the playtests README.
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the beats, his yes, his OK.
- `docs/workshop/lessons.md` ("Moving skin layers"): the turn clamp, the down-facing flip and how it was measured, test
  hooks losing to the game's own pass.
- `docs/plan/SKINS-PLAN.md` (undersides move, known limits), `docs/systems/planes-and-hangar.md` (Rares on both
  faces), `docs/workshop/tools.md` (`under` part), `state/STATE.md` (skins line). Checker: docs OK.
- Memory updated: studio-not-drawing (check the front window and idle time before and during a frame-rate run).

## POINTERS
- Code: `src/client/PlaneLooks.luau` (`WORDS`, `place`, `layersOn`), `src/shared/SkinMotion.luau` (`decal`),
  `tools/looks_check/server_plan.lua` (`under`), `tools/looks_check/client_sampler.lua` (twins counted and tracked).
- Pictures: `.planning/skins/undersides/needle-before-after.jpg`, `help-line-before-after.jpg`,
  `graffiti-four-builds.jpg`.
