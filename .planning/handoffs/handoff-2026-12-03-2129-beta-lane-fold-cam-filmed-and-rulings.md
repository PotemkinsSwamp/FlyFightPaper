# HANDOFF — 2026-12-03 — Fold cam built and filmed; Alan's notes: no roll (done), "Tap to refold" and a buy card (next, plan first)

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/client/FlightHUD.luau, src/client/MatchTips.luau, src/client/DevTools.luau, src/client/Bootstrap.client.luau, tools/film_fold_cam.py, docs/systems/tutorial.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-03 21:29 -05:00

★ START HERE: Goal: Roblox's charts, starting with a new player's first three minutes. The fold cam (piece 6b) is built and filmed; Alan watched the video and ruled: no victory roll (done in the repo), make it longer with **"Tap to refold"** (from 4 s; watch up to 10 s), and put a **card with the weapon, skin and trail, each with Buy on the card** on the fold cam, replacing the desk's "Folded by X's weapon" card. First action: write the short how-it-works note for that (numbers, how a refold tap and the Buy buttons are kept apart, 2-3 looks of the card, prices beside other games') and get his OK before any code. Done = his OK on the note, then on a new video, then in Play.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file. Previous: [first-match hints and goal](handoff-2026-12-03-2007-beta-lane-first-match-hints-and-goal.md). Rulings: [decision](../../docs/decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md). Memories: camera-work-on-fable, plan-before-building-features, offer-pieces-catch-the-eye, prices-need-other-games-first, visual-qa-before-showing, send-videos-not-gifs, studio-play-is-shared, mute-studio-tests. Skills before the card: `player-psychology`, `design-theory`.

## STATE (verify before acting)
- HEAD `b1091df0b` + this handoff's commit on main, pushed by the commit hook's mirror ("github: pushed"; plain `git push` has no upstream). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- **Studio place is one step behind the repo:** it holds the fold cam *with* the roll. Not yet copied in (Alan was in Play): `src/client/FoldCam.luau`, `src/client/LaunchThrow.luau`, `src/client/WeaponMotion.luau`. Copy all three in one go in Edit (`python tools/studio_push.py STUDIO_ID FILE "game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.NAME"`; it compile-checks, the no-roll FoldCam has never been compiled). Already in the place: FlightHUD, MatchTips, DevTools, Bootstrap, and a new FoldCam ModuleScript. Place not saved (his go). Rojo's plugin still disconnected.
- Studio: `DevMute` and my test attributes cleared in Edit. Alan was playing in it at about 21:10; check `get_studio_state` before anything.
- Tests: the full suite still **not run in Play** since the throw, first-visit, hint and fold cam changes. Run (his go): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` from the Server VM.
- Side session running: [Find why enemy planes pass through without damage](#local_0a6ca469-e678-4b19-bb13-ed16f3248382). Alan saw enemy planes clip through each other; `Service:ram` (`src/server/FlightService.luau`) needs no boost, so it is a fault. It must not touch FoldCam, FlightHUD or MatchTips.
- Cost: 1 reviewer agent (Sonnet) 118k tokens; Studio in Play about 75 minutes across 8 runs (quoted 10-15: the camera work took about 20 takes); primary context about 47% at handoff. The roll, its copy and streamers were built, polished and then cut.

## NEXT ACTION + PLAN
1. **Fold cam v2 note for Alan's OK** (no code first): "Tap to refold" (tap, click, Space) from 4 s, auto at 10 s, bots still 4 s; the follow view after the 2.6 s fly-by; the card (weapon that folded you, the folder's skin and trail, Buy on the card) in 2-3 looks; what free, owned, level-locked or bot-random items show; phones.
2. Build it; film with `python tools/film_fold_cam.py STUDIO_ID OUT_FOLDER NAME` (Play needs his go); one reviewer pass on the new stills; send an MP4.
3. His look in Play (get folded, or F8 > **Dev: fold cam**); then save the place on his go.
4. Then piece 6c the first fold (100 Paper gift, decided) and piece 7 the end of the first match (report card → Gift Calendar → "What next?": Keep playing / Learn more / Main menu, decided).
- **Holds (Alan's explicit go, each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number (the 10 s wait and the refold request are both); any change to an approved look; Studio Play while he's working; mouse nudge only while a picture is taken; no screen control; going public.
- **Review stop rule:** one reviewer pass per new picture set; when only taste items remain, show Alan with that list.

## DECISIONS & WHY (this session)
- Alan's rulings: [decision note](../../docs/decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md). He chose Buy **on the card** after I raised the mis-tap risk next to "tap to refold": the note must solve it, not reopen it.
- My calls, his to reverse (in STATE's first line and the tutorial page): the caption sits in one fixed place under the plane (not beside it); the old desk card waits until 0.5 s after the desk appears; a hint's arrow and note go the moment your plane stops flying; the room behind the plane goes soft (the winners' cutscene's blur); camera distances are in plane lengths; a **Dev: fold cam** button.
- The fold cam plays for a crash credited to a pilot ("hit the wall running from X"), not only for a shot.
- The camera numbers that survived the reviewer: lens 50 (44 put wingtips under the top strips), blur 0.2 far / 0.5 near, start 1.6 plane lengths ahead and 1.15 to the side.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories above. Camera moments get full craft (camera-work-on-fable): say the shot's beats in words and get his yes before polishing any one beat.

## CARRY NOTES / GOTCHAS
- Not checked: phone size of the caption; the Dev: fold cam button itself (never pressed; the fold cam ran from real folds and from my own trigger); the no-roll file in Play; a real first match.
- Reviewer's taste items Alan did not comment on: the hard cut to the desk; a prop sometimes close to the lens; the plane small for the first half second.
- No sound on the fold cam (his audio process: links, licensed, three candidates).
- The 10 fps recorder undersells smoothness; only his eyes in Play judge it.
- `tools/film_fold_cam.py` was made from the working scratch script and parses, but has not been run in its saved form.
- The first-match tip "Folded! You'll be back at your desk in a moment." sits top-middle during the fold cam; its words will be wrong once "Tap to refold" exists.
- STATE "Waiting on Alan" still lists the older open looks (chest, bots' cast, emotes, trails).

## WHAT SHIPPED / OTHER QUEUED
- `95a488656` Fold cam: folded by a plane, the camera whips over and films its fly-by with a victory roll and its name
- `936cbf5ca` Fold cam: no victory roll (Alan); its copy, streamers and helpers removed
- `b1091df0b` Alan's fold cam rulings: no roll, "Tap to refold" up to 10 s, a card with the weapon, skin and trail to buy
- This handoff's commit: the handoff, STATE trimmed to 59 lines, `tools/film_fold_cam.py` and its tools-page line.
- Queued after the first visit, in Alan's order: plane mastery; weekly and surprise events; come-back reminders. Backlog: H8 room liveliness, I4 bots around the players' average skill.

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md: the fold cam's "Where it stands" (what it does, his notes, what is not built) and its Code row.
- docs/systems/menus-and-hud.md: the fold offer card now waits for the desk after a fold cam.
- docs/plan/FIRST-MINUTES-PLAN.md: status line.
- docs/decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md (+ README line).
- docs/workshop/lessons.md: "Filming a camera move in Play". docs/workshop/tools.md: `tools/film_fold_cam.py`.
- state/STATE.md: top lines and "Waiting on Alan". Checker: OK (315 pages).

## POINTERS
- Code: src/client/FoldCam.luau (the whole shot, numbers at the top), src/client/FoldOffer.luau (the card to replace: its Paper and Robux buy paths), src/server/FlightService.luau (`respawn_seconds`, `Service:destroy`), src/client/PlaneDeaths.luau (`LIFE` 3.6 s, tied to the 4 s wait), src/client/MatchTips.luau (`tipFolded`).
- Video: .planning/first-minutes/fold-cam.mp4 (two real folds, still with the roll).
