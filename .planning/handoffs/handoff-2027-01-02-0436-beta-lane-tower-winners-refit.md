# HANDOFF — 2027-01-02 — The winners on the tower are smaller and further in, and every emote works there

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,docs
**Time:** 2027-01-02 04:36 -05:00

★ START HERE: Alan looks at a match end again in the FFP Test Studio window (Play, Dev, any "end:" button). Done when he says the tower is right. Then the blimp's-win scene, once he says yes to its five beats.

> Read on demand: CLAUDE.md, this, [the tower](../../docs/decisions/2027-01-02-winners-on-the-bell-tower.md).

## STATE
- HEAD: the commit of this file, on main, pushed. FFP Test Studio window: code synced ("0 differ"); last save is version 425, from BEFORE this refit. FFP Test online: 389. Public game 2520, untouched.
- Tests: 1468 passed, 1 failed (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. His look. 2. Save, and publish to FFP Test, each on his go (on the last ask he said "upload and save, don't publish"). 3. The blimp's win after his yes. 4. His duels and Paper Grab check by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- The winners are 23 studs tall up there (28 on a duel's roof): the belfry is narrower. The camera's distance follows `TALL`, so smaller alone would have looked the same: TALL went up too.
- Which emote 1st does is asked through `Cutscene.emoteName(1)`, never `Cutscene.chosen[1]`: only the first knows the Dev buttons. `DuelRoof` still reads `chosen`, as it ignores those buttons altogether.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: click-check-like-a-player, prove-with-the-real-thing.

## CARRY NOTES / GOTCHAS
- Lesson: a scene test must start the way Alan starts it (Dev button), not by setting the worn emote. `em.sh` in the temp folder's `pc` does a whole match end that way in the hidden copy.
- `film.py` (the duel's roof) leaves a render-step binding that pins Studio's Edit camera: unbind "DuelRoof" after it.
- Not checked: the bell by ear, a real phone.
- Everything else carried: [the handoff before](handoff-2027-01-02-0355-beta-lane-winners-on-the-bell-tower.md).

## WHAT SHIPPED / OTHER QUEUED
- f1980d590 the Homework Turn-In card uploaded (125764607594403) and in the game; this commit: the refit, Book Kicker, the crowd's names hidden while Camera Flick has the lens.

## KNOWLEDGE UPDATED
- The tower's decision note, modes and scoring. Checker OK.

## POINTERS
- `src/client/WinnersCutscene.luau` (KID, OUT_FIRST, OUT_SIDE, APART, TALL, MID).
