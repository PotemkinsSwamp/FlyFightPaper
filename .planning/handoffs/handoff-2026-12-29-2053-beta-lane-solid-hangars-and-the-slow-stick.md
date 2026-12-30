# HANDOFF — 2026-12-29 — Hangars are solid; the slow phone stick is not explained yet

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, assets/rug, state
**Time:** 2026-12-29 20:53 -05:00

★ START HERE: find why Alan's phone stick only turned slowly on FFP Test 251. He flies the next FFP Test version with Dev > Match > "Stick: show the numbers" and sends a screenshot of a full push. Done = the cause is named from those numbers, fixed, and he says a full push turns at full speed.

> Read on demand: CLAUDE.md, this file, then [the plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md). The session itself goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `5ec46ba83` plus this record (main), pushed. Confirm: `git status -sb`.
- Tests: 1,273 passed, 1 known failure (Shapecast in the hidden version); one other failed once and passed on the re-run. `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: live 251; saved 253 (solid hangars, stick readout), not published. Public game: 2516, untouched. `python tools/place_versions.py`.
- Cost since the last checkpoint: no helper agents; one main session.

## NEXT ACTION + PLAN
1. Reading the numbers: "finger moved" under about 50 points = the thumb never reached the edge; stick 100% but aim about 20 to 45 a second with "enemy mark: yes" = the aim help holds a plane; aim about 110 but plane slow = the plane's own turn.
2. Then the rest of his phone list for 251, step 5 of the plan (pictures and a proposal first), then the public publishes, about a day apart.
- HOLDS: his go for each publish (naming the game), a Play while he is at the PC, uploads, spending, page changes. No public publish of the first-match work before the stick is explained.

## DECISIONS & WHY
- Hangars solid (Alan, 2026-12-29): the game lands the plane itself, so new players can't crash into their own. The camera ignores walls until the plane flies: the back wall is nearer than the camera.
- The stick was not "fixed" on a guess: in the hidden version a full push turns about 110 degrees a second, a third of a push about 38, and the steering code is the same as the public game's.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: checkpoints then keep working, no quality cuts for FPS, play runs and publishes by his word.

## CARRY NOTES / GOTCHAS
- His match on 251 fired no shot in 46 seconds, though phones shoot by themselves when shots land. With no enemy near, that may simply be true; not proof of a fault.
- The public game's place still has see-through hangars: at its next publish switch the 16 `desk-hangar` parts there too (exact shape, CanCollide, CanQuery).
- Solid hangars are not flown yet: takeoff, landing, fold cam and the kid's throw at a desk.

## WHAT SHIPPED / OTHER QUEUED
- `74a393738` steps 3 and 4 · `8ff46d6ad` checkpoint · `93d59f6d1` FFP Test 251 noted · `5ec46ba83` solid hangars and the stick readout.
- Queued: new Home tile set (his yes), page video verdict, first creator preview, plane-part items off sale, STATE.md cut to 60 lines.

## KNOWLEDGE UPDATED
- docs/systems/damage-and-deaths.md (hangars solid), STATE.md. Checker OK.

## POINTERS
- src/client/TouchControls.luau, FlightController.luau (stick), src/shared/AimHelp.luau (hold), src/client/DevTools.luau (readout), assets/rug/toy-placements.json.
