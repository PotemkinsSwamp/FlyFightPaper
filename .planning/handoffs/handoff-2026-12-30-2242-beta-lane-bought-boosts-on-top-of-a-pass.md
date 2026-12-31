# HANDOFF — 2026-12-30 — Bought boosts go on top of a 2x pass (3x); waits for a publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/shared, src/server, src/client, tests/unit, docs
**Time:** 2026-12-30 22:42 -05:00

★ START HERE: publish FFP Test on Alan's go; done when it shows a published version newer than 319 and Dev > Account > 2x passes and bought boosts (test) there turns 2x into 3x with a running clock.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [boosts](../../docs/systems/economy-and-shop.md#boosts-you-keep-2026-12-19).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: only `Shapecast` and the flaky film-bot test may fail. `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 319 (22:25): codes, chest and boost questions, letters fix, first test button. Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has this commit on top; in Edit, unmuted.
- Public game = 2516, without any of it. Its live setting `codes` is ready.
- Cost: no agents, one muted Play, one web search.

## NEXT ACTION + PLAN
1. Publish FFP Test (his go). 2. The public game (his go; its place needs the 16 hangars switched to solid). 3. Then the first creator can post.
4. The 2x pass free try: one real try, then the Creator Hub switch (his go).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- Added, not multiplied, and only bought ones: Alan's words, [decision](../../docs/decisions/2026-12-30-a-bought-boost-goes-on-top-of-a-pass.md).
- The count of bought ones sits in `extensions.paidBoosts`, so the save's version did not change and an older server still reads it.
- Minutes that had stood still under somebody's pass start running, at 3x.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; no code name or creator's name in the repo.

## CARRY NOTES / GOTCHAS
- Checked by tests only: the report card's "(3x)", a real buy by a pass owner, a friend's gift to one.
- Prestige is still to come (Alan: "later we'll be adding prestiging").
- Asked of Alan: were letters still doubled on the phone in 319; a second spelling for the first code; the Marksman's two Paperclips.

## WHAT SHIPPED / OTHER QUEUED
- This commit. Before it: 9e4232968 (Paper instead of the boost, said), 97c00c915 (test button, doubled letters).

## KNOWLEDGE UPDATED
- Economy page, new decision and the Nov 25 one's status, decisions README, STATE. `check_docs.py` OK.

## POINTERS
- `BoostClock` `times`, `ProfileService` `keepBoost` / `paidBoosts`, `BoostsScreen`, `ShopScreen` `boostsPage`.
