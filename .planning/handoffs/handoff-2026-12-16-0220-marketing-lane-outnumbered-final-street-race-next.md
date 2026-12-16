# HANDOFF — 2026-12-16 — Marketing lane: Outnumbered is finished, tall and landscape; Street Race is next

**Labels:** kind=product+docs · lane=marketing · branch=main · issues= · areas=docs/plan/CLIP-SCRIPTS.md, docs/systems/director.md, docs/decisions, .claude/skills/clip-craft, D:/FlyFightPaper-footage/shorts (not in git)
**Time:** 2026-12-16 02:20 -05:00

★ START HERE: goal: marketing clips Alan calls final, one at a time, each at least as good as Outnumbered. Opening
action: show Alan the Street Race script in plain words (16 s, song already picked) with the three places it meets his
newer rulings (below), and get his edits. Done when he has said yes to the script and to a time limit; only then film.

> Read on demand: `docs/plan/CLIP-SCRIPTS.md` (section 2), the `clip-craft` skill, `docs/systems/director.md` ("A flight longer than
> the recorder", "How loud the game is in an edited clip"). Memories: edit-pass-rulings, one-continuous-flight, clips-under-an-hour,
> clips-scripts-first, endings-from-the-real-burst.

## STATE (verify before acting: state drifts between sessions)
- Branch main; the commit hook pushes by itself. Confirm: `git status -sb`. Files modified by another session at handoff time
  (economy, profile and match code) are not this lane's: leave them.
- Docs: `python tools/check_docs.py` = OK, 450 pages. No game code changed by this lane this session's end; tests not run.
- First Fold (Studio id `aa8ab5b2-dcdb-4491-a859-a9c99a768f39` today) is in Edit, no Dev settings left, nothing saved by this lane. It
  holds unsaved code synced by the beta lane.
- Finished clips, in `D:\FlyFightPaper-footage\clips`: `outnumbered-FINAL-tall-approved-2026-12-16.mp4` and
  `outnumbered-FINAL-wide-approved-2026-12-16.mp4` (47.4 s each). Nothing posted.
- The filming helper `python tools/director_files.py` was stopped; start it in the background before filming.
- Cost: no agents in the last stretch (since the context was compacted about 00:45); agents before that were not counted. Polish,
  sound rounds and landscape took 00:47 to 02:15, over the one hour promised: about 25 minutes went to two camera aims found
  wrong only after filming, waiting for other programs, and a busy Studio. Main session at about 40% of its context.

## NEXT ACTION + PLAN
1. **Street Race script to Alan** (waits on his edits and yes). It was written before three of his rulings; ask about each:
   - S5 "whips left (a streak)": he refused blurred joins. Plan it as a turn the camera follows.
   - S8 the kill: a paper puff with crinkle, not a bang; its own sound (`puff.py`, a new recipe).
   - S4, S6, S10 are marked NEW: rough-draft them inside the first whole rough clip, not one by one.
2. Plan and check the whole flight outside Studio, both shapes, then one rough tall version. Check: his yes.
3. Polish, tall and landscape. Check: "final" from him.
4. Then Reversal and The Long Shot (each needs his song by ear, and his answer on the impact frame their scripts still name).
5. Two videos for the store page: their own cuts, Roblox catalogue music, no sung words (`docs/plan/STORE-PAGE-PLAN.md`, Videos).

**HOLDS, his explicit go each:** saving or using the main place beyond Play, uploads, posting anywhere, any money, downloads beyond a
few public reference clips. Filming in First Fold Play without saving is approved, when the window is free.

## DECISIONS & WHY (this session)
- **One unbroken flight, no joins that show** (Alan). Studio records 30 s at most, so the same flight is played once per stretch and the
  stretches meet on the same picture. Looks wasteful; it is the only way that worked.
- **A fold is a paper puff, no two alike, under the music; a missile hitting a thing explodes** (Alan,
  `docs/decisions/2026-12-16-clip-folds-sound-like-paper.md`). The game's own sounds are unchanged: he spoke about the clip.
- **No impact frame in Outnumbered** ("completely out of place"); it stays in Team fight. Ask before using it again.
- **Landscape has its own camera aim in two shots** (`WIDE` and `wlook` in `outnumbered_one.py`): the tall aim loses the Dragon there.
- Small flaws he accepted in landscape: the Dragon is small in the street at 5 to 7 s; a pillar passes in front of it at 23 s.

## CONSTRAINTS / PRINCIPLES
- `AGENTS.md`; the `clip-craft` skill; clip rulings in the memories above; ask before changing an approved script; a sample is a gate.
- Agree a time limit (about an hour a clip) and say early when it will run over.

## CARRY NOTES / GOTCHAS
- **Credit line wherever Outnumbered is posted:** Music: "Closing in" by Mikael Hellman (mikaelhellman.com), CC BY 4.0, shortened and
  mixed with game sound.
- Before any filming: framing check for both shapes (`check_one.py cam -v`, with `WIDE=1` for landscape), other programs quiet, 50 frames a
  second or more. The Steam lane's `FlyFight.exe` speed tests and Unity builds slow Studio: message that session first.
- All calls for one stretch go in one batch (seg + untilSeg, record, wait, stop, `segcut.ps1`). `segcut.ps1` now refuses a recording older
  than 3 minutes; before that it once cut an old film when the Play had been stopped.
- Measure sound above 2 kHz as well as overall (`mixcheck.py`); I cannot hear it, Alan's ear decides.
- `mixcheck.py`, `one_edit.py`, `solve_one.py` are written for Outnumbered (its times, song and file names); the footage folder has no git.
- `one-s2-w-first/second.mp4` and `one-s3-w-first.mp4` in `pieces-directed` are older landscape stretches, safe to ignore.
- Open with Alan, not blocking: chalkboard words (Paper Flight 101 or FOLD/FLY/FIGHT); Loop and pencil and five older shorts without a
  verdict; Furball breaks the no-lines rule in three places (refilm or leave).

## WHAT SHIPPED / OTHER QUEUED
- `078728e27` Outnumbered: landscape refilmed with the Dragon kept in the picture
- `cf6676af5` Outnumbered: the tall clip is final
- `760ad403d` Clips: the four folds sound different and sit under the song; a missile hitting the planet explodes
- `77340c3cb` Clips: folds sound like a paper puff, weapons quieter, no impact frame in Outnumbered
- `35a91668e` Outnumbered refilmed as one unbroken flight; how to film a flight longer than the recorder
- `b5c6d2c3a` Clip rules: route checked before filming, whole rough clip first, no blurred joins, weapons under the song
- `760c21fe9` Outnumbered: Alan refuses the joins; it must be one unbroken flight
- `247971e40` Director page: what the Outnumbered review taught
- `8d228cf72` Outnumbered: what is in the clip, and how a whole clip is filmed and cut in the game's own place
- `4a1866579`, `92243a1e2`, `098a9a75e`, `2979c278d`, `361fb4519`, `ed1f73e6c`, `6fdbde14c`, `b40c0bfa5`, `abb774c74` the clip scripts, songs and endings
- `54dcb1f59` Director: guided erasers, staples and slowed misses in staged takes
- Earlier in the lane since the last marketing handoff (Team fight's edit, trailer, Director work): `7ec77091d` to `c5260aaee`, see
  `git log --since="2026-12-14 07:00" --grep="lip\|irector\|railer\|dit pass"`.
- The commit carrying this handoff: both versions final, STATE, Director "Where it stands".
- Queued: Reversal, The Long Shot, two store page videos.

## KNOWLEDGE UPDATED
- `docs/plan/CLIP-SCRIPTS.md` (Outnumbered finished; shared rules brought up to date), `docs/systems/director.md` ("Where it stands", loudness,
  landscape check, frame rate), `docs/decisions/2026-12-16-clip-folds-sound-like-paper.md` (new, listed), `.claude/skills/clip-craft`,
  `state/STATE.md` (marketing line). Memory: edit-pass-rulings. Checker: OK, 450 pages.

## POINTERS
- Footage tools: `D:\FlyFightPaper-footage\shorts` (`outnumbered_one.py` plan, `check_one.py` and `sim.py` checks, `film_kit.luau`,
  `segcut.ps1`, `one_edit.py`, `edit_pass.py`, `puff.py`, `mixcheck.py`, `check_clip.py`, `slide.py`).
- Songs: `D:\FlyFightPaper-footage\music\dl` (`yeah.mp3` is Street Race's).
