# HANDOFF: 2026-12-23: builds 1 to 5 of 6 are built and tested; the preset guns are next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/shared,config,docs
**Time:** 2026-12-23 06:19 -05:00

★ START HERE: build 6 (new preset guns and how-to-fly lines, [plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md) section 3, "Stronger presets") is the last. Done = played at phone and PC size, tests pass, code in the FFP Test window. A checkpoint, not a stop: Alan asked for one after every build and every ~400k tokens, and overrules the 40% reminder.

> Read on demand: AGENTS.md, then this; [build 1's checkpoint](handoff-2026-12-23-0534-beta-lane-first-minute-built-quick-launch-next.md) for its choices to tell Alan.

## STATE
- main, on GitHub: builds 1 to 4 `7704a5012`, `125cd497f`, `987309779`, `6c0e408e7`; build 5 in the commit before this file's. The first four are the ones to publish if time runs out. Tests: 1,186 passed, 1 known failure (Shapecast): `rm -f D:/FlyFightSteam/build/tests.log; FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- FFP Test's Studio window (id 209a9a18-9218-4ce3-b29c-19131c57ec36) holds all five, in Edit, not published. First Fold's window has none. Live is 2433.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- 6 preset guns and how-to-fly lines. Then tell Alan what to publish and try; copy everything to First Fold's window too.
- Alan's go: publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- A loop is told from flying upside down by the nose's own pull: it must have begun right side up and go on (pauses under half a second forgiven), 3.5 s at most.
- The switch is on Settings > Screen: the phone's Controls page is full. The saved setting is `stayUpright`, missing = on.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, wins-must-feel-earned, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- Studio's pretend save owns every skin, so its chest says "Duplicate"; a real new player gets a new skin. Not seen with a real new account.
- The feel (half a second, how fast it rolls) is Alan's to set in FFP Test: `flight.upright_after_s`, `upright_roll_per_s`.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- Build 5's commit ("A plane left upside down..."). Queued: the presets pop-up and the presets' paint (roadmap 36a).

## KNOWLEDGE UPDATED
- docs/systems/flight.md and menus-and-hud.md, the hits plan, the roadmap, STATE.md. Checker: OK.

## POINTERS
- src/shared/FlightRules.luau `upright`, src/client/FlightController.luau, tests/unit/FlightRules.spec.luau.
