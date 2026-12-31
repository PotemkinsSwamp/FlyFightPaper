# HANDOFF — 2026-12-30 — Alan's phone notes on FFP Test 295 are built; save, publish and the Crayon's level wait for him

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests/unit, docs
**Time:** 2026-12-30 20:35 -05:00

★ START HERE: ask for (or act on) his go to save and publish FFP Test with this evening's fixes, and his ruling on the unlock levels; done when his phone shows the new version and he has flown the course and a match end in slow mode.

> A checkpoint, not a stop: the session goes on. Read on demand: AGENTS.md, this file, [his notes and the causes](../../docs/playtests/2026-12-30-ffp-test-295-on-alans-phone.md).

## STATE
- HEAD: this commit on `main`, pushed by the hook. `git rev-parse --short HEAD`.
- Tests: 1,278 pass, 1 known failure (`Shapecast`, FlightService.spec). `cd D:/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test Studio (id 50c92308-536e-4e74-b2b4-781f00899e08): in Edit, all files pushed, DevMute cleared, simulator off, NOT saved. FFP Test live = 295, public game = 2516.
- Cost: no agents; about 1 hour, seven muted Plays.

## NEXT ACTION + PLAN
1. His go: save + publish FFP Test (File > Publish, never Publish As).
2. His ruling: Crayon 12 to 18, Bomber 8 to 18, Paperclip 9 to 11 (numbers in the playtest note). Then `config/catalog.json`, `python tools/generate_config.py`, tests, whoever owns a gun keeps it.
3. His second look on the phone, then the public game on his go (its place also needs the 16 hangars switched to solid).
- Holds: as in the [checkpoint before](handoff-2026-12-30-1934-beta-lane-bug-check-done.md).

## DECISIONS & WHY
- [The desk repairs by itself](../../docs/decisions/2026-12-30-the-desk-repairs-by-itself.md); any player hurt at the desk is mended, bots still ask for it (their launch waits for whole health).
- The dark of the winners' scene is a sheet on the screen during the glides, a curtain in the room only behind the winners: a fading piece of the plain town was drawn bright over a curtain in the room.
- The plain town leaves that shot building by building: half see-through, a merged building shows its pale inside.
- "Also in the menu: Hangar." is timed, not a task, so no "Done!" stands beside it.
- While `LessonDesk` is set only the mechanic and Customize answer at the desk.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: mute-studio-tests, click-check-like-a-player, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- Phone-size clicks: y = AbsolutePosition.Y + half (not the screenshot's y, which is 58 lower).
- Not testable here: a real phone; two people in one beginner room.
- `docs/plan/MARKETING-PLAN.md`, `docs/plan/REAL-OPPONENTS-PLAN.md` and the 0.5 decision page have other sessions' edits: never commit them.

## WHAT SHIPPED / OTHER QUEUED
- This commit: the seven notes. Queued: pending list of the checkpoint before.

## KNOWLEDGE UPDATED
- tutorial, desks-and-service, menus-and-hud, modes-and-scoring, two decision pages edited, one new; playtest note; three lessons; STATE. `check_docs.py` OK.

## POINTERS
- `src/client/CrashCourse.luau`, `CrashOffer.luau`, `BoosterMotion.luau`, `WinnersCutscene.luau`; `src/server/DeskService.luau`, `RoundRuntime.luau` (`finish`).
