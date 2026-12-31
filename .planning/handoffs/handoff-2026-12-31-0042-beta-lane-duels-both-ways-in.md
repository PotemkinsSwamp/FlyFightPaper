# HANDOFF — 2026-12-31 — Duels: both ways in work in FFP Test's Studio window (checkpoint; the session goes on)

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, src/shared, tests, docs/systems
**Time:** 2026-12-31 00:42 -05:00

★ START HERE: build the 0.5 beta update (Alan, 2026-12-30: "we need to start working on the 0.5 beta update stuff"). Next: two against two's own things (partner in blue through walls, watching your partner when you are down, a leaver's plane taken by a bot, New rivals), done when a 2 v 2 with a bot partner reads clearly on a PC and a phone.

> Read on demand: AGENTS.md, [duels](../../docs/systems/duels.md), [the plan](../../docs/plan/REAL-OPPONENTS-PLAN.md), [the screens](../../docs/plan/BETA-05-SCREENS.md).

## STATE
- Public game live = 2520 (Alan, 2026-12-30 23:25), fine so far. FFP Test live = 322; its Studio window holds the duels, unpublished.
- Tests: 1304 passed, 1 known failure (Shapecast in FlightService.spec). Re-run: `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Cost since the last checkpoint: no helper agents.

## NEXT ACTION + PLAN
1. Two against two's own screens. 2. The bot's start from the last ten matches, its change of plane, the glow, the rank bar. 3. Paper Grab, the clothesline vote, the day card. 4. The other days' modes. Alan plays duels and Paper Grab by Wednesday January 6; 0.5 starts Thursday January 7.
- Not tried yet: two real people in one duel. `StudioTestService:ExecuteMultiplayerTestAsync(2, "duel2")` can do it, but it opens extra Studio windows: only when Alan is away or says yes. The lobby's rules are tested with pretend people instead.
- Holds: uploads, publishing (say which game), new Robux products, recording, gun or part numbers.

## DECISIONS & WHY
- Challenge is gone from the code, with its fold count, GLOAT and GOOD GAME (Alan's rule: Duel replaces it). Bots never ask.
- The duel starts when both have put the report card away, or when the card's time is up: the match's Paper and results come first.
- Nobody can ask, or be asked, in a first match; a question from a match and one from the menu never show together.
- On a phone the question sits right of the aim ring, 15 seconds is too long to cover it.
- Mine, to mention to Alan: both down in the same moment is nobody's point; bots may be dueled without a daily Paper limit; looking for a player searches only the same server.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: match-the-approved-concept, stand-in-pictures-need-upload, click-check-like-a-player, bots-see-what-a-player-sees.

## CARRY NOTES / GOTCHAS
- Clicking on the iPhone 13 view with the Studio tool: x = the button's AbsolutePosition centre + 47, y = its AbsolutePosition centre as it is. A question lasts 15 s: ask and click in consecutive calls, or the click finds nothing.
- Dev > Marks and bonuses > "Somebody asks you to a duel" shows the question (a bot asks, Studio only).
- A pretend save with no matches shows no report card (a first-visit moment has its place): not a bug of the duel.
- Pages that still call the public copy unpublished: STATE, studio-and-rojo, the pay-back decision, part upgrades plan, economy, roadmap.

## WHAT SHIPPED
- 410756c61 the way in from the menu; 4675b7310 its tests and phone sizes; 044af01c8 Duel instead of Challenge; the commit of this file: the question's place and size on a phone, one question at a time.

## KNOWLEDGE UPDATED
- docs/systems/duels.md, menus-and-hud.md, modes-and-scoring.md, tutorial.md, docs/plan/PLAYER-INTERACTION-PLAN.md. Checker: OK.

## POINTERS
- src/server/DuelLobby.luau, src/client/DuelMenu.luau, src/server/RoundRuntime.luau (`askDuel` to `startDuels`), tests/unit/DuelLobby.spec.luau.
