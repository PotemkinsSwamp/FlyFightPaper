# HANDOFF — 2026-12-29 — The frozen desk screen is found and fixed; FFP Test needs a publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, state, docs/workshop
**Time:** 2026-12-29 21:04 -05:00

★ START HERE: get version 254 of FFP Test published (Alan presses it, or his go), then he flies as "Brand-new player (test)" on his phone. Done = no banner stays on the plane, the aiming marks show, the guns shoot by themselves and a full push turns at full speed.

> Read on demand: CLAUDE.md, this file, then the [checkpoint before it](handoff-2026-12-29-2053-beta-lane-solid-hangars-and-the-slow-stick.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD `5356db743` plus this record (main), pushed. Tests: 1,273 passed, 1 known failure (Shapecast in the hidden version).
- FFP Test: 253 published, 254 saved with the fix. Public game: 2516, never had the fault. `python tools/place_versions.py 134748327517583`.
- Cost: no helper agents.

## NEXT ACTION + PLAN
1. As above. Then takeoff, landing and a wall hit at the solid hangars, the rest of his phone list, step 5 of [the plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), then the public publishes about a day apart.
- HOLDS: his go for each publish (naming the game), a Play while he is at the PC, uploads, spending, page changes.

## DECISIONS & WHY
- Cause: `tidy` (new, 74a393738) and `putAway` in HangarWalls both used `room.away`; with under 3 finished matches the second crashed ten times a second, inside the loop that also hides the desk and draws the flight display. `tidy` now has `room.later`; DeskHangar guards the furniture call.
- That the slow stick and the missing shots came from the same freeze fits (the desk's whole-screen button takes the thumb first) but is not proven until he flies it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; checkpoints then keep working.

## CARRY NOTES / GOTCHAS
- The hidden PC version has no hangar furniture: HangarWalls never runs there (docs/workshop/lessons.md).
- The stick readout (Dev > Match) stays until he confirms, then it can go.

## WHAT SHIPPED / OTHER QUEUED
- `5ec46ba83` solid hangars, readout · `43b063de` checkpoint · `5356db743` the fix.

## KNOWLEDGE UPDATED
- STATE.md, docs/workshop/lessons.md. Checker OK.

## POINTERS
- src/client/HangarWalls.luau (tidy, putAway), DeskHangar.luau (self.update), FlightHUD.luau (the ten-a-second loop).
