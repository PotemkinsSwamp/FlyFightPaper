# HANDOFF — 2026-12-30 — The day's work was bug-checked and mended; FFP Test waits for Alan's go

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, src/shared, docs
**Time:** 2026-12-30 19:34 -05:00

★ START HERE: with Alan's go, save FFP Test and publish it (never the public game with it), then he checks on his phone. Done = the new FFP Test version is up and he has played it.

> Read on demand: CLAUDE.md, this file. The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `c2670ce44` on main, pushed. Tests: 1,278 passed, 1 failed (Shapecast in the test program, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 265 saved. Today's code is in the open Studio window, **not saved**. `DevMute` cleared, Studio in Edit. Public game: 2516, untouched.
- Cost: two reviewer agents (their tokens were not noted before the session was compacted), about 7 muted test Plays.

## NEXT ACTION + PLAN
1. His go: save and publish FFP Test. 2. His phone check. 3. The public game, his go; its place also needs the 16 hangars switched to solid. 4. The 0.5 update (other sessions' pages).
- HOLDS, his go each: saves, publishing (say which game), a Play while he is at the PC (checking my own change is allowed, muted), uploads, page or account changes, spending, bot matches, numbers beyond the decision pages.
- Stop rule: no more review rounds of this work before the phone check, unless something new breaks.

## DECISIONS & WHY (this session)
- The course's chest goes by "was in the hangar part", not by 15 seconds: a fast skipper got a celebration and no chest.
- `OriginalHealth` = the whole plane, `MaxHealth` = what the air still gives back. Anything asking "is it whole" reads the first.
- Alan on the day's work: "Did you thoroughly test them? … you didn't even notice the floor until I said something."

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- One frame of 1.2 s after the first match of one Play, not explained, not seen again in five match ends. If a phone shows it, look at what happens as the winners' scene ends.
- Not tried: two real people in one beginner room; any of it on a real phone; whether fights feel right with the heal. After a publish: `wallAt`, `healed`, crashes a minute (0.58 before), frame times on slow phones against 24.9 ms.
- Still open: Shard Dust's trail not re-measured, Dragon trail's 3 ms, winners' scene fades, `STATE.md` too long, his word on `.planning/kids-low-mode.jpg`.

## WHAT SHIPPED / OTHER QUEUED
- `c2670ce44` the bug check's fixes · this record's commit.
- Queued: his phone checks of 257, step 5 of the [after-the-first-match plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- [Playtest of the course](../../docs/playtests/2026-12-30-the-crash-course-in-fan-circle.md) (the bug check), lessons ("Copies and claims"). Checker OK.

## POINTERS
- `src/server/RoundRuntime.luau` (`course`, `lessonDone`), `src/server/SmallTown.luau`, `src/shared/AirRoutes.luau`.
