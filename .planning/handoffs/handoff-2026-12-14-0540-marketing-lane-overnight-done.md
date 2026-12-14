# HANDOFF — 2026-12-14 — Marketing lane: overnight clip run done, 21 reviewed clips waiting for Alan

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, src/server/DirectorRelay.server.luau, tools/cut_clip.py, tools/director_files.py, docs/systems/director.md, state/STATE.md
**Time:** 2026-12-14 05:40 -05:00

★ START HERE: the overnight run is finished. Goal now: Alan picks what to post. Opening action: ask Alan for his
picks from `D:\FlyFightPaper-footage\clips\2026-12-15\REVIEW-SHEET.md` (top 5 there) and his playtest-style notes on
the clips; done when his choices and notes are recorded in a decision note. Posting, uploads and money stay his go.

> Read on demand: CLAUDE.md → this file → [journal 2](handoff-2026-12-14-0527-marketing-lane-journal-2.md) → 
> `docs/systems/director.md` (tools, limits, what filmed well) → `docs/plan/MARKETING-CLIP-SCRIPTS.md`.

## STATE
- HEAD `ce7edd479` + this commit (main, pushed through the hook). `src/client/CombatEffects.luau` and the beta lane's
  other edits in the working tree are NOT mine; leave them.
- Clips: 21 in `clips\2026-12-15\` (S1 x8 incl. the rough one, S3, S4, S5, S6 x6, S7 x2, S8, S10 trailer), each with
  the end card except the rough one; `OVERVIEW.jpg`, `REVIEW-SHEET.md` beside them. Dropped: S2 (`dropped\`).
  Copies without end card: `clips-noname\`; raw captures `raw\2026-12-14\`; takes + tracks `takes\` (take3-ffa,
  take4-tdm load with `DirectorControl:Invoke("load", name)`).
- Test copy `ClipTest.rbxlx` (session scratchpad) still open in Studio, Play stopped; old town (pre Nov 30).
  Helpers stopped (file servers, keep-awake loop). To film again: start `python -m http.server 8765 --bind
  127.0.0.1 --directory D:/FlyFightPaper/src` (pushes), `python tools/director_files.py` (takes), the keep-awake
  loop only while Alan is away.
- Reviews: 4 rounds by fresh Sonnet helpers (~178k, ~185k, ~143k, ~126k tokens); results in `review\REVIEW-1..4.md`.
  Two clips (S1 UFO and Crystal versions) are re-dressed copies of a passed cut, not reviewed again.
- Cost: 4 Sonnet reviewers (~630k tokens total); primary context ~800k; wall clock 03:50-05:40 (Studio time
  included). No money, no uploads, no posting.

## NEXT ACTION + PLAN
1. Alan's picks and notes on the clips → decision note; fix what he flags.
2. If he grants `legacy-asset:manage` (Studio Assistant MCP Permissions): download the saved place, rebuild the copy
   with today's town, re-film the picks (takes replay exactly; dressing as before).
3. Later work, each on its own go: S9 wide battles need a line-of-sight viewpoint picker in the Director; hook lines
   in our lettering (not added: Alan said no screen writing for the first clip; the end card is the only text).
**HOLDS:** posting anywhere, uploads (Moments, Ads), money, main-place saves or Play, wider downloads.

## DECISIONS & WHY
- Dropped S2: the only reversal found had the chaser ~150 studs back; review 4 failed it and no camera fixes that.
- End card over a held last frame (1.2 s): the rubric needs the game's name; the first card hid the final folds.
- No slow motion; skin checks filmed from front and side; folds shown by cutting to a `hold` on the victim.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md limits; real gameplay only; nothing posts without Alan; never the main place for this lane's Play.

## CARRY NOTES / GOTCHAS
- `video_capture` stops at 30 s and starts ~6 s early; Studio must be in front and the screen awake (Alan's input
  resets idle; the loop nudges only after 30 s idle).
- Kill credit can name a far plane; check `where` before telling a story in a clip.

## WHAT SHIPPED (this session, all on main)
- `e895bc722` Director: moment finder, tracking for the tall crop, screens moved away; cut_clip.py
- `9aae56810` Director: save/load takes, shoulder camera, pair shot, cameras stop at walls; blended slow motion
- `2097eca1f` journal 1 · `4e17fc3f` end card · `c6e1479b` end card by shape · `da4732fb` reversals finder, held end card
- `295124ea` journal 2 · `ce7edd47` Director page lessons; STATE · this handoff's commit

## KNOWLEDGE UPDATED
- `docs/systems/director.md` (tools, filming limits, what filmed well), `docs/workshop/lessons.md` (old town in every
  file on disk), `state/STATE.md` (morning line). Checker OK.

## POINTERS
- `D:\FlyFightPaper-footage\clips\2026-12-15\REVIEW-SHEET.md` · `review\REVIEWER-BRIEF.md` · `docs/systems/director.md`
