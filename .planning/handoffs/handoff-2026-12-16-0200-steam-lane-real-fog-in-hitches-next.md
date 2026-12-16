# HANDOFF — 2026-12-16 — Steam: the fog is real, whole rounds pass on all three maps, short hitches are next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/decisions, D:/FlyFightSteam
**Time:** 2026-12-16 02:00 -05:00

★ START HERE: find the single slow frames (80 to 90 thousandths of a second) in the lab and on Snow Day, then go on with the list below. Done when Update 1 is the ordinary Steam game, plays a whole round on each map without a fault or a visible stutter, and the old builds are gone. Opening step: `sh build/h/clock.sh Lab` shows the average; catch the frames over 40 and name what ran in them.

> Read on demand: [the ruling, with the fog](../../docs/decisions/2026-12-15-steam-maps-and-models-before-menus.md), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands), `D:\\FlyFightSteam\\docs\\BETTER-MODELS.md`, `docs/SPEED.md` there.

## STATE (verify before acting)
- FlyFightSteam `main` at `31fe895`, clean, this PC only. FlyFightPaper `main`: this handoff's commit. Check: `git log --oneline -3`.
- The newest game is `build/fog` with `build/pack-u1` (Update 1). `build/u1` is the one before the fog; `build/windows` with `build/pack` is today's game of 2026-12-15 17:11, its scripts packed again tonight.
- Rule tests: 990 pass, 1 fails ("wanted Paper settles once"). That one is the beta lane's unfinished Most Wanted work in `src/`, not the port: our packs read that folder as it is. Run again: `python tools/run_tests.py`.
- Whole rounds (takeoff to vote to the next map) on Lab, Town and Snow: no errors, before the fog. After it: all pipes flown end to end, the fog kills in 8 seconds with its message, chalk, powder and blizzard looked at.
- Speed, no limit, five Studios open beside it: lab 84 pictures a second, Snow Day 69, town 96. The fog costs less than can be measured, also on the weak chip.
- Nothing of mine is running.
- Cost since the last handoff: one reviewer (Sonnet, 126k tokens), Astra round three 213k on the ChatGPT plan, one main session, compacted once.

## NEXT ACTION + PLAN
1. The hitches. Then the stutter when a round changes map, if any.
2. Flying things still to try by hand: the magnet, hoops and ducts with a plane, the giant's swat, breaking meteors and snowballs, the desk vote by mouse, saving after reopening, a run without `studio=yes`.
3. Other Roblox-only tricks: the code and the maps were searched. What is left is small (painted glints on glass that now shines by itself); flight-trail and weapon puffs stay puffs on purpose.
4. Stored light again for the lab and the town (`build/h/u1bake.sh`, 30 and 1.3).
5. Codex's newest scripts and place (`tools/take_update1.py`, `make_place.py`), the rebuilt game of today, then Update 1's pack becomes the ordinary one; rebuild `build/next` and `build/release`; delete old builds.

HOLDS, his go each: money, accounts, downloads other than sound files, the Roblox game and place, Codex's checkouts, publishing, Windows' protections, new features, a window on his screen.

## DECISIONS & WHY (this session)
- Alan: real fog, no Roblox tricks (see the ruling). The fog is worked out once a frame for the air before the eye and looked up by everything drawn. Working it out for every dot looked the same but made a build take over a quarter of an hour.
- From inside a pipe the glass itself is painted with the fog behind it. The two studs of fog between pipe and floor could never hide the floor.
- Inside the fog your own plane stays visible, the rest does not: as the Roblox rule intends.
- The volcano's lava glows a third as much and reads as paint. The reviewer also missed newsprint on the outside; left as it is until Alan says so.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project and Codex's checkouts; commit by exact path; plain words for Alan; 60 frames a second stays the bar; every test window through `tools/quiet.py`.

## CARRY NOTES / GOTCHAS
- **After rebuilding a model whose outer size changed, run `make_place.py`**, or the piece is drawn shifted: the pipes' rings sat a stud off.
- A build that fails without a word: look at free memory first. Five Studios and two test games leave none for Unity.
- Test builds are for Direct3D 12 only (3 minutes when a shader changed); `RELEASE=1` makes them for every card.
- Words the scripts keep in a StringValue reach the drawing side since tonight (`engine/net.luau`).
- `try mist 0`, `try pipe 0`, `try ice 0` (the old sheet) switch parts of the fog off in a test.
- Waiting on Alan, not urgent: the sounds page (`D:\\FlyFightSteam\\build\\sounds-listen\\index.html`), the small choices in STEAM-PLAN, the controller's three questions, up to eight old "Windows Security" questions (Cancel), one session on a real laptop, signing the game (costs money). He has the volcano's and the fog's pictures and has not answered yet.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `2bfbaa7` the volcano's third round, thrown paper rocks · `635ddc0` its lava as paint · `8d3a4ab` Codex's newest Update 1 · `31fe895` the fog.
- FlyFightPaper: this handoff's commit (ruling, plan row).
- Queued: controller, desk-player pictures, the AAA street corner (after the port), stronger window sun in the town.

## KNOWLEDGE UPDATED
- The maps-and-models ruling (real fog), STEAM-PLAN (Better models). Steam project: `docs/SPEED.md` (mist). Memory: real effects on Steam. Docs checker: see the commit.

## POINTERS
- `build/h/fog.sh NAME` with `fogview.luau` (ten places), `fogfly.sh` (into the fog until it kills), `labfly.sh` (tunnel and pipes), `fogs.sh` (blizzard), `clock.sh MAP` (what each script costs), `tests/play/cost.py` (what the picture costs).
