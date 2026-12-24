# HANDOFF: 2026-12-24: the Crash Course rebuilt after Alan flew it; calm camera for everybody; lessons pay

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,tests,docs,state,.planning/crash-course
**Time:** 2026-12-24 16:15 -05:00

★ START HERE: get Alan's notes on the rebuilt Crash Course (Tutorials > Crash Course in Studio, then his phone after he publishes FFP Test) and fix what he names. Done = he approves it, then the old binder is deleted on his word.

> Read on demand: AGENTS.md; [his rulings](../../docs/decisions/2026-12-24-calm-camera-for-everybody.md); [what was played](../../docs/playtests/2026-12-24-the-crash-course-again.md); [tutorial](../../docs/systems/tutorial.md).

## STATE
- main: the commit of this file. Tests: 1,233 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Neither has any of this.
- Both Studio windows' edit copies hold everything (compared, 0 different). No place was saved. FFP Test's test switches and phone size are cleared.
- Cost since the last handoff: no agents, no Codex, no uploads; about ten muted Studio Plays on Alan's go.

## NEXT ACTION + PLAN
1. Alan plays; fix his notes.
2. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: a Play while he is at the PC (given for checking the Crash Course), publishing, uploads, place saves, money, ads, account or page changes, more bot matches.

## DECISIONS & WHY
- 1,000 Paper once each for Flight School, Combat School, Hangar Tour; the Crash Course keeps its chest, the Range pays nothing. My reading of "each one done"; his to change. Skipped steps still count as finished.
- 70 degrees is the limit for everybody on the server, also with Legacy camera, so bots and people share one rule.
- The dark layer of the lessons' spotlight is its own screen (`TutorialDim`): Roblox drew the hole too wide on notched phones inside the notes' screen.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, first-sixty-seconds, say-when-a-checkpoint-is-written, play-runs-to-check-are-authorized.

## CARRY NOTES / GOTCHAS
- `DevAim` is a direction, not a place (testing.md). Studio ids change with every restart: read them from the list.
- Phone-size clicks by tool: x + 59, y as listed; the top bar (Menu) can't be clicked that way.
- Not proven: a real phone, a published game, a new player, Combat School's and the Hangar Tour's payment (same code as Flight School's), whether bots take fewer planes down with the new limit (3 in 70 s once; more matches need his go).
- After the next publish watch: offers "crash course", "Lesson - crash" steps, `PutBack`, `SettingChanged` "legacyCamera".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- This commit: all of the above. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- New decision and playtest note; tutorial, flight, bots, economy, menus, testing, STATE. Checker OK.

## POINTERS
- `CrashCourse`, `CrashOffer`, `Tutorial`, `TrainingCourse.floatOff`, `ProfileService` `lessonGift`, `ChaseView`; pictures `.planning/crash-course/rebuilt-2026-12-24.jpg`.
