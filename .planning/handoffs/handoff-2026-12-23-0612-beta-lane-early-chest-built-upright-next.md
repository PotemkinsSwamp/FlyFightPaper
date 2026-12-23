# HANDOFF: 2026-12-23: builds 1 to 4 of 6 are built and tested; planes that right themselves are next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,docs
**Time:** 2026-12-23 06:12 -05:00

★ START HERE: keep going through the six agreed builds; build 5 (planes that right themselves, [plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md) section 2) is next. Done = played at phone and PC size, tests pass, code in the FFP Test window. A checkpoint, not a stop: Alan asked for one after every build and every ~400k tokens, and overrules the 40% reminder.

> Read on demand: AGENTS.md, then this; [build 1's checkpoint](handoff-2026-12-23-0534-beta-lane-first-minute-built-quick-launch-next.md) for its choices to tell Alan.

## STATE
- main, on GitHub: builds 1 to 3 `7704a5012`, `125cd497f`, `987309779`; build 4 in the commit before this file's. The first four are the ones to publish if time runs out. Tests: 1,184 passed, 1 known failure (Shapecast): `rm -f D:/FlyFightSteam/build/tests.log; FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- FFP Test's Studio window (id 209a9a18-9218-4ce3-b29c-19131c57ec36) holds all four, in Edit, not published. First Fold's window has none. Live is 2433.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- 5 planes that right themselves, 6 preset guns and how-to-fly lines. Then tell Alan what to publish and try; copy everything to First Fold's window too.
- Alan's go: publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- The chest comes over the desk, in the Launch button's place, so the player sees their own plane take the skin.
- In a first match Wear asks nothing: "on which loadout?" means nothing to somebody one minute in. Also skipped for anybody with one loadout.
- The dashboard's step 8 ("Opened the welcome chest") now counts in the first match too, or it would have read zero.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, wins-must-feel-earned, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- Studio's pretend save owns every skin, so its chest says "Duplicate"; a real new player gets a new skin. Not seen with a real new account.
- If the match ends while the chest is up, "What next?" waits for it; not tried.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- Build 4's commit ("The welcome chest comes at the first takedown..."). Queued: the presets pop-up and the presets' paint (roadmap 36a).

## KNOWLEDGE UPDATED
- docs/systems tutorial.md and economy-and-shop.md, the beginner plan, the roadmap, the first-60-seconds decision, STATE.md. Checker: OK.

## POINTERS
- src/client/MenuController.luau (`Menu.welcome`, `Quick.instead`), src/client/WearPicker.luau, src/server/RoundRuntime.luau `combatDeath`.
