# HANDOFF — 2026-12-30 — A code now offers its chest and boost at once; built after FFP Test 314, waits for a publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests/unit, docs
**Time:** 2026-12-30 22:15 -05:00

★ START HERE: publish FFP Test on Alan's go; done when it shows a newer published version than 314 and a code there brings up its chest. Alan's own save there has used its one code, so somebody else's account has to try it.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [creator codes](../../docs/systems/economy-and-shop.md#creator-codes).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: only `Shapecast` and the flaky film-bot test may fail. `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 314 (Alan published it, 22:05): codes, the mended Shop, the 2x pass fix. He used the first creator's code there: works. Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has this commit on top; in Edit, unmuted. Studio saves it by itself every few minutes; publishing is Alan's go.
- Public game = 2516, without any of this. Its live setting `codes` is ready.
- Cost: no agents, two short muted Plays.

## NEXT ACTION + PLAN
1. Publish FFP Test (his go). 2. The public game (his go; its place needs the 16 hangars switched to solid). 3. Then the first creator can post.
4. The 2x pass free try: one real try, then the Creator Hub switch (his go).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- Chest first, then boost; Keep and X are the same answer: Alan's words, [decision](../../docs/decisions/2026-12-30-one-creator-code-per-player.md).
- "Where it waits" goes away by itself after 5 seconds or at a tap: no extra press.
- Other boosts (gifts, prizes) keep their note as it was; only a code's boost says where it is after Keep.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; no code name or creator's name in the repo.

## CARRY NOTES / GOTCHAS
- Alan misspelled the code once by one letter; offered him a second spelling for it, no answer yet.
- The client knows a code worked by the reply's words "Code used!" (`HangarService:useCode`, `MenuController`): change both together.
- Still asked of Alan: the Marksman (level 5) carries two Paperclips: keep?

## WHAT SHIPPED / OTHER QUEUED
- This commit. Before it: c4583dcc4 (busy, not "no such code"), ffdfac5f9 (codes, blank Shop).

## KNOWLEDGE UPDATED
- Economy page, decision note, STATE. `check_docs.py` OK.

## POINTERS
- `src/client/CodeGift.luau`, `BoostsScreen.ask`, `MenuController` (`offerBoosts`).
