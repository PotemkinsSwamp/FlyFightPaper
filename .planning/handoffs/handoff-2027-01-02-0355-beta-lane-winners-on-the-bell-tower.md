# HANDOFF — 2027-01-02 — The winners' circle on the bell tower is built; the card's upload and FFP Test wait for Alan's go

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,docs
**Time:** 2027-01-02 03:55 -05:00

★ START HERE: Alan's answer on two things: the blimp's-win scene (five beats, sent 2027-01-02) and the go to upload the Homework Turn-In card, save, and publish to FFP Test. Done when version 390 or later is in FFP Test with the tower in it and he has seen a match end there.

> Read on demand: CLAUDE.md, this, [the tower](../../docs/decisions/2027-01-02-winners-on-the-bell-tower.md), [modes and scoring](../../docs/systems/modes-and-scoring.md).

## STATE
- HEAD: the commit of this file, on main, pushed. FFP Test Studio window: code synced ("0 differ"), place not saved (BlimpParts changed in it). FFP Test online: 389. Public game 2520, untouched.
- Tests: 1468 passed, 1 failed (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. On his go: `.planning/modes-fix/card/cards-2.png` up in place of 130756549789080 (`UIAssets.day`, same places), save, publish to FFP Test. 2. Build the blimp's win once he says yes. 3. His duels and Paper Grab check by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- Every class match ends on the tower, the day's modes too; the blimp's own win will have its own scene.
- The crowd's names and buttons moved to the two sides: between the winners they covered them.
- Emotes start stepping only once all three kids are made (one a frame): Skeet Shoot looks for the others once and had no planes to shoot.
- On a slow phone the plain town's bell stands still: it is part of its tower's one shape.
- The gold boost has no model of its own: all-gold bottles and spray (his word).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: idea-in-words-before-concepts, no-quality-cuts-for-fps, prove-with-the-real-thing.

## CARRY NOTES / GOTCHAS
- Not checked: the bell's sound by ear, the tower in a real Studio Play or on a real phone.
- The hidden PC copy keeps the Studio window's screen size in the camera: set `workspace.CurrentCamera.ViewportSize` to the window first, or everything placed by the camera sits wrong.
- A leftover render-step binding pins Studio's Edit camera: unbind it before filming.
- Everything else carried: [the handoff before](handoff-2027-01-02-0310-beta-lane-modes-choices-built.md).

## WHAT SHIPPED / OTHER QUEUED
- 070a3af65 the gold boost all gold, the card closer together; 7cfdb0a01 the winners on the bell tower.

## KNOWLEDGE UPDATED
- Decision note and list, modes and scoring, menus, sound, day-modes, the winners' plan, the playtest table. Checker OK.

## POINTERS
- `src/client/WinnersCutscene.luau` (`Cutscene.play`), `src/client/WinnersCrowd.luau`, `src/client/WinnersSound.luau`, `src/client/DuelRoof.luau`.
