# HANDOFF — 2026-12-19 — Steam: the night scene and the PC basics are built; the shop idea waits for his yes

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/game/Assets/Scripts/Show, tools/make_pack.py, tools/opening, steam, tests/play, docs/plan
**Time:** 2026-12-19 04:20 -05:00

★ START HERE: Alan plays the new opening and settings from his button and says yes or no to the shop idea in words
([the six beats](../../docs/decisions/2026-12-19-steam-night-scene-and-pc-basics.md)). On his yes: one concept picture over a real screenshot of the menu, then build.
Done when he says the shop looks like a PC game's. The goal behind it: an exact working copy of the game in Unity, minus the Roblox-only things.

> Read on demand: [the decision](../../docs/decisions/2026-12-19-steam-night-scene-and-pc-basics.md), [what PC players expect](../../docs/plan/STEAM-PLAN.md), `D:/FlyFightSteam/docs/CHECKED.md`.

## STATE (verify before acting)
- FlyFightSteam `main` at `66f8a71`, this PC only, clean: `git -C D:/FlyFightSteam status -sb`. `build/next` is that commit; Alan's button copy was refreshed from it.
- Checked: rule tests 1049 passed (`$env:EXE='next'; python tools\run_tests.py`); `tests\play\keys.ps1` 0 bad (keys, view, credits, crash note, kept after a restart);
  `opens.ps1 -Rounds 1` 3 of 3; `lessons.ps1` 10 of 10; `python -X utf8 tests\play\crawl.py LONG=110` 598 presses, nothing broke.
- Cost: Astra once (about 15 minutes) and Codex pictures on his ChatGPT plan; no money, no helper agents. Context about 42% at handoff.

## NEXT ACTION + PLAN
1. His notes on the opening (the cat, the sounds, how long it takes) and the settings.
2. The shop: his yes in words, a concept picture, then build.
3. Open to his call: the $2.49 jar price, the achievements list, his ears on the sounds, a hangar overhaul, the squad idea.

**Not now, his words 2026-12-19:** controller; practice mode (bots' level, match length) "I don't want to do that right now"; newer beta work into Steam.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- The game's heavy start-up work waits until the name is lit (2.3 s) and the nap waits until that work is done: before, the name's letters stuttered. Costs about a second.
- Crash reports stay on the player's PC: there is no place to send them to.
- The test account now keeps its settings between starts (`settings.txt` beside the saves); everything else on it still starts anew.
- Voice chat's buttons are off in the Steam game: there is no voice chat.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change; idea in words before any new screen.

## CARRY NOTES / GOTCHAS
- The menu comes about 10 s after the click (4 s of that is Unity itself), some 3 s later than with the plain name. A click or key skips the scene.
- `Hidden/Internal-Colored` must not go on the always-included list: the build then fails with "Failed to write file".
- Today's game's pack (`FFP_PACK=build/pack-today`) is older: edits to ChaseCamera and CombatController live in `UPDATE1` only.
- ffmpeg's `adelay=all=1` with `amix` never ended here and slowed the whole PC; `build/h/mix.py` mixes in Python.
- The program file's own details still say Unity; Nvidia's and AMD's licence texts are not in `LICENSES.txt` yet.
- Next script number in `build/h`: 446. Next picture: 9040.
- AAR: a picture at 16:9 hid that the credit line sat wrong on other shapes; every full-screen scene gets 21:9 and 16:10 pictures.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam `b56aebc` (Roblox words gone), `66f8a71` (this stretch). FlyFightPaper `b1e61e917`, `3bc39caf8` and this handoff's commit.

## KNOWLEDGE UPDATED
- Decision note and README line, STEAM-PLAN's table, the CatNap note (his pick); in the Steam project docs/CHECKED.md. Docs checker: OK.

## POINTERS
- `D:/FlyFightSteam/tools/opening/` (Astra's scene and its notes), `game/Assets/Scripts/Show/Opening.cs`, `Reports.cs`, `steam/Credits.luau`, `tests/play/keys.ps1`.
