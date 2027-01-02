# HANDOFF — 2027-01-02 — The day's modes are rebuilt after Alan's playtest; the blimp is next

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,tests,docs
**Time:** 2027-01-02 01:40 -05:00

★ START HERE: make the blimp fight back, be fought by the bots, show its damage and run smoothly ([his notes](../../docs/playtests/2027-01-02-alans-blimp.md)); done when bots bring it down in the hidden PC copy in about 4 to 5 minutes, it hits planes, parts come off only when shot, and the frame time near it is measured. Then sync to Studio (only in Edit) and his look.

> Read on demand: CLAUDE.md, this, [the modes' page](../../docs/systems/day-modes.md), [his mode notes](../../docs/playtests/2027-01-01-alans-game-modes.md).

## STATE
- HEAD: the commit of this file, on main, pushed. FFP Test Studio window holds 083ed471d (vote, Dev buttons), not tonight's mode work. FFP Test online: 389. Public game 2520, untouched.
- Tests: 1,467 pass, 1 fails (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. The blimp. 2. The paid pick opens all six modes. 3. The forts and marks he has seen ("the other things were fine"): forts from plain parts, marks need an upload go. 4. Sync, his look, save and publish to FFP Test on his go; duels and Paper Grab there by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- Ink Spill pays half a point as Paper: its points doubled so that surviving wins, the pay should not.
- Last Plane ends at a fan, so whoever is left has lift. Its dark is rings of flat pieces: easy to see through from outside, nearly black from inside.
- The glass box's floating: the hips' height is no longer measured off the feet. Read from the code, not seen working (the hidden copy has no characters).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: bots-see-what-a-player-sees, plan-before-building-features, no-quality-cuts-for-fps.

## CARRY NOTES / GOTCHAS
- To ask him, with a recommendation each: clean planes in Ink Spill (inked ones only ram, a little faster); the golden ram's help; pick-ups in Last Plane; a name for Homework; the winners' place; the eraser's corners (built) or another of the three.
- The hidden copy draws the top notes off the picture; read them from `DayNote` instead.
- Everything else carried: the handoff before.

## WHAT SHIPPED / OTHER QUEUED
- 083ed471d the vote and the Dev buttons; 9d2fc1227 the modes; this commit: blimp notes.

## KNOWLEDGE UPDATED
- day-modes page, both playtest pages, the plan. Checker OK.

## POINTERS
- `src/shared/BlimpRules.luau`, `BlimpBody.luau`, `src/server/BlimpFlight.luau`, `src/client/BlimpWorld.luau`.
