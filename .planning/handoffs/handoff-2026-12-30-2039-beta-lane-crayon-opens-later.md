# HANDOFF — 2026-12-30 — The Crayon opens later; FFP Test 300 holds Alan's phone notes, the levels wait for the next publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=config, src/server, tests/unit, docs
**Time:** 2026-12-30 20:39 -05:00

★ START HERE: Alan looks at FFP Test 300 on his phone; fix what he finds. Then save and publish FFP Test with the new levels on his go; done when it shows a newer version than 300.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [the checkpoint before](handoff-2026-12-30-2035-beta-lane-phone-notes-built.md).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: 1,278 pass, 2 fail (`Shapecast`, known; the film-bot test, flaky). `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 300 (Alan published it himself, 20:32): all seven phone notes, not the levels. The Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has the levels, in Edit, unmuted, not saved. Public game = 2516.
- Cost: no agents, one muted Play.

## NEXT ACTION + PLAN
1. His phone look at 300. 2. Save + publish FFP Test (his go). 3. The public game (his go; its place needs the 16 hangars switched to solid).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- [The Crayon and the Bomber at 18, the Paperclip at 11; XP untouched](../../docs/decisions/2026-12-30-the-crayon-opens-later.md).
- The Paperclip has eight "skip" products; levels 1 and 2 are sold the eighth at the price shown, so no new Robux product was needed.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; never commit other sessions' edits (named in the checkpoint before).

## CARRY NOTES / GOTCHAS
- The Marksman (level 5) still carries two Paperclips: told to Alan, his call.

## WHAT SHIPPED / OTHER QUEUED
- 680a76c6c the seven phone notes; this commit the levels.

## KNOWLEDGE UPDATED
- One new decision, the unlock ladder, the playtest note, STATE. `check_docs.py` OK.

## POINTERS
- `config/catalog.json` (`min_level`), `src/server/CommerceService.luau` (`prompt`).
