# HANDOFF: 2026-12-24: matches are 6 minutes (3 for beginners) and Roblox's Shift Lock is off; next, new players led to the hangar without text, on Alan's yes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,config,docs,tests
**Time:** 2026-12-24 00:19 -05:00

★ START HERE: get Alan's answer on the no-text plan below (put to him in chat 2026-12-24), write it as a short plan page, build it. Done = a new player in the hidden PC version finishes a 3-minute match, is led to the new gun in the hangar and flies with it, with no arrow note on screen, and the tests pass.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [today's decisions and the numbers](../../docs/decisions/2026-12-24-shorter-matches-and-the-cursor.md); [first loop](../../docs/plan/FIRST-LOOP-PLAN.md).

## STATE
- main, on GitHub: `3debbdfa1` and the commit of this file. Tests: 1,213 passed; 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2448, FFP Test 79; neither has anything built since. Both Studio windows do: 262 code files compared, none different; both were in Edit when pushed.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- The plan put to him (nothing built): no pop-ups in the first match; after the podium and the chest, one "You unlocked" picture with one button to the hangar; there the gun itself waits on the workbench, lit and moving, the rest dimmer; a tap and the mechanic bolts it on; then the plane is the lit thing, tap and fly.
- Alan publishes FFP Test, tries, then First Fold. After it: `python tools/place_versions.py 132768925825316` above 2448, one match record read, STATE "Live now".
- At about 100 new players: still there at 5 minutes (28% now), a second match played (10% now).
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: 3 and 6 minutes; no gun changes in the air; no "pick a gun" screen; the notes may only go if something else leads people.
- Mine, for him to reverse: team targets 45 and 180 (were 60 and 240); a match pays its end bonus after a quarter of it flown; "in one match" missions ask about a quarter less.
- Beginner rooms still end after 3 to 5 matches, so about 15 minutes at most instead of 40. `most_matches` is also a limit the save checks: raising it makes saves an older server refuses.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories idea-in-words-before-concepts, commit-by-exact-path, say-when-a-checkpoint-is-written, studio-play-is-shared.

## CARRY NOTES / GOTCHAS
- The missing cursor was not reproduced (it needs a Roblox account with the Shift Lock setting on). The cause is read from Roblox's own scripts. If a player reports it again on the new version, look elsewhere.
- Seen running: the 6-minute clock, in the hidden PC version. The 3-minute one: unit test only; the room's class is set before anybody is let in. To see it: FFP Test, Dev > "Beginner bots", then the next match.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `3debbdfa1` match lengths and the cursor. Queued: the no-text plan; missions turning over at the player's own midnight (asked, not answered); the open list's rest (roadmap).

## KNOWLEDGE UPDATED
- New decision note, modes-and-scoring, STATE. Checker OK.

## POINTERS
- `MatchService:startRound`, `config/gameplay.json` `rounds`, `Bootstrap.server.luau` `markDev`, `FlightController` `busy`, `FirstVisit`, `QuickLaunch`, `TryPlanes`.
