# HANDOFF: 2026-12-23: builds 1 and 2 of 6 are built and tested; easier aim is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,config,docs
**Time:** 2026-12-23 05:46 -05:00

★ START HERE: keep going through the six agreed builds; build 3 (easier aim, [plan](../../docs/plan/EASY-AIM-PLAN.md)) is next. Done = played at phone and PC size, tests pass, code in the FFP Test window. A checkpoint, not a stop: Alan asked for one after every build and every ~400k tokens, and overrules the 40% reminder.

> Read on demand: AGENTS.md, then this; [the first-minute checkpoint](handoff-2026-12-23-0534-beta-lane-first-minute-built-quick-launch-next.md) for build 1's choices to tell Alan.

## STATE
- main, on GitHub: build 1 `7704a5012`, build 2 in the commit before this file's. Tests: 1,180 passed, 1 known failure (Shapecast): `rm -f D:/FlyFightSteam/build/tests.log; FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- FFP Test's Studio window (id 209a9a18-9218-4ce3-b29c-19131c57ec36) holds both, in Edit, not published. First Fold's window has neither. Live is 2433.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- 3 easier aim, 4 welcome chest at the first takedown (opened the next time they are down, before they launch: it now has to share that moment with Launch), 5 planes that right themselves, 6 preset guns and how-to-fly lines. Then tell Alan what to publish and try; copy everything to First Fold's window too.
- Alan's go: publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- Launch is yellow and Hangar blue, the main menu's own colours; green stays "buy".
- Bounty, Challenge and React moved out to both sides, and are hidden in a first match.
- Server: a quick launch builds the new plane already FLYING at the takeoff's end, so no screen ever sees it at the desk; the desk pad is left alone.
- The tip "You'll be back at your desk in a moment" is gone: the buttons say it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, wins-must-feel-earned, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- A new src file must first exist in Studio (an empty ModuleScript) before tools/studio_push.py can fill it.
- Root attribute `DevStick` = Vector2(0, 1) flies the plane into the ground in Studio (a crash on demand); RoundAction "devFoldMe" is a real fold.
- A crash soon after a hit counts as a fold: then the desk comes after 10 s, not 4.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- Build 2's commit ("A second after going down..."). Queued: the presets pop-up and the presets' paint (roadmap 36a).

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md (quick launch), the plan's and the roadmap's status, the decision, STATE.md. Checker: OK.

## POINTERS
- src/client/QuickLaunch.luau, src/client/FoldCam.luau, src/server/FlightService.luau `Service:again`.
