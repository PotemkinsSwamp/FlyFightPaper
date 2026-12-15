# HANDOFF — 2026-12-15 — Steam: Update 1's three maps and new menus run; the sounds are real recordings

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/decisions, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 18:15 -05:00

★ START HERE: finish putting Update 1 into the Steam version and take in the five helpers' work. Done when a new player can fly a whole round in the Science Lab, Snow Day and Classroom City, vote at the desk, and use the profile, album, Prestige and Flight Pass without a fault, with 60 frames a second and the rule tests green. Alan's word: the port counts as finished only then.

> Read on demand: `D:\FlyFightSteam\README.md`, [the decision](../../docs/decisions/2026-12-15-steam-port-done-with-update-one.md), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands).

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only): `b1077b7`, plus uncommitted: `RaycastLocal` in `engine/make.luau`, its check in `tests/play/shapes.luau`, the album picture size in `Art.cs`, `light/lab.*`. Check: `git log --oneline -3`, `git status --short`.
- Rule tests: last run 959 pass, 0 fail, before the look and Update 1 work of this evening. Re-run: `python tools/run_tests.py`.
- Update 1's game: `build/u1/FlyFight.exe` with `build/pack-u1`. Menus seen with real clicks; lab, Snow Day and town each visited; no faults left in the log but the snow question now added (not yet seen working).
- Today's game (without Update 1): `build/windows` with `build/pack`. `build/next` and `build/release` are older.
- Helpers at work, each in its own copy and branch on C: `furniture` (one commit), `props` (none yet), `planes` (2), `play` (2, writes `docs/CHECKED.md`), `speed` (none yet, writes `docs/SPEED.md`). Their rules: `D:\FlyFightSteam\build\h\RULES.md`.
- At most three builds or game runs at once (`tools/turn.sh`); mine may take a fourth with `SLOTS="1 2 3 4"`. `touch /c/FlyFightTurns/hold` keeps test windows shut for 20 minutes when somebody films the screen.
- Cost since the last handoff: sound-list helper 255k tokens and sound-making helper 301k (both Sonnet); the five others still running, not counted yet; one Opus session, compacted once.

## NEXT ACTION + PLAN
1. Update 1: the lab's light (30 lamps, 1.3 sky being tried; judge by the pictures), then play: blizzard and fog, icefall, giant, gerbil tubes, volcano, geyser, the desk vote at a round's end, earning Prestige, pass stages, album cards.
2. Merge helpers one at a time into `main`, read each diff and its pictures first; expect clashes in `Town.cs`, `Room.hlsl`, `Part.shader`, `Room.cs`, `Game.cs`. After them: packs again, rule tests, six views, menu tour, one light bake for the town (`BAKE=1 sh tests/play/look.sh NAME`) and the lab (`build/h/u1bake.sh`), speed.
3. Make Update 1's pack the ordinary one, then rebuild `build/next` and `build/release`.
4. Tell Alan plainly how weaker PCs do, from the speed helper's numbers.

HOLDS, his go each: money, accounts, downloads other than sound files, the Roblox game and place, Codex's checkouts, publishing, Windows' protections, new features.

## DECISIONS & WHY (this session)
- Alan: the port is done only with Update 1; AAA pass after that, one street corner first; sound files may be downloaded; the painted dark lines round blocks go (Steam only). In the decision note above.
- Update 1 is taken over by a tool, not by hand: `tools/take_update1.py` reads Codex's three-map place, finds which version of ours each script came from, joins both sets of changes into `update1/`, and fetches its local pictures. Four known clashes are settled in that file (`SETTLE`). Run it again when Codex builds a newer place, then `FFP_PACK=build/pack-u1 python tools/make_place.py PLACE` and `... make_pack.py`.
- Codex's copy of the town was older than ours, so the pack uses today's town with Update 1's two moved boats and its tape-roll contact.
- Codex's "only in the test place" guards are taken out for Steam by pattern (`REHEARSAL` in `make_pack.py`); buttons for testers and things for Robux are taken out or say "not out yet".
- Each map has its own stored light and its own room size (`Bounce.cs`); Snow Day borrows the town's until it gets its own.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project and Codex's checkouts; commit by exact path; plain words for Alan; 60 frames a second stays the bar.

## CARRY NOTES / GOTCHAS
- The first map of a game is drawn at random: a test goes to its room with `devTravel` first.
- This PC has an RTX 5080 and a Ryzen 7 9800X3D. Holding 60 here while it is busy says little about a weak graphics card; Alan hopes it does, so he needs the honest number.
- Snow pieces are shapes built while loading; if Snow Day stutters on arrival, look there first.
- The Bash tool refuses every command; PowerShell works, with scripts in files. An argument with quotes does not survive `sh -lc`.
- Nobody has listened to the new sounds. Alan's page: `D:\FlyFightSteam\build\sounds-listen\index.html`.
- Waiting on Alan: the [small choices](../../docs/plan/STEAM-PLAN.md#small-choices-made-while-porting-claude-2026-12-15-say-so-if-you-want-one-different), the controller's three questions, up to eight old "Windows Security" questions on his screen (Cancel), what he thinks of the sounds.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightPaper: `612563fee` the list of free recordings · this handoff's commit (docs only).
- FlyFightSteam: `26fc611` soft shading fixed · `fce3e92` 3D windows no longer freeze the screen · `e072d53` the outside · `59378a9` school brick, cardboard edge and dents · `b9ef522` wood grain, pool light · `1d0fdbf` painted rims gone · `56de77a` + `b1077b7` real recordings · `ebcf45c` Update 1 starts · `241ccac` the lab's own size, sun and light.
- Queued: controller, desk-player pictures, stronger window-sun stripes in the town.

## KNOWLEDGE UPDATED
- STEAM-PLAN (Update 1, sound and look rows), STEAM-SOUNDS (done), the new decision note, two lessons. Checker: OK, 441 pages.

## POINTERS
- `tools/take_update1.py`, `UPDATE1` and `REHEARSAL` in `tools/make_pack.py`, `graft` in `tools/make_place.py`, `Shape` in `Bounce.cs`, `build/h/u1rooms.sh`, `u1menus.sh`, `u1bake.sh`.