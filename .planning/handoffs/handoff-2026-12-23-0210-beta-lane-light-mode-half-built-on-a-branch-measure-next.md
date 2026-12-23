# HANDOFF — 2026-12-23 — slow phones: light mode is half built on a branch and 39% faster in the easy case; two freezes and the close fight are next

**Labels:** kind=product+docs · lane=beta-lane · branch=light-mode · issues=none · areas=src/client/LightMode.luau, src/client/PlaneTrails.luau, config/light-town.json, tools/studio, docs/decisions
**Time:** 2026-12-23 02:10 -05:00

★ START HERE: finish measuring **light mode** (branch `light-mode`, off by default). One Play of about 4 minutes in FFP Test, with Alan's go and **on a quiet PC**: do the two freezes (1.4 and 2.0 s, in the first 30 s after switching on) come back, and what does a close fight of many planes cost? Done when no frame after switching on is over about 40 ms, and the close fight's numbers with it on and off are on the decision page.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the decision page](../../docs/decisions/2026-12-22-weak-devices-may-look-plainer.md) (his words, every number, what is built). Skill: roblox-optimization. Memories: busy-pc-breaks-play-tests, studio-play-grabs-mouse, mute-studio-tests, name-the-cause-first, built-work-goes-in-his-game.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit on main (pushed by the hook). **The code is on the local branch `light-mode`, five commits from `371ce9d32`, only on this PC:** a push of the branch was refused (it would send the full history; GitHub holds a snapshot). `git log --oneline main..light-mode`.
- **Live: version 2428, without any of this.** Another session builds [tonight's seven items](../../docs/plan/BETA-ROADMAP.md) on main for its own publish.
- Tests on the branch: 1,171 passed, 1 failed (Shapecast, the Steam engine's, known). `FFP_GAME=<a folder with the branch's files> python D:/FlyFightSteam/tools/run_tests.py`.
- Studio: FFP Test is in Edit, on main's code, nothing of mine left, mute off, graphics level back to 12 / 21.
- Cost: no helper agents; about 45 minutes; two Plays (about 10 minutes, his yes each); 15 free uploads (his yes, used up).

## NEXT ACTION + PLAN
1. **The Play** (above). Look at the processor first (`node` programs from another session filled it last time). Files into FFP Test: `git archive light-mode src config`, `generate_config.py`, then `tools/studio_push.py`; `LightMode` and `Generated.LightTown` are new there, so make the two empty ModuleScripts first. Switch it with the player attribute `DevLight`; `.planning/engine-research/light-play.lua` measures. Alan watched the last ones and says what he sees: ask him.
2. **Merge the branch into main** once that is clean and tonight's publish is out; ask before it goes near a publish. `docs/systems/performance.md` was changed on both sides: keep main's "Where it stands", the branch's Code row.
3. **Lighter trails up close** if the close fight is too slow (his word: a lighter version, still recognisably that trail; his eyes on it beside the real one).
4. **Sensing:** on under 50 frames in the first seconds of flying, or when Roblox draws less far than about 1,250 studs (`draw-distance-probe.lua`); back only with room to spare; the player's own choice in Settings wins. **Then the record:** frames before and after, how far Roblox draws, which steps are on; a coin flip for the first days. Unit tests for the rules.
5. **His look, then its own publish.** Ask who clicks.
6. **Dated:** 2026-12-23 his footage; 2026-12-25 the ad's count (30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes).

**Holds, his explicit go for each:** a Play while he is at the PC (each one), any recording on his PC, taking his screen or mouse, further uploads, publish (say which game), place saves by hand, account or page changes, spending or an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** yes to the 15 uploads and to both Plays; "there is HUGE frame drops everytime it has to load something in" (watching the first one).
- **Mine: a branch, not main.** `Bootstrap`, `PlaneDeaths` and `WinnersCutscene` now need `LightMode`, which needs new lines in the config: a publish of half of it would stop the game from starting.
- **Mine: every desk is its own piece,** real within 400 studs: baked into the town, the launch throw's doors opened inside a closed plain hangar.
- **Mine: a far plane's parts leave the world** (its `Appearance` goes to nil on this client), not just hidden: that is what was measured to save, and most of our scripts rest by themselves then. Its trail and gun copies wait instead of being destroyed.
- **Mine: big trails are kept between flights for everybody,** light mode or not: the live game builds them anew at every take-off.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **Not seen yet:** a close fight, the winners' scene in light mode, the leaderboard's change from plain to written at 450 studs, any phone. A skinned plane coming back near was watched only by numbers (no part more than 25 studs from its plane).
- The two freezes: no plane changed in those frames; the first came about 4 s after switching on. The first Play, on a quiet PC, had none over 38 ms when switching on, before the last fixes.
- Module state can't be reached from `execute_luau` (its `require` is its own copy): use attributes.
- The test runner waits its full 200 s though the answer is there after 14: `subprocess.run(... timeout=200)` in `D:/FlyFightSteam/tools/run_tests.py`; read the log each second and stop at the `@@` line. Another lane's file, so not changed.
- `docs/plan/MARKETING-PLAN.md` may show as changed: not ours. Commit by exact path.
- A new skin needs its far colour in `config/light-town.json` (a unit test says so).

## WHAT SHIPPED / OTHER QUEUED
- On `light-mode`: `2fb3cc538` light mode; `4b85636e9` desks as their own pieces, uploaded; `75140864f` a test can flip it; `e8c44742e` no more stutters; `2d0e2d408` trails kept between flights.
- On main (docs, pictures, measuring scripts): `93dab5c69`, `72694cef7`, this handoff's commit.
- Queued: the rest of [the 23:20 handoff](handoff-2026-12-22-2320-beta-lane-frames-on-weak-devices-smoother-flying-next.md)'s plan, minus the nose; the roadmap's list.

## KNOWLEDGE UPDATED
- Updated: the decision page (built, both Plays, what is left), decisions README, performance (where it stands, the live trail stutter), lessons (four), STATE. `python tools/check_docs.py`: OK.

## POINTERS
- Pictures: [today against light mode](../light-mode-vs-today.jpg), [a desk near and far](../light-desk-near-far.jpg).
- Code (branch): `LightMode.luau` (numbers at the top), hooks in `PlaneTrails`, `LegendaryTrailEffects` (`rest`, `wake`), `WeaponMotion`, `BoosterMotion`, `PlaneLooks`, `PlaneDeaths`, `RoomLook`, `WinnersCutscene`, `Options`, `InView`, `DevTools`.
- Measuring: `.planning/engine-research/light-play.lua`, `trail-build-cost.lua`, `trail-rest-wake.lua`, `lowest-level.lua`, `draw-distance-probe.lua`.
