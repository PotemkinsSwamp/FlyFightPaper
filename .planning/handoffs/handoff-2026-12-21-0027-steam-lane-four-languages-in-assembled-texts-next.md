# HANDOFF — 2026-12-21 — Steam: four languages are in and switch live; texts put together from parts next

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/words, tools/words.py, game/Assets/Scripts/Engine/Speech.cs, Show/Paint.cs
**Time:** 2026-12-21 00:27 -05:00

★ START HERE: **the texts the game puts together from parts are still English** in the four new languages: missions ("Hit 2 paper targets",
"In 7 matches, fold 9 planes"), "New missions in 18 h 37 m", "0 / 800 XP to Stage 1", "Buy Premium - not out yet". Give the word lists
sentence patterns whose middle is translated too, list the patterns, translate them. Done when the tour's pictures
(`tests/play/words.ps1 -Screens tourA,tourB,tourC`) show no English except names and painted titles. Goal behind it: a full working copy of
the game in Unity, minus Roblox-only things.

> A checkpoint at the 40% mark: the same session carries on. What is not repeated here stands as in
> [the 20:40 handoff](handoff-2026-12-20-2040-steam-lane-online-steps-done-numbers-and-languages-next.md) (holds, decisions, gotchas).

## STATE (verify before acting)
- FlyFightSteam `main` at `3dd7136`, clean. Build 364, also in Alan's copy (`play/`), pack 313 scripts.
- Rule tests 1,099 passed, 0 failed (`python tools/run_tests.py` in D:/FlyFightSteam). Every older test passed on build 364, before the last
  three word changes: `build/h/track.ps1 -Track windows` and `-Track books`, side by side, 10 minutes. The squad keeper's test had been failing
  unnoticed (it expected the behaviour from before the Friends page, and the log filter missed the error): corrected, passes, and the filter
  now shows such errors.
- `python tools/words.py check`: no problems, 0 missing of the texts it knows of. It does not know the ones put together from parts.
- Looked at, in all four languages: menu, Settings (Gameplay page), Shop (first page), chests, emotes, hangar, Customize, Flight Pass, missions,
  Treasure Map, training board, the desk, a match. Friends: Russian and Chinese only. **Not looked at:** profile (its button has another name
  than `Buttons.MyProfile`), other Settings and Shop pages, match results, lessons, chest openings, notes.
- Cost: no money. Eight Sonnet helpers for the translation, about 1.7 million tokens together. Downloads: Pangolin, Nunito, ZCOOL KuaiLe from
  github.com/google/fonts, Defender result 0 for each.

## NEXT ACTION + PLAN
1. The assembled texts. `build/words/assembled.txt` lists 440 lines of code that join parts (46 of them are Telemetry, not screens). Missions are
   made in `MissionsScreen.describe`.
2. The pages not looked at yet, and Friends in Spanish and Portuguese (`tests/play/squad.ps1 -Case friends -Langs es,pt,zh`).
3. English painted into pictures: Alan's call. Recommendation: the Training board first (it says what each lesson is), the titles can stay.
4. After that, the release items in Alan's hands (accounts, rented machine, Easy Anti-Cheat, the privacy note).

## DECISIONS & WHY (this stretch)
- Fonts: Alan's yes on a sample picture ([decision](../../docs/decisions/2026-12-20-steam-numbers-and-languages-next-achievements-wait.md)).
- A translation too long for its label is drawn smaller, never cut (`Boxes.Write`). Papers cut to their words are cut again on a language change.
- The thin line that makes our letters bolder is left off Russian and Chinese ones: it filled the gaps inside them (`Letter.Dense`).
- Names go through `GuiService:KeepName` and are never translated, even when they are one of the game's words.
- The letters' picture is 8192 wide and may be at most 8192 tall: the game would not start in test mode with a taller one.

## CONSTRAINTS / PRINCIPLES
- As in the 20:40 handoff. The beta session may ask for a quiet PC while it measures: stop my runs, answer, wait for its word.

## CARRY NOTES / GOTCHAS
- **Unity says "No valid Unity Editor license" after a PC restart until Unity Hub has been opened** (Alan opens it).
- `host.Again()` (draw everything again) must never be called from a script's own call: the game stood still. `Game.cs` does it at the next frame.
- A test step's code that waits needs `task.spawn`.
- Next script in `build/h`: 582. Next build: 365. Next own picture: 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `a1fb616` four more languages · `01659ab` BatchSetValues tells colours and places apart (reported by the beta lane) ·
  `d056b02` languages: a change shows at once, names kept, letters clear; the squad keeper's test · `3dd7136` three words.
- FlyFightPaper: this checkpoint, the plan's Languages row, the font picks in the decision note.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (Languages row), the decision note of 2026-12-20 (fonts).

## POINTERS
- `game/Assets/Scripts/Engine/Speech.cs`, `tools/words.py`, `words/` (lists and the translators' brief), `tests/play/words.ps1`, `tests/play/batch.luau`.
