# HANDOFF — 2026-12-23 — slow phones: the plain room is uploaded and agreed; the code that switches it on is next

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=tools/studio, config/light-town.json, docs/decisions, docs/systems/performance.md
**Time:** 2026-12-23 01:25 -05:00

★ START HERE: build **light mode**, off by default: on a slow phone the game itself shows the plain room, simple far planes and resting decoration, and never takes away skins and trails up close. Start with the smallest true test: a client module that loads `config/light-town.json`'s pieces, hides the real ones and is switched by a Dev button. Done when, in a Play at Roblox's lowest level with 12 planes, the frame is about a third shorter than today's 7.95 ms, the whole room and planes at 1,000 studs show, close planes keep skin and trail, and with the switch off nothing has changed.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the decision page](../../docs/decisions/2026-12-22-weak-devices-may-look-plainer.md) (his words, every number, the five build steps). Skill: roblox-optimization. Memories: name-the-cause-first, studio-play-grabs-mouse, mute-studio-tests, visual-qa-before-showing, built-work-goes-in-his-game.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes. **Other sessions commit to main too, and one is building [tonight's seven items](../../docs/plan/BETA-ROADMAP.md) for one publish.** `git log` first.
- **Live: version 2428. FFP Test: published version 5, old.** `python tools/place_versions.py`, and with `134748327517583`.
- **Uploaded, not in the game:** 22 meshes and 2 pictures (`config/light-town.json`). Built back from the uploads alone in 3 s ([picture](../light-town-uploaded.jpg)). No game code uses them.
- Tests: last known 1,167 passed (`f1b21815c`); not run this session, no game code changed. `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py` (its one failure, Shapecast, is the Steam engine's).
- Studio: FFP Test is in Edit and clean (nothing of mine left, mute off, graphics level back to 12 / 21).
- Cost: no helper agents; about 2 hours; one Play of 5 minutes with his yes; 24 free uploads.

## NEXT ACTION + PLAN
1. **The switch and the room** (above). First question for that Play: does *hiding* the 17,000 real pieces (and their Decals) save as much as *taking them out* did? Collisions must stay.
2. **Planes by distance:** full within about 300 studs, however many; further away the uploaded stand-in in the skin's main colour, with an outline easy to see. Shots from far away must be drawn too.
3. **Decoration rests** in light mode: far planes' moving parts and trails, seated kids, fans, unreadable signs.
4. **Sensing:** on under 50 frames in the first seconds of flying, or when Roblox draws less far than about 1,250 studs (the probe); back only with room to spare; the player's own choice in Settings wins.
5. **The record:** frames before and after, how far Roblox draws, which steps are on; light mode for half the slow devices the first days. Unit tests for the rules.
6. **Then his eyes, then the publish.** Plan: its own publish, after tonight's seven items; he hasn't ruled on that, so keep it off in the code until he says go, and tonight's publish carries nothing half-built. Ask who clicks.
7. **Dated:** 2026-12-23 his footage; 2026-12-25 the ad's count (30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes).

**Holds, his explicit go for each:** any recording on his PC, taking his screen or mouse (a Play while he is at the PC counts), further uploads (this one's go is used up), publish (say which game), place saves by hand, account or page changes, spending or an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** walls, buildings and far planes must show even at Roblox's lowest level; the bar is above 50 frames, the aim 60; the nose stays as it is.
- **His:** skins and trails always show up close ("that makes you want them"). So distance decides, not a number of planes; if a close fight is still slow, something else gives way.
- **His:** the game senses the device and adjusts by itself, alongside Roblox's own setting.
- **Mine:** one plain copy, not two qualities; the stand-in wears the skin's main colour; about 300 studs, to be tried.
- **Why not just lower graphics:** a frame at Roblox's lowest level costs the same as at the top; the processor's work stays.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **No phone has run any of this.** 60 for the middle phone and 43 to 55 for the slowest quarter is an estimate from his PC; he was told so.
- Files the other session is likely in tonight: `FlightHUD`, `FlightController`, the presets, the fold screen. Keep to new files; hook in with one line each.
- A hidden piece's Decals are still drawn; a real board's writing still shows over the copy up close but vanishes past 500 studs, so the copy's `board` piece shows only then.
- 25 kinds of classroom things (planets, pencils, plants) can't be copied and stay real; the builder prints them as "(kept real)". The list of what to hide must be made in the game by the builder's own rule (`take`, `REAL`, `unread` in `light_town.lua`): it is not in the config.
- To change the copy: `light_town.lua` with `_G.LIGHT_FAR = true`, after the board's Luau from `tools/light_board.py`; the first run reads all shapes (about 70 s), later ones take 5.
- The slowest unproven part of the estimate is the seldom-seen case: 12 planes close together, where skins must stay.
- `docs/plan/MARKETING-PLAN.md` may show as changed: not ours. Commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- Shipped (docs, tools, pictures; no game code): `f11c92a6e`, `ae064562d`, `90583b04e` the plan and the draw distances; `7f3e180bb` the light copy; `e13b52681` far planes; `0513ef3e3` what a frame costs at the lowest level, and the probe; `7ac4d54cd` the upload; `1bf57f54c` his ruling on skins; this handoff's commit.
- Queued: the rest of [the 23:20 handoff](handoff-2026-12-22-2320-beta-lane-frames-on-weak-devices-smoother-flying-next.md)'s plan, minus the nose; the roadmap's list.

## KNOWLEDGE UPDATED
- Updated: the decision page, decisions README, performance (where it stands), lessons (what Roblox draws far away; uploading from Edit), tools, STATE. `python tools/check_docs.py`: OK.

## POINTERS
- Building and upload: `tools/studio/light_town.lua`, `tools/studio/light_upload.lua`, `tools/light_board.py`. Measuring in Play: `.planning/engine-research/lowest-level.lua`, `mpcap.lua`, `mpread.lua`, `sprof.lua`; the probe: `draw-distance-probe.lua`.
- Hooks: `src/client/Options.luau` (quality), `Report.luau` and `src/server/MatchRecord.luau` (the record), `PlaneLooks`, `PlaneTrails`, `LegendaryTrailEffects`, `WeaponMotion`, `RoomLife`, `FanSpin`, `BoardDetail`, `DevTools`; config into code: `tools/generate_config.py`.
