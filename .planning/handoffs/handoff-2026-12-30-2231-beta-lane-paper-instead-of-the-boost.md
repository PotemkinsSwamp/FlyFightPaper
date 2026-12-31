# HANDOFF — 2026-12-30 — Pass owners are told they got Paper instead of a code's boost; waits for a publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests/unit, docs
**Time:** 2026-12-30 22:31 -05:00

★ START HERE: publish FFP Test on Alan's go; done when it shows a published version newer than 319 and Dev > Account > Try a code again (test) brings the chest and then the boost question on Alan's account.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [creator codes](../../docs/systems/economy-and-shop.md#creator-codes).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: only `Shapecast` and the flaky film-bot test may fail. `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 319 (22:25): has the chest and boost notes, the letters fix, the test button. Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has this commit on top; in Edit, unmuted.
- Public game = 2516, without codes. Its live setting `codes` is ready.
- Cost: no agents, one muted Play.

## NEXT ACTION + PLAN
1. Publish FFP Test (his go). 2. The public game (his go; its place needs the 16 hangars switched to solid). 3. Then the first creator can post.
4. The 2x pass free try: one real try, then the Creator Hub switch (his go).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- Alan saw no boost question after a code: the account has 2x XP forever, so the save pays 500 Paper (ruling of 2026-11-25). Said nowhere until now.
- The test button's copy has no 2x XP pass, so it shows what most players see.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; no code name or creator's name in the repo.

## CARRY NOTES / GOTCHAS
- The new note was played with a made-up profile (Studio can't give the pass from outside); the 500 Paper itself is checked by a unit test.
- Asked of Alan: were letters still doubled on the phone in 319; a second spelling for the first code; the Marksman's two Paperclips.

## WHAT SHIPPED / OTHER QUEUED
- This commit. Before it: 97c00c915 (test button, doubled letters), 90ff7897a (chest and boost after a code).

## KNOWLEDGE UPDATED
- Economy page, STATE. `check_docs.py` OK.

## POINTERS
- `CodeGift.play`, `ProfileService` `keepBoost`, `ProfileRuntime:testAccount`.
