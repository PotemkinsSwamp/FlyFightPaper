# HANDOFF — 2026-12-15 — Steam: the newest town looks like Roblox and a whole match holds 60; the last checks next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 10:10 -05:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things (Alan: "keep working. Don't stop"). Next: fly Hangar Tour to its end in the new town and crash once in a lesson; done when the lesson finishes with no error and the guide line comes back after the crash.

> Read on demand: `D:\FlyFightSteam\README.md` (every command), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands). Memories: one-studio-per-cloud-place, studio-not-drawing.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only): `git log --oneline -3`, newest "Our own hard hat, burger…".
- Rule tests in the built game: 957 pass, 0 fail (10:10). Re-run: `python tools/run_tests.py` (15 s).
- A whole free-for-all in the real window, 12 planes, new town, 1280×720: 57 to 60 frames a second in every 40 s stretch, longest frame 72 ms, no errors, report card and next round came. Re-run: `sh tests/play/match.sh` (10 min, muted).
- Frame cost 14 to 15 ms of 16.7 on this fast PC: game scripts 5.3, sparks 1.7, helpers 1.8, town 1.3, signs 1.0, drawing about 3.
- `build/next` and `build/windows` are the same release build.
- Studio: mine are SteamExport (PID 31892) and SteamLook (42068), unsaved scratch windows; also `export_server.py` on port 8777. 50104 is First Fold. Others' windows: leave.
- Cost since the last handoff: no helpers, no Codex. One Opus session, compacted twice.

## NEXT ACTION + PLAN
1. Lessons in the new town (above), then team and airspace matches again in it, with `match.sh`.
2. Look again at all 34 trails (`build/trails.sh` was running at handoff) and the skins after the drawing changes.
3. More speed for ordinary PCs. 4. Small faults below. 5. Sounds by Alan's ear. 6. Realistic outside and classroom: one picture to Alan first.
- **Holds (his go):** money, accounts, the Roblox place or its saves, publishing, GitHub for the Steam folder, downloads, anything about Windows' protections.

## DECISIONS & WHY
- The town is now read from the live First Fold place, not from the older saved file: `take_place.py`, `make_place.py`, `make_kinds.py`.
- Comparisons are made with real Roblox Play in the SteamLook window (a full copy of the game, `DevMute` on), because Edit hides depth of field.
- The film-like colour curve is applied only when the place has a `ColorGradingEffect`, as in Roblox.
- Unity's grouped drawing (GPU Resident Drawer) is on: 52 to 59 frames a second at 1080p, same picture.
- Streaks and puffs outside the camera's view are not made that frame: a ball test, so nothing in view is lost.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; commit by exact path; plain words for Alan; no purchases, accounts or publishing.

## CARRY NOTES / GOTCHAS
- Ask Alan: (a) the Noob Blade skin, its trail and ten guns are Roblox's own toys, so leave it out of Steam or make another; (b) a faster Luau runner is a download (needs his go) and is the one big lever for ordinary PCs.
- Tell Alan: the window had been upside down until today; Combat School steps 2 and 7 lose their last words in Roblox too; Windows' Smart App Control blocks unsigned programs, so the finished game will need signing.
- Seen, not fixed: ceiling 8 to 15 of 255 darker than Roblox near the walls; clock hands thinner; jeans over the sweater on one student, double glasses ring, half-buried collars, hangar stripes without white, "Look rotation viewing vector is zero" once per launch.
- Built-in Wood and Plastic come out lighter than Roblox on strong colours (right on pale ones).
- Batch runs (`show.sh`) tell nothing about speed or the real window.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `776c002` mouse and pretend keys, `1b4c509` window sizes, `55cb942` trails on helper cores, `00dc3bb` slow-frame report, `fb2fde3` `2af46c5` `657f0b6` quick start, `206a9f4` window right way up, `7d65649` picture not waiting for the server, `f259942` board tiles, `bcd3ccb` typing, `9ac88d0` new town and colours, `4b6a4bc` metal, `a10a8ab` grouped drawing, `2946af2` unseen streaks, then our own trail pieces.
- Queued: choosing your own student, desk-player pictures, controller, real recordings for the 79 stand-in sounds.

## KNOWLEDGE UPDATED
- STEAM-PLAN (where the port stands), lessons (five: material pictures, the film curve, Edit hides blur, metal, check the real window). Checker: OK.

## POINTERS
- `.planning/steam-match-roblox-vs-unity.jpg`.
