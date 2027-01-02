# HANDOFF — 2027-01-01 — Bots crash like people, built; the evening's work waits for Alan's look

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server,config,tests,docs
**Time:** 2027-01-01 22:29 -05:00

★ START HERE: get Alan's word on the bots and the duel ending, then, on his go, save and publish to FFP Test (389 there, without any of this evening's work); done when he has played it there.

> Read on demand: CLAUDE.md, this, [bots](../../docs/systems/bots.md), [the handoff before](handoff-2027-01-01-2118-beta-lane-bots-follow-each-player.md).

## STATE
- HEAD b6d4c9932 on main, pushed. Code synced into the FFP Test Studio window (0 files differ), place not saved.
- Tests: 1,467 pass, 1 fails (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Bots flown in the real town on the hidden PC copy (no Studio Play, nobody has flown against them). Public game 2520, untouched. Cost: no agents.

## NEXT ACTION + PLAN
1. Alan looks (list in the ending's handoff). 2. His go: save, publish to FFP Test; he plays duels and Paper Grab there by Wednesday January 6. 3. The power-ups talk. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- A crash is a wall seen late, not a dice roll that kills: the bot still pulls up, and often makes it.
- About a third of real new players' crashes: more would leave nobody to shoot down. In a duel less, a crash hands over the round.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: bots-are-the-balance-test, wins-must-feel-earned.

## CARRY NOTES / GOTCHAS
- **Bots in the real town without Studio:** the hidden PC copy (live.py, FFP_PACK=build/pack-today) flies them when the server is told flight.active, bots.enabled, combat.enabled, setSafe(false), fill; four windows at once. With late walls off it gave live's own crash rate. Scripts town.sh, fill.txt, hook.txt, tell.txt are in the session's scratchpad.
- That copy's menu does not start today (SettingsScreen calls something the PC engine lacks), so no player can join there. Not looked into.
- Everything else carried: the handoff before.

## WHAT SHIPPED / OTHER QUEUED
- b6d4c9932 Bots crash like people: weak ones see a wall late now and then, aces almost never.

## KNOWLEDGE UPDATED
- docs/systems/bots.md, the decision on bots following each player. Checker OK.

## POINTERS
- `BotService:overlooks`, `config/gameplay.json` late_*.
