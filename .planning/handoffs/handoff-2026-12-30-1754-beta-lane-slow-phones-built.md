# HANDOFF — 2026-12-30 — Slow phones: all five steps built, the match-start freeze gone, nothing published

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, src/shared, docs/plan
**Time:** 2026-12-30 17:54 -05:00

★ START HERE: build the Crash Course in Fan Circle (the first of the three fixes left; Alan, 2026-12-30: "We're trying to get all the fixes done today"). Done = a new player goes through both laps on the small map in Play, lands, and walks straight into the beginner match, with no frame over about 35 ms when the map goes up.

> Read on demand: CLAUDE.md, this file, [the plan](../../docs/plan/SLOW-PHONES-PLAN.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `a6303852b` on main, pushed. Tests: 1,273 passed, 4 failed; the two trail tests were only impatient and pass now (30 of 30 in that file), the other two are known (Shapecast in the test program; film bots, now and then). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 265 saved. Today's code is in the open Studio window, **not saved**. The place still holds all four small maps. Public game: 2516, untouched.
- Studio (FFP Test window) is in Edit; `DevMute` and `DevSlow` are still on there: clear both before any save.
- Cost: no helpers; the session itself is past 400,000 tokens again.

## NEXT ACTION + PLAN
1. Crash Course in Fan Circle. 2. Beginner rooms of at most 6. 3. The slow heal ([page](../../docs/decisions/2026-12-29-health-comes-back-slowly.md)). Then ask Alan to publish FFP Test for a phone check, then the public game.
- HOLDS, his go each: publishing (say which game), a Play while he is at the PC (checking my own change is allowed, muted), uploads, page or account changes, spending, bot matches, numbers beyond the decision pages.

## DECISIONS & WHY (this session)
- The seated kids live in `workspace.DeskKids`, not in the room's model: every change inside that always-loaded model froze the server about 120 ms.
- Kids go plainer from 300 studs in low mode (Alan's yes to the idea; the picture was sent, his word on the look is open).
- No frame rate is promised: step 5's record from real phones after a publish is the proof.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- Small maps go in `workspace.SmallTowns`, never into the Arena; put them up over several frames.
- Shard Dust's trail not re-measured after its last change; the Dragon trail costs a steady 3 ms a frame on the PC.
- Normal mode's winners' scene still has many 30 to 39 ms frames in its fades.
- `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `f74830e10`, `1ebf10203` hidden town, winners' scene, script clock · `a6303852b` match start, trails, scripts, kids · this record's commit.
- Queued: his phone checks of 257, step 5 of the [after-the-first-match plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports, the duel glow.

## KNOWLEDGE UPDATED
- Slow phones plan, lessons (a freeze when something joins the room), weak-devices decision, planes-and-hangar, bots. Checker OK.

## POINTERS
- `src/server/AvatarService.luau`, `src/shared/Rooms.luau`, `src/client/Breathe.luau`, `src/client/LightMode.luau`.
