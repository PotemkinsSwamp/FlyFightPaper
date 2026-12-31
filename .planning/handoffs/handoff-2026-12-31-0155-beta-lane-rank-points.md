# HANDOFF — 2026-12-31 — Rank Points are counted and on the chalkboard; the badge on the other screens still goes by level

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/shared,src/server,src/client,config,docs,tests
**Time:** 2026-12-31 01:55 -05:00

★ START HERE: put the badge by Rank Points on every other screen and show what a duel or match gave on its end card. Done when no screen shows a badge by level and the end card shows the points moving.

> Checkpoint: the session goes on. Read on demand: CLAUDE.md, this file, `docs/systems/duels.md` (Rank Points).

## STATE (verify before acting)
- main, pushed. Tests: 1316 passed, 2 failed (Shapecast, the flaky film bot: both known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- FFP Test's Studio window holds all of it, unpublished, Edit mode, clean. Live: public 2520, FFP Test 322.
- Cost: no agents.

## NEXT ACTION + PLAN
1. Badge by points: `Ranks.of(level)` users (`grep -rn "Ranks\." src`), the rank-up moment, bots' badges by their strength; points moved on the duel's end card and the report card.
2. The test with two real people (`mp_setup`, `mp_run`, `mp_clean` in TEMP): opens three game windows, needs Alan's "run it".
3. Check the points against real match records before players see them (`tools/read_matches.py`).
4. Then: the bot's start from the last ten matches and its change of plane; Paper Grab; the clothesline vote; the other days' modes. 0.5 starts January 7; Alan plays by January 6.

## DECISIONS & WHY
- Rank Points start at 0 (Alan doubted 1,000) and only the number shown moved: the sums are the chess ones he said yes to.
- Mine, Alan can reverse: leaving a duel is losing it; points are per season in their own board store (`RankPoints1`), so the old season's numbers don't linger.
- Whoever leaves still counts for the three a day: before, two friends could trade paid wins by leaving.

## CONSTRAINTS / PRINCIPLES
- Uploads, publishing, Robux products, new mechanics: his explicit go. Code names and creators' names never in the repo. Plays muted, never while he plays.

## CARRY NOTES / GOTCHAS
- Before the public publish: deletion templates for `DuelWins` and `RankPoints1`; shut down old servers.
- The board's badge comes from the points now, not the season's best; the other screens should show the best.
- `finish` in a small unit test needs `met` and `bots` on the duel.
- Unanswered: doubled letters in the code box on his phone; the misspelling with a C; keep the Marksman.

## WHAT SHIPPED / OTHER QUEUED
- "Duels: someone who never touches anything is sent back after two rounds"; "Rank Points ...": `git log --oneline -4`.

## KNOWLEDGE UPDATED
- duels (Rank Points), saving, classroom, the decision note, the come-back plan. Checker OK.

## POINTERS
- `src/shared/RankPoints.luau`, `src/server/DuelService.luau` (rank, mayPay, leave), `src/server/Leaderboards.luau`.
