# HANDOFF: 2026-12-24: the new hangar and the new tutorial are both built; Alan's play is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,docs,state,.planning/crash-course
**Time:** 2026-12-24 07:58 -05:00

★ START HERE: get Alan's notes from playing the Crash Course, the new Customize board and the Hangar Tour (FFP Test after his publish, PC and phone), and fix what he names. Done = he approves them, then the old binder is deleted.

> Read on demand: AGENTS.md; [tutorial](../../docs/systems/tutorial.md); [planes and hangar](../../docs/systems/planes-and-hangar.md); the handoff before this one for the Crash Course's decisions.

## STATE
- main: the commit of this file. Tests: 1,231 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Neither has the Crash Course, the new board or the white-plane fix.
- Both Studio windows' edit copies hold everything (compared, 0 different). No place was saved.
- Cost since the last handoff: no agents, no Codex, no uploads, no Studio Play.

## NEXT ACTION + PLAN
1. Alan plays; fix his notes.
2. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- The tour lost its Select and Save steps: on the board one tap puts a part on, and Test in Range saves.
- The easel's stat rows have light areas on the parts page too (`HangarStage`), so the Weight step can point at them.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, first-sixty-seconds, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- Not proven: any of it by a person, in a real Studio Play or on a real phone.
- Not proven: tapping a Crash Course setting note while flying. In the hidden copy those clicks did nothing in flight and worked when not flying; the held mouse is the likely cause, not confirmed. The T key was tried on one setting and worked both ways.
- The Hangar Tour's first four steps were skipped in the last run and its last step's shooting wasn't played; their code didn't change.
- The offer for somebody who left their first match early was not played, nor was holding Skip to leave the whole course.
- After the next publish watch: offers "crash course", "Lesson - crash" steps, `PutBack`, `SettingChanged` "calmCamera".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `8af0aaff5` the Crash Course; `8d2704f03` its checkpoint; this commit: the Hangar Tour on the board. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Tutorial, planes and hangar, the plan, STATE. Checker OK.

## POINTERS
- `Lessons.hangar` in `TutorialLessons.luau`; pictures `.planning/crash-course/`.
