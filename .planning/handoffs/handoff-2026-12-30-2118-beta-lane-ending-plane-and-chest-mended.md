# HANDOFF — 2026-12-30 — FFP Test 303's course can't be finished by shooting; mended in the Studio, waits for a save and publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests/unit, docs
**Time:** 2026-12-30 21:18 -05:00

★ START HERE: save and publish FFP Test on Alan's go; done when it shows a newer version than 303 and Alan has shot down the plane at the course's end there.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [his notes and the causes](../../docs/playtests/2026-12-30-ffp-test-295-on-alans-phone.md).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: only the known `Shapecast` and the flaky film-bot test may fail. `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 303 (Alan published it, 20:52): levels and lock-on fix, with the unbeatable ending plane. Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has the mend, in Edit, unmuted, NOT saved. Public game = 2516, without any of this.
- Cost: no agents, three muted Plays.

## NEXT ACTION + PLAN
1. Save + publish FFP Test (his go). 2. His look. 3. The public game (his go; its place needs the 16 hangars switched to solid).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- The lock-on plane is marked when it is made (`eraserLast`), never told by its mode: modes are shared between steps.
- Chest after two finished matches, shop after three: agreed 2026-12-29, unchanged; only hidden whole now.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; never commit other sessions' edits.

## CARRY NOTES / GOTCHAS
- Studio shows the new-player hangar only with workspace `DevNewPlayer` = true before Play; clear it after.
- Asked of Alan: should a new player see chest and shop from the start instead? The Marksman (level 5) carries two Paperclips: keep?

## WHAT SHIPPED / OTHER QUEUED
- This commit. Before it: c439d14ac (lock-on), 81f19de20 (levels), 680a76c6c (phone notes).

## KNOWLEDGE UPDATED
- tutorial page, playtest note, two lessons, STATE. `check_docs.py` OK.

## POINTERS
- `src/server/CombatService.luau` (`hit`), `src/server/RoundRuntime.luau` (`lesson`), `src/server/BotService.luau` (`palFly`, `placePal`), `src/client/HangarWalls.luau` (`tidy`).
