# HANDOFF — 2027-01-01 — Toy Pilot, the repeated slam and the empty card after a duel are fixed; waiting for Alan's look

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,docs
**Time:** 2027-01-01 23:21 -05:00

★ START HERE: get Alan's word on a duel played to its end in Studio with Toy Pilot picked, then, on his go, save and publish to FFP Test (389 there, without any of this evening's work); done when he has played it there.

> Read on demand: CLAUDE.md, this, [the playtest](../../docs/playtests/2027-01-01-alans-first-duels.md), [the handoff before](handoff-2027-01-01-2256-beta-lane-empty-end-card.md).

## STATE
- HEAD: the commit of this file, on main, pushed. Code synced into the FFP Test Studio window, place not saved. Public game 2520, untouched.
- Tests: 1,467 pass, 1 fails (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. Alan plays a duel to the end card. 2. His go: save, publish to FFP Test; duels and Paper Grab there by Wednesday January 6. 3. The power-ups talk. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- The roof never uses the planes in the map: they are swapped as the scene starts. It builds them from the server's view at "Your round!".
- Toy Pilot without a plane still plays Toy Pilot, never a Roblox dance (also after a match).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: prove-with-the-real-thing, click-check-like-a-player.

## CARRY NOTES / GOTCHAS
- That the plane was missing in his own duel is read from the code and matched by film; it was not caught in the act.
- The Emotes page's TV copies its plane the moment it is built too, so a whole-shape skin (Dragon, UFO) probably shows as plain paper there. Live today; not looked at on the screen.
- His Play's log shows four "Unreliable Event dropped, payload 62 bytes over" (CombatCosmetics): not looked into.
- Everything else carried: the handoff before.

## WHAT SHIPPED / OTHER QUEUED
- 30629d8fd the end card's layers; this commit: the winners' planes, one slam.

## KNOWLEDGE UPDATED
- Playtest page, lessons (two). Checker OK.

## POINTERS
- `Roof.ready` in `src/client/DuelRoof.luau`, `holdPlane` in `src/client/WinnersCutscene.luau`, `PlanePhoto.copy`.
