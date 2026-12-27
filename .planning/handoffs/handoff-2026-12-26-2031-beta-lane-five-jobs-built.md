# HANDOFF: 2026-12-26: the five backlog jobs are built on the branch, not published; next the picture upload and one combined real Play

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=src/client, src/server, src/shared, config, assets/ui/guide, docs
**Time:** 2026-12-26 20:31 -05:00

★ START HERE: Alan (2026-12-26): build the five new backlog jobs, then test everything not yet seen in real play in ONE Play. All five are built (branch `part-upgrades`). Next: his go to upload the one picture sheet (`assets/ui/guide/ready/guide.png`), then push everything to FFP Test's Studio, then his go for the one combined Play. Done = every item on the list under GOTCHAS seen working in real Studio.

> Read on demand: AGENTS.md; [the order](../../docs/plan/BETA-ROADMAP.md) (row 37), [no words needed](../../docs/decisions/2026-12-26-learnable-with-the-words-covered.md), [the payout plan](../../docs/plan/GOING-DOWN-PAYOUT-PLAN.md), [the break](../../docs/decisions/2026-12-26-the-break-in-your-hangar.md).

## STATE
- FFP Test live on **162**; public game live on **2509**, untouched. Check: `python tools/place_versions.py 134748327517583`, and without the number (main folder only).
- Branch `part-upgrades` in `D:/FlyFightPaper-upgrades`, pushed (`git log -1 --format=%s origin/part-upgrades`).
- FFP Test's Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea`, process 41548, Edit) holds, unsaved and unpublished: 703 simple toy parts, low mode's new town, Hangar.luau. None of the five jobs' files are in it yet, and `ServerScriptService` still has `VoteRings` there, to be removed (`tools/studio_push.py`).
- Tests on the branch: 1,260 passed, 1 known failure (Shapecast). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades python tools/run_tests.py`.
- Cost since the last checkpoint: two Sonnet judges (148k and 131k tokens) on word-covered pictures.

## NEXT ACTION + PLAN
1. The guide sheet's upload (his go), its real id in `UIAssets.guide` (now the stand-in 9090). 2. Push all to FFP Test's Studio (`tools/studio_push.py`), delete `VoteRings` there. 3. The one combined Play (his go), PC and phone layout. 4. Publish FFP Test (his go), his iPhone and PC matches, read the timings, fix the biggest phone cost.
- Alan's go, each: publishing either game, any upload, the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words, bot matches, a Play while he is at the PC. His three choices are at the end of the audit page.

## DECISIONS & WHY
- Mine: the next match's mode is the one played longest ago; the strip names it. For him to change.
- Mine: the hand taps Launch only until a first match is done, and at the break after it. A fresh judge with every word covered missed Launch before that, and pressed it after.
- Mine: the ladder starts at the bottom and the gold star waits until you have points (everyone had "1st" with 0 points).
- Mine: on phones whose guns shoot by themselves the hand shows steering, never FIRE.
- The desk plane's hop is a copy (`DeskCare`, `Care.hop`): moving the real one made it drift.
- Alan 2026-12-26, on the break: "There's no balloons. The only balloons are in the crash course. So they shouldn't pay anything." and "Experienced players get the same break as the beginner matches." The rest: my picks stand (chest and weapon wait in the Hangar, one look at the going-down moment in the big test).
- Mine: small pay for simple flying is full for a pilot's first 3 matches and gone by the 11th; the finish bonus falls from 45 to 30 Paper the same way. The amounts are in `economy.json` `flight_pay`.
- Mine: flight pay passes no time to the save, so it uses the boost on now (the engine's own clock was refused).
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
- All five jobs were seen in the hidden PC version only, at 1280x720 and phone size. For the combined Play: down and pay (early launch, nothing earned, the bar filling twice), the card's X and a press beside it, the break alone and its gift, a menu open while the match starts, the first desk (Dev > Brand-new player), the hand on mouse and stick, bars, buttons, ladder, the whole Crash Course.
- Still weak with no words: Brake and Boost on a keyboard, the fan, whose plane the fold camera shows.
- Hidden version as a new player: `$TEMP/new.sh` (clears `Loading.holding`, or the desk click does nothing there). "Your gift" once stayed after a tap on its first run: look at it in the Play.
- `UnlockCard` opens from the Dev menu only now: delete it after the test if he likes the flow.
- Job 1 seen in the hidden PC version only: a real crash (+2, +5, total +7) and a staged big flight (six slips, a level). Not seen: a phone's layout, with the fold camera's cards up, launching early, nothing earned, the bar filling twice. Dev > "Going down (show)" plays it.
- Unity's picture baker has no licence now: `$TEMP/tex.py` writes a picture straight into the hidden version.
- First Play, seen good: loading, menu, Gift Calendar, hangar furnished, launch, match clock and score with fewer updates, no console errors of ours. Not seen: the Shop's Parts page, lessons and Crash Course, the phone layout and auto-fire, low mode's street, the launch hitch.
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
- On `part-upgrades`: `658ff5374` pictures, ladder, Crash Course hand; `ca21f2f26` the teaching hand; `77c4d1c53` the break and the closing report card; before: `56aa4139b` going down pays out, `681474cd0` main merged in; on `main`: `daa9a4046` the break's rulings; before: `c1e984b98` simple ground toys, low mode's lamps, cars and trees, the skin pause; `6d5e5bb87` arrows, wall help, way out, auto-fire, course button, Boost key, timings; `454807661` hidden pictures no longer painted, updates only when changed; `8950d91ea` hangars a slice a frame, thin town shapes; before: `3958efe70` and `69345fcb7` the slits fixed and holes counted, `cbdacb2c8` the Mech tears, `ecc133e30` all pieces in the game, `d0719d9e2` upgrades cost Paper, `ccce0a172` three small upgrades a condition and the flat-sticker fix, `25b23ca4d` a token can be used any time in the Hangar and the Shop's note. Queued: black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: modes and scoring (the break), menus and HUD, tutorial (the hand), the word-covered decision with its test result; before: economy (small pay), menus and HUD (going down), tutorial (two new files); before: performance (ground toys, low mode, memory), decision page on the toys and slow phones; before: performance (second round), menus, flight, hangar, audit and two decision pages. Tutorial and telemetry pages still lack the phone words and `row.ms`. Before that: the plan, the audit page, damage and deaths, lessons (box from used corners; meshes opened to read are fixed-size). Checker OK.

## POINTERS
- `src/client/Hand.luau`, `src/client/PlaceLadder.luau`, `RoundRuntime:stepBreak`, `src/client/QuickLaunch.luau` (`drawBreak`, `point`).
- `Runtime:flightEarn`, `payFlight`, `flightDown` in `src/server/RoundRuntime.luau`; `src/shared/FlightPay.luau`; `src/client/GoingDown.luau`, `src/client/Guide.luau`. For the break: `Runtime:phaseChanged`, `MatchService:_advance`, `src/client/RoundEnd.luau`, `src/client/DeskHangar.luau`.
- `Upgrades.pay`, `refuses`, `nextAt` in `src/shared/PartUpgrades.luau`; `upgradeFoot` in `src/client/HangarParts.luau`; `part_upgrades` in `config/economy.json`.
- `seen`, `holes`, `joining` in `tools/art/part_conditions.py`; `dressPart`, `settle` in `src/client/PlaneLooks.luau`; `src/client/HullBites.luau`; `tools/hit_shapes.lua`.
