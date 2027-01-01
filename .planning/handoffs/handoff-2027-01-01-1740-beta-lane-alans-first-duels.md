# HANDOFF — 2027-01-01 — Alan's first duels: his fixes are built, four choices wait for his yes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server,src/client,src/shared,config,docs
**Time:** 2027-01-01 17:30 -05:00

★ START HERE: get Alan's yes on the four choices below, then build them; done when a 1 v 1 and a 2 v 2 run from menu to end in Play with the new pay, and FFP Test is published on his go.

> Read on demand: CLAUDE.md, this, [the playtest](../../docs/playtests/2027-01-01-alans-first-duels.md), [duels](../../docs/systems/duels.md).

## STATE
- FFP Test holds version 389 (0.5 without these fixes). Public game: 2520, untouched. The FFP Test Studio window has the fixes in Edit, not saved.
- Tests: 1446 passed, 1 failed (known: Shapecast). One film-bot test is flaky. Run: `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` in D:/FlyFightSteam.
- Cost: no helpers, one short Play of about 9 minutes, muted.

## NEXT ACTION + PLAN
1. His yes on: duel amounts; menu duels in a server of their own and the cap; the roof scene for the winners; power-ups (talk only).
2. When he is away: a Play to look at the duel's scoreboard (its paper was mended after the last look), on a PC and a phone; Fan Circle's right hangar; the thing only two people can show (a new match in the middle of a duel).
3. Then save and publish FFP Test on his go. His Paper Grab notes by Wednesday January 6.
- Holds: publish, saves by hand, uploads, a Play while he is at the PC, new products and prices, the public game.

## DECISIONS & WHY
- One press starts "Play bots": the page in between was not a choice.
- Bots know health by looks only, in every mode, so matches change a little too: they ram and turn away by what they see.
- A duel's veteran has better hands than a match's: the match's were slowed because a room full of them was too much.

## CARRY NOTES
- Everything carried in [the last handoff](handoff-2027-01-01-1645-beta-lane-05-in-ffp-test.md) still stands.
- `.planning/mini-town/sight.lua` only looks at the main model; the pieces are in `bits` since the maps go up in pieces. Include them before trusting it.

## SHIPPED
- The commit "Duels after Alan's first ones" (this one).

## KNOWLEDGE UPDATED
- New playtest page; duels, small maps, bots. Checker OK.
