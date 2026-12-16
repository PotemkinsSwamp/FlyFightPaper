# HANDOFF — 2026-12-16 — Marketing lane: Street Race's rough is approved; make the final, tall and landscape

**Labels:** kind=product+docs · lane=marketing · branch=main · issues= · areas=docs/plan/CLIP-SCRIPTS.md, docs/workshop/lessons.md, docs/systems/director.md, D:/FlyFightPaper-footage (not in git)
**Time:** 2026-12-16 03:12 -05:00

This is a checkpoint: the same chat goes on working after it (Alan: "we create handoffs, but we don't actually clear the session. We compact").

★ START HERE: goal: Street Race finished; after it Alan wants another clip ("Let's do another one"). Alan saw the rough tall version (16.5 s) and said
"Yes, finish it". Opening action: build the kill as the script has it (a round puff the Hot Rod comes out of), then the weapon
sounds, the real ending card, and landscape. Done when he calls the tall and the landscape version final.

> Read on demand: `docs/plan/CLIP-SCRIPTS.md` (section 2, with its "Where it stands"), the `clip-craft` skill, `docs/systems/director.md`
> ("A flight longer than the recorder", "How loud the game is in an edited clip"). Memories: edit-pass-rulings, one-continuous-flight,
> clips-under-an-hour, endings-from-the-real-burst, keep-the-footage-folder-small.

## STATE (verify before acting: state drifts between sessions)
- Branch main; the commit hook pushes by itself. Confirm: `git status -sb`. Other sessions work in `src/`: leave their files.
- Docs: `python tools/check_docs.py` = OK, 451 pages. No game code changed by this lane; tests not run.
- First Fold (Studio id `aa8ab5b2-dcdb-4491-a859-a9c99a768f39` today) is in Edit, `DevMute` cleared, nothing saved. The beta lane was
  told the window is free and may be using it: ask before filming.
- The filming helper `python tools/director_files.py` is stopped; start it in the background before filming.
- The approved rough: `D:\FlyFightPaper-footage\clips\street-race-ROUGH-tall.mp4` (and `-send`, the smaller copy he got).
- Cost: no agents. Filming, the shadow hunt and the edit took about 02:43 to 03:04; planning the flight came before that. The context
  check fired at 40% while the rough was being made.

## NEXT ACTION + PLAN
1. **The kill (S8, S9).** In the rough the Race Car tumbles away whole with white scraps around it. The script wants a round puff of red
   and white scraps filling the middle, the Hot Rod coming out of it nose first. He was told this would be fixed in the final.
   Real pieces, never a drawn explosion over the film.
2. **Weapon sounds**, well under the song: staple bursts at take seconds .30, 1.60 (hit), 2.90 and 8.0 (hit), the popper at 18.5.
   The rough has only the song and one paper puff (`puff.py`, "scraps"). The kill's puff needs its own recipe: Outnumbered used all four.
3. **The ending card (S10).** The rough's is a draft: flame shapes and scraps drawn in code, the emblem fading in as it lands.
4. **Landscape**, same flight. Plans are written (`street-s1-wide.json`, `street-s2-wide.json`). Look first at T 8.0 to 8.2: a lamp post
   crosses the Race Car, and the camera passes 3 to 4 studs from a pad, a lamp and the market.
5. Check both, send, get "final" on both.
6. Then the next clip: he picks it (Reversal and The Long Shot have scripts; each needs his song by ear and his answer on the impact
   frame). The clean-up comes when the footage project is done, so not yet: erase `D:\FlyFightPaper-footage\_DELETE` (33 GB) and the old clip copies in `.planning\clips-out`
   (0.33 GB; keep `outnumbered-music-47s.mp3`, the tools use it). His word: "We'll keep it for now until this project of creating
   footage is done, and then we'll delete it." Name what goes and get his yes right before erasing: it can't be undone.
7. Later: two store-page videos (own cuts, Roblox's own music). Posting is his.

**HOLDS, his explicit go each:** saving or using the main place beyond Play, uploads, posting anywhere, any money, downloads beyond a
few public reference clips. Filming in First Fold Play without saving is approved, when the window is free.

## DECISIONS & WHY (this session)
- **Street Race is Alan's pick.** It was to be the last clip; after the rough ("pretty good ... pretty fast") he wants another one.
- **Bus, taxi and van at double size** (Alan: "size them up", after a check). Both planes weave through the same openings: going round
  the far side hits lamps and trees.
- **The corner is the egg-carton market**, not the sweet shop (Alan). The corner is a turn the camera follows, no blurred whip.
- **The Race Car flies with its still body**, so it has a shadow. Alan saw it missing: the game's spoiler code swaps the body for a
  live-edited mesh, and Roblox draws no shadow for one. `street_kit.luau` puts the normal body back by itself.
- **The game still has that fault.** Alan started a session for it ("Give the Race Car its shadow back in the game"); the beta lane
  was told. Shark Jet uses the same code and was not checked.

## CONSTRAINTS / PRINCIPLES
- `AGENTS.md`; the `clip-craft` skill; the memories above; ask before changing an approved script or flight.
- He has approved this flight: keep it, and refilm only what the final needs. Agree a time limit and say early if it runs over.

## CARRY NOTES / GOTCHAS
- **Stretch 1 is cut too early by `segcut.ps1`:** Studio also shows white while it loads. Trim the recording from 6.7 s, cut with
  `cut_short.py ... 18.6 ... --skip 1.2`, then check the join with `street_marks.py`: a difference near 3 is right (it was 42 when wrong).
- Stretches: 1 = take 0 to 8.9, 2 = 8.9 to 19.6; they meet at frame 551 of stretch 1 and frame 18 of stretch 2. Film both in one Play:
  `shared.cars(true)`, then `shared.street(1, 0)` and `shared.street(2, 8.9)` (a third argument `false` = landscape).
- `segcut.ps1` has `-Back 2` (the recording before the newest) and refuses one older than 5 minutes.
- Load `film_kit.luau` first, then `street_kit.luau`. Set `DevMute` in Edit before Play and clear it after.
- The Steam lane's `FlyFight.exe` tests drop Studio from 60 to 33 frames a second: message that session before filming.
- Outnumbered's recorded gun sounds (`one-1.wav`, `one-2-raw.wav`) are back in `sound\`; whether they suit this clip's guns is not checked.
- The song's last hit is on the kill (14.27 s), so the card is nearly silent; he was told and did not object.
- Bash does not run in this app at the moment (its set-up is too long for Windows): use PowerShell and the Write tool.
- **Credit lines when posted:** "Yeah" by Shane Ivers (silvermansound.com), CC BY 4.0; "Closing in" by Mikael Hellman, CC BY 4.0.

## WHAT SHIPPED / OTHER QUEUED
- `760c4932c` the last marketing handoff (Outnumbered final)
- `970060dd3` Clips: the footage folder is emptied the day a clip is final; only approved clips and tools stay
- `faeb79d14` Clips: one more to make, Alan picks it from three scripts; leftover footage kept until it is done
- `14549f687` Clips: Street Race is the last clip, rough filmed; why the Race Car has no shadow
- The commit carrying this handoff: the rough approved, STATE, LATEST, Director page.
- Queued: one more clip (his pick), the store page's two videos.

## KNOWLEDGE UPDATED
- `docs/plan/CLIP-SCRIPTS.md` (section 2, where it stands), `docs/workshop/lessons.md` (no shadow under a live-edited mesh),
  `docs/systems/director.md` (the white while loading), `state/STATE.md` (marketing line). Memory: keep-the-footage-folder-small.
  Checker: OK, 451 pages.

## POINTERS
- Footage tools in `D:\FlyFightPaper-footage\shorts`: `street_race.py` (the flight and its checks), `street_edit.py` (the edit),
  `street_marks.py` (the join), `edit_pass.py`, `puff.py`, `mixcheck.py`, `segcut.ps1`; `takes\street_kit.luau` and `film_kit.luau`.
- Song: `D:\FlyFightPaper-footage\music\dl\yeah.mp3`.
