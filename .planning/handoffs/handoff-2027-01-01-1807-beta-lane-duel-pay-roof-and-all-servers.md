# HANDOFF — 2027-01-01 — Duels: pay by deeds, rank bar, winners on the roof, rivals from every server

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server,src/client,src/shared,config,docs
**Time:** 2027-01-01 18:07 -05:00

★ START HERE: see the whole end of a duel once in a real Play (1 v 1 and 2 v 2), then publish FFP Test on Alan's go; done when a duel against somebody in another server has run online.

> Read on demand: CLAUDE.md, this, [duels](../../docs/systems/duels.md), [the decision](../../docs/decisions/2027-01-01-duels-pay-by-what-you-do.md).

## STATE
- Built and committed, in the FFP Test Studio window's Edit (not saved). FFP Test online holds version 389, without any duel fix. Public game 2520, untouched.
- Tests: all pass except Shapecast (known) and the film-bot test, which fails about one run in four on any version (checked against the last commit).
- Run: `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` in D:/FlyFightSteam.
- Cost: one helper (own servers), 338,000 tokens, 13 minutes.

## NEXT ACTION + PLAN
1. Play, muted, when Alan is away or he looks himself. Dev menu, Match: "Duel a bot (test)" or "Duel 2 v 2, bots (test)", then "Win this duel (while flying)". Look at: slow last hit, roof scene with its
   words and Skip, end card on a PC and a phone, the duel's scoreboard, Fan Circle's right hangar.
2. FFP Test on his go. Only online: a move to a duel's server (`TeleportOptions.ReservedServerId`, new here: that server must find its own row by `game.PrivateServerId`), times and losses, two real people.
3. Power-ups: only talk, when this is done (his word). His Paper Grab notes by Wednesday January 6.
- Holds: publish, saves by hand, uploads, a Play while he is at the PC, new products and prices, the public game.

## DECISIONS & WHY
- Bots-only duels have no daily limit and may pay about twice a match's Paper a minute for somebody who keeps winning: Alan is told; the lever is `duel.paper.win_bot`.
- Winners stand on the roof itself; only Book Kicker brings its books. A bot partner claps: no Sore Loser for somebody who won.
- The side the camera holds on and its way up are picked by eye for each map (`roof` in SmallMaps), not worked out while playing.
- The count "three paid duels a day against the same person" went into the save, because each duel server is a new one.

## CARRY NOTES
- Left by the helper, not done: two friends in different servers may meet as rivals in 2 v 2; "New rivals" after an away duel always means one more move; 80 parties per size at once.
- Watching where the mouse is to tell whether Alan is at the PC was refused: do not look for another way; let him say.
- Everything carried in [the handoff of 17:40](handoff-2027-01-01-1740-beta-lane-alans-first-duels.md) still stands.

## SHIPPED
- 4e333de7d Duels pay for what you do, the end card's rank bar, the roof, all servers.

## KNOWLEDGE UPDATED
- Duels page, the playtest, a decision note. Checker OK.
