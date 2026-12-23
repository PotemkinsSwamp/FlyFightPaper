# HANDOFF: 2026-12-23: the public game is live as version 2441; presets pop-up, painted presets and the menu rule built; the hangar's shop bag is next

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs,tests
**Time:** 2026-12-23 09:20 -05:00

★ START HERE: finish H, the last of the four Alan picked ("I want you to do A, B, G, and I think you can do H without me"): a Shop thing in the hangar that can be pressed, real 3D parts, a brown paper shopping bag with "Shop" on it on the floor between the clipboard and the mechanic (`HangarWalls.luau`). Done = seen from the desk at PC and phone shape, a tap opens the shop and Back returns to the desk, tests pass, in both Studio windows, committed.

> Read on demand: AGENTS.md; [the open list](../../docs/plan/BETA-ROADMAP.md#the-open-list-least-effort-first-agreed-2026-12-23); [the hits plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md).

## STATE
- main, on GitHub: `c13d398a4` and the commit of this file. Tests: 1,200 passed, 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2441 (Alan, 08:39), everything up to `d99f69f7f`. FFP Test 79 is the same. Not published anywhere: A, B, G and the escape menu's Shop. They are in FFP Test's Studio window; First Fold's window does not have them yet.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- H's bag, then push all of it to First Fold's window (new module there: `TryPlanes`), compare both windows with the files, and tell Alan what to publish and try.
- Then what he picks: hit sounds and tearing (his ear, uploads), Stubby Crayon bots, the one-tap question, more frames on weak devices.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- The pop-up holds the desk while it is up (20 s at most), through the fold cam's own "foldHold": 3 seconds is too short to read three cards.
- It and the mechanic's call share one tick (`tipMechanic`), so a player gets one or the other.
- A preset's paint is not owned and not saved (`LooksRules.flown`).
- Quitting Roblox still forfeits the finish bonus, from the menu too; only the menu trip is forgiven.
- The escape menu: Settings and Feedback share a row so Shop has one of its own.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories hangar-things-are-real-parts, doors-to-waiting-things-show-and-move, commit-by-exact-path, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- The hidden PC version needs today's scripts with an older Settings page and without LightMode's start (its own pack rules are behind): `$TEMP/rehearse.sh NAME` makes that copy. It has no hangar furniture: check the bag in Studio.
- None of A, B, G, H has been played on Roblox or a real phone.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- `2678d9f89` presets pop-up and painted presets, `c13d398a4` the menu is not leaving, and Shop on the escape menu.

## KNOWLEDGE UPDATED
- tutorial.md, planes-and-hangar.md, modes-and-scoring.md, economy-and-shop.md, menus-and-hud.md, the hits plan, the roadmap. Checker: OK.

## POINTERS
- src/client/TryPlanes.luau, QuickLaunch.luau; src/server/MatchService.luau `_depart`; src/client/PauseScreen.luau; src/client/HangarWalls.luau `build`.
