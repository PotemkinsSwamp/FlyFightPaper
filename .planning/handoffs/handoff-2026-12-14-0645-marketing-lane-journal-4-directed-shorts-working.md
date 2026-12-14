# HANDOFF — 2026-12-14 — Marketing lane journal 4: directed-shorts pipeline works; Short 1 and 2 in rehearsal

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, src/client/DirectorStage.luau, tools/cut_short.py, docs/systems/director.md
**Time:** 2026-12-14 06:45 -05:00

★ START HERE: journal checkpoint, the session goes on (Alan asleep; journal mode; compaction allowed; do not stop or
ask). Goal: when he wakes, several different directed shorts (choreographed actors, smooth flowing cameras), each
plain, with title card, and with music. Next: look at rehearsal `chase-r5` (recorded, not yet cut), record
`onetake-r2`, fix, film finals with sound, review, then more shorts. Done = clips + review sheet in
`D:\FlyFightPaper-footage\clips\2026-12-15-directed\`, STATE updated, final handoff.

> Read on demand: CLAUDE.md → this file → `docs/plan/MARKETING-DIRECTED-SHORTS.md` (rules, approved beats) →
> `docs/systems/director.md` ("Directed shorts"). [Journal 3](handoff-2026-12-14-0619-marketing-lane-journal-3-directed-shorts.md) has Alan's rulings.

## STATE
- HEAD `1da7b1567` + this commit (main, pushed).
- **Main place** `FlyFightPaper(First Fold)` is in MY Play (I started it; today's town). Never save it; stop my Play
  at the end; leave its Edit attributes as found (DevAccountLevel=12, ClaudeRugPack=280/280, DevAccountPaper=3000).
  Rojo syncs `src/` into it; a Director code change needs Play stopped and started (scripts load at Play start).
- **Per Play start (one execute_luau, Client):** wait 5 s; `Root.RoundAction:FireServer("mapReady")`; wait 1;
  `FireServer("join")`; wait 8; `door = PlayerScripts.DirectorControl`; `door:Invoke("load","take3-ffa.json")`;
  `door:Invoke("keep")` (cast names `bot-roster:1..11`; 10 and 1 = Tack Skirmisher builds).
- **Helpers running:** `python tools/director_files.py` (8766, folder `D:\FlyFightPaper-footage\takes`), keep-awake
  loop (`awake_loop.ps1`, stop by deleting `awake.flag` in the session scratchpad). Stop both at the end.
- **Plans** are small Python files in `D:\FlyFightPaper-footage\shorts\` (`lib.py` helpers: `to, follow, fire, fold,
  f, mv, path, write`; LEAD = 1.5 s lead-in added to every time); `python chase.py` writes `takes\chase.json`.
  Copies of the plan files are also in `takes\`.
- **One take of a short:** (1) `bash shorts/rec.sh NAME 34` in the background (ffmpeg ddagrab, 60 fps, game view
  x4 y196 2172x808; stops itself); (2) for a final also `video_capture` start; (3) execute_luau:
  `door:Invoke("stageFile","X.json")`, `len = door:Invoke("filmFile","X.json", true)` (true = tall), wait len+0.6,
  `door:Invoke("cut")`; (4) `video_capture` stop, copy its mp4 to `raw-directed\NAME-sound.mp4`;
  (5) rehearsal look: `bash shorts/sheet.sh NAME LENGTH 2 15` → sheet in scratchpad `sheets\NAME.jpg`;
  final: `python tools/cut_short.py raw-directed/NAME.mkv raw-directed/NAME-sound.mp4 LENGTH OUT.mp4 --skip 1.5
  --check`, then `python tools/cut_clip.py --endcard IN OUT` (title) and `python tools/cut_short.py --music IN
  D:/FlyFightPaper-footage/music/game-music-a.wav OUT` (the game's own music, recorded from the game).
- Path map: `python shorts/plot.py takes/X.paths.csv OUT.png x0 x1 z0 z1` after `door:Invoke("put","X.paths.csv",
  door:Invoke("paths"))`; town height map `takes\townmap.csv`.
- Measured: new recording has ~1% repeated frames (old method dropped 300-600 a recording).
- Cost since journal 3: 1 Sonnet reviewer (134k) + the War Thunder study (162k); primary ~800k context.

## WHERE THE SHORTS STAND
- **Short 1 "The chase"** (`chase.py`; hero Crystal Jet + shard_dust, villain Shark Jet + water_spray; route: roofs
  along z=-330, dive, street x=-383 south, pencil-case bridge at (-398,50,211), hard turn in the plaza, hero falls
  in behind, fold at clip 17.7 s, climb past the clock tower). Take r4 was cut (`clips\2026-12-15-directed\
  chase-crystal*.mp4`) and reviewed: **FIX** (`review2\REVIEW-chase-1.md`): walls filling the frame at 3.8-5.8 and
  12.3-13.3, hero too big in the hook (wants ~35% of the width, villain visible and firing), hard cuts feel like
  jumps, hero leaves the frame at the end. Plan rewritten (r5): fov 84, two long `path` moves (A 0-6.9, B 6.9-13.6),
  hunt shot from ahead of the villain, gun close-up, fold, end; villain fires crayons. **r5 is recorded
  (`raw-directed\chase-r5.mkv`) but not looked at.** The r4 files in the clips folder are superseded.
- **Short 2 "One take"** (`onetake.py`): one unbroken `path` shot: dive through the block arch (400,55,-484), low
  down the avenue x=400, turn west at z=0, pull up the clock tower's east face, over the top (y 575), camera lets
  go. r1 looked good except the Dragon's smoke hid the plane from behind: recast to Pixel Invader + pixel_burst;
  staged, **r2 not yet recorded**.
- Not started: "Dodge this" (homing shot, break round a tower), rescue (wingman), formation of Mythicals, crash.

## LEARNED TONIGHT (direction)
- Tall frames are narrow: at fov 72 a plane 45 studs away fills half the width. Use fov ~84 and 50-65 studs.
- Low in the streets a side camera gets squeezed against buildings; keep cameras behind/above inside the street
  corridor, or fly over the roofs. Big-smoke trails (Dragon Embers, Smoke Bomb) hide a plane filmed from behind.
- Long `path` moves read as "directed"; every hard cut needs a reason. Reviewer brief: `review2\BRIEF.md`.
- Town landmarks (today's town): bell/clock tower at (0,0) top 528, footprint about 180; block arch (400,-484)
  opening x 325..475 under y 115, flown along Z; pencil-case bridge (-400,211) opening x -450..-345 under y 90;
  avenue x=400 clear from z=-700 to 450; boulevard z=-330 clear from x=-900 to 150 and 230 to 900; monorail track
  top y=125 south-west of the bridge (cross under y 95 or over 145).

## NEXT ACTION + PLAN
1. Sheet `chase-r5`, record and sheet `onetake-r2`; fix what shows; film finals with sound; cut the three versions.
2. Reviewer (fresh Sonnet, `review2\BRIEF.md`, dense sheets at 5 fps) on each final; one fix round each.
3. More shorts, each with its own plan file and a look variant (basic skins) where cheap.
4. Morning: `clips\2026-12-15-directed\` with review sheet; phone-size copies (under 30 MB) sent with SendUserFile;
   STATE "Since Alan last checked" + "Decisions to review" (staged takes are not recorded matches; the music is
   the game's own); stop my Play, helpers; final handoff.
**HOLDS:** saving/publishing the main place, uploads, posting, money, outside music or more downloads.

## WHAT SHIPPED (since journal 3)
- `dac8c045` staged takes, move shots, tall filming, cut_short · `1da7b156` camera paths, over-the-shoulder space,
  music version · this commit

## KNOWLEDGE UPDATED
- `docs/systems/director.md` "Directed shorts" (to extend at the end with `path` shots and what was learned).

## POINTERS
- `src/client/DirectorStage.luau` (plan format in its header) · `D:\FlyFightPaper-footage\shorts\lib.py`
