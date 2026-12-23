# HANDOFF — 2026-12-23 — slow phones: the three dearest trails cost a tenth and look the same to Alan; the close fight measured again next

**Labels:** kind=product+docs · lane=beta-lane · branch=light-mode · issues=none · areas=src/client/RocketSmoke.luau, src/client/MythicalTrailEffects.luau, tests/unit/Trails.spec.luau, .planning/engine-research, docs/decisions
**Time:** 2026-12-23 03:17 -05:00

★ START HERE: measure **the close fight again** with the lighter trails: ask Alan for one Play of about 3 minutes in FFP Test (quiet PC, muted). Done when the middle frame of 11 planes in heavy skins and trails stands beside the last reading (16.66 ms light mode off, 15.96 on, 6.38 without trails) on the decision page, and he has it in plain words.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the decision page](../../docs/decisions/2026-12-22-weak-devices-may-look-plainer.md) (from "The third Play" on). Skill: roblox-optimization. Memories: busy-pc-breaks-play-tests, studio-play-is-shared, mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit on main (pushed by the hook). **The code is on the local branch `light-mode`, eight commits from `371ce9d32`, newest `91d36c530`, only on this PC** (GitHub holds a snapshot, so the branch can't be pushed). `git log --oneline main..light-mode`.
- **Live: version 2428, without any of this.** Main's `src` has not moved since the branch began; another session builds [tonight's seven items](../../docs/plan/BETA-ROADMAP.md) for its own publish.
- Tests on the branch: 1,173 passed, 1 failed (Shapecast, the Steam engine's, known). `FFP_GAME=C:/Users/gutie/AppData/Local/Temp/ffp-light python D:/FlyFightSteam/tools/run_tests.py`; the answer is in `D:/FlyFightSteam/build/tests.log` (the `@@` line) after about 15 s.
- Studio: FFP Test is in Edit, on main's code, checked: nothing of mine left, mute off, graphics level 12 / 21.
- Cost: no helper agents, no Play, no uploads, about half an hour; this session ended at a little over 40% of its context.

## NEXT ACTION + PLAN
1. **The close fight again** (above). The branch's files go into FFP Test first (gotchas), then in Play `light-server.lua` and `light-fight.lua` (`.planning/engine-research/`). It is also the first time the three new trails fly in a match: look at them, take-off and the first two seconds of Rocket Smoke and Pixel Burst too.
2. **If it is still slow:** Shard Dust and Spirit Wake the same way (0.53 and 0.42 ms of script a trail). If not, leave them.
3. **Merge the branch into main** after tonight's publish; ask before it goes near a publish. `docs/systems/performance.md` was changed on both sides: keep main's "Where it stands", the branch's Code row.
4. **The freezes:** see light mode once in the real Roblox app, in FFP Test (his go to publish there).
5. **Then as planned:** sensing slow devices (under 50 frames in the first seconds of flying, or Roblox drawing less far than about 1,250 studs), the frame record with its coin flip, his look, its own publish.
6. **Dated:** 2026-12-23 his footage; 2026-12-25 the ad's count (30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes).

**Holds, his explicit go for each:** a Play while he is at the PC, any recording on his PC, taking his screen or mouse, further uploads, publish (say which game), place saves by hand, account or page changes, spending or an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** Rocket Smoke "it looks the same", Pixel Burst "looks the same", each after watching old and new fly side by side. So every player gets both, not light mode only.
- **Mine: no flat particles at the far end.** He had agreed to them, but joined 3D shapes were cheap enough without.
- **Mine: the hangar's page keeps the loose pieces** for both. Clumps looked lumpy on its short path, and only one trail plays there. Pixel Burst's page is the same cube for cube (322 of 322).
- **Mine: if a device can't build the shapes, it keeps the old loose pieces.** The same pieces show for the first second or two while the shapes are built, one a frame.
- **Mine: a Rocket Smoke clump is fully solid while under 12% see-through** and is turned with its last ball toward the camera: a see-through shape draws its balls in the order they were built, and without this it looked like stacked plates, only in flight.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **None of the three new trails has been in a match,** only in Edit. No phone has run them.
- The branch is checked out at `C:/Users/gutie/AppData/Local/Temp/ffp-light`, with only the folders and linked pictures the docs check needs (a full one is 10 GB). If Windows cleaned it away: `git worktree prune`, then make it again; everything in it is committed.
- Files into FFP Test: `git archive light-mode src config`, `generate_config.py`, then `tools/studio_push.py`; make the two empty ModuleScripts (`LightMode`, `Generated.LightTown`) first, and put main's files back after (now also `RocketSmoke` and `MythicalTrailEffects`).
- The test run hangs without `src/generated/LightTown.luau`; it is on the branch now.
- `trail-compare.py` says what one redraw costs; before today it said what a trail costs in a frame of a 60-frame game, which came out too low when the PC fell under 60.
- The card shuffler session (`D:/SSBoxProto`) can fill the processor with `box.mjs` programs; check before measuring.
- Still not seen: the winners' scene in light mode, the leaderboard's change at 450 studs.
- `docs/plan/MARKETING-PLAN.md` may show as changed: not ours. Commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- On `light-mode`: `37fc1d2e1` Rocket Smoke in joined clumps, 2.95 to 0.29 ms a redraw; `91d36c530` Pixel Burst as a flipbook of ready-made shapes, 2.98 to 0.25.
- On main (docs, measuring scripts): `110f67dd3`, `0ee1e1928`, `d7bbf4bea`; this handoff's commit.
- Queued: the roadmap's list; the rest of [the 23:20 handoff](handoff-2026-12-22-2320-beta-lane-frames-on-weak-devices-smoother-flying-next.md)'s plan, minus the nose.

## KNOWLEDGE UPDATED
- Updated: the decision page (both trails, his words), decisions README, performance (where it stands), lessons (joined clumps; a flipbook of shapes), STATE; on the branch the two files' rows in planes-and-hangar. `python tools/check_docs.py`: OK.

## POINTERS
- Pictures: [Rocket Smoke, old above new](../rocket-smoke-old-new.jpg), [Pixel Burst, old above new](../pixel-burst-old-new.jpg).
- `.planning/engine-research/`: `trail-compare.py` (fly, cost, clear), `trail-stills.py` (one frozen moment from six places; `VIEWS=close,tail` for a small trail).
- The patterns to copy: `makeCloud` and `addBall` in the branch's `RocketSmoke.luau`; `buildBursts` and `joined` in its `MythicalTrailEffects.luau`.
