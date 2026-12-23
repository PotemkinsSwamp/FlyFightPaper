# HANDOFF: 2026-12-23: the menu keeps your desk and streak, and the shop bag has its new look and place; Alan tries them and publishes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,config,docs,tests
**Time:** 2026-12-23 16:01 -05:00

★ START HERE: hear what Alan found when he tried the new hangar and the menu trip (and A, B, H), fix it, then he publishes First Fold (he presses it). Done = `python tools/place_versions.py 132768925825316` shows a save newer than 2441 and one live match record reads well.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [the decision](../../docs/decisions/2026-12-23-the-menu-keeps-your-desk-and-streak.md).

## STATE
- main, on GitHub: `dbe8499d1` and the commit of this file. Tests: 1,202 passed, 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2441, FFP Test 79; neither has any of this. Both Studio windows do: 262 code files compared, none different; no dev switches left on; both in Edit.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Alan tries: the bag's look, its show and its press; Menu > Go to menu, then Play (same hangar, same streak); the present and the toolbox in their new places.
- Then his pick from what is left: hit sounds and tearing (his ear, uploads), Stubby Crayon bots, the one-tap question, more frames on weak devices.
- Beside it: light mode (about 20 slow players, then `COIN` in `LightMode.luau` to false); the ad's count 2026-12-25; the first records on 2441.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: the menu keeps the streak and the desk; bag left, toolbox by the mechanic, present far right by the wall; the bag needs style and movement.
- Mine, for him to reverse: hit in the last 10 seconds away from the desk, a menu trip is that enemy's takedown (else the menu escapes every losing fight); one bot fewer flies while a desk is kept (12 desks, 12 pilots).
- The desk is kept with no plane in it: a parked plane loses its safety after a while and could be shot.
- The planes come from this week's deals because that is what the shop sells; a phone loads one, a PC three, light mode none.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories hangar-things-are-real-parts, doors-to-waiting-things-show-and-move, commit-by-exact-path, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- Rehearsed in the hidden PC version: same desk, 60 of 120 health and MOST WANTED kept across the trip. The hangar was seen in Studio's editor only: the bag's press, its show in a real Play and a phone are not proven.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `dbe8499d1` the menu trip and the hangar's new layout. Queued: the open list's rest (roadmap).

## KNOWLEDGE UPDATED
- modes-and-scoring, desks-and-service, roadmap, STATE, a new decision note. Checker OK.

## POINTERS
- `src/client/HangarWalls.luau` (`BAG`, `bag`, `dealPlane`, `showDeals`), `src/server/FlightService.luau` (`away`, `giveBack`), [picture](../shop-bag-hangar.jpg).
