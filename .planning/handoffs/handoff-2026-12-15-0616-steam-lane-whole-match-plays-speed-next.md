# HANDOFF — 2026-12-15 — Steam: a whole match plays to its end in Unity; speed next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 06:16 -05:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things (Alan: "keep working. Don't stop"). Next: put the server side on its own processor core; done when a 12-plane match needs under 10 ms of work per frame in `build/bench.sh` (seeds 2 and 7) and the 957 tests pass.

> Read on demand: `D:\FlyFightSteam\README.md` (every command), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands). Memories: one-studio-per-cloud-place, studio-not-drawing, work-from-first-fold-place.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only) `9b6266c`. Confirm: `git log --oneline -3` in each.
- Rule tests in the built game: 957 pass, 0 fail (before the last drawing change). Re-run: `python tools/run_tests.py` (15 s).
- Speed: `SEED=2 sh build/bench.sh` (heavy trails) 24 ms, `SEED=7` 14 ms per frame, drawing not counted. Measured on a Ryzen 9800X3D, about the fastest gaming PC there is; a usual one takes twice as long.
- Memory about 3.4 GB, not looked at yet.
- Studio: mine are SteamExport (PID 31892) and SteamLook (42068), unsaved scratch windows. 50104 is First Fold. Others' windows: leave.
- Cost since the last handoff: no helpers, no Codex. One Opus session, compacted once.

## NEXT ACTION + PLAN
1. Server side on its own core: a second Luau machine, changes passed as bytes at the end of each frame (an online server would send the same bytes). `engine/net.luau` `Net.replicate` is the place.
2. Screens not looked at: gift calendar, pause, report card, practice range, lessons, chest opening; match modes (Team, Control).
3. A real window with real mouse, keys, controller; smallest window (640×360 breaks `DeskHangar:114`); loading screen.
4. Take the live place again when First Fold is in Edit (`tools/take_place.py`), with its fourteen "FFP" materials.
5. Memory. 6. Sounds by Alan's ear. 7. Then the realistic outside and classroom: one picture to Alan first.
- **Holds (his go):** money, accounts, the Roblox place or its saves, publishing, GitHub for the Steam folder, downloads, anything about Windows' protections.

## DECISIONS & WHY
- Alan, 2026-12-15: outside the windows and the classroom may look realistic now; the toy town stays toys. After the copy works, a picture first ([note](../../docs/decisions/2026-12-15-steam-realistic-outside-the-toys.md)).
- Robux buying and the Roblox group are switched off in the pack only (`DIFFERENT` in `tools/make_pack.py`); the tests still check the game's own files unchanged.
- Our Luau library runs scripts line by line: it has no machine-code maker, and Windows blocks one we would build ourselves. A signed build could have it later (about twice as fast).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; commit by exact path; plain words for Alan; no purchases, accounts or publishing.

## CARRY NOTES / GOTCHAS
- Test matches differ in weight by which trails the bots wear: compare speed only with the same `SEED`.
- Studio doesn't draw while Alan's screen sleeps: `build/compare.sh NAME` wakes it for the minute it needs, then stops.
- "host.commit: NullReference" once at the very end of a run is harmless. "Look rotation viewing vector is zero" once per launch: not looked at.
- Seen, not fixed: jeans poke over the sweater on one student, double glasses ring on another, collars half buried, hangar stripes without white between the red.
- `tests/layout.sh` not re-run since the change that brings re-added screen pieces to the front.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `9cbc9e8` our own room things, `0d9ac94` README, `841ff14` screen order, no Robux, portraits, profiler, `0477306` faster shapes and collisions, `9b6266c` pictures and neon as in Studio. The students, emotes, throw and winners came in before those (`git log`).
- Queued: PreloadAsync waiting for pictures; choosing your own student; desk-player pictures.

## KNOWLEDGE UPDATED
- STEAM-PLAN (where the port stands), lessons (three: see-through mixing, rounding drift, mesh part pictures). Checker: see commit.

## POINTERS
- `.planning/steam-winners.jpg`, `.planning/steam-light-side-by-side.jpg`.
