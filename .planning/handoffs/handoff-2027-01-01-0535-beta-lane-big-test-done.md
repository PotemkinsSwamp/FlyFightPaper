# HANDOFF — 2027-01-01 — 0.5: uploads in, the big test with bots is done, ready for FFP Test on Alan's go

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/client,src/server,assets/models,docs/systems
**Time:** 2027-01-01 05:35 -05:00

★ START HERE: with Alan's go, save and publish the FFP Test place (never the public game), so he can play duels and Paper Grab on his PC and phone by Wednesday January 6. Done when he has played them there and his notes are in.

> Read on demand: docs/systems/day-modes.md, docs/systems/duels.md. The checkpoint before this: handoff-2026-12-31-0307-beta-lane-real-models-and-blimp.md.

## STATE
- Code at `83731df5c` on main, pushed. Tests 1444 passed, 1 failed (Shapecast, known): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test's Studio window holds everything (code, pictures, models), in Edit, test switches off, NOT saved since the models were placed. Live there: 322. Public game: 2520.
- Cost since the last checkpoint: no helpers; one long session of Studio Plays.

## NEXT ACTION + PLAN
1. HOLD, his go: save + publish FFP Test.
2. He plays duels and Paper Grab there (PC, phone); fix his notes.
3. HOLDS, his yes each: the 49 Robux product `pick_mode`; the free try of a 2x pass (one try in Studio first).
4. Still not tested: two real people in a duel (bot takes over from a leaver, Asked / Busy / Not now) and in a vote; flying into the blimp, its guns hitting you, its wind; the duel bot's height against somebody who crashes; the glass box's Watch button pressed (seen, not pressed); the rank bar beside the "Double" button; the friends tag gone in the glass box (changed after the last look); low mode on a real phone.
5. Before the public publish: Creator Hub deletion templates for `DuelWins` and `RankPoints1` (key `{UserId}`); shut down old servers.
- Other HOLDS: uploads (the 11 are used up), public publish, page changes, messages, Plays while he is at the PC, the two-player test.

## DECISIONS & WHY
- The rings of thin lines round wall pictures in low mode are not our code: with the picture hidden they were still drawn the same, and nothing else of ours is there. Left alone.
- "What's new" buttons are wide and low because the green strip keeps its shape: a higher box only leaves the word hanging over.
- Low mode keeps a far plane's parts aside; a plane that changes in the air (Gold Rush) now swaps what is kept.

## CARRY NOTES / GOTCHAS
- `execute_luau` `require` loads a fresh copy of a module: screens not started there. To see "What's new", patch the gate in the Studio copy and restore with the sync.
- `DevLight` only works once the client has loaded. Phone view: click x = picture x / 1.868, y = picture y / 1.869 - 62.
- Homework in low mode had one hitch of 237 ms just after joining; not looked into.
- His open answers: doubled letters when typing a code on the phone; the C spelling; keep the Marksman?

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, the memory index.

## WHAT SHIPPED / OTHER QUEUED
- dbd53643f uploads in the game · 0ec70736f big test 1 · 5b83cf37d big test 2 · 83731df5c big test 3.
- Queued: blimp's names, sounds, dev button, death line; STATE.md over its limit; pages still saying 2520 is unpublished.

## KNOWLEDGE UPDATED
- day-modes, duels pages. Checker OK.

## POINTERS
- `.planning/beta-05/build/`, docs/plan/BETA-05-SCREENS.md.
