# HANDOFF: 2026-12-23: the four backlog pieces Alan picked (A, B, G, H) are built and in both Studio windows; he tries them and publishes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs,tests
**Time:** 2026-12-23 09:30 -05:00

★ START HERE: hear what Alan found when he tried A, B, G and H, fix it, then he publishes First Fold (he presses it). Done = `python tools/place_versions.py 132768925825316` shows a save newer than 2441 and one live match record reads well.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [the open list](../../docs/plan/BETA-ROADMAP.md#the-open-list-least-effort-first-agreed-2026-12-23).

## STATE
- main, on GitHub: `09708e520` and the commit of this file. Tests: 1,200 passed, 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2441, FFP Test 79; neither has A, B, G or H. Both Studio windows do: 262 code files compared, none different; 203 saved hit shapes; no dev switches left on. Both in Edit.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Alan tries: the shop bag and Back; Menu > Go to menu, then Play; Dev > Rewards > "Try a plane".
- Then his pick from what is left: hit sounds and tearing (his ear, uploads), Stubby Crayon bots, the one-tap question, more frames on weak devices.
- Beside it: light mode (about 20 slow players, then `COIN` in `LightMode.luau` to false); the ad's count 2026-12-25; the first records on 2441 (`steps`, `still`, `help`, server stall).
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- H's shop thing is a paper bag (the starter pack's look in the shop) of plain parts: no upload. It stands between the runway and the mechanic; nearer the wall it hid his sign and the clipboard's Lift row.
- The time capsule moved left of the plane: the bag hid its padlock on the right.
- The invisible launch area stops at the bag, or a wide plane's would fly the plane when the bag is pressed.
- Escape menu: Settings and Feedback share a row, so Shop has its own.
- The menu trip costs the streak only; quitting Roblox still forfeits the finish bonus.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories hangar-things-are-real-parts, click-check-like-a-player, commit-by-exact-path, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- **Not proven:** the bag's own press in Roblox (its door and Back were tested in the hidden PC version, which has no hangar furniture), and all four on a real phone.
- The hidden PC version reports a bigger screen than it draws (2177 wide for 1280), so things placed from the camera sit too far right there; not a game fault.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- `2678d9f89` A and B, `c13d398a4` G and the escape menu's Shop, `51011bfad` checkpoint, `09708e520` the bag and the counts.

## KNOWLEDGE UPDATED
- desks-and-service.md, economy-and-shop.md, modes-and-scoring.md, menus-and-hud.md, tutorial.md, planes-and-hangar.md, the roadmap, STATE.md. Checker: OK.

## POINTERS
- src/client/HangarWalls.luau `bag`, `BAG`; DeskHangar.luau `boxOf`, `BOX`; PauseScreen.luau; src/server/MatchService.luau `_depart`; picture .planning/shop-bag-hangar.jpg.
