# HANDOFF — 2026-12-16 — Steam: every map feature is tried, the newest Update 1 is in, next it becomes the ordinary game

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam, docs/decisions, docs/plan
**Time:** 2026-12-16 03:19 -05:00

★ START HERE: make Update 1 the ordinary Steam game. Done when `build/windows` and `build/pack` are Update 1, the lab's and town's stored light is fresh, the rule tests pass on it, and the old builds are gone. Opening step: the stored light (`build/h/u1bake.sh`, 30 and 1.3, with `try ice 0` so that the fog does not dim the lab).

> Read on demand: [the ruling on maps, models and real fog](../../docs/decisions/2026-12-15-steam-maps-and-models-before-menus.md), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands), `D:\FlyFightSteam\docs\CHECKED.md` (what was tried), `docs/SPEED.md` there.

## STATE (verify before acting)
- FlyFightSteam `main` at `4c997fb`, clean, this PC only. FlyFightPaper `main`: this handoff's commit. Check: `git log --oneline -3`.
- Newest game: `build/fog` with `build/pack-u1` (Update 1 of 02:03 tonight and the Roblox game as committed around 03:10). `build/u1`, `build/windows`, `build/pack` are older.
- Rule tests on the committed game: 1004 pass, 0 fail (`python tools/run_tests.py`).
- Lab and Snow Day: two minutes of fights, the round's end, the vote and the next round, no faults (`sh build/h/quick.sh MAP`). The town ran whole before the newest rules; run it again.
- Nothing of mine is running. No helpers were used since the last handoff; one main session.

## NEXT ACTION + PLAN
1. The stored light, then Update 1 as the ordinary pack; rebuild `build/next` and `build/release` (`RELEASE=1`); rule tests; a look at all three maps; delete `build/noburst`, `next2`, `next3`, `old.light`, `try.light`, `u1`.
2. Codex and the beta lane both still change things: `tools/take_update1.py` and `make_place.py` again now and then. A clash is listed and settled in `SETTLE`.
3. Saving after reopening, a run without `studio=yes`.
4. Speed at 1920x1080 and inside the pipes, on a quiet PC.

HOLDS, his go each: money, accounts, downloads other than sound files, the Roblox game and place, Codex's checkouts, publishing, Windows' protections, new features, a window on his screen.

## DECISIONS & WHY (this session)
- Alan: the swings in speed come from everything else running on his PC. Right: the same match runs at 50 or at 100 pictures a second. Don't chase averages while he works; only single slow frames that one script causes.
- The tools read the Roblox game's last commit, not its folder: another session's half-finished bounty work had got into our packs.
- Update 1's `PilotCard` is called `AlbumCard` here, because the game has a different `PilotCard` since tonight (`RENAME` in `take_update1.py`). Codex will meet the same clash when Update 1 goes into the Roblox game.
- The schoolyard snows over during the flight to Snow Day. Roblox's yard has no snow; ours had it in one step.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project and Codex's checkouts; commit by exact path; plain words for Alan; 60 frames a second stays the bar; every test window through `tools/quiet.py`.

## CARRY NOTES / GOTCHAS
- A script of Update 1 and one of the game may share a name by chance: the join then quietly keeps one of them. Look at "joined" scripts that call something missing.
- `git checkout -- game/ProjectSettings/ProjectSettings.asset` before each commit: builds leave a change there.
- Waiting on Alan, not urgent: the volcano's and the fog's pictures, the sounds page (`D:\FlyFightSteam\build\sounds-listen\index.html`), the small choices in STEAM-PLAN, the controller's three questions, old "Windows Security" questions (Cancel), one session on a real laptop, signing the game (costs money).

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `0645efe` no stop at the first snow pile · `d9a0955` the yard snows over and thaws · `f7fc6b0` newest Update 1, committed code only · `4c997fb` the card's name, CHECKED.
- Queued: controller, desk-player pictures, the AAA street corner (after the port), stronger window sun in the town.

## KNOWLEDGE UPDATED
- Steam project: `docs/CHECKED.md` (Update 1's maps), `README.md` (where scripts are read from). The Roblox docs needed nothing new since the last handoff.

## POINTERS
- `build/h/trip.sh NAME "Lab Snow Lab"` (the flights between maps), `weather.sh` (giant, rocks), `vote.sh`, `slow.sh MAP` with `slowsum.py MAP` (which script made a frame slow), `quick.sh MAP`.
