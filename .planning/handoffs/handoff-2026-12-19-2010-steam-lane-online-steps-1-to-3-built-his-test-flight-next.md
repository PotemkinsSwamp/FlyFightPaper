# HANDOFF — 2026-12-19 — Steam: online steps 1 to 3 are built and tested; Alan's test flight decides

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine, game/Assets/Scripts, tools, tests/play, docs/plan
**Time:** 2026-12-19 19:43 -05:00

★ START HERE: **Alan flies the "Fly Fight Paper (online test)" button on his desktop** (his game in a room of its own server, 80 ms away, on a copy of his progress) and says whether it still feels like our game.
Done when he says yes, or his notes are fixed and he says yes then. After that step 4 of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md#the-steps), the bank for saves, on his go.
The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: the online plan (numbers and steps), `D:/FlyFightSteam/README.md` (commands), `D:/FlyFightSteam/docs/CHECKED.md` (what was tried).

## STATE (verify before acting)
- FlyFightSteam `main` at `7903639`, this PC only, clean when written: `git -C D:/FlyFightSteam status -sb`. `build/next` = build331 = that commit; both of his buttons (`play/`) were refreshed from it.
- On build331: rule tests 1,062 passed; `keys.ps1` 0 bad twice; a dying server shows its note; the online button tried hidden (his level and Paper there, 60 FPS, the server stops with the game).
- On build330 (the same but for one line, who may reach the server): `opens.ps1` 3 of 3, `lessons.ps1` 10 of 10, `late.ps1`, `shop.ps1` all good, `crawl.py` no script faults, `evening.ps1 -Bad "40 5 2"`, `nasty.ps1`, `line.ps1` on three lines.
- FlyFightPaper `main`: pushed with every commit. Other lanes have uncommitted files there: not ours.
- Cost: no money, no helper agents, nothing downloaded.

## NEXT ACTION + PLAN
1. His test flight at 80 ms (above).
2. Each on its own go, in this order: 4 the bank (saves), 5 rooms and squads of 4 (the menu's picture first), 6 voice (how it works in words first), 7 the crowd of robots.
3. His call, open: the $2.49 jar price, the achievements list, his ears on the sounds, a hangar overhaul.

**Not now, his words:** controller; practice mode; newer beta work into Steam; a third weapon and full yaw, pitch and roll are backlog.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- **Only what differs from the place file is told to a newcomer.** Both sides have the room on disk; joining went from 2.2 MB to about a quarter.
- **Where bodies are goes in small messages that may get lost,** 30 times a second; a lost one is replaced by the next, so one lost packet holds nothing up.
- **Others are drawn where they are by now,** worked out from speed and turn (compared on a recorded minute of flying, `build/h/glide.py`), not a little late as on Roblox. Their speed as shown also steers the lead ring; that is what brought the hits back.
- **The server looks back by the shooter's true delay,** less by the target's own delay when the target is a person.
- **Each parcel is squeezed by itself.** One running squeeze per player would be smaller, but Unity's version puts nothing out until it is closed.
- **The server listens to this PC only** (`Wire.cs`, one word to change on a rented machine), so Windows' firewall has nothing to ask.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change; idea in words before any new screen or mechanic.

## CARRY NOTES / GOTCHAS
- **The server works harder than the cost plan assumed:** 8 to 13 ms of 16.7 for one room, measured while the PC also drew two or three games. The biggest part is asking what overlaps what (`services.luau` `overlap`, 21%). Step 7 measures it properly; make it lighter before renting.
- Somebody joining holds the server up for about a tenth of a second (`Net.serve`, telling the room).
- Known gaps for later steps: who a player is, is taken on trust (Steam's ticket, steps 4 and 5); joining only with `-join` (rooms screen, step 5); the country setting is per server; the clock is set once at joining; the line is not encrypted (Steam's network will be).
- A windowless program is slowed by Windows: the server sets itself to high priority.
- `Start-Process powershell -Command` loses inner quotes: put the line in a file and run it with `-File`.
- `keys.ps1` can run out of its 46 seconds when the PC is busy ("nothing was fired", no "KEYS done"): run it alone before believing it.
- After every build: `git checkout a4bd095 -- game/ProjectSettings/ProjectSettings.asset` (the build rewrites it).
- At most three games plus a server at once. Two rule-test runs at once spoil each other.
- In make_pack the edits of FittedMotion, SkinShapes, MythicalMotion, LaunchThrow and MatchTips go when `update1/game.txt` names a later copy; Update 1's own SkinShapes needs the UFO fix when it is merged.
- A release needs a Linux server: a Linux script runner and Unity's Linux piece, both downloads.
- Next script number in `build/h`: 491. Next build log: 332. Next picture: 9069.
- AAR: guessed 3 to 6 days for steps 1 to 3, took one evening; estimate later steps from this.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `f33d841` steps 1 and 2 · `d6f4091` step 3 · `7903639` cheats, floods, dying server, this PC only, his second button.
- FlyFightPaper: this handoff's commit (online plan, STEAM-PLAN row, HOME line).

## KNOWLEDGE UPDATED
- Online plan (numbers now against before, steps done), STEAM-PLAN table, HOME; FlyFightSteam README and CHECKED. Docs checker: OK.

## POINTERS
- `engine/net.luau` (serve, join, air), `engine/boot.luau`, `game/Assets/Scripts/Show/Wire.cs` (the line and the server program), `Engine/Host.cs` (ILine), `tests/play/room.ps1`, `evening.ps1`, `line.ps1`, `nasty.ps1`, `tools/online.ps1`.
