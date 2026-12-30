# HANDOFF — 2026-12-30 — All the fixes are built; FFP Test waits for Alan's go

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, src/shared, config, docs
**Time:** 2026-12-30 18:52 -05:00

★ START HERE: with Alan's go, save FFP Test and publish it (never the public game with it), then he checks on his phone. Done = the new FFP Test version is up and he has played it.

> Read on demand: CLAUDE.md, this file. The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `a22204914` on main, pushed. Tests: 1,278 passed, 1 failed (Shapecast in the test program, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 265 saved. All code changed today (56 files) was pushed again to the open Studio window and matches the repo; **not saved**. `DevMute` is cleared, Studio is in Edit. Public game: 2516, untouched.
- Cost: no helpers.

## NEXT ACTION + PLAN
1. His go: save and publish FFP Test. 2. His phone check. 3. The public game, his go; its place also needs the 16 hangars switched to solid. 4. The 0.5 update from Monday, January 4 (other sessions' pages).
- HOLDS, his go each: saves, publishing (say which game), a Play while he is at the PC (checking my own change is allowed, muted), uploads, page or account changes, spending, bot matches, numbers beyond the decision pages.

## DECISIONS & WHY (this session)
- The slow heal ([page](../../docs/decisions/2026-12-29-health-comes-back-slowly.md)): the lost part comes off at the hit that ends a heal, never from health the plane has; a wet plane doesn't heal (my choice); holes in the paper count against the full plane.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- Not tried: two real people in one beginner room; the heal on a phone; whether fights feel right with it. After a publish look at `wallAt` and `healed` in the match records, crashes a minute (0.58 before) and how many chased planes get away.
- Still open from before: the frame when the small map goes up beside a match, Shard Dust's trail, Dragon trail's 3 ms, winners' scene fades, `STATE.md` too long, his word on the far kids' picture.

## WHAT SHIPPED / OTHER QUEUED
- `a22204914` health comes back in the air, the desk makes whole · this record's commit.
- Queued: his phone checks of 257, step 5 of the [after-the-first-match plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- Desks and service, vision (wear line), the heal's decision page, decisions list, roadmap row 44, STATE. Checker OK.

## POINTERS
- `src/server/FlightService.luau` (`airHeal`, `damage`), `src/shared/ServiceRules.luau`, `config/gameplay.json` (`air_heal`).
