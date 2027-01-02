# HANDOFF — 2027-01-01 — Bots follow each player, built; the evening's work waits for Alan's look

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server,src/shared,config,tests,tools,docs
**Time:** 2027-01-01 21:18 -05:00

★ START HERE: get Alan's word on the bots and the duel ending, then, on his go, save and publish to FFP Test (389 there, without any of this evening's work); done when he has played it there.

> Read on demand: CLAUDE.md, this, [bots](../../docs/systems/bots.md), [decision](../../docs/decisions/2027-01-01-bots-follow-each-player.md), [the ending's handoff](handoff-2027-01-01-1923-beta-lane-duel-ending-hits.md).

## STATE
- HEAD e7cd44747 on main, pushed. Code synced into the FFP Test Studio window (0 files differ), place not saved.
- Tests: 1,466 pass, 1 fails (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Not run in Studio or flown by anyone. Public game 2520, untouched. Cost: no agents; three batches of offline fights.

## NEXT ACTION + PLAN
1. Alan looks (list in the ending's handoff; Dev > Match > "Your bot level" now also has 5).
2. His go: save, publish to FFP Test. He plays duels and Paper Grab there by Wednesday January 6.
3. Then the power-ups talk. January 7, 4 pm New York: 0.5 starts.
4. After the update: `python tools/read_matches.py`, "BOTS BY LEVEL"; from 300 fights and 30 people a level, take it to Alan.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- One hidden rating, not a second number: fights with bots now pull it to the wanted share (65, 65, 60, 50, 40, 40 at levels 0 to 5) instead of an even fight.
- Places count against people only: walls cost places and would have pulled the share away from what Alan wants.
- Level 5 is an ace that turns hard at once, points straight at you and stops dodging sooner. Those weights won the most offline; better aim or reactions gave nothing.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: bots-are-the-balance-test, wins-must-feel-earned. Numbers for Alan say what a percent is a percent of.

## CARRY NOTES / GOTCHAS
- The biggest tell left that a bot is a bot: walls. In 600 real matches new players crashed 0.74 times a minute of flying, rookie bots 0.02. Proposed to Alan, not built.
- A room's bots are around the average of the people in it: in a mixed room nobody gets exactly their own share.
- Beginner rooms (first 3 to 5 matches) are as they were and move no rating.
- Everything else carried: [bots on a curve](handoff-2027-01-01-2054-beta-lane-bots-on-a-curve.md) and the ending's handoff.

## WHAT SHIPPED / OTHER QUEUED
- e7cd44747 Bots follow each player: one ladder of skills from below the rookies to above the aces, and your own fights decide where yours are.

## KNOWLEDGE UPDATED
- docs/systems/bots.md, docs/systems/duels.md, a decision. Checker OK.

## POINTERS
- `src/shared/PilotRating.luau`, `src/shared/DuelRules.luau` skill, `config/gameplay.json` bots.rating, bots.beyond.
