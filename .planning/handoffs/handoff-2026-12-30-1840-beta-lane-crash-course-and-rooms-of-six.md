# HANDOFF — 2026-12-30 — The new Crash Course and beginner rooms of six are built; the slow heal is next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, src/shared, config, docs
**Time:** 2026-12-30 18:40 -05:00

★ START HERE: build the slow heal, the last of the fixes Alan wants today ("We're trying to get all the fixes done today"). The rule and the starting numbers are on [its page](../../docs/decisions/2026-12-29-health-comes-back-slowly.md). Done = tests for the numbers, and in Play a hit plane heals by itself, less each time, the bar shows the lost part, and the desk heals fully and starts it over.

> Read on demand: CLAUDE.md, this file. The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `29fdd0c59` on main, pushed. Whole test run before the last two commits: 1,277 passed, 1 failed (Shapecast, known). Matchmaking tests after: 35 of 35. `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 265 saved. Today's code is in the open Studio window, **not saved**. Public game: 2516, untouched.
- Studio is in Edit, no phone emulation. `DevMute` is still on in the workspace: clear it before any save.
- Cost: no helpers; the session is past 400,000 tokens once more.

## NEXT ACTION + PLAN
1. The slow heal. 2. Whole test run. 3. Clear `DevMute`, save FFP Test. 4. Ask Alan to let FFP Test be published for a phone check, then the public game.
- HOLDS, his go each: publishing (say which game), a Play while he is at the PC (checking my own change is allowed, muted), uploads, page or account changes, spending, bot matches, numbers beyond the decision pages.

## DECISIONS & WHY (this session)
- The Crash Course is two halves ([page](../../docs/decisions/2026-12-30-the-crash-course-in-fan-circle.md)); my own small choices are listed there.
- Beginner rooms: own country first, then the fullest; a failed move opens an own room ([page](../../docs/decisions/2026-12-29-beginners-face-each-other.md)).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- **Alan found on my pictures what I missed:** a wall panel filled the small room. Compare every picture with the approved one, the whole of it.
- Two real people in one beginner room is untested; the first evening after a publish, read the match records.
- The frame when the small map goes up beside a match was 63 to 77 ms before its last piece was split; not measured since.
- Mouse tool on the phone emulator: add 47 to x, nothing to y, to a button's own middle.
- From the last checkpoint, still open: Shard Dust's trail, Dragon trail's 3 ms, winners' scene fades, `STATE.md` too long.

## WHAT SHIPPED / OTHER QUEUED
- `3ba9f6d50` the Crash Course · `e7bccdb57` the room put right, the distance tag off the bars · `29fdd0c59` rooms of six · this record's commit.
- Queued: his phone checks of 257, step 5 of the [after-the-first-match plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- Tutorial, small maps, three decision pages, a playtest, lessons (look at a place in the real Studio beside the approved picture), roadmap rows 15 and 43. Checker OK.

## POINTERS
- `src/client/CrashCourse.luau`, `src/client/CourseChest.luau`, `src/server/SmallTown.luau`, `src/server/MatchmakingAdapter.luau`.
