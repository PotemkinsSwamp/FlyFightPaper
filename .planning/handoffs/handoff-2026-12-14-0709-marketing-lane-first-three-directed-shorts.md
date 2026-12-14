# HANDOFF — 2026-12-14 — Marketing lane: first three directed shorts filmed; Alan's verdict next

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, src/client/DirectorStage.luau, tools/cut_short.py, docs/systems/director.md, state/STATE.md
**Time:** 2026-12-14 07:09 -05:00

★ START HERE: goal: directed, choreographed marketing shorts Alan accepts (smooth, not too close, coherent). Three
are filmed and waiting for his verdict. Opening action: get Alan's verdict and notes on the three shorts in
`D:\FlyFightPaper-footage\clips\2026-12-15-directed\` (a sample is a gate: nothing more is filmed until he has
judged them). Done when his notes are in a decision note and the next batch is agreed.

> Read on demand: CLAUDE.md → this file → `docs/plan/MARKETING-DIRECTED-SHORTS.md` → `docs/systems/director.md`
> ("Directed shorts": tools and what the night taught). [Journal 4](handoff-2026-12-14-0645-marketing-lane-journal-4-directed-shorts-working.md)
> has the exact take-by-take commands. Memories: sample-first-then-wait, studio-not-drawing.

## STATE
- HEAD `7ec77091d` + this commit (main, pushed).
- Main place: my Play stopped, **not saved**, Edit attributes as found (ClaudeRugPack, DevAccountLevel,
  DevAccountPaper); `DevMode` nil. Helpers stopped (file drop, keep-awake). My old test copy `ClipTest.rbxlx` is
  still open in its own Studio (old town; can be closed).
- Clips: `clips\2026-12-15-directed\`: `chase-crystal`, `onetake-pixel`, `squadron-mythicals`, each as `.mp4`
  (title), `-music.mp4`, `no-title\`, `phone\` (under 30 MB); `REVIEW-SHEET.md`; `drafts\dodge-crane-draft.mp4`
  (not kept). Raw recordings `raw-directed\`; plans `shorts\*.py` (copies in `takes\`).
- Reviews (`review2\`): round 1 chase FIX; round 2 chase FIX, one take FIX, squadron REDO; all three re-filmed
  after fixes; **final round on the files Alan gets: chase FIX, one take FIX, squadron REDO** (`REVIEW-final.md`,
  seconds and scores in the review sheet). None passed: Alan is told so plainly.
- The first night's 21 clips (`clips\2026-12-15\`) are rejected drafts.
- Cost this session after Alan's redo ruling: War Thunder study (Sonnet, ~162k), 3 reviewers (~134k, ~135k, ~139k); primary context ~900k at handoff; wall clock 05:45-07:10.

## NEXT ACTION + PLAN
1. Alan's verdict on the three (sent to his phone). Record it as a decision note.
2. From his notes: fix or redo; then the next shorts (ideas: "Dodge this" in open air needs its hunt and fold
   shots re-aimed; a rescue; basic-skin versions by re-dressing the plans).
3. Still open from the plan page: the store-page video should use recorded matches, not staged takes.
**HOLDS:** saving/publishing the main place, uploads, posting, money, outside music or downloads.

## DECISIONS & WHY
- Staged actors (plans → `DirectorStage`) instead of bot orders: exact choreography, instant re-runs, no edits to
  BotService. Honest label everywhere: not a recorded match.
- Filming by screen capture (ffmpeg `ddagrab`) + `video_capture` for sound: ~1% repeated frames against hundreds.
- Tall shorts filmed with the camera on its side for a true 1080 x 1920 picture.
- Music versions use the game's own music (no outside downloads).

## CARRY NOTES / GOTCHAS
- A Director code change needs my Play restarted in the main place (per-start steps in journal 4).
- Reviewer sheets are small: ask a reviewer to pull full-size frames before calling a plane "tiny".
- `video_capture` holds 30 s: a short plus lead-in must fit (about 23 s of clip).

## WHAT SHIPPED (since journal 4)
- `7ec77091` camera aim averaged around the present; Director page and STATE · this commit
- Earlier tonight: `dac8c045` staged takes, move shots, tall, cut_short · `1da7b156` camera paths, music version ·
  `2087dc79` directed shorts plan · `771d316f` decision note · `4fc6e3df` music held at zero

## KNOWLEDGE UPDATED
- `docs/systems/director.md` (directed shorts: staged takes, `move` and `path` shots, tall, recording, what the
  night taught), `state/STATE.md` (morning line + decisions to review), decision note and plan page. Checker OK.

## POINTERS
- `D:\FlyFightPaper-footage\clips\2026-12-15-directed\REVIEW-SHEET.md` · `D:\FlyFightPaper-footage\shorts\lib.py`
