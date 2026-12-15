# HANDOFF — 2026-12-15 — Steam: skins glow and move, every special moment seen, a whole match holds 60; small faults and Alan's answers next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 12:35 -05:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things (Alan: "keep working. Don't stop"). Next: the treasure map, the hangar's and shop's 3D windows, the desk tally and the tower clock looked at close up; done when each is drawn as the game's code says, or fixed.

> Read on demand: `D:\FlyFightSteam\README.md` (every command), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands). Memories: one-studio-per-cloud-place, studio-not-drawing.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only): `1a43ae5` plus the README commit made with this handoff (`git log --oneline -3`).
- Rule tests in the built game: 957 pass, 0 fail, run after the last engine change. Re-run: `python tools/run_tests.py`.
- Whole match in the real window, 12:16 to 12:26: 60 frames a second in nearly every half-minute, 57 in one, the join slower; a frame takes 12 to 15 ms of the 16.7. Re-run: `sh tests/play/match.sh`, ten minutes, nothing else running.
- A new player's match with the developer tools off (12:27): no Robux button, winners, report card, vote, welcome chest.
- Studio: mine are SteamExport and SteamLook, unsaved scratch windows; also `export_server.py` on port 8777. Others' windows: leave. The PC's screen was asleep, so nothing new was compared with Roblox.
- Cost since the last handoff: no helpers, no Codex. One Opus session, compacted twice.

## NEXT ACTION + PLAN
1. The four things above.
2. The small faults under CARRY NOTES.
3. When Alan's screen is awake: the recorded flight path (`tests/play/path.luau`), bending glass, chalk cloud thickness, ceiling, wood and plastic on strong colours, against Studio.
4. After Alan's yes: [the controller](../../docs/plan/STEAM-CONTROLLER.md); the realistic outside and classroom (picture `.planning/steam-outside-today-vs-idea.jpg`).

HOLDS, his go each: money, accounts, downloads, the Roblox game and place, publishing, Windows' protections, new features (the controller is one).

## DECISIONS & WHY (this session)
- The controller is written up, not built: Roblox only fires with one, so it is a new feature, and new features need his OK first.
- The Shark Jet and Race Car fault was mended in the engine's shared list (`engine/make.luau`, `W.giveShapes`), not in the skins: one thrown-away shape stopped everything behind it.
- The spotlight sound is recorded with the hall's ring, because the game plays it through an echo the port doesn't have.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; Steam differences live in `DIFFERENT` in `tools/make_pack.py` and in `steam/`; commit by exact path; plain words for Alan.

## CARRY NOTES / GOTCHAS
- Waiting on Alan: the [small choices](../../docs/plan/STEAM-PLAN.md#small-choices-made-while-porting-claude-2026-12-15-say-so-if-you-want-one-different), the three questions in the controller note, his yes to the realistic-outside picture, the card for the group-chest bug in the Roblox game (`MenuBoard.luau`).
- **The Bash tool refuses every command** in this session: the text Alan's hooks load before each command has grown too long for Windows. PowerShell works; run scripts with `& "C:\Program Files\Git\bin\sh.exe" -lc 'sh /d/FlyFightSteam/...'`. Not touched, it is his setup.
- Commit words go in a file (`git commit -F`), or PowerShell cuts them: `ce611b8` and `1a43ae5` have broken titles; what they hold is below.
- Seen, not fixed: backpack straps half sunk, the balloon's own air puffs hard to see, ceiling a bit dark, wood and plastic lighter on strong colours, window wall's sun shadow stronger in the lobby.
- Looks wrong, is the game's own design: pink over the whole screen at the winners (the gum pops on the lens), the lit box round the report card (the tally note).
- The spotlight's ring was measured (2.2 seconds), not listened to.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `a41ebe7` changes heard in order, chalk cloud whole · `71e0dd9` Combat School flown to its end · `7772d11` skins glow and move · `ce611b8` ("Bending") bending skins never lose their body, hall echo, tests for special moments and skins · `1a43ae5` ("Co-Authored-By…") skins seen from below · the README commit.
- Queued: desk-player pictures, real recordings for the 79 stand-in sounds (free packs are a download).

## KNOWLEDGE UPDATED
- STEAM-PLAN (skins, special moments, speed), new [controller note](../../docs/plan/STEAM-CONTROLLER.md), lessons (six: order of changes, 1% pictures, a test's own pilot, list what is never read, one broken thing in a loop, make a fault happen first). Checker: OK.

## POINTERS
- Tests: `tests/play/skins.sh`, `dev.luau`, `sights.luau`, `match.sh`.
