# HANDOFF — 2026-12-31 — Duels: the first half works in FFP Test's Studio window (checkpoint; the session goes on)

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, src/shared, config, docs/systems
**Time:** 2026-12-31 00:12 -05:00

★ START HERE: build the 0.5 beta update (Alan, 2026-12-30: "we need to start working on the 0.5 beta update stuff"). Next: the way into a duel from the main menu, done when a person can press Duel, look for a player, get the three buttons after 35 s, play a bot, and two people in one server can find each other.

> Read on demand: AGENTS.md, [duels](../../docs/systems/duels.md), [the plan](../../docs/plan/REAL-OPPONENTS-PLAN.md), [the screens](../../docs/plan/BETA-05-SCREENS.md).

## STATE
- Public game live = 2520 since 2026-12-30 23:25 (Alan published). The first six matches on it are normal; nothing started on 2516 after 23:47. Alan told: the first creator can post.
- FFP Test live = 322. Its Studio window holds the duels, unpublished. Last commit before this one: 9c1a21237.
- Tests: full run 1274 passed, then the bot-view ones mended; only the two known failures stay (Shapecast in FlightService.spec, the film-bot one in BotView.spec). Re-run: `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Cost since the last checkpoint: no helper agents.

## NEXT ACTION + PLAN
1. Menu: Duel button (picture 01), choose, set up, looking, a bot that matches you, found (pictures 10 to 12, 16c). 2. Two real players and friends in the room. 3. Duel instead of Challenge in a match. 4. Two against two's own screens. 5. The bot's start from the last ten matches, its change of plane, the glow. 6. Paper Grab, the clothesline vote. Alan plays duels and Paper Grab by Wednesday January 6; 0.5 starts Thursday January 7.
- Holds: uploads, publishing (say which game), new Robux products, recording, gun or part numbers.

## DECISIONS & WHY
- Both down in the same step: nobody's point (mine; mention it to Alan).
- A small map gets a simple grid of points for the bots, no holes: enough by the measured match.
- Duel Paper goes through the pay a match uses, so a 2x pass doubles it. No XP in a duel yet.
- The rank bar of picture 15 is left out until the rank by skill exists.
- The goals board and the plane's clipboard stay in the hangar between rounds (the picture shows them empty).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: match-the-approved-concept, stand-in-pictures-need-upload, click-check-like-a-player, bots-see-what-a-player-sees.

## CARRY NOTES / GOTCHAS
- `devDuel` takes a table for tests: `{sides={{"bot"},{"bot"}},map="townSquare",levels={2,2}}`: bots alone. DevAimLead flies into walls in a small map (its loop is the classroom's).
- Pages that still call the public copy unpublished: STATE, studio-and-rojo, the pay-back decision, part upgrades plan, economy, roadmap.

## WHAT SHIPPED
- 9c1a21237 Duels, step 1; the commit of this file: the screens inside a duel.

## KNOWLEDGE UPDATED
- docs/systems/duels.md (new), docs/world/small-maps.md, docs/HOME.md. Checker: OK.

## POINTERS
- src/server/DuelService.luau, src/shared/DuelRules.luau, src/client/DuelScreens.luau.
