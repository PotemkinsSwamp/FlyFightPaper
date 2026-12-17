# HANDOFF — 2026-12-17 — Steam: the dressing screen works in the PC game, the old students are gone; next the newest Update 1

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine, D:/FlyFightSteam/steam, D:/FlyFightSteam/tools, docs/decisions
**Time:** 2026-12-17 00:40 -05:00

★ START HERE: bring the PC game up to today: Codex's newest Update 1 (its test place of 2026-12-17 00:03) joined with today's Roblox game. Done when `python tools/check_assets.py` names nothing new as missing, a match starts and ends on all three maps, and `python tools/run_tests.py` still passes. Opening step: `python tools/take_update1.py` in `D:/FlyFightSteam` (it now joins without a clash), then the numbers below.

> Read on demand: `D:/FlyFightSteam/README.md`, [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md). Memories: test-windows-stay-hidden, characters-genderless-pieces, context-hook-means-hand-off.

## STATE (verify before acting)
- FlyFightSteam `main` at `a6bf624`, clean, this PC only. FlyFightPaper: this handoff's commit, pushed.
- Rule tests: 1026 passed, 0 failed (`python tools/run_tests.py`). 60 frames a second at the desk and in the air with the PC half busy.
- The game runs on yesterday's Update 1 with the Roblox game it was joined with (`update1/game.txt` = `4f42367cc9b7`); the rule tests run on today's game.
- Cost since the last handoff: no helpers, no Codex; this session's own work only.

## NEXT ACTION + PLAN
1. **The newest Update 1.** Codex has uploaded all its art: scripts name about 130 Roblox numbers instead of local files. Its register (read only): `C:/Users/gutie/.codex/worktrees/update-one/FlyFightPaper/future/update-one/assets/registry.json`, name to number. Pictures: the same names lie in the Roblox versions folder `content/textures/firstfold_vault_paper` (subfolders too); only `SnowNotice.png` was not found there. `LabPrint.png` is our `LabPrints.png`. Models: 38 for skins, trails and paws from the `.mesh` files under `future/update-one/wind-up-rex`, `snap-attack`, `cursed-plush` and its `paw`, `paw/ghost`; 44 snow shapes from SnowStudy, which no longer carries them in its script. `build/h/reg.py`, `reg2.py` list what is missing.
   In `tools/make_pack.py` the `LabPrints.luau` change then becomes one line: `rbxassetid://90822724147273` to `rbxasset://textures/firstfold_vault_paper/LabPrints.png`. Run `tools/better/check_places.py` before `make_place.py`.
   New on Roblox since then: reactions after a fold, the crowd that claps and throws paper balls, the scoreboard. `python tools/own_pictures.py` has already fetched their pictures.
2. Small faults of the pieces: headphones stand clear of flat hair; braid through a raised arm; shorts through the open cardigan; ponytail through the bucket hat's brim; a backpack touches the chair's back.
3. [The gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md).

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- Characters sit with knees out and feet together. The chairs are deeper than the stout body's thighs: bent legs went through the seat, straight ones through the desk.
- A player who has not dressed yet, and each bot, wears a mix that is always the same for the same one. Nobody starts out with a frown.
- Head pictures are the character itself in a small window, so a saved look shows everywhere at once.
- "Surprise me" keeps the skin colour. Back asks once when something is not saved. An extra comes off with a second click.
- Update 1's joined scripts are always packed with the game version they were joined with: a newer game had stopped matches from starting.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; no test window on his screen; plain words; every screen looked at full size before he sees it.

## CARRY NOTES / GOTCHAS
- A model file may only hold points its triangles use: the game fits a model into its box by its points (lenses came out stretched). `tools/body.py` sees to it.
- `build/h` scripts are not in git. Next free number: fix198. `build/h/live.ps1 -fresh "step ; step"` starts the game hidden and runs steps; `build/h/look.luau` looks at one character.
- The Bash tool does not start in this session; run .sh files through Git's bash.exe from PowerShell.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `be1b3b8` old picker out · `5696fa5` the dressing screen · then Update 1 packed with its own game version · the sitting pose · `a6bf624` the sixteen students gone.
- Queued: a save kept after reopening (the look is kept, seen), old builds to delete, speed on a quiet PC, the controller plan.

## KNOWLEDGE UPDATED
- The characters ruling (built, how people sit). Docs checker: run at commit.

## POINTERS
- `.planning/steam-dressing-screen-in-game.jpg`, `.planning/steam-characters-in-game.jpg` (sent to Alan, no word yet).
