# HANDOFF — 2026-12-13 — Fold cam buy moment done ("it's good"); next: explore a much better-looking game

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/client/MenuController.luau, src/server/FlightService.luau, config/gameplay.json, docs/systems, docs/decisions, docs/plan, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-13 21:21 -05:00

★ START HERE: The goal is a finished beta that looks like the approved classroom-city picture pushed further (real cardboard, glossy pencils, shiny LEGO, warm sun, haze), with every menu looking exactly as today. First step: a **light-only test**, nothing saved or uploaded: Roblox's "Realistic" lighting style in place of today's "Soft", the other light settings retuned; before-and-after pictures from fixed spots (chase view over the town, the desk, a plane close up, the rug, the winners' stand) beside `assets/references/classroom-city-approved-v1.png`, with frame rates. Done when Alan has seen them and said which way to go.

> Read on demand: AGENTS.md → this file; then `docs/decisions/2026-12-13-backlog-trim-and-graphics.md` (his answers) and the Roblox lighting guide (https://create.roblox.com/docs/environment/lighting.md). Memories: reference-not-current-buildings, preview-colours-match-reference, no-quality-cuts-for-fps, visual-qa-before-showing, look-at-textures-before-upload, studio-play-is-shared, mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD `c06696cc9` plus this handoff's commit, on main; the commit hook copies to GitHub ("github: pushed"). Confirm: `git rev-parse --short HEAD`.
- Tests: 949 of 949 at `10d473331` (Play, Server). `2cd6c699f` came after (cap removed, cards fix), not re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in Play on the Server.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): Edit, DevMute cleared, Rojo connected. Nothing saved, uploaded or published this session.
- Today's light (read 2026-12-13 in Edit): `LightingStyle` **Soft**; Brightness 2.1; Ambient (0.50, 0.48, 0.44); EnvironmentDiffuseScale 0.3; EnvironmentSpecularScale 0.5; GlobalShadows on; ShadowSoftness 0.3 (only works under Realistic); ClockTime 15.5; ColorGrading on; Bloom 0.4 / 24 / 0.9; SunRays; Atmosphere density 0.06, haze 0.6; ColorCorrection "WarmTint" contrast 0.05, saturation 0.1. `PrioritizeLightingQuality` errored when read from the Studio link. Workspace: 1,817 SurfaceAppearances, 11 MaterialVariants, 292 PointLights, 16,695 Parts (mostly SmoothPlastic, Plastic, Metal).
- Cost: no helper agents, no Codex; about 12 short muted Plays of mine. Primary's context at handoff: about 45%.

## NEXT ACTION + PLAN
1. **Light-only test** (above). Lighting changed in Edit lands in the place on Alan's Ctrl+S: write down every value first and put them all back, or test in Play only. Frame rate at least on the chase view with 12 planes.
2. **The menus stay the same** (his rule): find which menus show the 3D world (the main menu's board, the Hangar's previews, the winners' scene...). Planned fix: today's light back on the player's screen while a menu is up. Check first whether a running client script may set `Lighting.LightingStyle`; if not, find another way. No change he would see before this is solved.
3. **Materials test** on four pieces, his order: **the Dragon**, the plain basic plane, the rug, a cardboard building. Bumps (normal maps) and shine (roughness maps) built in Blender; the rug and cardboard as one shared tiling material each (his worry is load time: measure the join before and after). Every upload is his go, and every texture sheet gets the contact-sheet check first (look-at-textures-before-upload).
4. He picks what stays. Then the next item on `docs/plan/BETA-ROADMAP.md` section 1b (item 15 is this work).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC (my own muted Play checks are authorized; never stop his Play).

## DECISIONS & WHY (this session)
- **Sticker:** one of Want it? / Payback time! / Check it out! per showing, random, never the last one's (his correction: "it doesn't cycle IN the cam"); "Want it?" drawn at 48 (long ones fit to about 40) so it fills the sticker.
- **Hold:** anything that shows interest (a button under the mouse, the buy note, Roblox's box, a bought look's unlock paper, any menu over it) holds the fold cam with **no time limit** (my 60 s cap brought his desk behind the Hangar); afterwards the whole 10 s restart ("the timer resets"); a tap off the buttons refolds at once. `combat.fold_cam_hold_seconds` is deleted; `fold_cam_hold_max_seconds` (60) now only covers a Roblox box the client never hears close.
- **Find in Hangar** opens the Hangar over the fold cam (hidden behind it); Back returns to it.
- **Bought skins show the unlock paper** like trails; a skin's own trail shows no second paper; chest prizes unchanged.
- **Off the list:** the cheat recording (I2), D5, G1, G5. Done by his word: Prestige note (1b item 14), the Noob skin and its guns, every old Play check in STATE and the carry lists ("If we moved on from it, then it's good"). H1 (effects in the paper look) is interesting, unsure; it goes with the graphics work.
- **Graphics:** target the approved picture pushed further; the PC gets the full look and Roblox's automatic quality handles weaker devices; the Lighting is on Soft (Roblox's flat retro style), our October plan wanted the advanced one. All in the decision note.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and the holds above; design-theory before showing a screen; concept-to-blender before building the Dragon's maps; memories in the read line.

## CARRY NOTES / GOTCHAS
- A real purchase can't be tested by me (Roblox's box has no pressable buttons for the Studio link). The skin's unlock paper after a buy, and Cancel in the box, were tried only by Alan; his "it's good" covered the fold cam as a whole.
- Joining a match in a fresh Play: the Gift Calendar and a chest notice pop up first; close them with `user_mouse_input` on `instance_path` `LocalPlayer.PlayerGui.DailyGiftScreen.Cover.Sheet.Close` and `...RewardNotice.Cover.Sheet.Note.OK`, then `...MenuBoard.Cover.Sheet.Buttons.Play`. `RoundAction:FireServer("devFoldMe", "paid")` gives the paid-gun fold cam.
- Still owed: the one 1.6 s freeze (open, unreproduced); the `DailyGift` string id; a place save and publish of everything since the time capsule (his go).

## WHAT SHIPPED / OTHER QUEUED
- `a0d5fb336` Fold cam sticker: one of Want it? / Payback time! / Check it out! a showing, at random
- `77b48be17` Fold cam stays while a bought trail's unlock paper is up, until Done
- `10d473331` Fold cam: looking restarts its 10 s, Find in Hangar comes back to it, bought skins show their unlock paper
- `2cd6c699f` Fold cam: no minute cap while you look, and its cards come back after the Hangar
- `b053e1047` Alan's OK on the fold cam's buy changes
- `e5a318ed1` Alan's rulings: Prestige note done, cheat recording and three small ideas off, a better look to explore
- `c06696cc9` Alan's answers for the better-looking game: the approved picture pushed further, menus unchanged, test the Dragon
- Queued: the graphics test (his go given to explore; uploads still his go each).

## KNOWLEDGE UPDATED
- `docs/systems/tutorial.md`: the fold cam's sticker, hold (no cap, 10 s restart), Find in Hangar return; stand date. `economy-and-shop.md`: the unlock paper for bought skins and trails.
- `docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md`: the sticker, hold, Hangar and cap rulings, his "it's good". New `docs/decisions/2026-12-13-backlog-trim-and-graphics.md` (+ README line).
- `docs/plan/BETA-ROADMAP.md`: item 14 struck, I2 dropped, new item 15 (graphics). `RELEASE-BACKLOG.md`: I2, D5, G1, G5, H1 rows.
- `docs/workshop/lessons.md` ("Scripted Play tests"): timing across MCP calls with attribute stamps; early-return render steps must set what they hide on every branch.
- `state/STATE.md`: the fold cam line, item 14 done, the graphics next step. Checker: OK (390 pages).

## POINTERS
- `src/client/FoldCam.luau`: `SLAPS`, `interested`, the render step (`keen`, the gone branch's `gui.Enabled`). `src/server/FlightService.luau` `foldHold`. `src/client/MenuController.luau` the ProfileView unlock block.
- Lighting: `docs/world/classroom.md` (lighting targets), `docs/research/AUDIT-2026-10-07.md` line 170 (the October plan), `docs/systems/performance.md` (60 FPS with 12 planes method).
