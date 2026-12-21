# HANDOFF — 2026-12-21 — Steam: the languages are finished and the pictures take 1.9 GB instead of 4.7; next, play-test Update 1's parts

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/words, game/Assets/Scripts/Engine/Speech.cs, game/Assets/Editor/Bake.cs, game/Assets/Scripts/Show/Art.cs, tools/spare_pictures.py, tools/words_left.py
**Time:** 2026-12-21 04:00 -05:00

★ START HERE: **play-test the Update 1 parts in the Steam game as a player**: breaking meteors and snowballs, the vote for the next map at the desk, the pilot album, Prestige and the pass rewards. Done when each has been used in a real
match or menu, found faults are fixed, and the tests pass. It is the last item on the list that needs nothing from Alan. Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [the 01:55 handoff](handoff-2026-12-21-0155-steam-lane-painted-words-done-in-four-languages-last-texts-next.md), [the Steam plan](../../docs/plan/STEAM-PLAN.md),
> [what differs from Roblox](../../docs/plan/STEAM-ROBLOX-GAPS.md). Memory: context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself, click-check-like-a-player.

## STATE (verify before acting)
- FlyFightSteam `main` at `e5d9f18`, clean (local git only). Build 369. **Alan's copy (`play/`) is this version**; started hidden on a test save, menu and match fine, no errors.
- Rule tests 1,106 passed, 0 failed (`python tools/run_tests.py`; they follow today's Roblox rules, so the count grows with the beta lane). The game itself stays joined with `2195187dbec1`.
- Older play tests (`build/h/track.ps1`, both tracks) passed on build 368. Build 369 after it changes only how a sentence is looked up in another language.
- Tours of every page in es, pt, zh, ru: no error lines. Button test in Russian: only names, element signs, font credits and folding news already in Russian are left on its list.
- Nothing of ours is running.
- Cost: no money, no helper agents, no Codex. About 5 hours of the PC's time in all. This session's context: about 45%.

## NEXT ACTION + PLAN
1. The play-test above.
2. Then only things that wait on Alan or on the beta lane are left (below).
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look, newer beta work into the Steam game.

## DECISIONS & WHY
- A sentence built from parts takes the first pattern whose pieces all have words, not simply the longest pattern: "Paper Pellet Gun: Weak, but fast" was cut at the comma, which left 29 of 36 item descriptions partly English.
- "Hit" on the weapon cards is now the word for damage (Daño, Dano, 伤害, Урон): the literal word was wrong and did not fit.
- Unused pictures are put aside in `build/spare/tex`, not deleted: `tools/spare_pictures.py` moves them, and moves one back when something names it again. The game writes "a picture that was put aside is asked for" if one is missed.
  The alarm was proved by putting a used picture aside on purpose.
- In Spanish a skin is feminine ("la skin"), as players say it.

## CONSTRAINTS / PRINCIPLES
- As in the 20:40 handoff of 2026-12-20. The beta session may ask for a quiet PC while it measures: hold our runs until its word.

## CARRY NOTES / GOTCHAS
- After `./bake.sh pictures`, run `python -X utf8 tools/spare_pictures.py`. A new version of the game may name a picture that is aside: run it then too.
- `play/pack/tex` is a link to `build/pack/tex`: when the pictures' format changes, refresh `play/` the same day.
- An old fault, not new: about once in many runs the log has "taking up what trail1 did: NullReferenceException" (`Engine/Host.cs`, `Take`), in logs since 2026-12-18. Nothing seen on screen. Not looked into.
- The longest mission lines are small in Spanish and Portuguese, on one line. For the native speaker's check: old Paper prices in Russian read "40,000 Бумага".
- `docs/*.md` may refuse a write for a few seconds (another program holds the file): wait and try again.
- Next build 370, next script in `build/h` 584, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `e5d9f18` the languages finished, the pictures shrunk.
- FlyFightPaper: this handoff's commit (docs).
- Queued: a native speaker's check before release; achievements wait for Update 1's on Roblox; on hold by Alan's word: newer beta work, controller, practice mode, lag, a third weapon, full yaw, pitch and roll.
- In Alan's hands: Steam account, Easy Anti-Cheat, a rented machine at launch, the privacy note and a look at the characters by the lawyer, his ears on the sounds, Nvidia and AMD licence texts, a weak PC or Steam Deck, the Flight Pass price.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Languages row) · `docs/plan/STEAM-ROBLOX-GAPS.md` (six rows) · `docs/decisions/2026-12-21-steam-everything-is-translated.md` (sizes) · `docs/workshop/lessons.md` (four lessons). Checker: docs OK.

## POINTERS
- `tools/words.py`, `tools/words_left.py`, `tools/spare_pictures.py`, `tests/play/words.ps1` (tours A to N), `tests/play/crawl.py`.
