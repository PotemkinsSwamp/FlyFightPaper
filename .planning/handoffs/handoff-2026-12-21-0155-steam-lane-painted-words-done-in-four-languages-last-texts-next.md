# HANDOFF — 2026-12-21 — Steam: the game speaks four languages, painted words too; next, find the last English texts

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/words, looks/signs, tools/make_signs.py, tools/order_signs.py, game/Assets/Scripts/Show/Art.cs, Engine/Speech.cs
**Time:** 2026-12-21 01:55 -05:00

★ START HERE: **find the last texts that are still English and give them words.** `WORDS=ru python tests/play/crawl.py` in D:/FlyFightSteam presses every button in Russian (8 minutes, hidden) and ends with a list of every text
without words; players' names, element signs and font credits on it stay. Done when nothing else is on the list and the pages below have been looked at in all four languages. Goal behind it: a full working copy of the game in
Unity, minus Roblox-only things.

> Read on demand: [the 01:35 checkpoint](handoff-2026-12-21-0135-steam-lane-painted-words-being-redrawn-in-four-languages.md) (decisions of tonight) and
> [the ruling](../../docs/decisions/2026-12-21-steam-everything-is-translated.md). Memory: context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `6721cce`, clean (local git only). Build 366. **Alan's copy (`play/`) is this version**, with all of tonight's work.
- Rule tests 1,101 passed, 0 failed (`python tools/run_tests.py`). Older play tests on build 366 (`build/h/track.ps1`): all passed but one lesson start ("again": no plane) while the PC was busy with other work of mine;
  run alone it passed three times out of three.
- `words.py check`: no problems; it lacks 2 lines that are not screen texts.
- Nothing of ours is running.
- Cost: no money. No helper agents. Codex drew about 170 pictures on Alan's ChatGPT plan: the week went from 41% to 46%. This session's context: about 65%.

## NEXT ACTION + PLAN
1. The list above. After new Chinese words: `python -X utf8 tools/make_fonts.py`, or a missing letter shows as "?". Then `tools/make_pack.py`.
2. Look in all four languages at the pages not seen yet: profile and album, the other Settings and Shop pages, match results, lessons, chest openings, the gift calendar, "Pick one!", the winners' stand, the Flight Lab's posters.
   Tonight only these were looked at in the game: training board, Treasure Map, missions, Flight Pass, desk, a match in the classroom.
3. The older tests, then `tools/play.ps1`.
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY (since the checkpoint)
- Combat School in Chinese is set in our own font, on bare paper from the same card: Codex's picture tool refused that card as violence, also without words. Not asked again.
- From Codex's sheets of little pieces only the worded pieces are used, made to fit their box; from the toy-town sheet only the posters, so the town's colours stay exact ("cut", "only", "inside" in `looks/signs/signs.json`).
- "Swap" is "Cambio" in Spanish and "Обмен" in Russian, because the note is small.

## CONSTRAINTS / PRINCIPLES
- As in the 20:40 handoff of 2026-12-20. The beta session may ask for a quiet PC while it measures: hold our runs until its word.

## CARRY NOTES / GOTCHAS
- Check Chinese pictures letter by letter, enlarged: the lab card for helium came back saying nitrogen (mended in `make_signs.py`).
- The pictures by language take 600 MB on the disk (47 a language, many not compressed, because their size does not divide by 4; the English ones are the same). Worth a look before release.
- Don't run picture work beside the play tests: a lesson test failed that way.
- Next build 367, next script in `build/h` 584, next own picture 9096. Unity builds only after Unity Hub has been opened once since the PC started.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `f086b6a` the 246 sentences · `83be913` painted words by language, the folding news as whole sentences · `4817876` all 43 pictures, words for the crawl's list · `dedfe24` two Chinese pictures mended ·
  `6721cce` Swap fits its note.
- FlyFightPaper: `755a68937` the ruling · `f08c84d70` the 01:35 checkpoint · this handoff.
- Queued: a native speaker's check; achievements wait for Update 1's on Roblox; the release items in Alan's hands (Steam account, Easy Anti-Cheat, rented machine, the privacy note, Nvidia and AMD licence texts).

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Languages row) · `docs/workshop/lessons.md` (a picture's words in another language) · the ruling's note at the checkpoint. Checker: docs OK.

## POINTERS
- `tools/order_signs.py`, `tools/make_signs.py`, `looks/signs/signs.json`, `words/folds.txt`, `words/patterns.txt`, `tests/play/crawl.py`, `tests/play/words.ps1`.
