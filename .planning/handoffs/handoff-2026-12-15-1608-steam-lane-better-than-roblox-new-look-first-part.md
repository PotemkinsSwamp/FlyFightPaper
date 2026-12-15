# HANDOFF — 2026-12-15 — Steam: it may look better than Roblox; the new look's first part is in the game

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/decisions, docs/workshop, src/client/MenuBoard.luau, D:/FlyFightSteam
**Time:** 2026-12-15 16:08 -05:00

★ START HERE: the PC version now looks like real cardboard, wood and plastic in real light (Alan: "you don't have to make it look exactly like the Roblox one"). Next: clean the jagged edges, then the classroom's furniture and the outside. Done when the pictures from `sh tests/play/look.sh NAME` stand beside the goal pictures without looking like a different game, and a flown match still holds 60.

> Read on demand: `D:\FlyFightSteam\README.md` ("The new look"), [the decision](../../docs/decisions/2026-12-15-steam-may-look-better-than-roblox.md), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands).

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only): `956fd92`. Check: `git log --oneline -3` in each.
- Rule tests: 957 pass, 0 fail, run this afternoon after the Roblox menu fix. Not run again since the look changed; that touches no rules, but `tools/make_pack.py` has two new text changes to `RoomLook.luau`. Re-run: `python tools/run_tests.py`.
- Speed at 1920x1080, ordinary build, flown match: 60 frames a second with the new look and 58 without (same within noise). Re-run: `sh build/h/fast.sh 1920 1080`. The graphics card (RTX 5080) works about 0.7 ms more per frame, worked out from how busy it was, not timed. No weaker card tried.
- `build/next` and `build/release` are older than the new look: copy `build/windows` to `build/next`, rebuild release, before any test that uses them.
- Goal pictures: `.planning/steam-look/wide-goal.jpg`, `street-goal.jpg` (drawn by Codex from our screenshots). Alan has those and the before-and-after pictures; no answer yet.
- Studio: mine are SteamExport and SteamLook (both in Edit); also `export_server.py` on port 8777. Others' windows: leave.
- Cost since the last handoff: no helpers; Codex drew ten pictures on Alan's ChatGPT plan; one Opus session, compacted once.

## NEXT ACTION + PLAN
1. Jagged edges on thin things (tube rims, ladders) and dotted lines on the notebook tower: both came with the new look.
2. Classroom: shelves, desks, chairs, plant, bags. Then the outside: brick, grass, asphalt, trees, sky (`looks/photo/brick.png` and the rest are ready).
3. Corrugated edges from `looks/photo/edge.png`; paper planes with real paper; the menus' 3D windows in the new look.
4. Re-measure with the release build, also at 2560x1440; make Medium graphics cheaper than High if needed.
5. After Alan's yes: [the controller](../../docs/plan/STEAM-CONTROLLER.md).

HOLDS, his go each: money, accounts, downloads, the Roblox game and place, publishing, Windows' protections, new features.

## DECISIONS & WHY (this session)
- **Alan, 15 December evening:** the Steam version need not copy Roblox's look; better textures and light are wanted. Matching puffs and light to Roblox stopped there. Gameplay, rules, screens and layout stay the same.
- Light is worked out once by us and stored (24 MB of files in all, most of it surfaces), because live bounced light would be too slow on ordinary cards.
- The sun through the windows is part of that stored light, so planes are lit by it but do not block it.
- Surfaces are chosen by material and name in code, so the Roblox place is untouched and a new building gets its surface by itself. Moving or adding a building does need a new bake (`BAKE=1 sh tests/play/look.sh NAME`).
- The old dark strips at the buildings' feet and the painted glow on the ceiling are left out on Steam: the new light does both jobs.
- Roblox's light from above is halved on Steam, because the lamps and windows now bring their own share.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; Steam differences live in `DIFFERENT` in `tools/make_pack.py` and in `steam/`; commit by exact path; plain words for Alan; 60 frames a second stays the bar.

## CARRY NOTES / GOTCHAS
- **Alan's screen:** old test copies may have left up to eight "Windows Security" network questions. He should press Cancel on each. New builds don't ask.
- Windows sometimes blocks one Unity library in a fresh build (event 3077): the game runs, but drawing is slower. Check before trusting a speed number. Last seen 14:58 today.
- The new look shows in a match only. The main menu, practice and Low graphics keep the plain light, though they do get the new surfaces and the softer colour curve; not looked at there yet.
- Other sessions' bot matches can fill the processor; speed numbers are worthless then. Count `luau` processes first.
- The Bash tool still refuses every command; PowerShell works, and quotes inside `sh -lc '...'` get lost, so put the command in a script file.
- The free group chest on the Roblox main menu is fixed and pushed (`3b8abbe2e`); players get it with Alan's next publish.
- Waiting on Alan: the [small choices](../../docs/plan/STEAM-PLAN.md#small-choices-made-while-porting-claude-2026-12-15-say-so-if-you-want-one-different), the controller's three questions, and anything he'd change in the goal pictures.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightPaper: `3b8abbe2e` group chest opens by itself, menu chest hops · `59d1db0ea` the better-than-Roblox decision · this handoff's commit.
- FlyFightSteam: `457ccc9` puffs, sparks and neon glow at their real size · `0c459e6` the new look, first part · `956fd92` comparison test and README.
- Queued: desk-player pictures, real recordings for the 79 stand-in sounds (free packs are a download).

## KNOWLEDGE UPDATED
- STEAM-PLAN (better-looking row), the new decision note, menus page (group chest), lessons (a setting nobody reads, which light a picture was taken in, one surface per material, measure effects first). Checker: OK, 434 pages.

## POINTERS
- `game/Assets/Scripts/Show/Bounce.cs`, `game/Assets/Resources/Bounce.compute`, `Look.Real` in `Town.cs`, `Surface` and `Shade` in `Room.hlsl`, `tools/make_surfaces.py`.
