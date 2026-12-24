# HANDOFF: 2026-12-24: new players are led by one lit thing at a time, and a vanishing cursor is reproduced and fixed; next, Alan tries both on FFP Test

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,docs,tests
**Time:** 2026-12-24 01:15 -05:00

★ START HERE: Alan publishes FFP Test and plays a first match there as a new player; fix what he finds. Done = his yes, then First Fold published by him and `python tools/place_versions.py 132768925825316` above 2448.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [one lit thing](../../docs/decisions/2026-12-24-one-lit-thing.md); [the cursor](../../docs/decisions/2026-12-24-shorter-matches-and-the-cursor.md).

## STATE
- main, on GitHub: `9dd46e4a5`, `433f7dd22` and the commit of this file. Tests: 1,215 passed; 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2448, FFP Test 79; neither has anything built since. Both Studio windows do: 263 code files compared, none different; both in Edit when pushed. No place was saved.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- After his publish: one match record read, STATE "Live now". At about 100 new players: still there at 5 minutes (28% before), a second match (10% before), and "unlock card", "bench gun", "bench plane" seen against tapped.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: "Yeah, build it and try to figure out that cursor bug."
- Mine, for him to reverse: a finished first match always reaches level 2 (else about a third would find an empty bench); the "What next?" card is gone; the welcome chest shows only at the first match's end (still saved at the first takedown); the mode vote waits while one thing is lit.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, display-things-move-calmly, hangar-things-are-real-parts, studio-play-is-shared.

## CARRY NOTES / GOTCHAS
- Played end to end in the hidden PC version only, at 1280x720 and a phone's shape with the phone layout; the clicks were a mouse's. The bench in the real hangar was looked at in Studio Edit. Not seen in a Roblox Play or on a real phone.
- The hidden version: a new player's match needs a real tap on the plane first (else the first match isn't counted as one), and a phone window no shorter than 540 (smaller, and clicks land wrong).
- The cursor: reproduced with the old rule (menu open in flight, another note closes, the cursor goes). Whether it is what that player had is not known.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `9dd46e4a5` one lit thing (unlock card, workbench, bolting; pop-ups and arrows out); `433f7dd22` the cursor. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest (roadmap).

## KNOWLEDGE UPDATED
- New decision note; the cursor added to today's other one; tutorial, economy, flight, menus, sound pages; first-loop plan marked replaced; STATE. Checker OK.

## POINTERS
- `HangarBench`, `UnlockCard`, `FirstVisit` (`bench`, `taken`, `ready`), `HangarWalls` (`take`, `cut`), `FlightService:home`, `HangarService` `bolt`, `RoundRuntime:queueSettlement`, `Overlay`, `FlightController` `busy`.
