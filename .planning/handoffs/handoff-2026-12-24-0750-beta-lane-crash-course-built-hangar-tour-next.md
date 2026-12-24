# HANDOFF: 2026-12-24: the Crash Course is built; next, the Hangar Tour's steps on the new board

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,tests,docs,.planning/crash-course
**Time:** 2026-12-24 07:50 -05:00

★ START HERE: redo the Hangar Tour's steps (`Lessons.hangar` in `src/client/TutorialLessons.luau`) on the new Customize board; it still opens the old binder. Done = every step can be finished on PC and phone sizes with the new board on, and `onBoard()` in `Hangar.luau` no longer needs a list of lessons.

> Read on demand: AGENTS.md; [tutorial](../../docs/systems/tutorial.md) (the Crash Course is at the top); [planes and hangar](../../docs/systems/planes-and-hangar.md).

## STATE
- main: the commit of this file. Tests: 1,231 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Neither has the Crash Course, the new board or the white-plane fix.
- Built, not published: all of those, the Calm camera setting, and Repair waiting its turn. Both Studio windows' edit copies hold it all (269 files compared, 0 different). No place was saved.
- Cost since the last handoff: no agents, no Codex, no uploads, no Studio Play.

## NEXT ACTION + PLAN
1. The Hangar Tour on the new board.
2. Alan plays the Crash Course (Training > Crash Course) and compares the board with the binder (Dev > Account > "Customize"); on his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- Two lesson keys, one course: `crash` in the air, `crash2` on the Range's stage, because the server gives each lesson its own plane and place. Steps are counted as one, 1 to 7.
- The hangar walk calls the board's own taps (`Hangar.tour.api`), so it can't show an old hangar.
- Players press Repair themselves in step 4, as in a match; it presses itself after 10 s.
- "Keep fighting" is saved and the offer never returns by itself: a small tag beside Training instead (Alan's plan).
- The chest is paid by its own save step (`crashChest`); a client can't tick `lessons.crash`.
- The course has its own slim torn strip for words: the lessons' yellow note is a sticky note, which Alan doesn't want on new pieces.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, text-fits-its-box, first-sixty-seconds, say-when-a-checkpoint-is-written.
- Alan asked for faster work (2026-12-24): several fixes per restart, sizes checked at once, shown sooner.

## CARRY NOTES / GOTCHAS
- Not proven: the course flown by a person, in a real Studio Play, on a real phone, or through the live move into the private room; whether it is fun; its real length for a beginner (the test pilot took about a minute and a half).
- Not proven: tapping a setting note with a real finger. In the hidden copy a click while flying is lost because the flying mouse is pulled to the middle; the T key works and Skip has always worked by touch.
- The offer for somebody who left their first match early is written but was not played.
- Robux price on the offer is Roblox's live price; the hidden copy shows the list price, 150.
- `tools/studio_push.py` can't make a new script: create the empty ModuleScript first.
- After the next publish watch: offers "crash course" seen / tapped / no, "Lesson - crash" steps, `PutBack`, `SettingChanged` "calmCamera".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `fb97fe20d` the new Customize board; `8af0aaff5` the Crash Course. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Tutorial, desks and service, the decision, the plan, STATE. Checker OK.

## POINTERS
- `CrashCourse` (steps, guns, walk, setting notes), `CrashOffer`, `Tutorial` (`live`, `thenKey`, `prize`, `ctx.arrow`), `RoundRuntime` (`balloon`, `fanBalloons`, lesson commands), `TrainingCourse.BALLOONS`; pictures `.planning/crash-course/built-2026-12-24.jpg`.
