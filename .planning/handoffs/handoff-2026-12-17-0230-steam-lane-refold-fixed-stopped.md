# HANDOFF — 2026-12-17 — Steam: paid refold works, today's Roblox game joined in, stopped at Alan's word

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine, D:/FlyFightSteam/tools, D:/FlyFightSteam/update1
**Time:** 2026-12-17 02:30 -05:00

★ START HERE: make the Escape key go back a page in the PC game. Done when Escape closes every menu page and pop-up by its own close button, closes the pause in a match, and does nothing on the main menu. Opening step: `git log --oneline -3` in `D:/FlyFightSteam`, then `src/client/MenuController.luau`, `escape()`.

> Read on demand: `D:/FlyFightSteam/README.md`, `D:/FlyFightSteam/docs/CHECKED.md` ("Not tried"), [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md). Memories: test-windows-stay-hidden, context-hook-means-hand-off.

## STATE (verify before acting)
- FlyFightSteam `main` at `4c26f6a`, this PC only, clean. Rule tests: 1029 passed, 0 failed (`python tools/run_tests.py`), run before the last small edit to the mission page's words; that page was looked at after it.
- Layout check against Studio (`sh tests/layout.sh`): 323 of 326 the same; the three others are about scrolling frames. Whether they differed before today was not checked.
- The PC game is joined with the Roblox game of `2195187db`. No test game is running.
- Cost since the last handoff: no helpers, no Codex; this session's own work only.

## NEXT ACTION + PLAN
1. The Escape key (above). Nothing is written yet. The main menu's own X is called `Quit`: leave it alone.
2. A whole match on each map, since only Classroom City was flown after the join.
3. The rest of "Not tried" in CHECKED.md.
4. Old builds nobody uses, about 580 MB in `D:/FlyFightSteam/build`: `noburst`, `next2`, `next3`, `old.light`, `try.light`, `u1`.
5. Waits on Alan: the Roblox refold fault (below); his yes to [the controller plan](../../docs/plan/STEAM-CONTROLLER.md); his ears on `D:/FlyFightSteam/build/sounds-listen/index.html`; the small choices in STEAM-PLAN and the gaps list.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- Offsets on screen keep their fraction (`engine/types.luau`); Roblox cuts them to whole numbers, which left one-dot lines where two pictures join. Every menu page was looked at after it.
- The saved refold is checked as "a ready-made plane of any level, or parts you own". The sale itself still checks the level; a saved profile must never be refused because a prestige set the level back.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; no test window on his screen; plain words; every screen looked at full size before he sees it.

## CARRY NOTES / GOTCHAS
- **Fault in the live Roblox game, not touched there:** Full refold into a ready-made plane (Fighter, Striker, ...) always answers "Refold unavailable" unless the player owns all its parts. Nothing is charged. Cause: `src/shared/ProfileSchema.luau`, the line `assert(catalog:validateLoadout(intent.loadout,p.ownership,level))`. The PC version's cure is in `tools/make_pack.py` under "ProfileSchema.luau". Needs Alan's yes.
- Two faults for the Update 1 lane stand in [the handoff before this one](handoff-2026-12-17-0210-steam-lane-piece-faults-and-menu-sweep.md) (ice line, binder strip).
- Landing by itself in a test: `build/h/land.luau` (not in git): `_G.atdesk()` at the desk, `_G.land()` just before Launch. Moving the plane through the air crashes it. `build/h/ops.luau` prints what the saving code answers. Next free number fix230.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `4c26f6a` today's Roblox game, refold, fractions, mission page words. FlyFightPaper: `2195187db` the handoff before this one.
- Queued: speed on a quiet PC.

## KNOWLEDGE UPDATED
- FlyFightSteam's `docs/CHECKED.md` (repair, refill, refold, weekly chest, what is not tried). Docs checker: run at commit.

## POINTERS
- Seen this session: landing, tape repair, wind refill, paid refold into the Striker and its flight, the weekly chest from claim to prize, every menu page at 1600x900, chests and flight at 2560x1440.
