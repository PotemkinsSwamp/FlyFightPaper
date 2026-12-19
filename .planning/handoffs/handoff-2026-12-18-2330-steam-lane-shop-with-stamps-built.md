# HANDOFF — 2026-12-18 — Steam: the shop with Stamps is built on practice payments; Alan's look comes next

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/steam, D:/FlyFightSteam/tools/make_pack.py, D:/FlyFightSteam/tests/play, docs/plan/STEAM-SHOP-PLAN.md, docs/decisions
**Time:** 2026-12-18 23:30 -05:00

★ START HERE: Alan plays the Steam version with his own desktop button and tries the new shop. His copy already has it. Take his notes, fix what he names, and get his
answer on one price (below). Done when he has bought things in it and says it is right. The goal behind it: an exact working copy of the game in Unity, minus the
Roblox-only things.

> Read on demand: [the shop plan](../../docs/plan/STEAM-SHOP-PLAN.md), [where the port stands](../../docs/plan/STEAM-PLAN.md), `D:/FlyFightSteam/README.md`.
> Memories: alan-opens-the-steam-game-himself, test-windows-stay-hidden, built-work-goes-in-his-game, avoid-sticky-note-and-tape.

## STATE (verify before acting)
- FlyFightSteam `main` at `16d8553`, this PC only (no GitHub), clean: `git -C D:/FlyFightSteam status -sb`. `build/next` needs no new build: the shop is scripts only.
- Rule tests 1042 passed (`$env:EXE='next'; python tools\run_tests.py`). Shop: `powershell -File tests\play\shop.ps1`, all five runs fine. Starts: 3 of 3 fine.
- Alan's button copy (`D:/FlyFightSteam/play`) was refreshed from the packed scripts after the checks. His save there is never used for tests.
- No hidden game of mine is running.
- Cost since the last Steam handoff: on his ChatGPT plan, Astra about 155,000 and 111,221 tokens (menu classroom), Codex 63,057 and 38,730 (stamps); Google pictures
  about $1. No helper agents for the shop. Main session past 40% of its context, one compaction.

## NEXT ACTION + PLAN
1. His notes on the shop. One price to settle: things at 550 Stamps (three emotes, nine Legendary trails) sit just above the 500 pack, so the window marks the $9.99 pack
   as enough, while 500 + 100 ($5.98) would do. Recommendation: make them 500, so the $4.99 pack buys them. One number in `steam/shared/Stamps.luau` plus the plan's table, then check
   again that each trail chest costs less than its average prize.
2. Answers he still owes: the studio's name ("STUDIO NAME" stands in the opening; he doesn't want his own name public); whether the Repair press lost right after a
   landing gets fixed in the Roblox game too.
3. Then: a release build check with the upscalers (`RELEASE=1 ./unity.sh`), DLSS's speed on the RTX 5080, a whole match on each map, the gloat in a match, standing blinks.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look, changes from the beta into the Steam game ("not yet").

## DECISIONS & WHY (this session)
- Stamps, 1 cent each; dollars only on Stamp packs, Paper packs and the starter pack; airmail stamp design ([ruling](../../docs/decisions/2026-12-18-steam-coin-not-dollars.md)).
- `StampBank.luau` stands where Roblox's marketplace stood, so the game's own receipt code still hands out everything. Steam's real window replaces only that file later.
- `Commerce.luau` stays in "live" mode in the Steam pack. The old edit to "mock" switched every sale off ("Shop is closed for now"); don't bring it back.
- What is paid and what is still to be given are written in one stroke in `saves/Stamps.json`; leftovers are given at the next start.
- "First buy 2x" on Paper packs stays, as on Roblox. Belgium and Brazil: no Paper packs, no starter pack, chests only earned (try it: `-option country=BE`).
- No borders on any screen; the menu's classroom is 18 separate drawings by Astra. Alan: never cut pictures apart by script; order the pieces.
- The opening runs straight into the room; settings that need a restart say so; invites are out; Escape goes back a screen.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; pictures before building new looks; hidden test windows; safe downloads (CLAUDE.md).

## CARRY NOTES / GOTCHAS
- `.gitignore` had `play/`, which also hid new files in `tests/play`; it is `/play/` now.
- `steam/shared/*.luau` goes to the game's shared scripts and `steam/server/*.luau` to its server ones, beside `steam/*.luau` for the player's side.
- The fold cam test shows the cards over the desk's own screen, so its picture looks crowded. After a real fold the desk's screen is gone; it was not looked at after a real one.
- Pictures used up to 9038; next 9039. Next script number in `build/h`: 328. The Bash tool refuses here; PowerShell works.
- Small leftovers: the hangar's orange Boost tab is faint on the cork; Flight Pass buttons say "not out yet"; a 0.4 s hitch as a match opens; one unexplained slow start on a
  single core (watch only); the starter pack's chest should become a skin in Belgium and Brazil; real payments need his Steamworks account and $100.
- AAR: the "closed" shop came from an old edit made when nothing could be bought; asking the server to say why (`not sold:` in the log) found it in one run. Writing the
  by-hand buying test first would have found it a round earlier.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: a match at 167 to 206 frames a second `6beae3b`, rug picture `a928457`, speed notes `5e39100`, five-second start and no Noob Blade `3af13b9`, the opening `a5b5c19`,
  dark room, Play and upscalers `2d0794e`, Repair, invites, Flight Pass `df5358b`, Escape and button tests `73eb488`, Alan's button `ddb3a0f`, Astra's classroom `43f4d0c`,
  no borders `616d575`, the menu's board and ruler `f90684f`, stamp designs `07e5bbe` `66af6a7`, the shop `16d8553`.
- FlyFightPaper: `62bc9956a` `f72f9c049` `c1bdd0efc` `137863d06` `d061d7fc0` `5f30bf672` `b9063df28` `2fb0687a9` `a2ca445cf` `1674462ec` `a0a8fc1a8`, and
  this handoff's commit.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-SHOP-PLAN.md` (built, what differs), `docs/plan/STEAM-PLAN.md` (where the port stands),
  `docs/decisions/2026-12-18-steam-coin-not-dollars.md` (the stamp he picked), README in FlyFightSteam. Docs checker: OK.

## POINTERS
- Picture sent: `.planning/steam-shop-built.jpg`. The approved drawing: `D:/FlyFightSteam/looks/shop/stamps/stamps-page.png`.
- [Handoff before this](handoff-2026-12-18-1705-steam-lane-standard-graphics-options.md).
