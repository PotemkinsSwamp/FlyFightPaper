# HANDOFF — 2026-12-14 — Marketing lane journal 1: first clip sent, Director batch-ready, filming S1 from take 3

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, src/server/DirectorRelay.server.luau, tools/cut_clip.py, tools/director_files.py, docs/systems/director.md, docs/workshop/lessons.md
**Time:** 2026-12-14 04:53 -05:00

★ START HERE: journal checkpoint, the session goes on (journal mode). Goal unchanged: good marketing clips of real
gameplay made overnight in Claude's test copy. Next: film S1 from saved take 3 in looks A and B (tall, one capture each),
then S2-S10, adversarial review, morning folder. Done for the night = kept clips + review sheet + top 5 in
`D:\FlyFightPaper-footage\clips\2026-12-15\`.

> Read on demand: CLAUDE.md → this file → [previous marketing handoff](handoff-2026-12-14-0410-marketing-lane-overnight-clip-run.md)
> → `docs/plan/MARKETING-CLIP-SCRIPTS.md`, `docs/systems/director.md` (all tools and limits). Memories:
> studio-not-drawing, work-from-first-fold-place, send-videos-not-gifs.

## STATE
- HEAD `9aae56810` + this handoff's commit (main, pushed through the hook). `config/gameplay.json` and
  `src/client/FlightController.luau` are modified by the beta lane: not mine, leave them.
- Test copy: `C:\Users\gutie\AppData\Local\Temp\claude\s\274912547184\scratchpad\ClipTest.rbxlx` (built from the Dec 10
  FlightTest + today's code; **old town**, from before Nov 30), open in Studio (`studio_id` from list_roblox_studios),
  in Play, take 3 loaded live. Its Edit has DevBotTier=ace_mix, DevNoBots cleared, Director and DirectorRelay pushed.
- Running in the background: `python -m http.server 8765` on `src/` (pushes), `tools/director_files.py` (8766, takes
  folder `D:\FlyFightPaper-footage\takes`), `awake_loop.ps1` (scratchpad; nudges only when idle 30+ s; stop by deleting
  `awake.flag`).
- Takes on disk: `take3-ffa.json` (378 s FFA, 12 planes) + `take3-ffa.moments.txt` (finder lists and fold log).
  Load: `DirectorControl:Invoke("load", "take3-ffa.json")`.
- Sent to Alan: `clips/2026-12-15/S1-rough-triple-fold-tall(-phone).mp4` (19 s, take 1, Shark Jet triple fold).
- Cost so far: no helper agents; ~400k context; wall clock 03:50-04:53.

## NEXT ACTION + PLAN
1. S1 from take 3, one capture each (<= 21 s of replay): 148.5-166.5, hero `bot-roster:10` (folds 5 at 152.5, chased by
   7 151.6-155.7, down at 165.4); short 88-101.5 (10 chased by 7 93.5-97.9, down 100.1). Looks A and B. Check every cut
   on a contact sheet before keeping it. Avoid starting a replay while the hero sits on its desk (flat beige frames).
2. More takes (FFA and TDM: `DevMode` "TDM" on ReplicatedStorage.FlyFightPaper in Edit), save each right away.
3. S2-S10 per the scripts; adversarial review (brief: `D:\FlyFightPaper-footage\review\REVIEWER-BRIEF.md`; stop rule
   and ~10 reviewers as in the previous handoff); morning folder, review sheet, top 5, STATE's "Since Alan last checked".
**HOLDS:** as before (main place save/Play, uploads, posting, money, wider downloads). Alan's yes (04:2x) to download
his saved place is spent: both routes refused for the missing `legacy-asset:manage` scope; I asked him to tick it in
Studio's Assistant MCP Permissions before bed. If granted, download and rebuild the copy with today's town.

## DECISIONS & WHY
- Filmed in the old-town copy: no file on disk has the rebuilt town; Alan's "first clip either way".
- Screens are moved out of PlayerGui during replays (switching them off let the score bar into frames).
- Shoulder camera rebuilt on the target line (the old one lost the hero on turns).
- Takes saved to the PC through a Studio-only server relay (client can't do HTTP; Assistant code in Play can't either).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; never the main place; no screen writing; real gameplay only; sound on, music off.

## CARRY NOTES / GOTCHAS
- `video_capture` caps at 30 s and starts ~6 s before the replay. Viewport 2176x800: tall crop is 450x800 upscaled.
- Kill credit can name a plane far away (take 3: "by 5" from 800 studs): check `where` before writing a story.
- The finder's chase test is strict (3 per take); `gaps` needs reach 60 in this town; `low` 110 = street level.
- execute_luau shows the Edit DM's HTTP to localhost works; Play DMs only through the real relay script.

## WHAT SHIPPED
- `e895bc722` Director: moment finder, plane tracking for the tall crop, screens moved away during replays; cut_clip.py
- `9aae56810` Director: save and load takes on the PC, shoulder camera keeps both planes, pair shot, cameras stop at walls; blended slow motion in cut_clip
- This handoff's commit (cut_clip `--join`, lessons line, this file, LATEST).

## KNOWLEDGE UPDATED
- `docs/systems/director.md`: tools, limits, filming facts. `docs/workshop/lessons.md`: old town in every file on disk,
  the scope, sleeping screen, 30 s cap. Checker: OK (406 pages).

## POINTERS
- Footage: `D:\FlyFightPaper-footage\{raw,pieces,clips,takes,review}`. Cut: `python tools/cut_clip.py -h` (docstring).
