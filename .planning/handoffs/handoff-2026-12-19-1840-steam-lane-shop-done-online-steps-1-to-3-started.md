# HANDOFF — 2026-12-19 — Steam: the shop, two bugs and the file cleanup are done; online play starts with steps 1 to 3

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine, game/Assets/Scripts, tools, tests/play, steam, docs/plan
**Time:** 2026-12-19 18:40 -05:00

★ START HERE: online play, **step 1 of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md#the-steps): the server half runs as its own program and the game connects to it over a real line.**
Done when a whole match is played through the line and every test we have still passes. Then step 2 (several people in one room) and step 3 (bad internet; Alan flies it at 80).
The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: the online plan, [his answers](../../docs/decisions/2026-12-19-steam-online-play-squads-and-voice.md), `D:/FlyFightSteam/engine/net.luau` and `boot.luau` (the two halves), `README.md` there.

## STATE (verify before acting)
- FlyFightSteam `main` at `a4bd095`, this PC only, clean when written: `git -C D:/FlyFightSteam status -sb`. `build/next` = build325 = that commit; Alan's button copy (`play/`) was refreshed from it.
- Checked on it: rule tests 1,058 passed (`$env:EXE='next'; python tools\run_tests.py`); `opens.ps1 -Rounds 1` 3 of 3; `shop.ps1 -Only all`; `keys.ps1` 0 bad; `lessons.ps1` 10 of 10;
  `crawl.py LONG=110` no script faults; new `late.ps1` all ok; his copy started once, hidden, 60 frames a second at the desk.
- FlyFightPaper `main`: pushed with every commit. Other lanes have uncommitted files there: not ours.
- Cost: no money, no helper agents in this stretch; Codex pictures and Astra for the shop on his ChatGPT plan. Context about 44% at handoff.

## NEXT ACTION + PLAN
1. Steps 1 to 3 of the online plan (his go, 2026-12-19). Nothing to download: Unity Transport comes with the Unity we have.
2. Each on its own go, in this order: 4 the bank (saves), 5 rooms and squads of 4 (the menu's picture first), 6 voice (how it works in words first), 7 the crowd of robots.
3. His call, open: the $2.49 jar price, the achievements list, his ears on the sounds, a hangar overhaul.

**Not now, his words:** controller; practice mode; newer beta work into Steam; a third weapon and full yaw, pitch and roll are backlog.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- **No Fish-Net.** Our two halves already send each other packed bytes; they only lack a line between two programs. Steam's own network takes the line's place at release, so the line
  sits behind one small file.
- **Steps 1 to 3 before saves and squads,** so the feel with delay is known early.
- **Voice at launch** (Alan; I had suggested none). Who hears whom is his table of 2026-12-16 and already coded in `VoiceService`; last words before the fold become possible on Steam.
- The 7,500 Paper pack is $5.49 on Steam and stays 549 Robux on Roblox ("No, don't do that").
- ProfileStore's file is packed with its notes: it is somebody else's, under the Apache licence.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change; idea in words before any new screen or mechanic.

## CARRY NOTES / GOTCHAS
- **Measured, one person and eleven bots:** joining sends 12 MB (2.2 squeezed) because the server describes the whole room; a match 110 to 140 KB a second in 60 sends (a third squeezed);
  the server 4 to 5 ms of 16.7. Aims: under 30 KB a second, under 2 s to join.
- `Net.serve` and `S.send` know one player (`boot.luau` makes "Pilot" itself); both sides share one clock (`Host.cs`, `Began`), a server elsewhere must tell its time.
- Two rule-test runs at once spoil each other. At most three games at once on this PC.
- In make_pack the edits of FittedMotion, SkinShapes, MythicalMotion, LaunchThrow and MatchTips go when `update1/game.txt` names a later copy; Update 1's own SkinShapes needs the UFO fix when it is merged.
- The pack maker now stops when Alan's, Claude's or Codex's name is left in a script (`tools/bare.py`, `NAMES`).
- `Testers:24 GetConfigAsync` in the logs is old and harmless (a Roblox live setting; it just asks again every minute).
- Removing a pack copy made with folder links: delete the links first, or the real pictures go with them.
- A release needs a Linux server: a Linux script runner and Unity's Linux piece, both downloads.
- Next script number in `build/h`: 470. Next build log: 326. Next picture: 9069.
- AAR: I called the Enter fault "in both games" from reading one key handler; Roblox had already lost it. Check the current code of both before saying "both".

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `20abf45` cat and AMD's licence · `0a84c9b` shapes that bend · `d4eb955` cat's leg and head · `104a09c` the new shop · `53e3dc3` UFO guns, chest note · `344ae3c` $5.49 · `a4bd095` two bugs, notes out, Catnap LLC.
- FlyFightPaper: `bcf073d5c` shop docs · `f186804a5` UFO fix · `de7c413e7` Steam notes · `8d5aed1a4` the folded tip · `15fee6a07` online plan · and this handoff's commit.

## KNOWLEDGE UPDATED
- Online plan (new), STEAM-PLAN tables, the "nothing of Roblox" note, decision note and its README line, HOME. Docs checker: OK.

## POINTERS
- `D:/FlyFightSteam/engine/net.luau` (serve, join), `boot.luau` (startServer, startPlayer), `game/Assets/Scripts/Engine/Host.cs` (Post, Mail, Machine), `tests/play/`.
