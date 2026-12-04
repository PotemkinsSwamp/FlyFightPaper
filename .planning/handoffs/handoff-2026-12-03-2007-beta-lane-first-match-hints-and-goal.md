# HANDOFF — 2026-12-03 — First-match hints and goal note built and OK'd; match tips restyled; next: the fold cam

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/MatchTips.luau, src/client/FirstVisit.luau, src/client/Bootstrap.client.luau, src/shared/ProfileSchema.luau, docs/systems/tutorial.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-03 20:07 -05:00

★ START HERE: Goal: Roblox's charts, starting with a new player's first three minutes. Pieces 1-5 of the [first minutes plan](../../docs/plan/FIRST-MINUTES-PLAN.md) are built and OK'd by Alan (4-5 today: "Looks good"). Next: piece 6b, the fold cam (when you're folded the camera swings to the plane that got you: a flourish, its name and rank badge, about 2 s inside today's 4 s wait). Show Alan a short video first (MP4, not GIF); done = his OK.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file. Previous: [first visit rulings and throw fix](handoff-2026-12-03-0253-beta-lane-first-visit-rulings-and-throw-fix.md). Memories: plan-before-building-features, visual-qa-before-showing, send-videos-not-gifs, studio-play-is-shared, mute-studio-tests, white-lettering-on-paper, help-notes-dont-move-the-screen.

## STATE (verify before acting)
- HEAD `9ba0af715` + this handoff's commit on main, pushed (`tools` push mirror: "github: pushed"). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: the full suite **not run in Play** since the throw, first-visit and hint changes. Run in Play (Alan's go): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` from the Server VM. No test touches the hint keys (Schema.TIPS only widened).
- **Studio:** FlyFightPaper in Edit, Play stopped, DevMute cleared. **Rojo's Studio plugin stopped syncing** this session (the Studio link reconnected with new ids): code was copied in with `python tools/studio_push.py STUDIO_ID FILE "game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.X"`; the open place matches the repo for MatchTips, FirstVisit, LaunchThrow. Stray duplicate FirstVisit and LaunchThrow scripts were deleted in the open place (not saved). Before relying on live sync: Alan clicks Connect in the Rojo plugin, or keep using studio_push. Place not saved (his go).
- Cost: 2 reviewer agents (Opus) 136k + 131k tokens; three muted Play runs (~45 min in all; the plane needed steering and protecting, see lessons); primary context about 55% at handoff.

## NEXT ACTION + PLAN
1. **Piece 6b, the fold cam:** short video first, then build; done = Alan's OK on the video and then in Play.
2. **Piece 6c, the first fold:** bigger paper-shred burst, 0.5 s slow motion, "FIRST FOLD!" stamp, points flying to the score, **100 Paper gift** (decided). Later folds a smaller burst. Pictures/video first.
3. **Piece 7:** report card → Gift Calendar (wired: `CardRead`) → "What next?" card: **Keep playing / Learn more / Main menu** (decided); ignored, it goes when the next round starts.
4. When Alan publishes: one beginner join, one regular join (one longer loading screen), one friend follow.
- **Holds (Alan's explicit go, each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; mouse nudge only while a picture is taken; no screen control; going public.
- **Review stop rule:** one independent reviewer pass per new picture set; when only trade-offs remain, show Alan with that list first (memory visual-qa-before-showing).

## DECISIONS & WHY (this session)
- **Match tips restyled (Alan: "Yes, restyle"):** white letters with a dark edge, centred, one size with the paper growing, no Got it button (a tap or the Got it key still closes it). Why: the reviewer measured 14 px shrunken hint words and a 7-9 px Got it. [Decision](../../docs/decisions/2026-12-03-match-tip-note-restyle.md).
- My calls (in STATE "Decisions to review"): enemy hint words "Enemy planes are this way!"; "a fan near" = nearer than your desk; the enemy hint retires after the first fold; the desk arrow points where your plane sat before LAUNCH; the last goal tick shows over the first 2 s of "Pencils down!" (the winners' cutscene starts 0.17 s after the round ends, and the round's ENDING phase may never reach clients, so the goal ticks on any phase leaving ACTIVE).
- The off-screen arrow sits at the real screen edge but only in the middle bands (sides 33-70% of height, bottom middle third, "up" under the tip note): the HUD lives in the corners. An oval was tried and rejected by the reviewer (arrow floated inward).
- Notes keep tape at its own size: slice `Rect(760, 120, 880, 280)` on the wide sticky note (only plain paper right of the tape stretches).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above. Notes never move the screen; white letters on paper; reuse loaded art; the house "words and paper fit" rule.

## CARRY NOTES / GOTCHAS
- The last three reviewer fixes (tape at its own size, tip note 18 px lower, ring sized to the fan/desk/plane on screen) are in code but **not re-pictured**; Alan OK'd before seeing them.
- Not checked: phone size of the hints and goal note; a real first match (goal note in a published game, gift after the first card).
- The yellow enemy arrow and the HUD's red enemy chevrons can both show (reviewer trade-off; Alan didn't comment).
- Play-picture recipes (steer with `DevAim`/`DevAutopilot`, keep Health/Lift with a server loop, hide on-screen enemies locally, duplicate scripts): [lessons](../../docs/workshop/lessons.md#play-pictures-of-flying-hints-first-match-hints-2026-12-03).

## WHAT SHIPPED / OTHER QUEUED
- `40374e122` First match: hints with an arrow to the nearest enemy, fan or your desk; one goal note (Fold a plane, Finish the match)
- `2cb2d82ad` Hints: the off-screen arrow rides an oval clear of the HUD; goal note fits its words and shows its last tick as the round ends
- `56321d512` Hints: bigger arrow with a dark edge, the crayon ring round the fan, desk or enemy, off-screen arrow at the real edge away from the HUD corners; goal note keeps its tape whole and centres its words
- `e3163615f` Match tips: white centred words, paper fits them, no Got it (Alan); goal note fits its words
- `c7faa3f98` Hints: tip note keeps its tape at its own size, sits clear of the match strip; the ring circles the whole fan, desk or plane
- `9ba0af715` First match hints and goal note OK'd by Alan; STATE rewritten
- Queued after the first visit, in Alan's order: plane mastery; weekly and surprise events; come-back reminders. Backlog: H8 room liveliness, I4 bots around the players' average skill.

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md: the hints and goal note ("Where it stands", OK'd), Code table rows for MatchTips and FirstVisit, the restyle.
- docs/plan/FIRST-MINUTES-PLAN.md: status, pieces 4-5 OK'd, next 6b.
- docs/decisions/2026-12-03-match-tip-note-restyle.md (+ README line).
- docs/workshop/lessons.md: "Play pictures of flying hints".
- state/STATE.md rewritten top, 58 lines. Checker: OK (317 pages).

## POINTERS
- Code: src/client/MatchTips.luau (TIPS, hints, edge arrow, ring), src/client/FirstVisit.luau (`FirstVisit.goal`), src/client/PlaneDeaths.luau and src/client/ChaseCamera.luau (likely homes for the fold cam), src/server/FlightService.luau (the 4 s wait after a fold).
- Pictures: .planning/first-minutes/hints-play.jpg, goal-note-play.jpg.
