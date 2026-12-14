# HANDOFF — 2026-12-14 — Marketing lane journal 2: 17 clips cut, review round 1 done, round 2 next

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, tools/cut_clip.py, docs/systems/director.md
**Time:** 2026-12-14 05:27 -05:00

★ START HERE: journal checkpoint, the session goes on. Goal unchanged (marketing clips of real gameplay, overnight, test
copy only). Next: review round 2 by a fresh reviewer on every clip changed or added since round 1, then the morning
folder: `D:\FlyFightPaper-footage\clips\2026-12-15\REVIEW-SHEET.md` (each clip, script, score, notes, top 5), a contact
sheet, and STATE's "Since Alan last checked".

> Read on demand: CLAUDE.md → this file → [journal 1](handoff-2026-12-14-0453-marketing-lane-journal-1.md) (test copy,
> background helpers, takes) → `docs/systems/director.md`. Review files: `D:\FlyFightPaper-footage\review\`.

## STATE
- HEAD `da4732fbc` + this commit (main, pushed). Beta lane's `config/gameplay.json`, `FlightController.luau` edits are
  not mine.
- Test copy in Play, take 4 (TDM) loaded; takes on disk: `take3-ffa.json`, `take4-tdm.json` (load and replay checked
  frame for frame against the original). Background: file servers 8765/8766, `awake_loop.ps1` (delete `awake.flag`
  in the scratchpad to stop it).
- Kept clips (`clips\2026-12-15\`, all tall 1080x1920 except the trailer, all with the end card except the rough one):
  S1 chase A (flame) and B (dragon), S1 short A (tiger) and B (UFO), S1 team rescue B (crane), S3 tube (crystal),
  S5 street POV (race car), S6 skin checks x6, S7 crashes x2, S10 trailer (wide, 29.5 s), S1 rough (sent to Alan).
  Copies without the end card: `clips-noname\`. Raw captures: `raw\2026-12-14\`; tracks and takes: `takes\`.
- Review round 1 (Sonnet, ~178k tokens): 12 pass, 2 fail (tube interior: 2 s of flat brown). Fixed: tube cut to
  ~0.6 s, trailer reordered, lulls trimmed in S1, end card now holds the last frame 1.2 s so it hides no action.
  Round-1 file: `review\REVIEW-1.md`. Clips added after round 1: S5, S7 part 2, S1 team rescue.
- Not done: S2 reversals (none in takes 3-4 with the finder's rules), S4 combo (take 1's rough clip is the only
  3-fold one), S8 "which one", S9 wide battle (static wide cameras get blocked by buildings: needs a line-of-sight
  check in the Director before trying again).
- Alan did not grant `legacy-asset:manage`: everything is in the old town (pre Nov 30).
- Cost so far: 1 Sonnet reviewer (~178k); primary ~800k context; wall clock 03:50-05:27.

## NEXT ACTION + PLAN
1. Review round 2 (fresh reviewer, the same brief; stop rule: no blocker = pass; at most one more fix round, then drop).
2. Morning folder + review sheet + top 5 + contact sheet; STATE "Since Alan last checked" rewritten; journal/final
   handoff. If time remains: more takes for S2/S4, a line-of-sight check for wide shots (S9).
**HOLDS:** as before (main place, uploads, posting, money, wider downloads).

## DECISIONS & WHY
- No slow motion: blended and motion-estimated in-between frames both marked the paper shreds.
- End card = the game's own title art (`assets/ui/mainmenu/ready/title.png`), low in the frame, over a held last
  frame: the rubric needs the name; the first placement covered the final folds.
- Skin checks film the plane from the front and side, never from behind: big trails (Dragon Embers, Photo Finish,
  Holo Rainbow) fill a chase camera's view.

## CARRY NOTES / GOTCHAS
- Kill credit can name a far plane (homing shots, lingering damage): check `where` before telling a story.
- The capture holds ~21 s of replay; `pass` and `hold` can end up inside hanging props (the tube); trails with
  smoke look bad from behind.

## WHAT SHIPPED
- `4e17fc3f` cut_clip: end card with the game's title art; slow motion off by default
- `c6e1479b` cut_clip: end card sized by shape
- `da4732fb` Director: reversals finder and looser chase settings; end card holds the last frame
- (and journal 1's commits) · this handoff's commit

## KNOWLEDGE UPDATED
- `docs/systems/director.md` (editing tools, slow motion off). Checker OK.

## POINTERS
- Reviewer brief: `D:\FlyFightPaper-footage\review\REVIEWER-BRIEF.md`; clip list: `review\CLIPS.md`.
