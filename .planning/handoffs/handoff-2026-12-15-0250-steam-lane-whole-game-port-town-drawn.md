# HANDOFF — 2026-12-15 — Steam: the whole match runs outside Roblox, Unity draws the town, screens are next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/decisions, D:/FlyFightSteam
**Time:** 2026-12-15 02:50 -08:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things. Build the screen layer (boxes, words, pictures, buttons) in `D:\FlyFightSteam\game\Assets\Scripts\Show\`; done when the loading screen and the main menu look like `.planning/menus-1080-home.jpg` and a click joins a match.

> Read on demand: `D:\FlyFightSteam\README.md` (how it works, every command), [STEAM-PLAN section 11](../../docs/plan/STEAM-PLAN.md). Memories: one-studio-per-cloud-place, studio-play-is-shared, work-from-first-fold-place.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, on this PC only) `9fbd8cf` plus uncommitted export tools. Confirm: `git log --oneline -3` in each.
- Screenless: `./play.sh 14` loads with no errors; a match with 11 bots flies, shoots, hits. Unity: `./unity.sh` builds in 40 s, `./show.sh` takes pictures.
- Rule tests on the older stand-in: 820 pass, 22 waiting (`python tools/run_rules.py`), not re-run on the new engine.
- Studio: my SteamExport window (31892, finished, may be closed). Window 50104 holds First Fold because I opened it twice; someone is playing in it: leave it.
- Cost: no helpers, no Codex. One long Opus session; compacted twice.

## NEXT ACTION + PLAN
1. Screens: layout, words, pictures, 3D windows inside screens, clicks and typing. Then show it all in a real window.
2. Take the live place again (`tools/take_place.py`): the file used now is from 2026-12-15 01:29 but lacks the fourteen "FFP" materials and some town parts. Needs First Fold in Edit, not Play.
3. Light: match the room to Roblox (picture from the same camera spot: (-900,500,1000) looking at (0,60,0)).
4. Flying with keys, mouse and controller; HUD. 5. Smoke, trails, glow. 6. Sound. 7. The student and emotes. 8. Screen-by-screen compare. 9. Speed.
10. After that: the realistic outside (Alan, 2026-12-15).
- **Holds (his go):** anything with money, accounts, the Roblox place or its saves, publishing, GitHub for the new folder.

## DECISIONS & WHY
- Run the same game on a stand-in layer instead of rewriting 45,000 lines: [note](../../docs/decisions/2026-12-15-steam-port-the-whole-game.md).
- The world around the toys may look real: [note](../../docs/decisions/2026-12-15-steam-realistic-outside-the-toys.md).
- Both sides (server, player) run in one program and talk through a queue, so real servers later change only the queue.
- Joined parts move as one group with one place: halved the thinking time. Don't go back to a place per part.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; commit by exact path; plain words for Alan; no purchases, accounts or publishing.

## CARRY NOTES / GOTCHAS
- About 105 models and 70 pictures are other people's: grey boxes until replaced. Kalam Bold comes from Google's own font repository (free licence, `art/fonts`).
- The place's numbers and the match's differ: `RoomLook.luau` changes the light in a match.
- A stuck `flyfight.exe` blocks rebuilding: stop only your own, by number.
- Not done: `PreloadAsync` waiting for pictures; the student, Animator and key-frame animations; turn speed of AlignOrientation against Roblox.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `fe29423`, `6f8438d` bots fly, `17a9429` groups, `aa5d540` whole match, `abcc075` baked art, `9fbd8cf` town drawn.
- Queued: retire `standin/` and `tools/roblox_assets.py` once the 820 tests run on the new engine.

## KNOWLEDGE UPDATED
- STEAM-PLAN (status, where the port stands), STEAM-CHANGE-ONCE (note), two decision notes. Checker: OK.

## POINTERS
- Light reference `.planning/match-look/old-vs-bright-2.jpg`; first Unity picture `.planning/steam-town-first-look.jpg`.
