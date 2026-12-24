# HANDOFF: 2026-12-24: Alan's five wishes after the Crash Course: hangar sign, Auto graphics, the pipe, three gun steps, Crazy Camera Flight

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,tests,tools,docs,state
**Time:** 2026-12-24 17:06 -05:00

★ START HERE: get Alan's word on the five wishes (a match for the sign, the Crash Course flown the wrong way on purpose, his phone once he publishes FFP Test) and fix what he names. Done = he approves them, then the old binder is deleted on his word.

> Read on demand: AGENTS.md; [his rulings](../../docs/decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md); [what was played](../../docs/playtests/2026-12-24-the-lost-pilot-and-the-gun-spots.md); [tutorial](../../docs/systems/tutorial.md); [performance](../../docs/systems/performance.md).

## STATE
- main: the commit before this file. Tests: 1,236 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Neither has any of this.
- Both Studio windows' edit copies hold everything (271 files compared, 0 different). No place was saved. Test switches and phone size are cleared.
- Cost since the last handoff: no agents, no Codex, no uploads; about eight muted Studio Plays on Alan's go.

## NEXT ACTION + PLAN
1. Alan plays; fix his notes.
2. After the next publish: `python tools/read_matches.py`, frame rates by `light.cpu`; move `WEAK` in `LightMode` to where phones really are slow.
3. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: a Play while he is at the PC (given for checking this work), publishing, uploads, place saves, money, ads, account or page changes, more bot matches.

## DECISIONS & WHY
- Roblox tells a game nothing about the phone, so a short sum timed at the start decides (`Light.weak`, 1.75 ms, about an iPhone XR by published scores; not measured on real phones).
- Old quality picks are read no more (his "everyone should be set to auto"); `quality` stays in the save because servers still running the old version need it.
- PCs go light only when slow in the air: 21 of 26 slow-looking PCs flew fine.
- The pipe turns the aim, never the plane by force, and stays on until the target changes, so it can't flicker.
- The three gun steps use a practice plane on a Range build nobody has touched, so no player's own build is overwritten.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, bots-see-what-a-player-sees, say-when-a-checkpoint-is-written, play-runs-to-check-are-authorized.

## CARRY NOTES / GOTCHAS
- `DevAim` pins the aim every frame, so the pipe can't work against it: use `DevStick` or nothing. `DevSlow` in Edit = a slow phone (testing.md).
- A BillboardGui made for the sign never drew; it is a ScreenGui that follows the hangar's place.
- On a notched phone measure places from the sheet itself, not from the view's width (`Hangar`, Fly and Undo).
- Not proven: a real phone, a published game, the slow-phone cut-off, the pipe in Combat School and the Hangar Tour's Range steps.
- After the next publish watch: `PutBack`, `SettingChanged` "graphics" and "legacyCamera", offers "crash course", "Lesson - crash" steps (16 now), `light.cpu`.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- The commit before this one: all of the above. Queued: missions turning over at the player's own midnight (asked, not answered); a smoother stick on phones; the open list's rest.

## KNOWLEDGE UPDATED
- New decision and playtest note; tutorial, flight, menus, performance, testing, STATE. Checker OK.

## POINTERS
- `HomeSign`, `LightMode`, `Options`, `FlightRules.herd`, `Tutorial` (herd), `CrashCourse` (fit, addGun, swapGun, oneMore); pictures `.planning/crash-course/home-sign-auto-pipe-guns-2026-12-24.jpg`.
