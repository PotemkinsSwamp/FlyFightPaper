# HANDOFF — 2026-12-15 — Steam: all three maps fly, and their models are being rebuilt as real things

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/decisions, D:/FlyFightSteam
**Time:** 2026-12-15 20:36 -05:00

★ START HERE: finish the maps and their models, then prove Update 1 by playing it. Done when the lab, Snow Day and Classroom City look right from a plane and close up, nobody flies through a thing they see, a whole round plays in each map, and it holds 60 frames a second. Alan's word of this evening: maps, the flights between them, models and how things work under the hood; nothing in the menus, those still change.

> Read on demand: `D:\FlyFightSteam\README.md`, `D:\FlyFightSteam\docs\BETTER-MODELS.md`, [the ruling](../../docs/decisions/2026-12-15-steam-maps-and-models-before-menus.md), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands).

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only): branch `main`; check `git log --oneline -5` and `git status --short`.
- Update 1's game: `build/u1/FlyFight.exe` with `build/pack-u1`, built this evening with everything below. Today's game (`build/windows`, `build/pack`) has not been rebuilt since the models and the newest merges: do that and look at it before trusting it.
- Rule tests: 969 pass, 0 fail, on the play-through branch and on the glass branch; not run again on `main` since the merges. Re-run: `python tools/run_tests.py`.
- Films of all the flights between the maps exist (`build/t-r4-1..4.jpg`); they work from start to finish.
- Helpers: the play-through, glass and instruments branches are merged. Still at work: `crafts` in `C:\FlyFightSteam-planes` (lab furniture and paper crafts) and `speed` in `C:\FlyFightSteam-speed` (weaker PCs, writes `docs/SPEED.md`).
- Cost since the last handoff: play-through 412k tokens, glass 455k, instruments 310k (Opus); two still running, not counted; one main session, compacted once.

## NEXT ACTION + PLAN
1. Take in `crafts` and `speed` when they report: read the diff and the pictures, merge, make the models and packs again. Then work out the lab's stored light again (`build/h/u1bake.sh`, 30 and 1.3) and the town's, since the models changed.
2. Fly it: the volcano's tunnel, the lab's clear pipes, the magnet and hoops, the ducts. So far bumps were checked with test rays only.
3. Play Codex's newest rules (heavy shots break meteors and snowballs), a blizzard, the giant's swat, the desk vote with a real click, then a whole round in each map. Run `tools/take_update1.py` again first: Codex saved newer ones at 20:10 to 20:19.
4. Speed with all models in, also inside the clear pipes, at 1920x1080; then today's game rebuilt and looked at; rule tests.
5. Make Update 1's pack the ordinary one; rebuild `build/next` and `build/release`.

HOLDS, his go each: money, accounts, downloads other than sound files, the Roblox game and place, Codex's checkouts, publishing, Windows' protections, new features, a window on his screen.

## DECISIONS & WHY (this session)
- Alan: maps, flights between them and models first; models may be rebuilt to look real, same size and place; menus wait. In the decision note above.
- Alan: test windows popped up over his work. Every test run of the game now starts on a hidden desktop (`tools/quiet.py`); helpers' copies too. Tell each new helper.
- What moves keeps its old parts, and our models ride on them (`WEAR`, `SKINS` in `tools/better/models.py`), so Codex's scripts need no change.
- In Update 1's profile page the testers' part is switched off in one place (`practice=nil` in `tools/make_pack.py`) instead of cutting out single buttons, for Codex keeps changing those.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project and Codex's checkouts; commit by exact path; plain words for Alan; 60 frames a second stays the bar.

## CARRY NOTES / GOTCHAS
- **Our own models' bump shapes were read off centre until this evening**, and the volcano stood 75 studs too low since it was made. Both fixed; both were found by looking from an odd place (under the mist) and by rays. After any new model: `python tools/better/check_places.py PLACE`, and a few rays in the game.
- The Bash tool refuses every command; PowerShell works, with scripts in files. A here-string with a lone apostrophe in a double-quoted string beside it can break the whole call: write the file with the Write tool. `build/h` is full of old scripts: take a new name, an old `plan1.py` ran by mistake once.
- A blizzard comes at 45, 160, 275 and 390 seconds: Snow Day pictures are taken between two (`build/h/snowbake.sh`). The lab erupts at 60 and 300.
- About 17 pictures, sounds and movements that matter are missing from our pack (`docs/CHECKED.md`); they need Roblox Studio.
- Waiting on Alan: the sounds page (`D:\FlyFightSteam\build\sounds-listen\index.html`), the [small choices](../../docs/plan/STEAM-PLAN.md#small-choices-made-while-porting-claude-2026-12-15-say-so-if-you-want-one-different), the controller's three questions, up to eight old "Windows Security" questions (Cancel).

## WHAT SHIPPED / OTHER QUEUED
- FlyFightPaper: `074d3e4cc` the maps-before-menus ruling · this handoff's commit (docs only).
- FlyFightSteam, by this session: `4f441e9` volcano, trees, what the lab is made of · `cb69720` fog ends at the windows, winter sun · `3a5ce97` Codex's newest scripts · `b48f193` schoolyard, giant snowman, ducts, winter outside, Snow Day's light · `37a3eb7` hidden test windows · merges `c6579d0` (play), `8c6aa1d` (glass), `89e7fb0` (instruments) · `2b14f64` volcano raised, far lawn, heaters, `check_places.py`.
- Queued: controller, desk-player pictures, the AAA street corner (after the port), stronger window sun in the town.

## KNOWLEDGE UPDATED
- STEAM-PLAN (Update 1 row rewritten, new row "Better models"), the ruling's decision note. Steam project: README, `docs/BETTER-MODELS.md`, `docs/CHECKED.md`. Memory: test windows stay hidden. Docs checker: OK, 444 pages.

## POINTERS
- `tools/better/*.py`, `tools/take_update1.py`, `UPDATE1` and `REHEARSAL` in `tools/make_pack.py`, `OutSky`/`FarLawn`/`Mirrored` in `Room.hlsl`, `build/h/eyes.sh` (pictures from given places in a map), `trip.sh` (films a flight between maps), `snowbake.sh`, `u1bake.sh`.
