# HANDOFF: 2026-12-24: the Crash Course is fixed and played through in real Studio; Alan's look is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,docs,state,.planning/crash-course
**Time:** 2026-12-24 08:55 -05:00

★ START HERE: get Alan's notes on the Crash Course (Studio, then his phone after he publishes FFP Test), the new Customize board and the Hangar Tour, and fix what he names. Done = he approves them, then the old binder is deleted.

> Read on demand: AGENTS.md; [the playtest note](../../docs/playtests/2026-12-24-the-crash-course-in-real-studio.md); [tutorial](../../docs/systems/tutorial.md).

## STATE
- main: the commit of this file. Tests: 1,231 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Neither has the Crash Course, the new board, the white-plane fix or the no-plane fix.
- Both Studio windows' edit copies hold everything (compared, 0 different). No place was saved. FFP Test's test switches are cleared.
- Cost since the last handoff: no agents, no Codex, no uploads; about six muted Studio Plays on Alan's go.

## NEXT ACTION + PLAN
1. Alan plays; fix his notes.
2. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- The course flies at 50 to 70% speed (`SLOW` in `CrashCourse`); Alan: too fast. His to judge.
- A player who gets no desk as a match starts is queued (`RoundRuntime:queueJoin`), the same way as a mid-match joiner.
- The Range's signs are hidden only in the course (`RangeBoard`), the Range itself is unchanged.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, first-sixty-seconds, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- The hidden running copy stacks Global screens differently from Roblox (its `Boxes.cs`, not fixed): look at such screens in real Studio.
- Not proven: a real phone, a published game (the course's own room there), a new player, the offer for early leavers, the Hangar Tour past step 1 in real Studio.
- After the course a player can land in the break between matches and wait up to about 45 s without a plane; not changed.
- After the next publish watch: offers "crash course", "Lesson - crash" steps, `PutBack`, `SettingChanged` "calmCamera".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- This commit: the ten fixes. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Playtest note, tutorial, bots, lessons, STATE. Checker OK.

## POINTERS
- `CrashCourse`, `Tutorial`, `RangeBoard`, `HangarWalls`, `RoundRuntime`; pictures `.planning/crash-course/`.
