# HANDOFF — 2027-01-01 — Bots on a curve, duel ending waiting for Alan's look

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server,src/shared,config,tests,docs
**Time:** 2027-01-01 20:54 -05:00

★ START HERE: get Alan's word on the bots and the duel ending, then, on his go, save and publish to FFP Test (389 there, without any of this evening's work); done when he has played it there.

> Read on demand: CLAUDE.md, this, [bots](../../docs/systems/bots.md), [duels](../../docs/systems/duels.md), [the ending's handoff](handoff-2027-01-01-1923-beta-lane-duel-ending-hits.md).

## STATE
- HEAD c79986d06 on main, pushed. Code synced into the FFP Test Studio window, place not saved.
- Tests: 1,462 pass, 1 fails (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Public game 2520, untouched. Cost: no agents; about twelve batches of offline fights.

## NEXT ACTION + PLAN
1. Alan looks (list in the ending's handoff); fix what he names.
2. His go: save, publish to FFP Test. He plays duels and Paper Grab there by Wednesday January 6.
3. Then the power-ups talk. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- [Bots on a curve](../../docs/decisions/2027-01-01-bots-on-a-curve.md): about 65, 60, 50, 40 of 100 fights won, beginner to best. Measured 67, 59, 47, 45.
- The first try of the evening had it upside down (29, 26, 50, 65): it was tuned against one stand-in for every level.
- An ace stops dodging sooner than a veteran (shaken_seconds 1.6 against 2.8): dodging longer made it easier to beat.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: bots-are-the-balance-test, wins-must-feel-earned. Numbers for Alan say what a percent is a percent of.

## CARRY NOTES / GOTCHAS
- The stand-ins must not read the bots' own settings (they once got worse with the bots): fixed values in the fight script.
- Fight scripts (throwaway) are in the session's scratchpad: fight.spec.luau, mk.py, setbots.py, par.sh.
- Ace at 45, not 40: aim, hands, turn and brake changes gave nothing more. Few real records of the best players.
- After the update: read the match records by level (tools/read_matches.py) and compare with the table on the bots page.
- Everything else carried: the ending's handoff.

## WHAT SHIPPED / OTHER QUEUED
- c79986d06 Bots on a curve: new and regular players mostly win against bots of their level, good ones get a real fight.

## KNOWLEDGE UPDATED
- docs/systems/bots.md, docs/systems/duels.md, a decision. Checker OK.

## POINTERS
- `config/gameplay.json` bots.profiles, duel.adapt_*; `src/shared/DuelRules.luau` adapt.
