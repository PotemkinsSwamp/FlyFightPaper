# HANDOFF — 2026-12-23 — slow phones: the close fight is measured, its trails are the cost; Doodle Line is a quarter of the price and looks the same; Rocket Smoke next

**Labels:** kind=product+docs · lane=beta-lane · branch=light-mode · issues=none · areas=src/client/LegendaryTrailEffects.luau, src/client/RocketSmoke.luau, tests/unit/Trails.spec.luau, .planning/engine-research, docs/decisions
**Time:** 2026-12-23 02:45 -05:00

★ START HERE: make **Rocket Smoke** cheaper without losing its look, on the branch `light-mode`. No Play and no upload needed. Done when `trail-compare.py ... cost` shows it well under today's cost, the two photographs match, the tests pass, and Alan has watched old and new side by side and said whether he can tell them apart (no: every player gets it; yes: light mode only).

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the decision page](../../docs/decisions/2026-12-22-weak-devices-may-look-plainer.md) (from "The third Play" on: numbers and his trail rules) → [engine costs](../../docs/research/ENGINE-COSTS-2026-12-20.md). Skill: roblox-optimization. Memories: busy-pc-breaks-play-tests, effects-are-3d-shown-in-3d, watch-in-studio-not-films.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit on main (pushed by the hook). **The code is on the local branch `light-mode`, six commits from `371ce9d32`, newest `6935cbb3c`, only on this PC** (GitHub holds a snapshot, so the branch can't be pushed). `git log --oneline main..light-mode`.
- **Live: version 2428, without any of this.** Main's `src` has not moved since the branch began; another session builds [tonight's seven items](../../docs/plan/BETA-ROADMAP.md) there for its own publish.
- Tests on the branch: 1,171 passed, 1 failed (Shapecast, the Steam engine's, known). `FFP_GAME=<a folder with the branch's files> python D:/FlyFightSteam/tools/run_tests.py`; it waits 200 s though the answer is in `D:/FlyFightSteam/build/tests.log` (the `@@` line) after about 15.
- Studio: FFP Test is in Edit, on main's code, checked: nothing of mine left, mute off, graphics level 12 / 21.
- Cost: no helper agents, one Play of about 3 minutes (his go), no uploads, about 45 minutes; this session ended at about 45% of its context.

## NEXT ACTION + PLAN
1. **Rocket Smoke** (above). About 365 pieces, 1.03 ms of our script a frame: 3D puffs that hang, swell and fade, each told about 30 times a second; fading is the dearest change there is. Agreed with him: real puffs near the plane, flat particles at the far, faint end. It lives in `RocketSmoke.luau`, so the comparison must swap that module too, and it needs a plane with a `Root` (`PLANE` in the two .lua files).
2. **Pixel Burst** the same way: about 345 cubes (`MythicalTrailEffects.luau`, `pixels`); the splitting and tumbling near the plane is its look; its square particles are already there. Then Shard Dust and Spirit Wake if the fight is still slow.
3. **Measure the close fight again** (one Play, his go, quiet PC): `light-server.lua`, then `light-fight.lua`. Before: 16 ms with every plane in a heavy skin and trail, 6.4 without trails.
4. **Merge the branch into main** after tonight's publish; ask before it goes near a publish. `docs/systems/performance.md` was changed on both sides: keep main's "Where it stands", the branch's Code row.
5. **The freezes:** see light mode once in the real Roblox app, in FFP Test (his go to publish there).
6. **Then as planned:** sensing slow devices (under 50 frames in the first seconds of flying, or Roblox drawing less far than about 1,250 studs), the frame record with its coin flip, his look, its own publish.
7. **Dated:** 2026-12-23 his footage; 2026-12-25 the ad's count (30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes).

**Holds, his explicit go for each:** a Play while he is at the PC, any recording on his PC, taking his screen or mouse, further uploads, publish (say which game), place saves by hand, account or page changes, spending or an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** go to the Play. "ok" to the far, faint end of a trail becoming flat particles while everything near stays 3D, and to: looks the same = everybody gets it, can be told = light mode only. Doodle Line: "they look the same", so everybody.
- **Mine: the freezes are not hunted further in Studio.** They stop the whole program, the server too; the plain room alone never froze in 60 s; Studio froze like this on 2026-12-13 without light mode; of 43 live PC seats at 56 frames or more only one had a second under 30. Probably Studio's own, **not proven**.
- **Mine: Doodle Line is a four-sided tube, one-sided.** Two-sided, each fade counted twice and the tail stayed too dark. If the shape can't be built, it falls back to the old sticks.
- **Mine: his goal "no frame over 40 ms after switching on" holds apart from the freezes;** switching off gave one frame of 70 ms, four planes back at once. Not worked on.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **The new Doodle Line has not been in a match,** only in Edit. A thin light shine on one stretch and a slightly lighter far end can be seen zoomed in; he was told, and saw no difference.
- Frame times for one trail at a time wobble more than they measure; twelve of each, turn and turn about, is steady (`trail-old-new-cost.lua`).
- The card shuffler session (`D:/SSBoxProto`) fills the processor with `box.mjs` programs. It held its batch when asked, and waits for Alan's word to go on.
- Still not seen: the winners' scene in light mode, the leaderboard's change at 450 studs, any phone.
- Files into FFP Test: `git archive light-mode src config`, `generate_config.py`, then `tools/studio_push.py`; make the two empty ModuleScripts (`LightMode`, `Generated.LightTown`) first, and put main's 12 files back after.
- `docs/plan/MARKETING-PLAN.md` may show as changed: not ours. Commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- On `light-mode`: `6935cbb3c` Doodle Line's spirals are one bending shape.
- On main (docs, measuring scripts): `589b532e7` the close fight and the freezes; this handoff's commit.
- Queued: the roadmap's list; the rest of [the 23:20 handoff](handoff-2026-12-22-2320-beta-lane-frames-on-weak-devices-smoother-flying-next.md)'s plan, minus the nose.

## KNOWLEDGE UPDATED
- Updated: the decision page (third Play, his trail rules, Doodle Line), decisions README, performance (where it stands), lessons (four), STATE. `python tools/check_docs.py`: OK.

## POINTERS
- Picture: [Doodle Line, old above new](../doodle-line-old-new.jpg).
- Compare and time a trail: `.planning/engine-research/trail-compare.py` (fly, cost, clear). Script time of every big trail: `trail-steady-cost.lua`.
- The Play's scripts, same folder: `light-freeze.lua`, `light-memory.lua`, `light-server.lua`, `light-fight.lua`.
- The pattern to copy: `buildWire`, `startWire`, `wireRing` in the branch's `LegendaryTrailEffects.luau`; `EffectThrift.luau`.
