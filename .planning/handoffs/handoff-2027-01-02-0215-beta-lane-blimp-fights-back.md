# HANDOFF — 2027-01-02 — The blimp fights back and the bots fight it; Alan's look and his choices on the modes are next

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,tests,docs,assets/models/day-modes
**Time:** 2027-01-02 02:15 -05:00

★ START HERE: get Alan's look at the blimp and the rebuilt modes in Studio (all synced, place not saved), and his answers to the choices below; done when he has played them and said go or what is wrong. Then save and publish to FFP Test on his go.

> Read on demand: CLAUDE.md, this, [his blimp notes](../../docs/playtests/2027-01-02-alans-blimp.md), [his mode notes](../../docs/playtests/2027-01-01-alans-game-modes.md), [the modes' page](../../docs/systems/day-modes.md).

## STATE
- HEAD: the commit of this file, on main, pushed. FFP Test Studio window: all code synced; BlimpParts in the open place changed (both sides drawn, plates' own shape), not saved. FFP Test online: 389. Public game 2520, untouched.
- Tests: known failures only (Shapecast; the film-bot test by chance). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. His look. 2. Measure the frame time near the blimp in a real Play (only with his OK or when he is away). 3. The Homework fort from plain parts after `.planning/modes-fix/fort/fort.png`. 4. FFP Test on his go; duels and Paper Grab there by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- No phases by the clock: parts fall only by their own damage (his word). The clock keeps one thing, the burst at 5:40, so that a weak room still sees the end.
- Everything on the blimp holds so many seconds of the whole room's damage; `SHARE` is measured with eleven bots, not with people.
- The Robux pick opens all six modes, their day come or not (his word).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: prove-with-the-real-thing, bots-are-the-balance-test, plan-before-building-features.

## CARRY NOTES / GOTCHAS
- The lag is not proven gone: the touch check is 0.17 -> 0.0003 ms a plane, measured in Studio's Edit, but no Play was run.
- The hidden PC copy draws stand-in shapes for the blimp; look at the real one in Edit (clone BlimpParts before the camera).
- To ask him, with a recommendation each: clean planes in Ink Spill (inked ones only ram, a little faster); the golden ram's help; pick-ups and repairs in Last Plane; a name for Homework; the winners' place; the eraser's corners (built) or another of the three.
- Not seen working: characters in the glass box, FREE HANGAR sign, the eraser's corners on screen, rings away in Homework.
- Everything else carried: [the handoff before](handoff-2027-01-02-0140-beta-lane-modes-rebuilt.md).

## WHAT SHIPPED / OTHER QUEUED
- 9d2fc1227 the modes; ef17e78ac notes and checkpoint; this commit: the blimp, the pick, smaller shot messages.

## KNOWLEDGE UPDATED
- day-modes page, blimp playtest page, the plan. Checker OK.

## POINTERS
- `src/shared/BlimpRules.luau`, `BlimpBody.luau`, `src/server/BlimpFlight.luau`, `src/client/BlimpWorld.luau`, `BlimpBar.luau`.
