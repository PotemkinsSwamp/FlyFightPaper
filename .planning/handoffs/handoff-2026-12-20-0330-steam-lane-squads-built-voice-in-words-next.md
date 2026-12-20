# HANDOFF — 2026-12-20 — Steam: rooms and squads of four are built (online step 5 done); voice in words next, on Alan's go

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine, steam, bank, game/Assets/Scripts, tools, tests/play, docs/plan
**Time:** 2026-12-20 03:30 -05:00

★ START HERE: **step 6 of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md#the-steps), voice, waits for Alan's go.** First thing then: how it works, in plain words, for his yes, before anything is built
(who hears whom, "last words", the question asked once, mute and report, the settings). Done when he has said yes to the words; then when the right copies on this PC hear the right sound file and nobody else does.
The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: the online plan (Squads, Voice, steps), `D:/FlyFightSteam/README.md` (commands, "Rooms and squads", "Where saves are"), `D:/FlyFightSteam/docs/CHECKED.md` (what was tried).

## STATE (verify before acting)
- FlyFightSteam `main` at `97103b5`, this PC only: `git -C D:/FlyFightSteam status -sb`. `build/next` = build 342 = that commit; both of Alan's buttons (`play/`) were refreshed from it.
- On build 342: rule tests 1,071 passed (`$env:EXE='next'; python tools\run_tests.py`), and every older test once: `build/h/all.ps1` (log `all.log`, 11 minutes) and `build/h/rest.ps1` (`rest.log`). All passed. (In `rest.log`, `late-old` is a log from an earlier day.)
- Squads: `tests/play/squad.ps1 -Case three|late|gone|grown|train`; the rules alone in a second: `build/h/sqtest.ps1`.
- FlyFightPaper `main`: pushed with every commit. Other lanes have uncommitted files there: not ours.
- Cost: no money, no helper agents, nothing downloaded. Pictures drawn by Astra on his ChatGPT plan: three concepts and six small pieces.

## NEXT ACTION + PLAN
1. Step 6 on his go (above).
2. Each on its own go after that: 7 the crowd of robots (what a server and a teller can carry); 8 cheating, before release. Its first part (test commands out, code locked) can be done any time, the rest needs the Steam and Epic accounts.
3. His call, open: the $2.49 jar price, the achievements list (I draft, he picks), his ears on the sounds, a hangar overhaul, the small Roblox fault below.

**Not now, his words:** controller; practice mode; newer beta work into Steam; a third weapon and full yaw, pitch and roll are backlog.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- **No figure may look like a LEGO one** (Alan found the stud on the empty photos' outline): our own student with messy hair now, `looks/squad/outlines.png`. The concept pictures still show the old one.
- **He picked the one-sheet layout** ([decision](../../docs/decisions/2026-12-20-steam-squad-on-one-sheet.md)).
- **The teller keeps squads and rooms, in memory.** Everybody at home already talks to it, and it knows levels from its own books, so nothing is believed from a player's PC. If it restarts, squads are gone; saves are not.
- **Rooms are servers that are already running** and say every two seconds, through the bank, who is in them. Starting new ones by themselves belongs to launch, when there is a machine to rent.
- **A trip to a room happens in the same window** (1 to 2 seconds): the player's side is taken down and made new. The alternative, a second program, would show a second window.
- **"Back to menu" in a room keeps the connection**, so Join is at once; Training and the Range go home, because they always run on the own PC.
- **A squad with anybody who is no beginner goes to the others' rooms**, all of it. Squads are never moved on by themselves; somebody alone who outgrows the beginners is, after the round.
- **"Cancel", not "Not ready"** on the button, like at the desk.
- **The menu waits 1.5 seconds for a locked save, not 15** (one edit of `Loading` in make_pack): after a room died he would have looked at a bare classroom.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change; idea in words, then the concept on a real screenshot, before any new screen.

## CARRY NOTES / GOTCHAS
- **Changes to the game's own scripts for online play are in `tools/online_edits.py`**, not make_pack. Each piece of text to replace must occur once in the raw script.
- Three games is the limit: `lessons.ps1` runs three by itself, so nothing beside it (it and `shop` failed once that way and passed alone).
- A test that stops reading early (`Select-Object -First`) leaves its teller and room running: look for them and stop only your own.
- Max (the computer's friend) and the test itself meet the gift calendar and level-ups like anybody: Max therefore answers through `Squad.play()`, and `online.ps1 -Test` begins with a fresh save.
- "Nobody can reach us" is only tried with the plug pulled on one PC.
- Known gaps: who a player is, is believed until Steam's ticket; friends are the people one has flown with until Steam's list; bank, teller and rooms listen to this PC only, the line is not encrypted; paid chests by country are one setting per teller; practice payments give Stamps for nothing until Steam's real ones.
- **A small fault in the Roblox game too, not touched:** a brand-new player who leaves within half a minute and is back within 15 minutes gets no play time counted on that visit (`ProfileRuntime` playtimeMap). One line; his go.
- Never make_pack or build while tests run on `build/next`.
- Next script number in `build/h`: 529. Next build log: 343. Next picture: 9088.
- AAR: one evening and a night for a step guessed at 1 to 2 days. The rules alone (made-up clock, one second) found most faults; the plugs found the rest.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `90a56e8` rooms and squads · `149e414` the online button with Max, Training from a room · `97103b5` the new outline, three old Roblox screenshots out.
- FlyFightPaper: `fda6ff05c` the three concepts · `37d60d9b4` cheating as a step, squads in words · this handoff's commit.

## KNOWLEDGE UPDATED
- Online plan (Squads rewritten to what is built, step 5 done), STEAM-PLAN rows, a decision note and its line, a lesson on other firms' shapes; FlyFightSteam README ("Rooms and squads") and CHECKED. Docs checker: OK.

## POINTERS
- `engine/squads.luau` (the keeper, a player's line, a room's report), `steam/Squad.luau` (the screens), `tools/online_edits.py`, `game/Assets/Scripts/Show/Game.cs` (Travel), `Show/Wire.cs`, `tools/online.ps1`, `tests/play/friend.luau`.
- Concepts: `.planning/steam-squad/`.
