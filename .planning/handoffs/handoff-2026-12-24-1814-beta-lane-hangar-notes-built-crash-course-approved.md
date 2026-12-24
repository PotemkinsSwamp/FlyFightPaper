# HANDOFF: 2026-12-24: his hangar notes are built, the lessons' pipe is a gentle nudge, speed effects back for everybody, the test clock right, bots that ram without thinking on the list

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,tests,tools,docs,state
**Time:** 2026-12-24 18:14 -05:00

★ START HERE: write the short how-it-works note for bots that decide by their health whether to ram or break off (row 21 of [the open list](../../docs/plan/BETA-ROADMAP.md)) for Alan's yes, and take his notes on the five wishes and the speed effects. Done = his yes to the note, or his notes fixed.

> Read on demand: AGENTS.md; [his rulings](../../docs/decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md); [what was played](../../docs/playtests/2026-12-24-the-lost-pilot-and-the-gun-spots.md); [tutorial](../../docs/systems/tutorial.md); [performance](../../docs/systems/performance.md).

## STATE
- main: the commit before this file. Tests: 1,238 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Neither has any of this.
- Both Studio windows' edit copies hold everything (272 files compared, 0 different). No place was saved. Test switches and phone size are cleared.
- Cost since the last handoff: no agents, no Codex, no uploads; five muted Studio Plays (PC and phone size) on Alan's go.

## NEXT ACTION + PLAN
1. The note for bots and ramming (weaker breaks off early, stronger may hold, character decides close ones); build after his yes; bot matches need his go.
2. Alan plays; fix his notes.
3. After the next publish: `python tools/read_matches.py`, frame rates by `light.cpu`; move `WEAK` in `LightMode` to where phones really are slow.
4. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: a Play while he is at the PC (given for checking this work), publishing, uploads, place saves, money, ads, account or page changes, more bot matches.

## DECISIONS & WHY
- [His hangar notes](../../docs/decisions/2026-12-24-customize-in-the-showroom.md): plane in the middle, stays 10 s where turned, wheel stays put, Guns clicks stay on Guns, All off always there. The dead All off and the leftover eraser were the other test account's plane still held by the open hangar (`Hangar.update`, `BuilderModel:update`).
- The Crash Course is approved: "the tutorial in the crash course is good now" (Alan, 2026-12-24).
- [The pipe is a nudge](../../docs/decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md) (his words at the end of the page): points the nose back, the hand wins, lets go when facing the way. The speed bolt step now keeps one bolt as its target; it used to switch to the nearest as the plane turned. Checked with a scripted thumb only.
- [The speed effects](../../docs/decisions/2026-12-24-the-speed-effects-come-back.md): air lines and the widening view (72 to 84) are everybody's again; shake, loops and tipping stay with Crazy Camera Flight. Bots see through the wider view too. The widening is the first to go if testers feel sick.
- His clock that went from 2 to 4 minutes: a 6-minute match kept running when the Dev menu made the room a beginner room. `Match:shorten` cuts it. Live is fine: 661 of 661 finished beginner matches on 2478 ran 3:00.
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
- The commit before this one: the hangar notes; `efd497905`: the nudge; `843dbeefc`: the speed effects, the clock, the backlog row; `a3284aac9`: the five wishes. Queued: missions turning over at the player's own midnight (asked, not answered); a smoother stick on phones; the open list's rest.

## KNOWLEDGE UPDATED
- New decision note, playtest note grown, flight, open list, STATE. Checker OK.

## POINTERS
- `HomeSign`, `LightMode`, `Options`, `FlightRules.herd`, `Tutorial` (herd), `CrashCourse` (fit, addGun, swapGun, oneMore); pictures `.planning/crash-course/home-sign-auto-pipe-guns-2026-12-24.jpg`.
