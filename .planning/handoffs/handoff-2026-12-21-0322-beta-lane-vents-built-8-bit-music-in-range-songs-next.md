# HANDOFF — 2026-12-21 — Beta lane checkpoint: vent targets and fan Lift built, the game's music is 8-bit; the Hangar Range's songs and a publish wait on Alan

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/Audio.luau, src/client/WinnersSound.luau, src/shared/DuctRules.luau, src/server/FlightService.luau, config/gameplay.json
**Time:** 2026-12-21 03:22 -05:00

★ START HERE: **put in the Hangar Range songs Alan picks by number.** Done when his picks are `rangeList` in `Audio.luau`, the stand-ins he didn't pick are gone, and each has been heard to start in a muted Play (by its numbers). Then he publishes, then the old Mac's frame rates are compared.

> Checkpoint at 40% of the context; the same session carries on. Read on demand: AGENTS.md → this file → [his words, every pick and every id](../../docs/decisions/2026-12-21-targets-in-the-vents-fans-give-lift-and-new-music.md). Memories: audio-picks-links-and-studio, mute-studio-tests, alan-does-play-checks.

## STATE (verify before acting)
- HEAD = this checkpoint's commit on main (code: `1dffdcc8e`), pushed by the hook; the Steam lane commits here too and has four pages open unsaved to git (`lessons.md` among them: stage only your own lines). `git log --oneline -5`.
- Tests 1,104 passed, 0 failed (03:18, in Play). Re-run: Play, then on the Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` through `tools/studio_cli.py`.
- **Live: 2370.** Not live: crash words, ceiling strings (`c301264d7`, `2b365b181`) and everything below. `python tools/place_versions.py`.
- Studio: First Fold open in Edit, my test settings cleared, Rojo connected. `ThreeMaps-FlightTest` is Codex's.
- Cost since 02:30: no helpers, no Codex, about 50 minutes. Own context 40%.

## NEXT ACTION + PLAN
1. **Range songs:** eight sent (ids in the decision note); Whimsical Walk, 8 Bit Days (Instrumental), Fun and Games and High-Class Hip stand in. `gain` evens loudness.
2. **His ear in Studio:** music against the guns in a match; the winners' five ("End match: you win it" in the Dev menu).
3. **Publish** (his go): strings, crash words, vents, Lift, music together.
4. **Old Mac** after that: `python tools/read_matches.py`, pilot `3ede70ff`, matches on 2370 or newer. None yet; before: 53 to 58, slowest second 28 to 46.
- Later, not now: an achievement for all ten targets in one match.
- **Holds, his explicit go each:** uploads, publish, place saves by hand, account settings or page changes, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **Targets:** broccoli in room K, spider in room N, each beside a duct mouth, so only one way of flying in shows it. Both shot and paid 50 in Play; still ten.
- **Vent Lift 15 s a second**, the room fans' number, in all the moving air, whichever way you fly (`DuctRules.wind`'s second value).
- **No uploads:** he chose 8-bit songs already on Roblox. All APM; single artists' songs were left out (some copy famous games, one could be taken down).
- **"The hanger range" = the Hangar Range**, the lesson key `range`: only that place has the slow list. The Hangar screen keeps the menu music; told him.
- **Tutorials** carry on with the match list at the lessons' old quiet level (0.067), so the step chimes stand out (his rule of October).
- **Music 0.2 to 0.175:** the new songs measure about 1 dB louder. Escape the Donjon at 0.65, All Dropping 8 Bit Beats at 1.35, Final Boss at 1.4 for the same reason.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plain words, bad news first; commit by exact path and push each; mute Studio tests; say where a song or sound comes from when offering it.

## CARRY NOTES / GOTCHAS
- I can't hear: picks come from album, title and measured loudness, bass, speed. Say so with every list.
- A script that sets `Sound.TimePosition` in a test poisons every later song in that Play (lesson written).
- Asked twice, not answered: processor and graphics time in the match record. Only if the Mac still dips.
- STATE.md is far over its 60 lines; a rewrite is its own job. Older items: [the 02:16 checkpoint](handoff-2026-12-21-0216-beta-lane-frame-drops-and-mouse-fixed-publish-next.md).

## WHAT SHIPPED / OTHER QUEUED
- `cc39da13b` Two hidden targets in the vents, the vents' fans fill Lift
- `2167e54aa` The new music comes from songs already on Roblox: fourteen to listen to
- `304c56997` His eight picks play in menus and matches; Final Boss for the winners
- `2e26e884c` The winners' five songs; Escape the Donjon joins the match music
- `5474acbe9` The sound pages name the new songs
- `1dffdcc8e` Tutorials play the match music; the Hangar Range has its own list
- Queued: the plan above; the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- Decision note (targets, Lift, all music picks) and its index line; escapes, modes and scoring, town, sound and effects; the 2026-11-21 winners' note points on; lessons (finding and measuring songs silently, the test trap, the upload limit); STATE. Checker: OK.

## POINTERS
- Music: `src/client/Audio.luau` (`playlist`, `rangeList`, `nextTrack`), `src/client/WinnersSound.luau` (`TRACKS`). Vents: `src/shared/DuctRules.luau`; where the signs are: `.planning/vent-targets.jpg` (this PC only).
