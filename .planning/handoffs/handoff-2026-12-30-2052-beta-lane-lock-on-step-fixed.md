# HANDOFF — 2026-12-30 — The Crash Course's lock-on step can't be skipped with pellets any more; waits for a save and publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests/unit, docs
**Time:** 2026-12-30 20:52 -05:00

★ START HERE: save and publish FFP Test on Alan's go (new unlock levels + the lock-on step); done when it shows a newer version than 300 and Alan has flown the course there.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [the checkpoint before](handoff-2026-12-30-2035-beta-lane-phone-notes-built.md).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: only the known `Shapecast` and the flaky film-bot test fail. `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 300 (without the levels and this fix). Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has both, in Edit, unmuted, NOT saved. Public game = 2516.
- Cost: no agents, two muted Plays.

## NEXT ACTION + PLAN
1. Save + publish FFP Test (his go). 2. His look. 3. The public game (his go; its place needs the 16 hangars switched to solid).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- Pellets still hit and tear the runaway plane (down to 1 health) instead of doing nothing: hits that do nothing look broken.
- In the Crash Course an eraser never leaves without a lock (`p.crash` in `CombatService:fire`); everywhere else a click still sends it straight.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; never commit other sessions' edits.

## CARRY NOTES / GOTCHAS
- `LockProgress` fills by aiming alone; a real shot is the client's `EraserAwayAt`.
- Open question to Alan: the Marksman (level 5) carries two Paperclips; keep it? Not seen on a phone: the new words of the lock-on step.

## WHAT SHIPPED / OTHER QUEUED
- This commit. Before it: 81f19de20 (levels), 680a76c6c (phone notes).

## KNOWLEDGE UPDATED
- tutorial page, playtest note, STATE. `check_docs.py` OK.

## POINTERS
- `src/client/CrashCourse.luau` (`eraser`), `src/server/CombatService.luau` (`fire`, `hit`), `tests/unit/CombatRules.spec.luau`.
