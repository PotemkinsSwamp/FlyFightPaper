# HANDOFF — 2026-12-21 — Steam: caught up with the beta and Update 1, committed; not yet in Alan's copy

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/update1, tools/make_pack.py, tools/online_edits.py, tools/take_update1.py, engine, bank, game/Assets/Scripts/Show, words, tests/play
**Time:** 2026-12-21 05:32 -05:00

★ START HERE: **put the caught-up version into Alan's copy**: run `tools\play.ps1` in `D:\FlyFightSteam` while his game is closed, then check that it starts and reaches the menu and a match without errors. Done when his desktop button
opens this version. Alan paused the work at 05:30 ("pause and save work"); start again on his word. Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [the 04:00 handoff](handoff-2026-12-21-0400-steam-lane-languages-finished-pictures-shrunk.md), [today's ruling](../../docs/decisions/2026-12-21-steam-catches-up-with-the-beta-and-update-1.md),
> [the Steam plan](../../docs/plan/STEAM-PLAN.md), [what differs from Roblox](../../docs/plan/STEAM-ROBLOX-GAPS.md). Memory: context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `a49e04d` (local git only). Only `art/props/codex-log.txt` and `art/props/work/` (14 MB of Codex's leftovers) are left out on purpose. Build 373 in `build/next`.
- Joined with the beta's `d420d0f66` (`update1/game.txt`) and Codex's Update 1 as it stood that night. **Alan's copy (`play/`) is still the version before it (build 369).**
- On the final version: rule tests 1,107 passed, 0 failed (`$env:EXE='next'; python -X utf8 tools\run_tests.py`); keys 0 bad; all ten ways into a lesson take off (eight in one run, the report card and the results after the test was
  mended); the mouse held in all 2,774 frames of a flight; 60 frames a second in a match at 1920 by 1080, with one stop of 0.48 s as the match opens.
- On build 373 before the new mouse aim, not repeated since: the saving tests, the shop, nasty, evening and online tests (all fine), and the button test in Russian for the hangar, the shop and the new pages (209 presses, no faults).
- Tours of the pages in English, Spanish, Portuguese, Chinese and Russian: no error lines.
- Nothing of ours is running.
- Cost: no money, no helper agents, one Codex job (Astra, five props). This session's context: over 40%.

## NEXT ACTION + PLAN
1. Alan's copy, as above.
2. A quick look at what was changed last and not seen on screen: the 12 new crash lines in four languages, and the shorter word on the Gear tab (Russian "Оружие", Portuguese "Armas").
3. Then the play-test of Update 1's parts as a player (meteors and snowballs, the map vote at the desk, the album, Prestige, the pass rewards). Alan put the catching-up before it.
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY
- The new mouse aim came along although it was made after the first version taken: Alan had flown and approved it on Roblox. It sits together with Steam's closer nose (2026-12-19). He has not flown the two together.
- Left out on Steam: the renewed mouse hold (our window holds the mouse), the "play one beginner match first?" question, the Oof! fold effect (with the Noob Blade), the group's Free chest.
- The best pilots' list and the Feedback page use our own bank. Without the bank the board shows only your own row.
- The clown, chess pieces and clipboard were other people's models; Astra made ours.

## CONSTRAINTS / PRINCIPLES
- As in the 04:00 handoff, except that newer beta work may come in now. The beta session may ask for a quiet PC while it measures: hold our runs until its word.

## CARRY NOTES / GOTCHAS
- An old Steam edit can still fit and yet switch off something new: one hid the new ceiling. Look at the old edits again after each newer version.
- Tests now take off by pressing the plane on the desk (`Row.Launch`); the LAUNCH button and the pause menu's Training are gone in the beta.
- `ChaseCamera` is changed by both the beta and Update 1; how the two are joined is in `SETTLE` in the Steam project's take_update1.
- A new Chinese letter needs the Steam project's make_fonts (over two minutes); none is missing now.
- Old, not looked into: about once in many runs the log has "taking up what trail1 did: NullReferenceException".
- Next build 374, next script in `build/h` 585, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `bf32e32` Astra's five props; `a49e04d` the catch-up.
- FlyFightPaper: this handoff's commit (docs).
- Queued: a native speaker's check before release; achievements wait for Update 1's on Roblox; on hold by Alan's word: controller, practice mode, lag, a third weapon, full yaw, pitch and roll.
- In Alan's hands: Steam account, Easy Anti-Cheat, a rented machine at launch, the privacy note and a look at the characters by the lawyer, his ears on the sounds, Nvidia and AMD licence texts, a weak PC or Steam Deck, the Flight Pass price.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Update 1 row, what is missing) · `docs/plan/STEAM-ROBLOX-GAPS.md` (five rows) · `docs/decisions/2026-12-21-steam-catches-up-with-the-beta-and-update-1.md` (new) · `docs/workshop/lessons.md` (two lessons). Checker: docs OK.

## POINTERS
- In the Steam project: `tools/take_update1.py`, `tools/make_pack.py`, `tools/online_edits.py`, `tests/play/aim.luau`, `folds.sh`, `trails.sh`, `lessons.ps1`, `nastybooks.ps1 -Case board`.
