# HANDOFF: 2026-12-26: the town's ground toys are cut to a quarter or less, for everybody and for low mode; two uploads, the rest of the Studio Play and a phone match are next

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=src/client, tools/art, assets/models/planes
**Time:** 2026-12-26 18:23 -05:00

★ START HERE: Alan (2026-12-26): find everything that can be faster, "60 frames with 4 gigabytes of RAM"; the ground toys "do not have to be like super good", low mode least of all. Next: on his go, upload the eight simple toys and low mode's new town, put them in FFP Test's Studio, finish the muted Play, then his go to publish FFP Test, then one match on his iPhone 12 Pro Max and the same on his PC. Done = row 33's timings are read and the biggest phone cost named.

> Read on demand: AGENTS.md; [the audit](../../docs/research/FULL-AUDIT-2026-12-26.md) and [the plan](../../docs/plan/PART-UPGRADES-PLAN.md), both newest on the branch.

## STATE
- FFP Test live on **162**; public game live on **2509**, untouched. Check: `python tools/place_versions.py 134748327517583`, and without the number (main folder only).
- Branch `part-upgrades` in `D:/FlyFightPaper-upgrades`, pushed (`git log -1 --format=%s origin/part-upgrades`).
- FFP Test's Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea`, process 41548) holds the branch's code (the later docs and tools need no push) and the first, careful set of seven thin toys, uploaded 2026-12-26 and swapped into 695 parts. Not saved, not published. No Play running, DevMute cleared, test objects gone; the view was last on the PC layout (set the iPhone again before a phone Play).
- Tests on the branch: 1,258 passed, 1 known failure (Shapecast). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades python tools/run_tests.py`.
- Cost since the last checkpoint: no agents; 14 small model uploads (two tries at seven shapes; the second is in use), two short muted Plays.

## NEXT ACTION + PLAN
1. Upload on his go: `.planning/slim-town/*.fbx` (eight, `python tools/upload_texture.py FILE.fbx --creator 52064999 --name .. --output ..json --model`), swap with `ApplyMesh` keeping Size and CFrame (32 giant trees keep the old shape), then write the new ids into `assets/models/toys/*/upload.json` and `assets/models/city-toys*.rbxmx`. Low mode: run `light_town.lua` with `_G.LIGHT_FAR = true`, `_G.LIGHT_IDS = nil`, `_G.LIGHT_KINDS = { Town = true, Room = true }`, then `light_upload.lua` (12 shapes), put them in `config/light-town.json`, `python tools/generate_config.py`. 2. The rest of the Play: the Shop's Parts page, lessons and Crash Course (also from the air), phone layout and Auto-fire, low mode's new street, launch hitch (measure on a quiet PC). 3. Publish FFP Test. 4. His phone match. 5. Row 28: list the game's words; ask before loading. 6. Then what the timings name: physics at 240 steps a second is the first suspect.
- Alan's go, each: publishing either game, any upload, the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words, bot matches, a Play while he is at the PC. His three choices are at the end of the audit page.

## DECISIONS & WHY
- Alan 2026-12-26: ground toys may be simple for everybody; hints of toys in low mode. Mine: plain blocks instead of the flat pictures he suggested (same cost, right from above).
- Alan 2026-12-26: slow phones load no skins ahead during a match (built).
- Alan 2026-12-26: upgrades cost Paper; a token skips the Paper and the level; five free tokens as level rewards, the rest Robux; never tokens for Paper. His words are in the decision page.
- Alan 2026-12-26: several upgrades before the condition changes. Yes to three a condition at 200, 400, 600 Paper, one token filling the whole bar.
- Mine, for him to change: tokens at levels 10 to 50 by tens, Crisp at 15, Mint at 30, Creased open from the start.
- Unfold gives Paper back as Paper: turned into tokens it would be a way round the levels.
- A token is never used without a note that asks; Paper goes at once.
- No light copies of skins (Alan 2026-12-26: more to load, and looks are what makes them wanted). Thin them only where nothing shows.
- The Toilet Roll's Crisp pieces have their own boxes, a hair bigger than the old ones: squeezed into the old ones, the tube broke through the wrap.
- Planes in light mode still fly today's plain shape; they are dressed again when light mode ends.

- Thin skins dropped from the speed list: triangles are not what a skin costs (its moving parts and trail are). Tiny shadows dropped: about 0.1 ms. Numbers on the performance page (branch).
- SLIM (Roblox's own far copies) not tried: it needs Team Create, the town grouped into Models, and may look different: his choice, on a copy.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, look-at-textures-before-upload, click-check-like-a-player.

## CARRY NOTES / GOTCHAS
- First Play, seen good: loading, menu, Gift Calendar, hangar furnished, launch, match clock and score with fewer updates, no console errors of ours. Not seen: everything in plan 2.
- Far-plane tint (row 24): pictures at 0, 0.4 and 0.75 differ too little to choose by; low mode had come on by itself (PC at 99%, five Studios open). Take them again in full mode, or keep 0.5.
- That busy PC makes every frame time from this session useless; the launch hitch is not measured.
- Memory in Play: our scripts 33 MB, sounds under 2 MB: only pictures are left to save.
- A FFP Test save that used more tokens than the new rule gives loads with every part Crumpled (bought parts stay Mint) and its free tokens back.
- A bent sticker lying perfectly flat made the plane's place 0/0 and hid the plane (Creased Swept Wings only, never published); fixed in `settle`/`moved` in PlaneLooks. All 24 parts x 4 conditions built clean after it.
- FFP Test 162's saves hold two numbers a part; the new code loads them Crumpled with their tokens back (unit test).
- Every lesson step needs an `update` function, or the lesson stops with an error (the unit tests don't see it).
- The hidden PC version: `$TEMP/start.sh` and `$TEMP/go.sh`, and the Settings stand-in in testing.md.
- Looking at new pieces: build planes in a muted Play with `Aircraft.build`, set `OnShow` and `Conditions`, `PlaneLooks.dress`, a bright pink wall behind, today's piece beside it. Blender alone missed three faults (lessons, Making 3D models).
- A piece in `AircraftPieces` has its own turn: change `Position`, never write a bare `CFrame.new(x, y, z)`.
- In a phone-view Play the Studio mouse tool does nothing: open screens with the `DevScreen` player attribute ("missions", "boosts").
- The Mech never tore in Play (its 13 pieces asked for too much room); fixed on the branch, **the public game still has it**, with the cork fix for its next update.
- The gap between the roll and its wings is in today's plane too; left as it is.
- FFP Test's File menu takes only a real mouse: full screen control, File, Publish (never Publish As). Never press a Robux button in a test.
- Still unseen: a part's Mint "Done" card, a gun card with Paper and Robux, "Next:" near the top level, the token plate moving, Unfold for Paper, an old-shop part, the emote screen's plane, the fold camera on another plane, the crash course.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read. A Chrome tab of Creator Hub's performance page may still be open.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`; the branch folder's picture copies.

## WHAT SHIPPED / OTHER QUEUED
- On `part-upgrades`: `c1e984b98` simple ground toys, low mode's lamps, cars and trees, the skin pause; `6d5e5bb87` arrows, wall help, way out, auto-fire, course button, Boost key, timings; `454807661` hidden pictures no longer painted, updates only when changed; `8950d91ea` hangars a slice a frame, thin town shapes; before: `3958efe70` and `69345fcb7` the slits fixed and holes counted, `cbdacb2c8` the Mech tears, `ecc133e30` all pieces in the game, `d0719d9e2` upgrades cost Paper, `ccce0a172` three small upgrades a condition and the flat-sticker fix, `25b23ca4d` a token can be used any time in the Hangar and the Shop's note. Queued: black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: performance (ground toys, low mode, memory), decision page on the toys and slow phones; before: performance (second round), menus, flight, hangar, audit and two decision pages. Tutorial and telemetry pages still lack the phone words and `row.ms`. Before that: the plan, the audit page, damage and deaths, lessons (box from used corners; meshes opened to read are fixed-size). Checker OK.

## POINTERS
- `Upgrades.pay`, `refuses`, `nextAt` in `src/shared/PartUpgrades.luau`; `upgradeFoot` in `src/client/HangarParts.luau`; `part_upgrades` in `config/economy.json`.
- `seen`, `holes`, `joining` in `tools/art/part_conditions.py`; `dressPart`, `settle` in `src/client/PlaneLooks.luau`; `src/client/HullBites.luau`; `tools/hit_shapes.lua`.
