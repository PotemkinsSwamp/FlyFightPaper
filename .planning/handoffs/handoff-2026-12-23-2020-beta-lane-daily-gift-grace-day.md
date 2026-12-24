# HANDOFF: 2026-12-23: the daily gift has a grace day; with Alan's six notes on live 2448 it is built, in both Studio windows; he tries them and publishes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs,tests
**Time:** 2026-12-23 20:20 -05:00

★ START HERE: hear what Alan found trying the six fixes on his phone (speed match above all), fix it, then he publishes (he presses it). Done = `python tools/place_versions.py 132768925825316` shows a published version newer than 2448 and one live match record reads well.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [the six fixes, what and why](../../docs/decisions/2026-12-23-your-own-day-launch-at-once.md).

## STATE
- main, on GitHub: `c864b94d2`, `73bc163f7` and the commit of this file. Tests: 1,212 passed; 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py` (takes 75 s to 3 min; run it in the background).
- Published: the public game 2448 (the first loop), FFP Test 79; neither has any of this. Both Studio windows do: 262 code files compared, none different. FFP Test's window has stood in one Play since about 17:30 (Alan's): it runs the old code until Stop and Play.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Alan tries, on his phone in FFP Test: his fastest plane behind a slow one; a tap on the plane while it is being repaired; a challenge refused twice; the daily gift the next day. Then he publishes First Fold.
- Read one live match record of 2448 and later. About 100 new players after 2448: second gun or plane (7% on 2441), still there at 2 and 3 minutes (56% and 43%).
- Then his pick from what is left: backlog C, D, E, F, I, J, K, L; light mode (about 20 slow players, then `COIN` in `LightMode.luau` to false); the ad's count 2026-12-25. He can't work on 2026-12-24.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: all six, quoted in the decision note.
- His, after the first checkpoint: the gift "needs to be more forgiving ... a grace period". Mine: one whole day (`daily_gift.grace_days`), the missed day's gift not paid, after two missed days only the second counts (free save, then 25 Robux each). A question the old rule left open over one day goes away by itself (unit test).
- Mine, for him to reverse: a launch finishes a repair, refill or refold on the spot; a first launch before the student sits has no throw (it used to wait up to 5 s for it, his wish of 2026-12-15, replaced by "immediately"); the speed match numbers.
- Missions still turn over at midnight in London (7 p.m. for him): he asked only about the gift. Offered, not built.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories commit-by-exact-path, say-when-a-checkpoint-is-written, check-where-he-played, studio-play-is-shared.

## CARRY NOTES / GOTCHAS
- A streak the old rule already dropped on the live game is not given back by this; his own save was not read.
- Checked in the hidden PC version: a goal finished mid-match saved and claimed, the menu agreeing; a launch during a repair (0.04 s) and a normal one (throw begins at 0.09 s); challenges with real clicks; speed match on a phone-shaped screen (150 behind 48: down to 47, about 120 studs behind). Not seen: Studio Play, a real phone. Reactions: unit tests only.
- The 650 Paper mission: the cause fits the code; his own save was not read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `c864b94d2` the six fixes. `73bc163f7` the grace day. Queued: the open list's rest (roadmap).

## KNOWLEDGE UPDATED
- New decision note; economy-and-shop, saving, desks-and-service, modes-and-scoring, menus-and-hud, flight, daily gift plan, player interaction plan, STATE. Checker OK.

## POINTERS
- `CommerceRules.giftToday`, `Missions.bank`, `DeskService:job`, `LaunchThrow.launch`, `RoundRuntime` (`saidNo`, `react`), `SpeedMatch.luau`.
