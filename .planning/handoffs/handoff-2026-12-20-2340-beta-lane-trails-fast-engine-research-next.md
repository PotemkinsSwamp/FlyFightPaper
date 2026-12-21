# HANDOFF — 2026-12-20 — Beta lane: the big trails no longer slow the game; next, deep research into Roblox's engine and where the rest of our frames go

**Labels:** kind=product+infra · lane=beta-lane · branch=main · issues=none · areas=src/client/EffectThrift.luau, src/client/LegendaryTrailEffects.luau, src/client/MythicalTrailEffects.luau, src/client/RocketSmoke.luau, src/client/PlaneTrails.luau, tools/looks_check, docs/research, docs/systems/performance.md
**Time:** 2026-12-20 23:40 -05:00

★ START HERE: Alan wants to understand why our frame rate drops and how Roblox's engine works, before more fixes. **Break the problem down first: in a normal 12-plane match and in the worst room, name what each millisecond of a frame is spent on, with the proper terms.** Then find what others did about those same things, research the engine in depth, and come back with a ranked list of what would win frames in the whole game, not only the trails. Done when he has read, in plain words, (1) what the time goes on, measured, (2) what the terms mean, (3) the ranked list with expected gain, what it touches and whether the look stays identical.

> Read on demand: AGENTS.md → this file → [engine costs](../../docs/research/ENGINE-COSTS-2026-12-20.md) (what we already measured) → [performance](../../docs/systems/performance.md) → [60 is the floor](../../docs/decisions/2026-12-20-sixty-frames-is-the-floor.md). Skill: `roblox-optimization` (November's research, its `reference/` files); Studio's own skills `rbx-perf-profiling` and `rbx-scene-analysis`. Memories: busy-pc-breaks-play-tests, mute-studio-tests, studio-play-grabs-mouse, play-runs-to-check-are-authorized, no-quality-cuts-for-fps, big-workflows-cost, look-before-explaining.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, pushed through the GitHub hook (the Steam lane commits here too). `git log --oneline -5`.
- Tests 1,099 passed, 0 failed (23:33). Re-run: in `D:/FlyFightSteam` delete `build/tests.log`, then `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` (28 s; not while a `FlyFight.exe` runs: that is the Steam session's own test).
- **Live is 2340** (save 26: never roll back). `python tools/place_versions.py`. In First Fold's code, **not published**: the phone bars under the plane and tonight's trails.
- Studio: First Fold in Edit, Rojo serving and connected, DevMute off, nothing of mine left in the place.
- Cost this session: 2 web-reading helpers (Sonnet-class, about 50k tokens each), no Codex or Astra, 5 muted Plays, about 25 editor benches, 1 h 30 min; context about 62%.

## NEXT ACTION + PLAN
1. **The research above.** What we know, so it isn't found again:
   - **The processor is the limit, not the graphics card.** Normal room: 7.1 to 8.8 ms a frame, of which 5.4 to 6.8 ms is the processor preparing the drawing (`Stats.RenderCPUFrameTime`), graphics card 2.3, physics 0.7, our Heartbeat scripts 0.25. Terms to start from: CPU-bound, render thread, draw calls, instancing, FastCluster rebuilds, overdraw, frame budget.
   - **Even normal looks draw 1,630 to 1,680 batches a frame (draw calls); our own bar is under 1,000.** Triangles 0.62 to 0.66 M (bar 1 M). November's audit: almost nothing in the town is reused (924 of 983 colour pictures used once), so nearly every piece is its own draw call. The likeliest big win outside the trails; not proven.
   - The worst room is still 46: all 12 in the Dragon and Pixel Burst (22 ms). The Dragon alone on all 12 was 114 a second, Pixel Burst alone 70. Nobody has looked at that frame with the MicroProfiler (Roblox's own tool that names every job in a frame; readable from script with LibMP). That is the first measurement to make.
   - **Studio runs the server and the player's game on one PC** (server frames 6 to 9 ms), so a real player's game may be faster than our numbers. Check on the live game.
   - **The live game already records each player's frame rate, worst second and device in every match** (`src/server/MatchRecord.luau`, `fps` and `low`; `read_matches.py`). Real phones, for free: read it early.
   - Roblox's engine code is private; only Luau, its script language, is public. The research is docs, staff posts, release notes, talks, the MicroProfiler's list of job names, Luau's source, and others' measured work. Say so to Alan.
   - He asked for "everything we can find": say the cost first if it needs more than a few helpers. Stop when new sources only repeat known answers.
2. Then his yes on the ranked list, and the fixes, best first.
3. Then the rest of the roadmap's what's-left: his publish; a live test with a second person; the last 12 of 64 telemetry records and the `PutBack` records; his owed looks; the old skin-count rows; going public.

**Waiting on Alan, asked tonight, not answered:** do the trails look and move right in flight (Dev menu, Trail; near and far), and his publish of them with the phone bars; then one match on his phone.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **60 is the floor, in the worst room too, and speed work starts now** ([decision](../../docs/decisions/2026-12-20-sixty-frames-is-the-floor.md)); November's "wait until the content is done" is replaced.
- Fixed the shared method, not one trail at a time (his word: "why don't we just fix the way it's done?"): `EffectThrift.luau` and `Effects.due`.
- Your own trail and any within 60 studs redraw every frame; the rest share about two redraws a frame and ride along with their plane. My numbers, his eyes still to judge.
- Shard Dust's mist is one mesh, not 800 picture cards; the cards remain as the fallback when a phone has no room for a mesh.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; never trade looks for frame rate; commit by exact path; plain words for Alan.

## CARRY NOTES / GOTCHAS
- Frame-rate runs: Studio in front, `tools/keep_screen_awake.ps1` in the background, no `FlyFight.exe` running, tell Alan to stay off the mouse and when it is over. Studio now draws up to 240 a second (every run before tonight was held at 60).
- The looks-check plans `baseline` and `worst` are in `tools/looks_check/server_plan.lua`; the editor benches in `.planning/trail-bench/` (README there) need no Play.
- `ZEUS CAST` (screen casting) and Discord run on his PC; both small.
- STATE.md is still ~64 KB (rule: under 60 lines); a rewrite is its own job.

## WHAT SHIPPED / OTHER QUEUED
- `68489c9d5` The two 12-plane frame-rate runs: a normal room 130 a second, all in Dragon and Pixel Burst 11, three heavy trails 55
- `b0fc90de7` The big trails no longer slow the game: three heavy trails in a room 119 (was 55), all 12 in the worst 46 (was 11)
- this handoff's commit (decision, lessons, benches, roadmap, STATE, LATEST)
- Steam lane, by its own session: `01659ab` in `D:/FlyFightSteam` (its engine tells batched colours apart, which our trails now need).

## KNOWLEDGE UPDATED
- docs/research/ENGINE-COSTS-2026-12-20.md (new), docs/decisions/2026-12-20-sixty-frames-is-the-floor.md (new) and the November note marked replaced, docs/systems/performance.md, docs/systems/planes-and-hangar.md (code table), docs/workshop/lessons.md ("Making an effect faster"), docs/workshop/tools.md, docs/plan/BETA-ROADMAP.md item 20, docs/HOME.md, STATE beta bullet, the `roblox-optimization` skill's Luau page. Checker: docs OK.

## POINTERS
- `.planning/trails-before-after.jpg` (six trails, old above new); Roblox's [Improve performance](https://create.roblox.com/docs/performance-optimization/improve) and [EditableMesh batching](https://devforum.roblox.com/t/full-release-editablemesh-batching-apis-parallel-queries/4779401); [optimization research 2026-11-13](../../docs/research/OPTIMIZATION-RESEARCH-2026-11-13.md).
