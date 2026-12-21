# HANDOFF — 2026-12-21 — Steam: sentences built from parts can be translated; 246 of them still need their words

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/words, game/Assets/Scripts/Engine/Speech.cs, tools/words.py
**Time:** 2026-12-21 00:30 -05:00

★ START HERE: **translate the 246 sentences the game puts together from parts into Spanish, Portuguese (Brazil), Simplified Chinese and Russian (15 are done in Spanish).** The list is ready: `python -X utf8 tools/words.py todo` in D:/FlyFightSteam writes it, the translators' rules are in
`words/brief.md`. Done when `words.py check` lacks 0 in every language and the tour's pictures show no English except names and titles painted
into the art. Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [the 00:27 checkpoint](handoff-2026-12-21-0027-steam-lane-four-languages-in-assembled-texts-next.md) (what was looked at, decisions, gotchas of the languages) and
> [the 20:40 handoff](handoff-2026-12-20-2040-steam-lane-online-steps-done-numbers-and-languages-next.md) (holds, the online lane). Memory:
> context-hook-means-hand-off, no-surprise-desktop-control, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `2cb0717`, clean (local git only, no push). Build 365 in `build/next`; **Alan's copy (`play/`) is build 364**, with the
  four languages but without the patterns.
- Rule tests 1,099 passed, 0 failed on build 365 (`python tools/run_tests.py`). The older play tests passed on build 364; not run on 365.
- `words.py check`: no problems; lacks 231 in Spanish, 246 in Portuguese, Chinese and Russian. One of them is a log line, not a screen text
  ("No editable mesh memory for the mist").
- Nothing of ours is running. Unity builds only after Unity Hub has been opened once since the PC started.
- Cost this session: no money. Eight Sonnet helpers (translation), about 1.7 million tokens together. This session's context: about 60%.

## NEXT ACTION + PLAN
1. The 246 sentences, four languages. `{a}` and `{b}` stand for words the game fills in (a plane part, a name, a time): keep them, move them where
   the language needs them. The brief does not mention them yet: add a line. `words.py parts N` and `merge LANG` hand the list out and back.
2. Then the tour in each language with `FLYFIGHT_WORDS` set to a new file: the game writes down every text it still has no words for.
3. The older tests on the new build (`build/h/track.ps1 -Track windows` and `-Track books`, side by side, 10 minutes), then `tools/play.ps1`.
4. Pages not looked at yet: profile, the other Settings and Shop pages, match results, lessons, chest openings, notes; Friends in Spanish and
   Portuguese.
5. English painted into pictures (Treasure Map, Mission Planner, Flight Pass, Training board, the First Fold stamp): Alan has been told, not
   asked. Recommendation: the Training board first, because it says what each lesson is; the titles can stay.
- HOLDS, his go each: money, accounts, publishing, other downloads than the language fonts, the Roblox game and place, a window on his screen,
  Windows' protections, any change to the fog's look.

## DECISIONS & WHY (since the checkpoint)
- Patterns are tried only when no exact line fits, the one with most fixed words first. What stands at `{a}` is translated by itself, so mission
  texts nest ("In 7 matches, fold 9 planes") and names stay.
- `words/patterns.txt` is written by hand from the code that joins texts (`build/words/assembled.txt`): the game's code stays as on Roblox.

## CONSTRAINTS / PRINCIPLES
- As in the 20:40 handoff. The beta session may ask for a quiet PC while it measures: stop our runs, answer, wait for its word.

## CARRY NOTES / GOTCHAS
- On the missions page "Cambiar" (Swap) nearly touches its note's edges in Spanish: look at it once "free" is translated too.
- The world's own signs ("Press LAUNCH to fly!", the lab's element signs) are among what the game writes down as untranslated: the two Press lines
  need words, the element signs stay.
- Next script in `build/h`: 583. Next build: 366. Next own picture: 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `a1fb616` four more languages · `01659ab` BatchSetValues tells colours and places apart · `d056b02` a language change shows at once,
  names kept, letters clear, the squad keeper's test · `3dd7136` three words · `2cb0717` sentence patterns.
- FlyFightPaper: `06ed71d6a` the 00:27 checkpoint · this handoff.
- Queued: achievements wait for Update 1's on Roblox; the release items in Alan's hands (Steam account, Easy Anti-Cheat, rented machine, the
  privacy note with the lawyer, Nvidia and AMD licence texts).

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Languages row) and the decision note of 2026-12-20 (fonts) at the checkpoint; still true. Checker: docs OK.

## POINTERS
- `game/Assets/Scripts/Engine/Speech.cs` (Pattern), `tools/words.py`, `words/patterns.txt`, `words/brief.md`, `tests/play/words.ps1`.
