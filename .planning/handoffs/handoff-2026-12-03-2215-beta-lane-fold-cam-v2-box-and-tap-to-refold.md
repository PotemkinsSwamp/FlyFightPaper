# HANDOFF — 2026-12-03 — Fold cam v2 built to Alan's layout and filmed ("Tap to refold", the box with skin, weapon, trail); waiting on his look

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/server/FlightService.luau, src/server/CombatService.luau, config/gameplay.json, src/client/FlightHUD.luau, src/client/MatchTips.luau, src/client/DevTools.luau, src/client/HangarCustomize.luau, tools/film_fold_cam.py, docs/systems/tutorial.md, docs/decisions, state/STATE.md
**Time:** 2026-12-03 22:15 -05:00

★ START HERE: Goal: Roblox's charts, starting with a new player's first three minutes. The fold cam's second version is built to Alan's own layout, seen on real folds in Play and sent to him as [fold-cam-v2.mp4](../first-minutes/fold-cam-v2.mp4); he has not answered yet. First action: get his notes on the video (ask what he saw; do not guess), then his look in Play (get folded by a bot, or F8 > Dev: fold cam; try a tap, a click and Space on "Tap to refold"). Done = his OK in Play.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file. Previous: [fold cam filmed and rulings](handoff-2026-12-03-2129-beta-lane-fold-cam-filmed-and-rulings.md). Rulings: [decision](../../docs/decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md). What it does: [tutorial page](../../docs/systems/tutorial.md) ("The fold cam"). Memories: camera-work-on-fable, visual-qa-before-showing, send-videos-not-gifs, studio-play-is-shared, mute-studio-tests, prices-need-other-games-first, offer-pieces-catch-the-eye.

## STATE (verify before acting)
- HEAD `7ab6df265` + this handoff's commit on main, pushed by the commit hook's mirror ("github: pushed"; plain `git push` has no upstream). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- **Studio place matches the repo** for everything this session and the collision session changed (copied in with `tools/studio_push.py`, each compile-checked): client FoldCam, FlightHUD, MatchTips, DevTools, HangarCustomize, LaunchThrow, WeaponMotion, Bootstrap; server FlightService, CombatService; `Generated.Gameplay`; `tests/unit/FlightService.spec`. Place **not saved** (Alan's go). Rojo's plugin still disconnected. `DevMute` and the test attributes cleared in Edit.
- Tests: the full suite still **not run in Play** (throw, first visit, hints, fold cam, the collision fix and its new spec). Run on his go: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` from the Server VM.
- Side session [Find why enemy planes pass through without damage](#local_0a6ca469-e678-4b19-bb13-ed16f3248382): fixed and pushed (`7af89b99f`, a detection fault: thin wings slipped between the server's checks; no numbers changed); it reported it was waiting on Alan.
- Cost since the last handoff: 2 agents (Explore, Sonnet, 131k tokens; reviewer, Sonnet, 120k); Studio in Play about 45 minutes in 4 runs; primary context about 61% at handoff (Alan waived one handoff: "smartly compact and keep moving ... 1 time").

## NEXT ACTION + PLAN
1. Alan's notes on the video, then his look in Play. Check there what filming could not: a real tap, click and Space on "Tap to refold" (the request was only ever sent by script); the Buy button on a weapon he does not own (none of the filmed folds had one: every weapon was owned or free gear); the **Dev: fold cam** button; phone size.
2. Then piece 6c the first fold (100 Paper gift, decided) and piece 7 the end of the first match (report card → Gift Calendar → "What next?": Keep playing / Learn more / Main menu, decided).
3. Backlog from the fold cam (Alan's words in the decision note): direct sale of skins and trails at a marked-up price (prices beside other games' first; then their cards get a Buy); fold cam emotes; counting box taps and buys; sound.
- **Holds (Alan's explicit go, each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; mouse nudge only while a picture is taken; no screen control; going public.
- **Review stop rule:** the v2 pictures had their one reviewer pass; its must-fixes are done and were not re-reviewed. Only taste items remain (below): next is Alan, not another review.

## DECISIONS & WHY (this session)
- Alan's rulings (decision note): no roll; "Tap to refold" from 4 s, early taps remembered, 10 s at most, bots and lessons 4 s; his box layout (skin | weapon | trail, then name, rank, then "Tap to refold"); skins and trails shown without a Buy until direct sale exists.
- My calls, his to reverse: the weapon's card is bigger than the other two (its name wrapped small and its picture was a blob at equal size); no "Folded by" words in the box (his layout names only name and rank; the death line at the top says it); "You have it" / "Yours at level N" above the weapon card when there is no sale; a Paper Buy needs a second tap ("Tap again to buy"); the weapon picture stands still (it read as unstable when turning at that size); match tips hide during the fold cam; the camera follows a folder in to land and only stops when it is at its desk or folded; a Fresh plane gets no fold cam.
- With a fold cam there is no desk card any more; the old "Folded by X's" card shows only for a fold with no fold cam (the shop's Featured card still picks the part up through `FoldGoal`).
- The server decides the wait: `FlightService:watch` sets `RefoldAt` on your plane and stretches `respawnAt` to `combat.fold_cam_seconds`; the client asks with the flight action `refold`, and also asks at once when it shows no fold cam, so nobody waits 10 s on a mismatch.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories above. For camera work: say the beats in words first (camera-work-on-fable).

## CARRY NOTES / GOTCHAS
- Reviewer's taste items left: cream cards on a tan desk merge a little (no outline or shadow); the box takes about 40% of the screen's height; the box pops in at once; the hard cut to the desk; a prop sometimes close to the lens.
- Since the collision fix a Health-2 test plane often dies of a brush before a bot folds it: `tools/film_fold_cam.py` may need 2-4 tries per take (it retries by itself, 4 times).
- The first-match tip "Folded! You'll be back at your desk in a moment." now only shows for folds with no fold cam.
- On a hot-swapped FoldCam (the tool's `--swap`) "You have it" can be missing until the next profile update; a fresh Play shows it.
- STATE "Waiting on Alan" still lists the older open looks (chest, bots' cast, emotes, trails).

## WHAT SHIPPED / OTHER QUEUED
- `7af89b99f` Planes that cross between server checks now ram: thin paper wings are swept, not only checked once a frame (side session)
- `7fa5cc785` Fold cam: watch up to 10 s with "Tap to refold", a follow view, and the box with the folder's skin, weapon and trail
- `7ab6df265` Fold cam box: bigger weapon card and labels, steady weapon picture, the camera follows a plane in to land; docs and video
- This handoff's commit: the handoff and LATEST.
- Queued after the first visit, in Alan's order: plane mastery; weekly and surprise events; come-back reminders. Backlog: H8 room liveliness, I4 bots around the players' average skill.

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md: the fold cam's "Where it stands" rewritten to the second version (box, wait rules, what gets none, what is untested) and its Code row.
- docs/systems/menus-and-hud.md: the desk card only for a fold with no fold cam. docs/systems/damage-and-deaths.md: the wait may stretch to ten seconds while watching.
- docs/decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md: the second round of rulings and the backlog.
- docs/plan/FIRST-MINUTES-PLAN.md status; docs/workshop/tools.md (`tools/film_fold_cam.py`, now run in its saved form); state/STATE.md (59 lines). Checker: OK (315 pages).

## POINTERS
- Code: src/client/FoldCam.luau (numbers at the top; `fill` builds the box), src/server/FlightService.luau (`Service:watch`, action `refold`), src/server/CombatService.luau (`Service:death` calls watch), src/client/FoldOffer.luau (the old desk card).
- Videos: .planning/first-minutes/fold-cam-v2.mp4 (current), fold-cam.mp4 (first version, with the roll).
