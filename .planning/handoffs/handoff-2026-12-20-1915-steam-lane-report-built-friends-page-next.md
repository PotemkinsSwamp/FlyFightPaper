# HANDOFF — 2026-12-20 — Steam: mouse fence, Max talks, report a player built; building the Friends page now

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/game/Assets/Scripts/Show/Hands.cs, Show/Talk.cs, steam/server/PlayerReports.luau, tools/online_edits.py, tools/online.ps1, tests/play
**Time:** 2026-12-20 19:15 -05:00

★ START HERE: **build the Friends page** (step 6b of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md)), as drawn in
[friends-page.jpg](../steam-squad/friends-page.jpg) and [friends-button.jpg](../steam-squad/friends-button.jpg); Alan said yes 2026-12-20 ("start with mute and report
then do the rest in the order you recommended"). Done when two hidden copies add each other by friend code, see each other online and where, get each other under
Recently played after a match, accept a request, and Join works; then pictures checked and Alan's copy refreshed. After it, in his order: 7 the crowd of robots,
then 8's first part (the players' copy refuses test commands and changed files). Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [report decision](../../docs/decisions/2026-12-20-steam-report-a-player.md), `engine/squads.luau` (the keeper: people online, where they are, squads,
> rooms, `does.friends`), `steam/Squad.luau` (the invite list: the Friends page reuses its pieces).

A checkpoint at the 40% mark (Alan's rule): the same session carries on.

## STATE (verify before acting)
- FlyFightSteam `main` at `44738b2`, this PC only. Pack 312 scripts; build 355. Alan's copy refreshed after the report work (`tools\play.ps1`).
- Checked this stretch: report test (`tests\play\squad.ps1 -Case report`: Profile on the strip, Report on the card, the sheet, Send; 5 "sent" then "full" from one player,
  another player still "sent"; the bank kept 6); four strip buttons fit (picture); squad marks unchanged; online test with Max (he is heard, his slip shows the mic).
- Rule tests (`python tools\run_tests.py`) were queued behind the marks test in a background run at 19:13; re-run to confirm (last full pass: 1,083).
- Not proven: the cursor fence with a real mouse (Alan said "looks better now"); the game's log now names any program that takes the screen.
- Cost: no money, nothing downloaded. Windows' built-in speech voice recorded Max's 6 lines.

## NEXT ACTION + PLAN
1. Friends page: friends kept in the bank ("Friends" store, one record a player: code, friends, asks, recent, sent; "FriendCodes" code -> user; "LastSeen"). The keeper
   gets the stores from `engine/teller.luau` (`Squads.keeper({...})`). New talk: befriend (by code, or by user from Recently played), friendAnswer, join; invite allows friends.
   Recently played comes from the rooms' lists in `Keeper.read`. Page: `steam/Friends.luau`; purple Friends strip under Missions/Rewards with a count (MenuBoard edit).
   Tests run with `friends=all` (everyone a friend): keep that for the old cases, and make a new case without it.
2. Step 7, then 8's first part, each when the one before is done.

HOLDS, his go each: Windows' protections, money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look. Not now (his words): controller, practice mode, newer beta work into Steam. Lag: noted, he said not now.

## DECISIONS & WHY (this stretch)
- **The cursor:** Unity's lock re-centres once a frame, so a flick could reach the other monitor; now Windows' ClipCursor fences it in the window every frame while it is
  held (and in menus in Fullscreen/Borderless). Alt-Tab still leaves.
- **Report (Alan):** only harassment, cheating, something else typed; "not a children's game", no bans for words or names; only from the profile card; 5 an hour from one
  player on another, unlimited from different players; nothing recorded. Harassment also mutes for you (Claude's call, in the decision note).
- **Mute and Mute all** came over from Roblox and already stop a muted player's sound being sent.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden tests; tests never open a microphone; commit by exact path; never edit committed handoffs.

## CARRY NOTES / GOTCHAS
- PowerShell 5.1 strips `"` from arguments to Python: `build\h\raw.py` searches with quotes fail silently; put such searches in a Python file.
- After joining a match the player's scripts start fresh: load `tests/play/hand.luau` again before tapping.
- `client:`/`server:` test lines can't wait (no task.wait or bank calls): wrap them in `task.spawn`. No `;` inside them (it splits the steps).
- A stopped test can leave its bank (`python bank\bank.py build\bank-testN`) running and the next run gets 403: find it by command line and stop it.
- Old behaviour seen, not changed: for a brand-new player at the desk, the "Presets let you try weapons" tip stays over the scoreboard.
- Next script in `build/h`: 574. Next build: 356. Next own picture: 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `c65a46a` cursor confined, Max talks · `fd3cef6` ClipCursor fence + focus log · `44738b2` report a player.
- FlyFightPaper: `6e2c7d511` report decision, voice step done in the plan · this checkpoint.

## KNOWLEDGE UPDATED
- New decision note (report a player) and its README line; the online plan's Voice line and step 6 marked done. Checker: docs OK.

## POINTERS
- `steam/server/PlayerReports.luau`, `tools/online_edits.py` (end: report edits), `tests/play/squad.ps1` (`report`, `lock`), `Show/Hands.cs` (Fence).
