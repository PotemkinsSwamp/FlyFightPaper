# HANDOFF — 2026-12-22 — Steam: the hangar's clipboard is quiet, the goals board lights up whole, in Alan's copy

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools/make_pack.py, game/Assets/Scripts/Show/Signs.cs, game/Assets/Shaders/Mark.shader, tests/play/desk.ps1
**Time:** 2026-12-22 02:45 -05:00

★ START HERE: **ask Alan what else he sees in his copy, and mend what he names.** Done when he has nothing left, or it is mended and in his copy.
Then a speed reading of his copy on a quiet PC (still owed). Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [his notes of the night](../../docs/playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md), [the 02:21 handoff](handoff-2026-12-22-0221-steam-lane-hangar-things-answer-the-mouse.md), [the Steam plan](../../docs/plan/STEAM-PLAN.md).
> Memory: click-check-like-a-player, context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `9d95a44` (local git only). Untracked on purpose: `art/props/codex-log.txt`, `art/props/work/`. Build 386 in `build/next`.
- **Alan's copy (`play/`) holds exactly this version**; his saves are unchanged (backup `build/saves-backup/2026-12-22-before-386`).
- Checks on build 386: rules 1,117 passed, 0 failed (`python -X utf8 tools\run_tests.py`); the hangar under the real mouse 23 of 23 (`tests\play\desk.ps1`); outlines round other planes looked at. The long tracks (shop, lessons, evening, online) last ran on build 385; since then only two script lines and the drawing order of the light changed.
- Speed: still not proven on a quiet PC.
- Nothing of ours is running.
- Cost: no money, no helper agents, no Codex jobs. This session's context: over 40%.

## NEXT ACTION + PLAN
1. His next notes (above).
2. A match at 1920 by 1080 on a quiet PC must hold 60 frames a second, the menu 10 to 12 seconds after the click. Done when both are written down or the slowdown is found.
3. When the beta's six guns are live: take the newer beta over (`tools/take_update1.py`, then `tools/make_pack.py`).
- Asked, waiting on him: should the clipboard stop opening the Pit stop sheet on Roblox too? (`src/client/HangarWalls.luau`, `PlaneTap`; the beta lane's to do.)
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY
- The clipboard is no door: the mechanic beside it opens the same sheet (Alan). Its Health and Lift stay the plane's best, not what is left (Alan).
- A light with a wash in it (hangar things) is painted before the signs, so papers always lie on it; a bare outline (planes) still goes in last, over smoke.

## CONSTRAINTS / PRINCIPLES
- As in [the 01:35 handoff](handoff-2026-12-22-0135-steam-lane-his-play-notes-mended.md).

## CARRY NOTES / GOTCHAS
- As in [the 02:21 handoff](handoff-2026-12-22-0221-steam-lane-hangar-things-answer-the-mouse.md). Next build 387, next script in `build/h` 585, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `9d95a44` the clipboard only shows the stats, no split across the goals board.
- FlyFightPaper: this handoff's commit (docs).
- Queued, and in Alan's hands: as in the 01:35 handoff.

## KNOWLEDGE UPDATED
- `docs/playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md` (his next notes) · `docs/plan/STEAM-ROBLOX-GAPS.md` (the clipboard). Checker: docs OK.

## POINTERS
- In the Steam project: `tools/make_pack.py` (`UPDATE1`, HangarWalls), `game/Assets/Scripts/Show/Signs.cs` (`Under`), `tests/play/desk.ps1`.
