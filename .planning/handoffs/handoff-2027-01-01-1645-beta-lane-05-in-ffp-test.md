# HANDOFF — 2027-01-01 — 0.5 is in FFP Test: all six modes played by a test pilot, two faults fixed, published there

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/server,src/shared,src/client,config,docs/systems
**Time:** 2027-01-01 16:45 -05:00

★ START HERE: Alan plays duels and Paper Grab in FFP Test on his PC and phone by Wednesday January 6; fix his notes. Done when both have been played there and his notes are in.

> Read on demand: docs/systems/day-modes.md, docs/systems/duels.md. The checkpoint before this: handoff-2027-01-01-0535-beta-lane-big-test-done.md.

## STATE
- Code at `a4ef4b003` on main, pushed. Tests 1445 passed, 1 failed (Shapecast, known): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: saved as version 389 and published 2027-01-01 16:42 on Alan's yes; Studio said "published". The live version number was not read back. Public game: 2520, untouched.
- FFP Test's Studio window is in Edit, test switches and the test pilot removed.
- Cost: no helpers; seven matches' worth of Studio Plays.

## NEXT ACTION + PLAN
1. His notes on duels and Paper Grab. In FFP Test: Dev > Match > "Next: Paper Grab" (also the other modes, not the blimp: no button yet); Duel is on the main menu.
2. HOLDS, his yes each: the 49 Robux product `pick_mode`; the free try of a 2x pass (one try in Studio first); further uploads; the public publish; the two-player test in Studio.
3. Not tested: two real people in a duel or a vote; low mode on a real phone; the duel bot's height against somebody who crashes; Watch pressed; the rank bar beside "Double"; any Robux button; the blimp's new crash lines on screen.
4. Before the public publish: Creator Hub deletion templates for `DuelWins` and `RankPoints1` (key `{UserId}`); shut down old servers.

## DECISIONS & WHY
- Gold Rush: whose nose hit is judged from how the two planes came together, put back to just before they met. A player-and-bot ram is told a moment late, after they crossed, so a golden head-on counted for nobody and the match went on.
- Small day points (under 10) are shown ten at a time: carrying the homework pays 1 or 2 every tenth of a second. The points themselves are unchanged.
- The pink sheet over a winners' scene is the Bubblegum emote, not a fault.

## CARRY NOTES / GOTCHAS
- **Corrects the last checkpoint:** the thin lines round wall pictures in low mode WERE ours (empty gaps in the shared picture); mended, uploaded (86766919498490), seen clean. The Homework hitch is the server seating eleven pilots, in every mode.
- The test pilot is not in the repo: a temporary LocalScript that sets `FlightController.state.aimOverride` and the `DevFire` attribute. Gold Rush's bell (45 s) and Last Plane's lights were shortened for it.
- Computer use: grant the full path of the Studio that has FFP Test open, not just "Roblox Studio".
- His open answers: doubled letters when typing a code on the phone; the C spelling; keep the Marksman?

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, the memory index.

## WHAT SHIPPED / OTHER QUEUED
- b6ec792bc low mode's lines, cause open · b56d20ab7 their cause, gun patterns cut over several frames, blimp crash lines · a4ef4b003 the test pilot's two fixes, the mended picture.
- Queued: blimp's names, sounds, dev button; STATE.md over its limit; pages still saying 2520 is unpublished.

## KNOWLEDGE UPDATED
- day-modes page. Checker OK.

## POINTERS
- `.planning/light-posters/`, docs/plan/BETA-05-SCREENS.md.
