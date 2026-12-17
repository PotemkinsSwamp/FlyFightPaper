# HANDOFF — 2026-12-17 — Steam: piece faults mended, every menu page looked at as a real player

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools, D:/FlyFightSteam/engine, D:/FlyFightSteam/game
**Time:** 2026-12-17 02:10 -05:00

★ START HERE: try the last things on the port that nobody has tried: a paid Full refold after landing at the desk, and the weekly chest from the Mission Planner. Done when both are seen working in the hidden PC game and their line in `D:/FlyFightSteam/docs/CHECKED.md` ("Not tried") is gone. Opening step: `git log --oneline -5` in `D:/FlyFightSteam`, then read that section.

> Read on demand: `D:/FlyFightSteam/README.md`, `D:/FlyFightSteam/docs/CHECKED.md`, [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md). Memories: test-windows-stay-hidden, context-hook-means-hand-off.

## STATE (verify before acting)
- FlyFightSteam `main` at `d39b60e`, this PC only, clean. Rule tests: 1029 passed, 0 failed (`python tools/run_tests.py`).
- The PC game is joined with the Roblox game of `ffbcd2dde`. The Roblox game has moved on since (`6cf2e9620`: the backpack's Later closes the whole backpack; a repair tapes the plane, a refuel lifts it). `python tools/take_update1.py` takes it over.
- Nothing of mine is running. Cost since the last handoff: no helpers, no Codex; this session's own work only.

## NEXT ACTION + PLAN
1. The untried things above.
2. Take over today's Roblox changes again, then play one match on each map.
3. Delete old builds nobody uses (`noburst`, `next2`, `next3`, `old.light`, `try.light`, `u1` in `D:/FlyFightSteam/build`).
4. Waits on Alan: his yes to [the controller plan](../../docs/plan/STEAM-CONTROLLER.md); his ears on the sounds page (`D:/FlyFightSteam/build/sounds-listen/index.html`); the small choices in STEAM-PLAN; the choices in the gaps list.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- Headphones have one bow per hairstyle, a smooth arch as high as the hair in the middle; buns and puffs stand beside it. Under a hat the wide bow goes over the hat.
- Puffs vanish under a hat (no room for them); a ponytail comes out below the brim.
- A frame limit (30, 60, Highest) in Settings, Screen. It keeps step with the screen when it can, so movement stays even. Saved with the player's settings.
- With nothing for real money, the chest pages put the one button in the middle; both places return by themselves once there is a price.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; no test window on his screen; plain words; every screen looked at full size before he sees it.
- Look at the menus as a real player (`-option "seed=3"`, without `studio=yes`): the Studio mode shows invites and Robux that players never get.

## CARRY NOTES / GOTCHAS
- **For the Update 1 lane (Codex), two faults in its place, put right in the PC version only:** (1) the snow script lost the line that says which shapes are ice, so ice looks like snow (`future/snow-day/SnowStudy.luau` line 66 has it); (2) `ProfileView.luau` cuts the binder's cover from a packed picture sheet as if it began at 0, so a violet strip shows beside Prestige and Achievements; the piece begins at 8, 8 (`src/first/UISheets.luau`).
- After each take-over, open Settings: our rows there are placed by hand, and a new row of the Roblox game landed on top of one.
- `build/h/cuts.luau` (not in git) lists pictures cut across a sheet's edge; `build/h/desk1.luau` dresses and films the seated player. Next free number fix225.
- Clothes change between matches only, not while sitting in one.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `504c105` notes · `ada2eb6` headphones, ponytail, puffs, frame limit · `b70ea49` binder strip, chest page, visit numbers · `d39b60e` chest pages, chance bar. FlyFightPaper: `ee46cba43` the handoff before this one · `d95a3779a` gaps list.
- Queued: speed on a quiet PC.

## KNOWLEDGE UPDATED
- The gaps list (frame limit). FlyFightSteam's `docs/CHECKED.md` (settings, the two faults of Codex's place, what was tried). Docs checker: run at commit.

## POINTERS
- Seen this session as a real player: main menu, Rewards, Gift Calendar, Missions, Emotes, Shop, chests (bought, opened, worn), Training, profile with all tabs, Hangar, Settings; in a match: the desk, the air, the death card with React, the winners, the report card, the vote. Sizes 1600x900, 1920x1080, 2560x1440.
