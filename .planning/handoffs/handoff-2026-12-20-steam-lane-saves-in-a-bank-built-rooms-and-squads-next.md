# HANDOFF — 2026-12-20 — Steam: saves live in a bank of our own (online step 4 done); rooms and squads next, on Alan's go

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/bank, engine, steam, game/Assets/Scripts/Engine, tools, tests/play, docs/plan
**Time:** 2026-12-20 01:08 -05:00

★ START HERE: **step 5 of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md#the-steps), rooms and squads of 4, waits for Alan's go.** First thing then: the squad on the main menu in words, and one concept picture from Astra drawn over a real
screenshot of our menu, for his yes before anything is built. Done when he has said yes to the picture, and then when three copies on this PC can squad up, ready up, play in the same room and come back together.
The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: the online plan (squads, steps), `D:/FlyFightSteam/README.md` (commands, "Where saves are"), `D:/FlyFightSteam/docs/CHECKED.md` (what was tried).

## STATE (verify before acting)
- FlyFightSteam `main` at `0175439`, this PC only: `git -C D:/FlyFightSteam status -sb`. `build/next` = build339 = that commit; both of Alan's buttons (`play/`) were refreshed from it.
- On build339: rule tests 1,071 passed (`$env:EXE='next'; python tools\run_tests.py`), `nastybooks` teller and room, `lessons.ps1`, `evening.ps1 -Bad "40 5 2"`, `nasty.ps1`, `opens.ps1 -Rounds 1` (`build/h/last.log`).
- On build333 (the same but for one line about which shape counts as the small one): every other `nastybooks` case, `keys`, `late`, `shop`, `crawl`.
- FlyFightPaper `main`: pushed with every commit. Other lanes have uncommitted files there: not ours.
- Cost: no money, no helper agents, nothing downloaded.

## NEXT ACTION + PLAN
1. Step 5 on his go (above). A player who goes from home to a room must close the save at the teller first; lessons stay on the own PC.
2. Each on its own go after that: 6 voice (how it works in words first; last words = the 5 seconds before a fold, memory only), 7 the crowd of robots (what a server and a teller can carry).
3. His call, open: the $2.49 jar price, the achievements list (I draft, he picks), his ears on the sounds, a hangar overhaul. The small Roblox fault below.

**Not now, his words:** controller; practice mode; newer beta work into Steam; a third weapon and full yaw, pitch and roll are backlog.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- **Two programs, not one.** The bank only keeps saves (plain Python, no game in it); the teller is our own game without a room, so prices, chests and the shop have one set of rules everywhere.
- **The game's own saving code is untouched** (ProfileStore's lock, receipts given once). Only the store under it asks the bank: read, change, write if nobody else did, else again.
- **A player's PC only asks.** What a match at home may ask for is a list (`ASKED` in `engine/teller.luau`), with limits: 650 points a minute, 8,000 at most saved up, a finished match each 150 seconds. Measured: a good player 150 a minute, the test pilot 1,000.
- **When ours can't be reached, play goes on and nothing counts,** with a note over everything. The other way, no play at all without our server, is simpler, but a bad evening of ours would then close the game for everybody. Alan may turn it round.
- **Bought, opened and won things are saved within a second, points within ten.** More often would cost writes and gain little.
- **Update 1's free test buttons are shut where real saves are** (`trialProgress`, most of `trialPass`): anybody could have given themselves the top level or the paid Flight Pass.
- **The online button starts him at level 9** like the test bench, with his Stamps, and keeps what he does from then on. His normal button is as it was: a test bench that starts anew.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change; idea in words, then the concept on a real screenshot, before any new screen.

## CARRY NOTES / GOTCHAS
- `lessons.ps1` can fail once on a busy PC (it presses Play before the menu is on screen): repeat that one with `-Only card` before believing it.
- `bank/*/key.txt` is the servers' secret: never show or commit it (the folders it lies in are ignored by git).
- A dictionary key used twice in make_pack's DIFFERENT loses the first one silently.
- **A server's slowdown: ask which room first.** The Flight Lab took 141 ms a step, the town 5. `times` on a server now says what its hit checks cost; `server: game.ServerStorage:SetAttribute('TrialFirstRoom','Lab')` right at the start opens the Lab. `build/h/plain.ps1 NAME PORT [Lab]` measures one room around the first take-off.
- When a step takes longer than 16.7 ms the server does up to six at once to catch up, so a small overload looks like a huge one.
- Known gaps: who a player is, is believed until Steam's ticket; the bank listens to this PC only and has no encryption (a rented machine needs both); paid chests by country are one setting per teller; practice payments still give Stamps for nothing until Steam's real ones; joining only with `-join`.
- **A small fault in the Roblox game too, not touched:** a brand-new player who leaves within half a minute and is back within 15 minutes gets no play time counted on that visit (`ProfileRuntime` playtimeMap goes below zero). One line; his go.
- Screen tests must look at what the player sees: the "nothing counts" line was set correctly and covered by the Gift Calendar.
- Pretended bad internet holds back the goodbye, so a leaving player is noticed after 10 s in tests.
- At most three games plus a server at once; never make_pack or build while tests run on `build/next`.
- Next script number in `build/h`: 504. Next build log: 340. Next picture: 9069.
- AAR: the plan said a day for step 4; it took one long evening, most of it the nasty tests, and those found six real faults.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `a235db5` the bank, the teller, the nasty tests · `1cc5d22` the online button on the bank, the note over everything, limits from measured play · `0175439` the Flight Lab's slow hit check.
- FlyFightPaper: this handoff's commit (online plan, STEAM-PLAN rows, HOME line, a playtest note).

## KNOWLEDGE UPDATED
- Online plan (Saving rewritten to what is built, steps 3 and 4 done), STEAM-PLAN table, HOME, playtest note 2026-12-19; FlyFightSteam README ("Where saves are", "The bank is hurt?") and CHECKED. Docs checker: OK.

## POINTERS
- `bank/bank.py`, `bank/look.py`, `engine/teller.luau`, `engine/services.luau` (bankStore), `engine/boot.luau` (startTeller), `game/Assets/Scripts/Engine/Bank.cs`, `steam/SentOut.luau`, `tests/play/nastybooks.ps1`, `books.ps1`, `tools/online.ps1`.
