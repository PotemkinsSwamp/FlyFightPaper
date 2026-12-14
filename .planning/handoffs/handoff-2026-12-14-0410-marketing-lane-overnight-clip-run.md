# HANDOFF — 2026-12-14 — Marketing lane: Director built and tested; overnight clip run next

**Labels:** kind=product+docs · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, src/client/CombatEffects.luau, src/client/PlaneDeaths.luau, src/client/DevTools.luau, src/client/Bootstrap.client.luau, docs/plan/MARKETING-*.md, docs/research/MARKETING-RESEARCH-2026-12-14.md, docs/systems/director.md, docs/decisions
**Time:** 2026-12-14 04:10 -05:00

★ START HERE: Alan is asleep and gave the overnight run: make good marketing clips of real gameplay with the Director
(record Ace-bot matches, replay them exactly, film with scripted cameras), script by script from
`docs/plan/MARKETING-CLIP-SCRIPTS.md`, **S1 "The chase" first**, each in the basic and the Mythical/Legendary looks.
Opening action: build Claude's test copy (NOT the main place) and test Studio's video capture (size, smoothness,
sound). Done for S1 = at least three kept MP4s (tall 30 s and 15 s cuts, looks A and B) in
`D:\FlyFightPaper-footage\clips\2026-12-15\` that passed the adversarial review, plus a review sheet.

> Read on demand: CLAUDE.md → AGENTS.md → STATE.md → this file; then `docs/plan/MARKETING-CLIP-SCRIPTS.md` (the
> scripts, looks and overnight steps), `docs/systems/director.md` (the tool), `docs/workshop/studio-and-rojo.md`
> ("Claude's test copy"). Memories: work-from-first-fold-place, studio-play-is-shared, mute-studio-tests,
> big-workflows-cost, send-videos-not-gifs, honest-time-estimates, prove-with-the-real-thing, camera-work-on-fable.

## STATE (verify before acting)
- HEAD `103c4670d` (main); every commit pushed through the repo's hook ("github: pushed"; `main` has no upstream by
  design). Confirm: `git rev-parse --short HEAD`.
- Tests: full suite not run this session (needs Play). Changed files compile:
  `/c/Users/gutie/AppData/Local/Luau/luau-compile.exe --binary src/client/Director.luau` (same for the 4 touched files).
- Director Play test PASSED 2026-12-14 in the main place (slot given by the beta-lane session, muted, not saved):
  50 s Ace take, 12 planes, 14 folds; replay gap 0.000 studs; skins, trails, shreds shown; every camera kind cuts;
  no screen writing. Main place left stopped, DevMute/DevBotTier cleared, Device Simulator untouched (iPhone 17 Pro).
- Rojo is serving into the main place (`rojo.exe` running). Another FlyFightPaper session (beta lane, Settings
  binder) is active and owns the main place's Play.
- Cost this session: 1 Sonnet helper (creator list, 246k tokens); about 30 web searches and page reads in session;
  2 Play runs (~6 min); wall clock ~1 h 50 min (02:20-04:10); primary context about half used.

## NEXT ACTION + PLAN
1. Test copy: `tools/save_place.py` with PLACE pointed at the copy, open with `explorer.exe`, push `src/`, Play
   **unmuted with the music at zero** (Alan: sound effects on, music off; his headset is off), Device Simulator off.
2. Director batch pieces: a moment finder (chase = a plane within 80 studs behind another for 3+ s; folds by one
   plane within 6-8 s; hole/gap passes; collision deaths; low passes near the room's edge; fights of 4+), shot-list
   templates per script, recording each replay with Studio's `video_capture`, and checking its output (size, fps,
   sound). Proof: one S1 replay rendered to MP4 and looked at frame by frame.
3. Record several 3-5 min Ace matches (free-for-all and team), render S1 (best 3 moments x 2-3 camera variants x
   looks A/B), cut with ffmpeg (tall crop, slow motion in edit, hook line, end card), review, keep.
4. Then S2 to S10 in order; references (a few public clips, Alan's yes) as beat sheets for the review.
5. Morning: the clips folder, a contact sheet, the review sheet with a top 5; rewrite STATE's "Since Alan last
   checked". **Review stop rule:** a clip passes when a fresh reviewer finds no blocker (screen writing, a glitch, the
   plane lost from frame, no hook in the first second, no game name); at most two fix rounds per clip, then drop it.
   Text-level preferences never block. Keep reviewer helpers to about ten for the night and report the cost.
**HOLDS (Alan's go each):** saving or publishing the main place; using the main place's Play (the beta lane's);
uploads of any kind; posting anywhere; any money (ads, creators, Buffer, Plus); downloads beyond "a few public
references"; any change players would see.

## DECISIONS & WHY (this session)
- First audience is age-checked 16+ (Roblox Kids and Select): Roblox Moments (16+ viewers, Join button) and Roblox
  Ads' Engagement objective come first; kid-audience creators wait for the all-ages unlock.
- Money: choice B, about $200 ([decision](../../docs/decisions/2026-12-14-marketing-budget-small.md)).
- No in-game "film button": Alan wanted a creative plan first ("we need a plan"), then scripted scenes, then full
  control. Record-and-replay instead of steering live bots: physics drifts, a replay is exact and can be filmed
  from any angle again and again.
- Replay = client-side planes built from `LoadoutData` in `workspace.Planes`, so the game's own looks, trails and
  deaths run unchanged; live planes are put away (one-way per Play). Screens are switched off every frame (once was
  not enough: the game turns them back on).
- Overnight in a test copy (Alan: "don't take control of main"); every script in looks A (basic), B (Mythical hero +
  Legendaries), C (mix); music off, effects on ([decision](../../docs/decisions/2026-12-14-overnight-clip-run.md)).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; no posting, buying or publishing. Facts live on one page; new code goes on its system page
  (`docs/systems/director.md`). Real gameplay only: nothing in a clip that the game doesn't do.

## CARRY NOTES / GOTCHAS
- Takes live only for one Play session; a Studio crash loses them (re-record). Saving takes is a later build.
- `PlayerScripts.DirectorControl:Invoke(...)` from Studio's tools: return one value per action (a second return
  value did not arrive: `heroes` gave names only).
- Replays run at normal speed (shots move by the clock); slow motion is done in editing.
- The player's launch throw and avatar aren't in bot recordings (S5 notes it).
- Marketing plan still open for Alan: account names, players' "Share this clip" note, his account's ID/2-step/Plus,
  free or paid creator asks. Moments' "outside files" rule: re-check (a June 2026 Roblox line suggests uploads).

## WHAT SHIPPED / OTHER QUEUED
- `2bb81b773` Marketing research and plan for the beta launch
- `dc9ccd907` Marketing money: small, about $200 (Alan's pick)
- `833c091e5` Marketing creative plan: shot list, clip series, editing, pilot; film button dropped
- `8ae54f9c2` Creative plan: scripted bot scenes with a director camera, first scene's beats
- `ff97a47fc` Creative plan: full control by recording real bot fights and replaying them exactly
- `cfb9d03d5` Director: record a match and replay it exactly with a scripted camera (Studio only, not yet run in Play)
- `202e4e369` STATE: Director built, waiting on its first Play test
- `8f7fcec0d` Director: hide screens every frame, exact drift check; first Play test passed
- `26604c136` Clip scripts and the overnight clip run plan
- `103c4670d` Overnight clip run rulings: references, sound on with music off, chase first, every script in several looks
- (Beta-lane commits in the same window are that lane's: cf96a2426, acbee8a09, a7f1de50d, df42fe34a, 549f31776.)

## KNOWLEDGE UPDATED
- New: `docs/research/MARKETING-RESEARCH-2026-12-14.md` (16+ start, Moments, Ads costs, share links, creator prices
  and a starter list of 30, automation, filming/editing facts, rules); `docs/plan/MARKETING-PLAN.md`,
  `MARKETING-CREATIVE-PLAN.md`, `MARKETING-CLIP-SCRIPTS.md`; `docs/systems/director.md`; decisions
  `2026-12-14-marketing-budget-small.md`, `2026-12-14-overnight-clip-run.md`; HOME and decisions README linked;
  STATE's "Next" line updated. Checker: `python tools/check_docs.py` OK (406 pages).

## POINTERS
- Tool: `src/client/Director.luau`; hooks in `CombatEffects.luau` (`Effects.replay`, `DevReplaying`), `PlaneDeaths.luau`.
- Shot kinds and controls: `docs/systems/director.md` (Rules). Store-page rules for the trailer: `docs/plan/STORE-PAGE-PLAN.md`.
