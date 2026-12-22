# HANDOFF — 2026-12-21 — Steam: Update 1 played through as a buyer, the shop delivers again, all of it in Alan's copy

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/update1, tools/make_pack.py, tools/online_edits.py, tools/take_update1.py, engine/world.luau, game/Assets/Scripts/Show/Sparks.cs, words, tests/play
**Time:** 2026-12-21 23:55 -05:00

★ START HERE: **measure the speed of Alan's copy on a quiet PC** (nothing else heavy running: look at the processor first). A match at 1920 by 1080 must hold 60 frames a second, and the menu should come about 10 to 12 seconds after the click.
Done when both numbers are written down, or the slowdown is found. Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [the 05:32 handoff](handoff-2026-12-21-0532-steam-lane-caught-up-with-beta-and-update-1.md), [the Steam plan](../../docs/plan/STEAM-PLAN.md), [what differs from Roblox](../../docs/plan/STEAM-ROBLOX-GAPS.md).
> Memory: context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `41e9a28` (local git only). Untracked on purpose: `art/props/codex-log.txt`, `art/props/work/`. Build 374 in `build/next`.
- Joined with the beta's `0675254b1` (`update1/game.txt`) and Codex's Update 1 place as saved at 21:58 on 2026-12-21. The beta's `a83b83085` (Roblox's own loading layer) is not needed on Steam.
- **Alan's copy (`play/`) holds exactly this version**; his saves are unchanged (backup `build/saves-backup/2026-12-21-before-374`). Started on a copy of his progress: the menu, a bought chest and a match worked, no error lines.
- Checks: rules 1,109 passed, 0 failed (`python -X utf8 tools\run_tests.py`); shop, evening, nasty, keys, the opening, and all saving and online tests good. Lessons: nine of ten roads in the full run; the tenth (from the vote) failed there on
  a slow PC and passed alone, also after 40 seconds of waiting at the desk. Two shop cases and the opening check were out of date and were mended first. After these runs only names on a board and eleven translations changed.
- **Speed not proven:** the PC was 85 to 99% busy with other projects all evening. In that state 48 frames a second at 1080p. The only drawing change since the last good reading (60) is in how particles fade.
- Nothing of ours is running.
- Cost: no money, no helper agents, no Codex jobs. This session's context: over 40%.

## NEXT ACTION + PLAN
1. The speed reading above.
2. Then what Alan asks for. Nothing in the port waits on us; see "In Alan's hands" below.
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY
- Buying is switched on when Codex's scripts are taken in, and the pack maker refuses a pack with buying off. Codex's test place has it off on purpose, and it came along with the catch-up (`a49e04d`): for most of 2026-12-21 bought things did
  not arrive. Practice money only, and no order of Alan's was lost.
- The "View profile" paper hides once a title or a picture card is worn: both sit in that corner, and whoever wears one has found the profile.
- In Chinese, Extra Crispy is "burnt just right" and Cold Blooded "ice-cold, merciless": the closer words need letters our font does not have.

## CONSTRAINTS / PRINCIPLES
- As in the 05:32 handoff.

## CARRY NOTES / GOTCHAS
- `live.py start` rebuilds `build/pack` each time: never start one while a test track runs.
- Matches ended with the dev button pay no pass XP, same as Roblox. `build/h/passmatch.luau` books one as played, for tests.
- A name shown for someone outside the room needs `KeepName` (GuiService), or it is translated when it is also a word ("Max").
- Old, not looked into: about once in many runs the log has "taking up what trail1 did: NullReferenceException".
- Seen, same as on Roblox, left alone: the achievement ticket lies over the prize's card for a moment; "1 season items earned"; Prestige's prize art says it comes later.
- Next build 375, next script in `build/h` 585, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `919f22e` four faults mended and the beta's newest fixes in; `34ab448` bought things arrive again; `c4243a9` names on the best pilots' board; `41e9a28` the weather cards' names in four languages.
- FlyFightPaper: this handoff's commit (docs).
- Queued: a native speaker's check before release; achievements wait for Update 1's on Roblox; on hold by Alan's word: controller, practice mode, lag, a third weapon, full yaw, pitch and roll.
- In Alan's hands: how the new aim feels on Steam; the Steam account, Easy Anti-Cheat, a rented machine at launch, the privacy note and a look at the characters by the lawyer, his ears on the sounds, Nvidia and AMD licence texts, a weak PC or
  Steam Deck, the Flight Pass price.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Update 1 row, the profile paper) · `docs/workshop/lessons.md` (three lessons: play new parts by hand, no heavy jobs beside a timing test, a test place's settings come along). Checker: docs OK.

## POINTERS
- In the Steam project: `tools/take_update1.py` (under 5 minutes now), `tests/order.luau`, `tests/play/breaks.luau`, `tests/play/shop.ps1`, `build/h/track.ps1`.
