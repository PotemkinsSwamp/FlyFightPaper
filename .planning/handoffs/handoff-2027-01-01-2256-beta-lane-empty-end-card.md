# HANDOFF — 2027-01-01 — The duel's empty end card is fixed; the evening's work waits for Alan's look

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,docs
**Time:** 2027-01-01 22:56 -05:00

★ START HERE: get Alan's word on a duel played to its end card in Studio, then, on his go, save and publish to FFP Test (389 there, without any of this evening's work); done when he has played it there.

> Read on demand: CLAUDE.md, this, [duels](../../docs/systems/duels.md), [the handoff before](handoff-2027-01-01-2229-beta-lane-bots-crash.md).

## STATE
- HEAD: the commit of this file, on main, pushed. Code synced into the FFP Test Studio window, place not saved. Public game 2520, untouched.
- Tests not re-run for this (one layer number in one screen); last full run 1,467 pass, 1 fails (Shapecast, known).
- Cost: no agents.

## NEXT ACTION + PLAN
1. Alan plays a duel to the end card. 2. His go: save, publish to FFP Test; duels and Paper Grab there by Wednesday January 6. 3. The power-ups talk. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- The card's gold backing is on layer 0: removing the slap's scraps reorders the card's pieces, and equal layers draw in that order.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: click-check-like-a-player.

## CARRY NOTES / GOTCHAS
- The fault was reproduced in Edit only by drawing a copy of the finished card (it came out as his picture). What redraws it in a real Play was not traced. No real duel has been played on the fix.
- His Play's log also shows four "Unreliable Event dropped, payload 62 bytes over": some effect or position news did not arrive four times. Not looked into.
- Everything else carried: the handoff before.

## WHAT SHIPPED / OTHER QUEUED
- The end card's fix (this commit).

## KNOWLEDGE UPDATED
- Playtest page, lessons (removing a piece shuffles the others). Checker OK.

## POINTERS
- `over` in `src/client/DuelScreens.luau`.
