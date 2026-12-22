# HANDOFF — 2026-12-22 — Steam: the hangar's things answer the mouse, in Alan's copy

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine/hands.luau, game/Assets/Scripts/Engine/Boxes.cs, game/Assets/Scripts/Engine/Host.cs, game/Assets/Shaders/Mark.shader, tests/play/desk.ps1
**Time:** 2026-12-22 02:21 -05:00

★ START HERE: **ask Alan whether the mechanic, the treasure chest, the clipboard and the goals board now open for him, and mend what he names next.** Done when he has said yes or named what is still off.
After that: a speed reading of his copy on a quiet PC (still owed). Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [his notes of the night](../../docs/playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md), [the 01:35 handoff](handoff-2026-12-22-0135-steam-lane-his-play-notes-mended.md), [the Steam plan](../../docs/plan/STEAM-PLAN.md).
> Memory: click-check-like-a-player, context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `489d15b` (local git only). Untracked on purpose: `art/props/codex-log.txt`, `art/props/work/`. Build 385 in `build/next`.
- **Alan's copy (`play/`) holds exactly this version**; his saves are unchanged (backup `build/saves-backup/2026-12-22-before-385`). His own program was started hidden on a copy of his progress: the mechanic and the chest opened with real clicks.
- He said of the 01:35 version: "Everything that you fixed seems good" (boost, shots, music, map change).
- Checks on build 385: rules 1,116 passed, 0 failed (`python -X utf8 tools\run_tests.py`); shop, evening, nasty, keys, opening, every saving and online test good; `tests\play\desk.ps1` 23 of 23. Lessons: four of ten failed in the full run because the menu took 15 seconds on the overloaded PC; each passed alone.
- Speed: still not proven on a quiet PC (91 to 100% busy with other projects all night; menu 13 to 16 seconds after the click).
- Nothing of ours is running.
- Cost: no money, no helper agents, no Codex jobs. This session's context: over 40%.

## NEXT ACTION + PLAN
1. His answer (above).
2. A match at 1920 by 1080 on a quiet PC must hold 60 frames a second, the menu 10 to 12 seconds after the click. Done when both are written down or the slowdown is found.
3. When the beta's six guns are live: take the newer beta over (`tools/take_update1.py`, then `tools/make_pack.py`).
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY
- The mouse asks the room only when nothing on the screen takes it, and then only the first part it meets, as on Roblox: an open sheet covers what is behind it.
- The light round a thing (Highlight) is drawn with a tiny fixed nudge now, not one that grows with the slope: with the old one the mechanic's light came through the sign in front of him.

## CONSTRAINTS / PRINCIPLES
- As in [the 01:35 handoff](handoff-2026-12-22-0135-steam-lane-his-play-notes-mended.md).

## CARRY NOTES / GOTCHAS
- `_G.tap` in the test helpers tells a button it was pressed. It says nothing about the mouse. Things in the room need `click X Y` (see `tests/play/desk.ps1`).
- `build.ps1` stops waiting after 280 seconds; on a busy PC the build may still be going. Look for "done" at the end of `build/h/buildNNN.log` before starting the game (one test ran on a half-written build and showed a room without its hangar).
- `tests/play/lessons.ps1` starts pressing 7.5 seconds after the start; with a slow menu it fails for that alone. Run the failed ones again with `-Only`.
- Phones aside, only the hangar has buttons on things in the room (looked through all scripts); the Range's boards take taps on a phone and keys on a PC.
- Next build 386, next script in `build/h` 585, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `489d15b` the hangar's own things answer the mouse.
- FlyFightPaper: this handoff's commit (docs).
- Queued, and in Alan's hands: as in [the 01:35 handoff](handoff-2026-12-22-0135-steam-lane-his-play-notes-mended.md).

## KNOWLEDGE UPDATED
- `docs/playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md` (his next play) · `docs/workshop/lessons.md` (a test that presses a button by its name is not a click). Checker: docs OK.

## POINTERS
- In the Steam project: `engine/hands.luau` (`onPart`, `find`), `game/Assets/Scripts/Engine/Boxes.cs` (`OnFace`), `tests/play/desk.ps1`, `build/h/track.ps1`.
