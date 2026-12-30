# HANDOFF — 2026-12-30 — Slow phones come first: a five-step plan agreed, nothing built

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=docs/plan, docs/playtests, docs/systems, src/client (to come)
**Time:** 2026-12-30 16:10 -05:00

★ START HERE: Alan's go to start building the [slow phones plan](../../docs/plan/SLOW-PHONES-PLAN.md); then steps 1 and 5. Done = low mode's hidden town no longer costs a frame anything we can measure, planes crash exactly where they see a wall, and the switch stutters no more than today.

> Read on demand: CLAUDE.md, this file, the plan. The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD: this record's commit on main, pushed. No game code changed since `f0dfee235`; tests then: 1,274 passed, 2 failed (Shapecast, known; film bots, now and then). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 265 saved. It still holds all four small maps; the parked ones leave with the next code push. Public game: 2516, untouched.
- Studio (FFP Test window) is in Edit, `DevMute` and `DevSlow` cleared. Hidden PC version stopped. Cost: one small web reader (53,000 tokens); the session itself is at about 400,000.

## NEXT ACTION + PLAN
1. Slow phones, five steps. 2. Crash Course in Fan Circle, the map put up over several frames, landing tested. 3. Beginner rooms of at most 6. 4. The slow heal. Then the 0.5 update.
- HOLDS, his go each: publishing (say which game), a Play while he is at the PC, uploads, page or account changes, spending, bot matches, numbers beyond the decision pages. "Don't build anything yet" was his last word on building.

## DECISIONS & WHY (this session)
- Maps approved; three of the four parked for the 0.5 update (`.planning/mini-town/duel-maps.luau`), Fan Circle stays for the Crash Course.
- Low mode's winners' scene keeps the simple town; the winners stay whole.
- Physics dropped from the plan: on the PC it runs beside the frame, and the phone records fit that.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder. He wants talk answered fast, before any file work.

## CARRY NOTES / GOTCHAS
- **The record's `ours` is not all our scripts:** `RenderStepped` and `PreRender` connections run after the last bound step. Real share on slow phones is about a quarter of the frame.
- `RenderCPUFrameTime` holds the wait for the graphics chip and not our scripts.
- Resting things in Play to see their cost: take turns before/after, 14 rounds or more, a "nothing" row, a still camera, and stop before the match ends (one run past the end was worthless: the winners' scene changes the room).
- `LightMode` gives the real town back for the winners' scene (`Light.scene`); `WinnersCutscene` `hideForShot` fades single buildings, which the merged copy can't.
- `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `37ac20ca8`, `58860cd74`, `64e8908fb` (the phone numbers and the recording), this record's commit. Queued: his phone checks of 257, step 5 of the [after-the-first-match plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports, the duel glow (unanswered).

## KNOWLEDGE UPDATED
- New: the plan page. Updated: roadmap (order and row 45), HOME, [what slows the slow phones](../../docs/playtests/2026-12-30-what-slows-the-slow-phones.md), performance. Checker: run by the commit hook.

## POINTERS
- `src/client/LightMode.luau`, `config/light-town.json`, `tools/studio/light_town.lua` (builds the copy), `src/client/Report.luau`, `src/client/WinnersCutscene.luau`.
