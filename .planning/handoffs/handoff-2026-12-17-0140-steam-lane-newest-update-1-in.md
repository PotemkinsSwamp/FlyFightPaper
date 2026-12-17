# HANDOFF — 2026-12-17 — Steam: the PC game has Codex's newest Update 1 and today's Roblox game

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/update1, D:/FlyFightSteam/tools, D:/FlyFightSteam/engine, D:/FlyFightSteam/game
**Time:** 2026-12-17 01:40 -05:00

★ START HERE: mend the small faults of the character pieces: headphones stand clear of flat hair, a braid goes through a raised arm, shorts show through the open cardigan, a ponytail goes through the bucket hat's brim, a backpack touches the chair's back. Done when each is looked at in the game at the desk and in an emote without the fault. Opening step: `git log --oneline -5` in `D:/FlyFightSteam`, then `tools/characters_blender.py` (`look` and `emotes` in its first lines).

> Read on demand: `D:/FlyFightSteam/README.md`, [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md), [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md). Memories: test-windows-stay-hidden, characters-genderless-pieces, context-hook-means-hand-off.

## STATE (verify before acting)
- FlyFightSteam `main`: this PC only, clean; the take-over is `9445489`, a docs commit follows it.
- Rule tests: 1029 passed, 0 failed (`python tools/run_tests.py`).
- The PC game is Codex's test place of 2026-12-17 00:46 joined with the Roblox game of FlyFightPaper `bcd76ceaf` (`update1/game.txt` names the commit). `python tools/take_update1.py` joins again without a clash.
- Speed in the air 51 to 58 frames a second with the PC 57 to 86% busy with other work, 60 at the desk. Not measured on a quiet PC.
- Cost since the last handoff: no helpers, no Codex; this session's own work only.

## NEXT ACTION + PLAN
1. The small faults above.
2. What is left of [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md) that needs no choice of Alan's: window size and a frame limit, a controller once he says yes to the plan.
3. Ask Alan when convenient: the sounds page (`D:/FlyFightSteam/build/sounds-listen/index.html`), the small choices in STEAM-PLAN.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- Codex's art is looked up by its own register (`future/update-one/assets/registry.json`, read only), so the next upload needs no list by hand. All 87 models were compared with their originals: same shape, same way round.
- Pictures wider than 1024 count as 1024 for scripts that show a piece of one: Roblox shrinks them, and Codex's scripts count that way.
- A model's simpler far version is left out when it would smear the paint (805 of 2210 models). Measured: no speed lost.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; no test window on his screen; plain words; every screen looked at full size before he sees it.

## CARRY NOTES / GOTCHAS
- **For the Update 1 lane (Codex), a fault in its place:** the snow script lost the line that says which shapes are ice (`local ice=source.Name:match("^Ice") ...`), so on Roblox all ice now looks like snow. Its own file `future/snow-day/SnowStudy.luau` line 66 still has it. Put right in the PC version only.
- Test menu: a launch pressed within about a second of a skin swap is swallowed. Press again.
- `build/h` scripts are not in git; next free number fix210. A file there called `grp.py` breaks Python scripts run from that folder that unpack archives.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `a6bf624` the sixteen ready-made students gone · `9445489` the newest Update 1. FlyFightPaper: `f9642c497` and `bcd76ceaf` the dressing screen's handoff, pointer and ruling.
- Queued: old builds to delete, speed on a quiet PC, the controller plan.

## KNOWLEDGE UPDATED
- The gaps list (characters are in the game). FlyFightSteam's README and `docs/CHECKED.md` (the ice). Docs checker: run at commit.

## POINTERS
- Seen working in the game: all three maps, the map vote, claps and paper balls for the winners, "Throw back!", React, Flight Pass, titles, album, stamps, achievements, the Wind-Up Rex and Cursed Plush planes with their trails.
