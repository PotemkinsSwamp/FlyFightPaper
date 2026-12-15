# HANDOFF — 2026-12-15 — Steam: planes turn as in Roblox, every gun and button tried, pick your student; polish and controller next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 11:12 -05:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things (Alan: "keep working. Don't stop"). Next: see Combat School steps 14 and 15 flown by the test pilot in the new town; done when the lesson ends on its own with no error.

> Read on demand: `D:\FlyFightSteam\README.md` (every command), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands). Memories: one-studio-per-cloud-place, studio-not-drawing.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only): newest `82fa797` "No hairlines…" plus the README and test-pilot commit made with this handoff (`git log --oneline -3`).
- Rule tests in the built game: 957 pass, 0 fail (11:10). Re-run: `python tools/run_tests.py`.
- Flight against Roblox: `sh tests/turning.sh` (a 90° step at most 0.28° off, a steady turn 0.39°, a new speed 0.65 studs a second).
- Button test: five runs, over 250 different buttons, no errors after the fixes (`sh build/monkeys.sh`, not in git; it uses `tests/play/monkey.luau`).
- Real window: full screen flips to 2560×1080 and back, Quit closes the game (11:06).
- Whole-match speed was last measured 10:10 (57 to 60 at 1280×720). Not repeated since.
- Studio: mine are SteamExport and SteamLook, unsaved scratch windows; also `export_server.py` on port 8777. Others' windows: leave.
- Cost since the last handoff: no helpers, no Codex. One Opus session, compacted once.

## NEXT ACTION + PLAN
1. Combat School to its end (above): `sh build/lessons.sh` in the background, about 15 minutes.
2. A whole match again in the real window with `sh tests/play/match.sh`; still 57 or better.
3. Controller support; what the Roblox game already does for a gamepad is the measure.
4. The small faults under CARRY NOTES, then whatever still differs from Roblox when the same screens are laid side by side.
5. When Alan's screen is awake: the recorded flight path (`tests/play/path.luau`) and the bending glass against Studio.
6. After Alan's yes to the picture: the realistic outside and classroom.

HOLDS, his go each: money, accounts, downloads, the Roblox game and place, publishing, Windows' protections.

## DECISIONS & WHY (this session)
- Turning: Roblox's nose follows like a spring (measured in Play), so the port uses a spring with a push limit, not the numbers as written.
- Things with nothing behind them are hidden, not greyed: friends' tag, the shop's side tabs, every Robux button, the beta letter, the time capsule.
- The student choice is kept beside the saves on this PC and read by both sides. With real servers it must be sent to them (marked in `engine/services.luau`).
- Emotes other than the two free ones say "Not out yet": their earning route is Alan's, waiting on the beta's numbers.
- New objects get Roblox's own default names, because the game's code looks some up by them.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; Steam differences live in `DIFFERENT` in `tools/make_pack.py` and in `steam/`; commit by exact path; plain words for Alan.

## CARRY NOTES / GOTCHAS
- Waiting on Alan: the [small choices](../../docs/plan/STEAM-PLAN.md#small-choices-made-while-porting-claude-2026-12-15-say-so-if-you-want-one-different), his yes to the realistic-outside picture, the card for the Roblox bug below.
- **A real bug in the Roblox game:** in `MenuBoard.luau` "Join our group" gives an error after the menu refreshes and the free group chest never opens by itself (since `beaa71c5c`). Not touched here; a card was offered.
- Tell Alan some time: Combat School steps 2 and 7 lose their last words in Roblox too; a launch throw can draw over the winners' scene.
- Seen, not fixed: ceiling a bit dark, Wood and Plastic lighter on strong colours, hangar stripes without white, window wall's sun shadow stronger in the lobby, backpack straps half sunk, the balloon's own air puffs hard to see.
- A windowless run draws only when a picture is taken, so take one throwaway picture first or faces and photos are missing.
- Long commands are refused by the shell: put the script in a file under `build/h/`.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `1a0c685` glass, `ed360d8` pilot flies Hangar Tour, `e0cdf16` Quit and full screen, `2d2bab2` clock hands and quality, `f43b7de` no Robux or beta, `7876abf` students, `fcb6160` turning, `03e1535` names and tests, `4c220aa` pick your student, `1fb817f` friends' tag, `82fa797` hairlines and tabs.
- Queued: controller, desk-player pictures, real recordings for the 79 stand-in sounds (free packs are a download).

## KNOWLEDGE UPDATED
- STEAM-PLAN (where the port stands; small choices for Alan), lessons (four: default names, measure flying, dead buttons, tile hairlines). Checker: OK.

## POINTERS
- `.planning/steam-pick-your-student.jpg`, `.planning/steam-outside-today-vs-idea.jpg`.
