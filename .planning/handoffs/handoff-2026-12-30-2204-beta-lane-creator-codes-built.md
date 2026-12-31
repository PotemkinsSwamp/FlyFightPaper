# HANDOFF — 2026-12-30 — Creator codes built and tried in Studio; FFP Test 307's blank Shop mended; both wait for a save and publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, config, tests/unit, docs
**Time:** 2026-12-30 22:04 -05:00

★ START HERE: save and publish FFP Test on Alan's go; done when it shows a newer version than 307, the Shop there has pages again, and the code that is on gives its gift to a real account.

> A checkpoint, not a stop. Read on demand: AGENTS.md, this file, [creator codes](../../docs/systems/economy-and-shop.md#creator-codes).

## STATE
- HEAD: this commit on `main`, pushed by the hook. Tests: 1,282 pass, 2 known failures (`Shapecast`; the film-bot test, which passes alone). `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test live = 307 (Alan published it, 21:20): course and chest fixes in, **whole Shop blank for everyone**. Its Studio (id 50c92308-536e-4e74-b2b4-781f00899e08) has the mend, the codes and the 2x pass fix; in Edit, unmuted, phone view off, NOT saved. Public game = 2516, without any of this; its Shop is fine.
- Live settings: key `codes` published in the public game and FFP Test, 2026-12-30 22:01. Names and which is on: the git-ignored `private/creators/roblox-accounts.md`.
- Cost: no agents, about eight short muted Plays.

## NEXT ACTION + PLAN
1. Save + publish FFP Test (his go). 2. Try the code there. 3. The public game (his go; its place needs the 16 hangars switched to solid). 4. Then the first creator can post.
5. The 2x pass free try: one real try, then the Creator Hub switch (his go).
- Holds: as in [the bug-check checkpoint](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- One creator code per player, ever: [decision](../../docs/decisions/2026-12-30-one-creator-code-per-player.md).
- The used code sits in the save's optional `extensions`, so a server on an older version still reads the save.
- A code set to `false` answers "This code isn't on right now."

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; no code name or creator's name in the repo; never commit other sessions' edits.

## CARRY NOTES / GOTCHAS
- The three weeks (data store `CreatorCodes`) run only live; so far checked by tests alone.
- Alan, testers and creators don't start a code's weeks and aren't counted.
- Studio's own tools may not write live settings (no permission); it was done on the Creator Hub page.
- Still asked of Alan: the Marksman (level 5) carries two Paperclips: keep?

## WHAT SHIPPED / OTHER QUEUED
- This commit (codes, Codes button, blank Shop). Before it: b9da7873d (2x pass free try), 3395b332b (ending plane, hidden chest).

## KNOWLEDGE UPDATED
- Economy, menus, plan, decision note, lesson, STATE. `check_docs.py` OK.

## POINTERS
- `src/server/Codes.luau`, `HangarService:useCode`, `ProfileService` op `codeGift`, `ShopScreen` `codesPage`, `MenuBoard`.
