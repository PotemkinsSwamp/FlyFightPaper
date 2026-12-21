# HANDOFF — 2026-12-20 — Steam: every online step without accounts is built; game numbers and four languages next

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine/squads.luau, steam/Friends.luau, tests/play/load.ps1, tests/play/players.ps1, game/Assets/Scripts/Show/Lock.cs, Show/Wire.cs, Editor/Build.cs
**Time:** 2026-12-20 20:40 -05:00

★ START HERE: **send the Steam version's play numbers to our own server**, then **the four languages** (Alan 2026-12-20,
[decision](../../docs/decisions/2026-12-20-steam-numbers-and-languages-next-achievements-wait.md)). Numbers are done when a room and a home game
both leave the same events the Roblox game logs (its analytics calls) in the bank, and a small tool prints a day's totals. Languages are done when
Settings offers English, Spanish, Portuguese (Brazil), Simplified Chinese and Russian, and every screen shows its words in the one picked, checked
on pictures. Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: the decision above; `engine/services.luau` (line ~694, `AnalyticsService` is a stub whose Log calls do nothing), `engine/teller.luau`
> (what home may ask), `tools/make_fonts.py` (the letter sheet), `docs/plan/STEAM-PLAN.md` ("Missing" table).

## STATE (verify before acting)
- FlyFightSteam `main` at `2428937`, this PC only, clean. Pack 313 scripts; build 358 is in Alan's copy (`tools\play.ps1`).
- FlyFightPaper `main` at `df77b2923`, pushed (the post-commit hook pushes).
- Passed this stretch: rule tests 1,090/0 (`python tools\run_tests.py` in D:\FlyFightSteam); squad `three` and `friends`
  (`tests\play\squad.ps1 -Case friends`); online test with Max (ping 143 on the 80 ms line, his voice heard); `tests\play\players.ps1` (3 of 3).
- Cost: no money, nothing downloaded. One web search (Steam's language shares).

## NEXT ACTION + PLAN
1. **Numbers.** Server-side only, as on Roblox. Make the Log calls buffer events (name, user, the call's values, time, room) and write them in batches
   (a minute, and on closing) to a bank store such as "Numbers". Rooms have the bank already. The home game runs on the player's PC: its events go
   through the teller as a new message it allows, with a size and rate cap. Plus a reader in `bank/` for a day's funnels and economy. A privacy note
   for the store page is a release item (the lawyer item), not this step.
2. **Languages.** First, the fonts (Alan's go is given: free fonts from Google Fonts, safe-download rules, a Defender scan, then tell him). Choose
   ones with Russian and Chinese letters that match our lettering (Kalam, Fredoka One, Permanent Marker). Show him a sample line in each before using
   them. Then a Roblox-style auto-translate in the engine: every text a screen draws is looked up in a table (numbers as {1}). The table is collected
   by running the screens with a collect option, then translated by AI. Add a language choice in Settings (default: the PC's language). Chinese needs
   thousands of letters: a sheet of its own or letters drawn on demand.
3. Then the remaining release items (accounts, rented machine, Easy Anti-Cheat) are Alan's hands.

HOLDS, his go each: Windows' protections, money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing,
downloads other than sound files and the language fonts, a window on his screen, any change to the fog's look.
Not now (his words): achievements (they copy Update 1's later), controller, practice mode, newer beta work into Steam. Lag: noted, not now.

## DECISIONS & WHY (this stretch)
- **Friends live in the bank** ("Friends", "FriendCodes", "LastSeen" stores; the keeper in `engine/squads.luau`). A 4-letter code each.
  Recently played is filled from the rooms' own lists. Tests keep `friends=all` except the `friends` case.
- **A room costs 0.35 to 0.4 of a core and about 1.25 GB of memory** (measured with up to 8 rooms; `tests\play\load.ps1`). So the cost plan's
  2 rooms a core holds on a slower rented processor, and the machine needs 32 GB.
- **The players' copy** (`PLAYERS=1` or `RELEASE=1` builds) takes no test commands and checks fingerprints of the scripts, town and engine files
  at start. The big art folders are left to Steam's file check and Easy Anti-Cheat. It's a speed bump, not a wall: anything that counts is decided
  on our servers.
- **Windowless copies keep the rate their test gives them.** The screen setting used to unlock them to run about 5 times too fast.
- **The network queues hold 2048, not 512** (Unity's docs: raise both together, about 1.5 KB a place). A joining player's queue had overflowed.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden tests; tests never open a microphone; commit by exact path; never edit committed handoffs.

## CARRY NOTES / GOTCHAS
- A windowless robot must send `RoundAction:FireServer('join')` (the menu's Play) before `tests/play/ace.luau`. A room needs a bank beside it.
- In PowerShell, `$rooms` and `$Rooms` are the same name. Commands with `../` plus brackets are refused: put such edits in a Python file.
- The science-lab scripts wait harmlessly for lab props in town matches ("Infinite yield ... Volcano"): noise, not a fault.
- Still unchanged: for a brand-new player at the desk, the "Presets let you try weapons" tip covers the scoreboard strip (Roblox behaviour).
- Next script in `build/h`: 577. Next build: 359. Next own picture: 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `6bfe04f` Friends page · `bc416af` crowd of robots, windowless rate · `2cc3d70` README · `ba184a2` players' copy locked · `2428937` network queues.
- FlyFightPaper: `8572f36b3` checkpoint · `1773206d9` plan: friends · `b3c4acb28` plan: crowd numbers · `662a11e67` plan: lock · `ee979353f` plan rows ·
  `f5bfbf1a1` decision: numbers and languages next · `df77b2923` plan: achievements wait · this handoff.

## KNOWLEDGE UPDATED
- New decision note (numbers and languages next, achievements wait) and its README line. Online plan: 6b, 7 and 8's first part marked done;
  the server row carries the measured numbers. Steam plan: the cost line, and the online, voice, friends, achievements, numbers and languages rows.
  Checker: docs OK, 515 pages.

## POINTERS
- `steam/Friends.luau`, `engine/squads.luau` (friends half), `tests/play/load.ps1`, `tests/play/players.ps1`, `game/Assets/Scripts/Show/Lock.cs`,
  `game/Assets/Editor/Build.cs` (`Fingerprints`). The Steam repo's README lists every test.
