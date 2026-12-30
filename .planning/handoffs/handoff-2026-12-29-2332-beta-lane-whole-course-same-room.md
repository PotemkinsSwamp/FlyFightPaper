# HANDOFF — 2026-12-29 — The first desk offers the whole Crash Course, in the same room, ending in the match with its chest

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, docs/decisions, state
**Time:** 2026-12-29 23:32 -05:00

★ START HERE: get FFP Test 258 published (Alan presses it, or his go), then he plays the first desk's pop-up on his phone as "Brand-new player (test)": Crash Course, all of it. Done = no loading screen on the way in or out, the eraser, hangar and Range parts come, and the chest comes at the desk of the match.

> Read on demand: CLAUDE.md, this file, then the [checkpoint before it](handoff-2026-12-29-2104-beta-lane-frozen-desk-found-and-fixed.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `0dc68e8fb` plus this record (main), pushed. Tests: 1,273 passed, 1 known failure (Shapecast in the hidden version); a film-bot test fails now and then. `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published (22:02), 258 saved with this. Public game: 2516, has none of it. `python tools/place_versions.py 134748327517583`.
- Hidden PC version stopped. No agents this stretch.

## NEXT ACTION + PLAN
- His phone check (above; also "Play now", then the offer after the first match). Then step 5 of the [plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md) (pictures of the first 60 s, a list, a proposal, his OK before cutting), then his go for the public game: steps 1+2 first, the rest about a day later.
- HOLDS, his go each: publishing (say which game), a Play while he is at the PC, uploads, page or account changes, spending, bot matches, new mechanics.

## DECISIONS & WHY (this session)
- [The first desk asks](../../docs/decisions/2026-12-29-the-first-desk-asks-lesson-or-play.md): the "quick lesson" is gone; he took it for a broken course. The whole course, its chest, no card at the end.
- A beginner alone in their room has the lesson there (`RoundRuntime:lessonRoom`). Two or more people, or a regular player: still a practice room.
- The aim help in the Range, no dimming, quiet pellets in the eraser step: see STATE.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- Everything told to the match engine uses `roundNow()`, never `os.clock()`: with `os.clock()` no hit counted after a lesson ("invalid_order"), caught in the test copy.
- When beginner rooms open to other beginners (row 15), fewer are alone and the move to a practice room comes back for them.
- During a real move the bar can still stand still in its last seconds: Roblox shows a frozen copy between two servers.
- Not checked on real Roblox: the lesson in the same room; somebody joining in the middle of it; the bar.
- The test copy has no Settings page: the course's last step needs `SettingsScreen.section` and `MenuController.away()` by hand there.
- `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `3d3e33023` no dimming, Range aim help · `c08973580` first-desk question, eraser fix · `9f9882009` pop-up · `0dc68e8fb` whole course, same room, moving bar.
- Queued: roadmap rows 15 and 43 (other beginners in the match), health that comes back (another session's rulings), the page video, creators' reports.

## KNOWLEDGE UPDATED
- Decision page and README, tutorial.md, STATE, roadmap row 43. Checker: OK.

## POINTERS
- `src/server/RoundRuntime.luau` (`lessonRoom`), `src/server/Matchmaking.luau` (`alone`), `src/client/Tutorial.luau` (`finish`), `src/client/MenuController.luau` (`onPrize`), `src/client/Loading.luau` (`moving`).
