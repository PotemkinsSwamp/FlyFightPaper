# HANDOFF — 2026-12-31 — Two against two is built, the chalkboard shows wins, folds, rank, duels; the rank's number waits for Alan

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client,src/server,src/shared,docs,tests
**Time:** 2026-12-31 01:27 -05:00

★ START HERE: settle the rank's number with Alan (proposal below), then build ranks by skill. Done when the board's Rank column shows badge and points, best player first, and both can go down.

> Checkpoint: the session goes on. Read on demand: CLAUDE.md, this file, `docs/systems/duels.md`, `docs/plan/COME-BACK-TOMORROW-PLAN.md` (Ranks by skill).

## STATE (verify before acting)
- HEAD `1ca3ab64f` on main, pushed. `git rev-parse --short HEAD`.
- Tests: full run 1308 passed, 2 failed: Shapecast (known) and one of the new tests, since fixed; ProfileService 64/0, DuelService 1/0, Leaderboards 4/0 after that. Full run not repeated. `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- FFP Test's Studio window holds all of it, unpublished, Edit mode, mute off. Live: public game 2520, FFP Test 322.
- Cost: no agents.

## NEXT ACTION + PLAN
1. Alan's answer on the rank's number: points as in chess, everybody starts at 1,000, highest = best.
2. Ranks by skill: the ordered store must be able to go DOWN (`Leaderboards` keeps only higher numbers today); bots worth what they are; the two top ranks only against people.
3. The bot's start from the last ten matches, its change of plane after a lost round, the rank bar on the end card.
4. Paper Grab and the clothesline vote. 0.5 starts Thursday January 7; Alan plays duels and Paper Grab by Wednesday 6. The other days' modes follow in the plan's order.

## DECISIONS & WHY
- Board = Wins, Folds, Rank, Duels (Alan, `docs/decisions/2026-12-31-board-rank-and-duels.md`). Rank is ordered by level until ranks go by skill.
- Mine, Alan can reverse: a duel won against a bot counts too; against the same person three a day. `statistics.duelWins` is optional in the save, so no new schema number.
- Googly eye uploaded with his go: 89969769159012, in Roblox's review.

## CONSTRAINTS / PRINCIPLES
- Uploads, publishing, Robux products, new mechanics: his explicit go. Code names and creators' names never in the repo. Plays muted, never while he plays.

## CARRY NOTES / GOTCHAS
- Before the public publish: the Creator Hub deletion template for `DuelWins` (Ordered Key `{UserId}`); shut down old servers.
- Slow phones' far copy of the board still says PAPER and LEVEL: needs one upload (his go).
- Not checked: two real people in a duel, a leaver replaced by a bot live, the "nothing touched" rule live.
- Unanswered: doubled letters when typing a code on his phone; the misspelling with a C; keep the Marksman.
- Older carries: `handoff-2026-12-31-0042-beta-lane-duels-both-ways-in.md`.

## WHAT SHIPPED / OTHER QUEUED
- `1ca3ab64f` Two against two, the board's columns, duels won, the googly eye.

## KNOWLEDGE UPDATED
- duels, saving, classroom pages; decision note; Ranks by skill proposal. Checker OK.

## POINTERS
- `docs/plan/REAL-OPPONENTS-PLAN.md`, `docs/plan/BETA-05-SCREENS.md`, `src/shared/PilotRating.luau`, `src/server/Leaderboards.luau`.
