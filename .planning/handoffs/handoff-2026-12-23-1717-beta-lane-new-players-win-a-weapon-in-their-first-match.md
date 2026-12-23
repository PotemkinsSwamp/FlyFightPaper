# HANDOFF: 2026-12-23: new players win a weapon in their first match, in both Studio windows; Alan tries it and publishes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,docs,tests
**Time:** 2026-12-23 17:17 -05:00

★ START HERE: hear what Alan found with Dev > Account > "Brand-new player (test)", fix it, then he publishes First Fold (he presses it). The live version 2441 hides the planes, so soon is better. Done = `python tools/place_versions.py 132768925825316` shows a save newer than 2441 and one live match record reads well.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [the first loop](../../docs/plan/FIRST-LOOP-PLAN.md).

## STATE
- main, on GitHub: `426d6012b` and the commit of this file. Tests: 1,204 passed, 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2441, FFP Test 79; neither has any of this. Both Studio windows do: 262 code files compared, none different; both in Edit.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Alan tries: the brand-new player (bar, drop-down, Put it on, the arrows); the stall once more after flying; Menu > Go to menu, then Play. Then he publishes.
- About 100 new players later: second gun or plane (7% on 2441), still there at 2 and 3 minutes (56% and 43%). If those don't move, the loop isn't why they leave.
- Then his pick from what is left: hit sounds and tearing (his ear, uploads), Stubby Crayon bots, the one-tap question, more frames on weak devices. Beside it: light mode (about 20 slow players, then `COIN` in `LightMode.luau` to false); the ad's count 2026-12-25. He can't work on 2026-12-24.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: chest first, "Try a different plane!" from the second time down, the arrow at the mechanic stays; a bar after the first takedown; a small drop-down at the moment something is unlocked; the hangar shown.
- The records differ from his guess: 89 of 107 went down, only 38 of those had a takedown first. The rule works either way; he was told.
- Mine, for him to reverse: the weapon is a button beside Launch, not a pop-up of its own (only 21 to 29 of 107 had a time down to spare); the drop-down comes for every player at every level that gives something.
- Mine: "Put it on" changes the loadout they have selected and keeps the plane as full as it goes (`Catalog:withWeapon`); the Point Popper takes one Pellet Gun's place.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, help-notes-dont-move-the-screen, commit-by-exact-path, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- Checked in the hidden PC version at PC and phone shape, Put it on with a real click. Not seen: Studio Play, a real phone, the mechanic's arrow with the new words (that version has no mechanic).
- The hidden PC version draws at 1280 wide but reports 2177 by 812: override `ScreenFit.view` there or corner notes sit off the screen.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `426d6012b` the loop. Queued: the open list's rest (roadmap).

## KNOWLEDGE UPDATED
- first-loop plan, tutorial, menus-and-hud, roadmap row 39, HOME, STATE. Checker OK.

## POINTERS
- `UnlockMoment.luau` (`prize`, `nextWeapon`), `MatchNotices.unlock`, `QuickLaunch.luau`, `FirstVisit.luau` (`goal`, steps `gun`, `custom`), `FlightService:sooner`, [picture](../first-loop-built.jpg).
