# HANDOFF: 2026-12-23: phone aim approved with slow, hidden tuning; the server stall is gone; Alan picks what comes next from the backlog

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs,tools
**Time:** 2026-12-23 08:44 -05:00

★ START HERE: build what Alan picks from the backlog list put to him in chat (the open list on the roadmap, with the two he missed first: the presets pop-up, then the tearing and hit sounds). Done = each piece tested, in both Studio windows, and committed.

> Read on demand: AGENTS.md; [the open list](../../docs/plan/BETA-ROADMAP.md#the-open-list-least-effort-first-agreed-2026-12-23); [the hits plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md); [the aim decision](../../docs/decisions/2026-12-23-easier-aim-that-eases-off.md).

## STATE
- main, on GitHub: `d99f69f7f` and the commit of this file. Tests: 1,197 passed, 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: FFP Test 79 (has everything). The public game is still 2433. First Fold's Studio window holds the same code and the 203 saved hit shapes, in Edit, not published.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Wait for Alan's pick; he means to let it run by itself after that.
- His: publish First Fold (he can't work on 2026-12-24).
- Beside it: light mode (about 20 slow players on 2433, then `COIN` in `LightMode.luau` to false); the ad's count 2026-12-25; the first records of the public game after its publish (`steps`, `still`, `help`).
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- Aim help moves only between matches, at most 3 points of 100, never under 50%, from the player's own flying; the opponent's skill does not count (Alan: "contrived"). Kept in a MemoryStore map `AimSkill` for 45 days, because a server of the older version can't read a new field in the save.
- Everybody starts at 100%, so nobody feels a drop at the publish.
- A mouse's shots land from 3 degrees off at 500 studs up to 6 at 100 ("pretty good"); 7 felt magnetised in October.
- Hit shapes are saved in the place (`tools/hit_shapes.lua`): run it after adding a plane piece, weapon or shape skin.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, plan-before-building-features, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- The server stall at a match's start: 3.2 s before, 0.09 s in both records since (75 and 79). Two matches only.
- Alan's phone still gets gaps mid-match (up to 1.6 s) while the server runs whole: his connection, as far as the records show.
- Checkpoints: Alan wants one every 400,000 tokens and after each finished task, **and to be told in chat each time**.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- `c78602fd9` PC aim by distance, `cd7f35870` saved hit shapes, `885a04dd3` and `4c731f863` two earlier aim tunings (replaced), `d99f69f7f` the one that stays.

## KNOWLEDGE UPDATED
- menus-and-hud.md, damage-and-deaths.md, performance.md, the aim decision, the playtest note, the roadmap's open list. Checker: OK.

## POINTERS
- src/server/AimTuner.luau, config `combat.aim_tuning`; src/shared/AimHelp.luau `hold`, `eased`; src/server/HitShapes.luau.
