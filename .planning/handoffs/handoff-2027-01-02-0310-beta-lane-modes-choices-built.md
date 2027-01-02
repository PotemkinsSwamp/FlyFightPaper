# HANDOFF — 2027-01-02 — Alan's five choices on the modes are built; two scenes in words, one card upload and FFP Test are next

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,tests,docs
**Time:** 2027-01-02 03:10 -05:00

★ START HERE: send Alan two scenes in numbered beats for his yes, the blimp's win and the winners' circle on the bell tower, then build them; done when he has said yes and both play. Ask in the same go for the upload of the Homework Turn-In card and for saving and publishing to FFP Test.

> Read on demand: CLAUDE.md, this, [his choices](../../docs/decisions/2027-01-02-the-modes-after-the-playtest.md), [the modes' page](../../docs/systems/day-modes.md).

## STATE
- HEAD: the commit of this file, on main, pushed. FFP Test Studio window: all code synced, place not saved (BlimpParts changed in it, see the handoff before). FFP Test online: 389. Public game 2520, untouched.
- Tests: known failures only (Shapecast; the film-bot test by chance). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents; one Codex picture (55k tokens).

## NEXT ACTION + PLAN
1. The two scenes in words. 2. The gold boost's model: concept picture, his yes, Blender, upload on his go. 3. The card: `.planning/modes-fix/card/cards-2.png` in place of 130756549789080 (`UIAssets.day`, cardHomework and cardGold, same places). 4. FFP Test on his go; duels and Paper Grab there by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- One popper, not two: the slim body's second mount is light, so one fits every body.
- The golden ram's booster became the fire button's dash; `BoostMax` is 0 on it, so no gauge shows.
- The blimp's win still pays by damage done; Alan has not said otherwise (ask with the scene).
- The card: only the name plate is new, laid over the old picture, because he said "match the one before, and just change the name".

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: idea-in-words-before-concepts, match-the-approved-concept, prove-with-the-real-thing.

## CARRY NOTES / GOTCHAS
- Codex with `--sandbox` cannot write or run anything on this PC; leave the flag out. Its picture is then still in `~/.codex/generated_images`.
- The hidden PC copy has no Guide pictures, so the heart over a plaster is empty there (it is switched on and placed).
- Not heard: the blimp's new gun sounds. Not proven: lag near the blimp in a real Play.
- `Day:open` now skips places walled in on four sides (Paper Grab's balls and the plasters could hang inside a hollow building).
- Everything else carried: [the handoff before](handoff-2027-01-02-0215-beta-lane-blimp-fights-back.md).

## WHAT SHIPPED / OTHER QUEUED
- 63aa03cc1 the blimp; this commit: poppers, gold boost, closed desks and plasters, the blimp can win, its sounds, the forts, the new name.

## KNOWLEDGE UPDATED
- day-modes page, both playtest tables, the decision note, names on the plan pages. Checker OK.

## POINTERS
- `src/client/HomeworkFort.luau`, `src/shared/LastPlaneRules.luau`, `src/server/DayModes.luau`, `src/server/FlightService.luau` (dash, patch).
