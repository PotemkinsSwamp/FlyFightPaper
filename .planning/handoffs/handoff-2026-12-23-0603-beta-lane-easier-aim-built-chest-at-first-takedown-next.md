# HANDOFF: 2026-12-23: builds 1 to 3 of 6 are built and tested; the chest at the first takedown is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs
**Time:** 2026-12-23 06:03 -05:00

★ START HERE: keep going through the six agreed builds; build 4 (welcome chest at the first takedown, [plan](../../docs/plan/BEGINNER-WINS-PLAN.md), "A first reward that comes sooner") is next. Done = played at phone and PC size, tests pass, code in the FFP Test window. A checkpoint, not a stop: Alan asked for one after every build and every ~400k tokens, and overrules the 40% reminder.

> Read on demand: AGENTS.md, then this; [build 1's checkpoint](handoff-2026-12-23-0534-beta-lane-first-minute-built-quick-launch-next.md) for its choices to tell Alan.

## STATE
- main, on GitHub: build 1 `7704a5012`, build 2 `125cd497f`, build 3 in the commit before this file's. Tests: 1,184 passed, 1 known failure (Shapecast): `rm -f D:/FlyFightSteam/build/tests.log; FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- FFP Test's Studio window (id 209a9a18-9218-4ce3-b29c-19131c57ec36) holds all three, in Edit, not published. First Fold's window has none. Live is 2433.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- 4 the chest (opened the next time they are down, before Launch: it shares that moment with the quick-launch buttons), 5 planes that right themselves, 6 preset guns and how-to-fly lines. Then tell Alan what to publish and try; copy everything to First Fold's window too.
- Alan's go: publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- PC help eases to nothing by 50 takedowns (the plan says "down to today's", and a PC has none today). Tell Alan.
- The hook is on for everybody on a phone, and the marked plane goes by the plane or its ring, whichever is nearer. Alan will feel both even with many takedowns.
- A new player's guide only stops for a firm push (0.6 of the stick): at 0.15 a shaky thumb did worse than a still one.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, wins-must-feel-earned, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- Not checked: a real phone, and a real hand on a mouse (Studio can't fake a locked mouse; the stick stood in for it).
- Alan tries it with Dev > "Beginner bots" (0, 5, then 15 takedowns: full help at all three) or `EasyAim` on the player.
- Tools run in their own copy of the scripts: `require` in Studio's command line does not see the running game's state. Use attributes and what is on screen.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- Build 3's commit ("Easier aim for new players..."). Queued: the presets pop-up and the presets' paint (roadmap 36a).

## KNOWLEDGE UPDATED
- docs/systems/menus-and-hud.md, the aim plan (with the Studio numbers), three decisions, the roadmap, STATE.md. Checker: OK.

## POINTERS
- src/shared/AimHelp.luau (`easy`, `eased`, `mouse`, `guide`, `pick`), src/client/FlightController.luau, config/gameplay.json `easy_*`, `mouse_guide_*`.
