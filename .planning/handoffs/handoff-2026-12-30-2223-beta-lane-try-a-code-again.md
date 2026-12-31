# HANDOFF — 2026-12-30 — A dev button to try a code again, and no more doubled letters; both wait for a publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests/unit, docs
**Time:** 2026-12-30 22:23 -05:00

★ START HERE: publish FFP Test on Alan's go; done when it shows a published version newer than 317 and Alan, on a phone, types a code without doubled letters after Dev > Account > Try a code again (test).

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [creator codes](../../docs/systems/economy-and-shop.md#creator-codes).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: only `Shapecast` and the flaky film-bot test may fail. `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 317 (Alan published it, 22:16): has the chest and boost notes. Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has this commit on top; in Edit, unmuted.
- Public game = 2516, without codes. Its live setting `codes` is ready.
- Cost: no agents, one muted Play, one web search.

## NEXT ACTION + PLAN
1. Publish FFP Test (his go). 2. The public game (his go; its place needs the 16 hangars switched to solid). 3. Then the first creator can post.
4. The 2x pass free try: one real try, then the Creator Hub switch (his go).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- The button uses the test account (a copy in the server's memory), so his real save keeps its one used code.
- On a phone the capitals come when the box is left, not letter by letter: small letters work anyway.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; no code name or creator's name in the repo.

## CARRY NOTES / GOTCHAS
- The doubled letters were never seen here: Studio's phone view has no phone keyboard. The cause fits other makers' reports; his phone is the proof.
- `check_code.py` does not catch a service name that a file never defined.
- Still asked of Alan: a second spelling for the first code; the Marksman's two Paperclips.

## WHAT SHIPPED / OTHER QUEUED
- This commit. Before it: 90ff7897a (chest and boost after a code).

## KNOWLEDGE UPDATED
- Economy page, Studio page, lessons (a text box on a phone), STATE. `check_docs.py` OK.

## POINTERS
- `ShopScreen` `codesPage`, `ProfileRuntime:testAccount`, `DevTools` Account.
