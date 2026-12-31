# HANDOFF — 2026-12-30 — The public game's window holds everything; the publish is Alan's

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, tests/unit, docs
**Time:** 2026-12-30 23:24 -05:00

★ START HERE: after Alan publishes the public game, check it: `python tools/place_versions.py` shows a published version newer than 2516, the servers of the old version are restarted, and the first match records show pay and no new errors.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [how to copy and go back](../../docs/workshop/studio-and-rojo.md).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: 1,292 pass, 1 known failure (`Shapecast`). `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Public game live = 2516. Its Studio window (id b19cf397-e0ad-428e-ac90-462e88f1d5a6, minimised) = commit 5d8dfab2f, 289 scripts and 16 solid hangars; not published. Save number still 27, so going back to 2516 is possible.
- FFP Test live = 322 (Alan, 22:41), without 5d8dfab2f; its window (id 37a7ae80-35fa-4ff8-a5f7-f813c7dbfa1f) has it. Both in Edit, unmuted. Studio updated itself at 22:57 (new window ids, new program folder version-0f7d2691d8c34f57).
- Cost: one reviewer (about 299,000 tokens, 4 minutes); three muted Plays.

## NEXT ACTION + PLAN
1. Alan publishes the public game; restart outdated servers; look at the first records. 2. Then the first creator can post. 3. FFP Test publish when he likes. 4. The 2x pass free try: one real try, then the Creator Hub switch (his go).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- Alan, 2026-12-30: "if the results come back and it's clean, go ahead and copy everything over to the public game. And then before I publish, check everything". It was not clean: fixed, tested, then copied.
- Boosts bought before today are told from the purchase records; a friend's old gift can't be, and turns into Paper as before.
- A free boost already running when the pass is bought goes on at 3x: allowed by the plan he agreed to.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; no code name or creator's name in the repo.

## CARRY NOTES / GOTCHAS
- The pay bug (two clocks after a lesson) came in on 2026-12-29 and was only ever in FFP Test.
- The public window was minimised: the world was not drawn there. Looks were checked in FFP Test's window, whose objects are the same.
- Not tried: a real Robux buy by a pass owner, a real friend's gift, two real people in one beginner room.
- Left alone, small: "(3x)" shows when only part of a match was 3x; Studio's dev accounts don't swap the bought count; "Double this match" never costs more than 299 Robux.
- Asked of Alan: letters still doubled on the phone? a second spelling for the first code? the Marksman's two Paperclips?

## WHAT SHIPPED / OTHER QUEUED
- 5d8dfab2f (pay after a lesson, old bought boosts, free-try countdown), ff93303d3 (3x), this commit (docs).

## KNOWLEDGE UPDATED
- Economy page, lessons (two clocks), studio-and-rojo (last copy, minimised window), STATE. `check_docs.py` OK.

## POINTERS
- `Runtime:reward`, `Service:producerCapture`, `countBought`, `keepBoost`, `CommerceService:_lookAgain`.
