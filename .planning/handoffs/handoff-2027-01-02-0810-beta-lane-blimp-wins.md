# HANDOFF — 2027-01-02 — The blimp's win is built in the FFP Test Studio window

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,tests,docs
**Time:** 2027-01-02 08:10 -05:00

★ START HERE: on Alan's go, save the FFP Test place (publishing is a separate go), then he looks at the blimp's win and the new menu there. Done when he says both are right.

> Read on demand: CLAUDE.md, this, [the modes' page](../../docs/systems/day-modes.md).

## STATE
- HEAD: this file's commit, main, pushed. FFP Test Studio window: code synced ("334 files, 0 differ"), in Edit, not saved. Last save 425 (before the tower refit, the menu and this). FFP Test online: 389. Public game 2520, untouched.
- Tests: 1470 passed, 2 failed (Shapecast, known; Lines, fixed after and its file re-run: 5 passed). Blimp files re-run last: 24 passed. `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. Save on his go. 2. His look at the menu, the blimp's win, a match's end on the tower. 3. Publish to FFP Test on his go, so he can play duels and Paper Grab by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- The camera stands by the desks at the room's east end (1050, 60, 400), not under the blimp: from there nothing stands between it and the blimp the whole way, and the town is behind it.
- Planes that fall at its win count as nobody's crash (`how.kind == "won"`); they stay down until the break brings everybody to their desks.
- One gun fires a step: more shots in one message would be too big to arrive.
- Somebody at their desk goes to the low camera at once; somebody flying sees their own plane come down first (1.9 s).
- The motors are the propeller booster's recording at half speed: no upload.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: watch-in-studio-not-films, effect-beats-before-building.

## CARRY NOTES / GOTCHAS
- Not checked: the scene in a real Studio Play, its motors by ear, a real phone. The hidden copy draws the blimp as a plain box (its models are not baked into that build); the real one was looked at in Studio, in the scene's darkness, before the dark was eased from 0.9 to 0.7.
- Everything else carried: [the handoff before](handoff-2027-01-02-0630-beta-lane-launch-desk-built.md).

## WHAT SHIPPED / OTHER QUEUED
- This commit: The blimp wins.

## KNOWLEDGE UPDATED
- Modes' page, the modes decision note, STATE. Checker OK.

## POINTERS
- `src/client/BlimpWins.luau`, `BlimpBody.wonPose`, `BlimpFlight:finale`; pictures `.planning/blimp/7-the-blimp-wins-beats.jpg`, `7-the-blimp-wins-in-studio.jpg`.
