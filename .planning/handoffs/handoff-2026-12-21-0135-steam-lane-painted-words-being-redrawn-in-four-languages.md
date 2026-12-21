# HANDOFF (checkpoint, the session goes on) — 2026-12-21 — Steam: every sentence has its words; the painted pictures are being redrawn in four languages

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/words, looks/signs, tools/make_signs.py, tools/order_signs.py, game/Assets/Scripts/Show/Art.cs
**Time:** 2026-12-21 01:35 -05:00

★ START HERE: **finish the 43 pictures with English painted on them, then list what is still English and give it words.** The pictures: `python -X utf8 tools/order_signs.py take`, `python -X utf8 tools/make_signs.py`
(it says which are still to draw), look at each one (`make_signs.py sheet OUT.jpg NUMBER ...`), `./bake.sh pictures`. The list: `WORDS=ru python tests/play/crawl.py` presses every button in Russian and prints every text
without words. Done when both lists are empty and the tour's pictures show no English except names. Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [the 00:30 handoff](handoff-2026-12-21-0030-steam-lane-sentence-patterns-built-231-to-translate.md) (what was looked at, gotchas) and
> [the ruling](../../docs/decisions/2026-12-21-steam-everything-is-translated.md). Memory: context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `83be913` (local git only). `build/next` is build 366 with the pack after it; rule tests 1,101 passed, 0 failed. **Alan's copy (`play/`) is still build 364.**
- `words.py check`: no problems, lacks 1 in each language (a log line, not a screen text).
- Seen in the game in Russian and Chinese: Flight Pass, missions, Treasure Map, training board. The older play tests have not run on 366.
- Codex is drawing the rest of the pictures (`build/signs/`); one picture in four languages is 10,000 to 40,000 Codex tokens. Alan's ChatGPT plan stood at 42% of the week when it began. No money.

## NEXT ACTION + PLAN
1. The pictures, as above. To redo one: `python tools/order_signs.py langs=zh NUMBER`.
2. The list from the crawl, then words for it; `tools/make_fonts.py` after new Chinese words (a letter it lacks shows as "?").
3. Older tests on the new build (`build/h/track.ps1 -Track windows` and `-Track books`, side by side, 10 minutes), then `tools/play.ps1`.
4. Pages not looked at yet in other languages: profile, the other Settings and Shop pages, match results, lessons, chest openings, notes; Friends in Spanish and Portuguese.
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY
- Codex redraws the whole picture with the new words, as an edit of the English one: paper and drawings come back in the same place, and the crayon letters are better than letters set by a script.
- A picture in another language is a file of its own, `pack/tex/LANG/NUMBER.tex`, used in place of the English one with the same number. No screen's code changed.
- Who folded whom (`words/folds.txt`, 175 jokes) is said as a whole sentence before it is drawn, because the names stand between the words. Spanish and Russian use a form without a verb, so that it is right for "you" and for a name.
- Kept as they are: the game's name, company names, children's names on the posters, the alphabet strip, element signs, the soda can's brand.

## CONSTRAINTS / PRINCIPLES
- As in the 20:40 handoff of 2026-12-20. The beta session may ask for a quiet PC while it measures: hold our runs until its word.

## CARRY NOTES / GOTCHAS
- Codex can return three pictures instead of four: then the order is unknown (`take` stops and says so). Pieces on a sheet must fit their box, or the game cuts the last letter (`cut` in signs.json).
- Unity builds only after Unity Hub has been opened once since the PC started. Next build 367, next script 584, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `f086b6a` the 246 sentences · `83be913` painted words by language, the folding news as whole sentences.
- FlyFightPaper: `755a68937` the ruling · this checkpoint.
- Queued: achievements wait for Update 1's on Roblox; the release items in Alan's hands.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Languages row), the ruling's note (what was found). Checker: see the commit.

## POINTERS
- `looks/signs/signs.json` (every worded picture and its words), `tools/order_signs.py`, `tools/make_signs.py`, `words/folds.txt`, `game/Assets/Scripts/Engine/Speech.cs`.
