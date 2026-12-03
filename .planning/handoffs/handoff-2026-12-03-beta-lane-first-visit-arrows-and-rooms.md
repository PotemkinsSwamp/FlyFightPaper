# HANDOFF — 2026-12-03 — First visit pieces 1-3 built and checked in Play pictures; beginners' rooms reworked; throw approved

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/FirstVisit.luau, src/client/MenuController.luau, src/client/DeskHangar.luau, src/client/Loading.luau, src/server/Matchmaking.luau, src/server/MatchmakingAdapter.luau, src/client/LaunchThrow.luau, docs/systems/tutorial.md, docs/plan/FIRST-MINUTES-PLAN.md
**Time:** 2026-12-03 02:50 -05:00

★ START HERE: Goal: Roblox's charts (the first three minutes first). Pieces 1-3 of the approved first visit are built, and the launch throw (piece 6a) is approved. Open by asking Alan for his notes on the first-visit arrows (he tries them with F8 > **Dev: first visit**). Then plan pieces 4-5 (hints you can ignore, one goal on screen): pictures first for his OK. Done = his OK on the arrows and on those pictures.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file; then [first minutes plan](../../docs/plan/FIRST-MINUTES-PLAN.md) and [tutorial page](../../docs/systems/tutorial.md) as the step needs. Memories: help-notes-dont-move-the-screen, white-lettering-on-paper, bots-only-fill-empty-seats, alan-does-play-checks, mute-studio-tests, side-session-pricier-model.

## STATE (verify before acting)
- HEAD `f45c85afc` (main) plus this handoff's commit, pushed through the commit hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests (Studio Edit, 2026-12-03): Matchmaking.spec 17/17 (run on fresh code; see the lessons.md note on Edit's require cache), MatchmakingAdapter 7/7, ProfileSchema 42/42. The **full suite was not run in Play** since the throw and the first-visit changes. Re-run in Play (Alan's go) from the server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (id e41295e4-…) in Edit; Rojo `serve.project.json` syncing; DevMute cleared. **Place not saved** this session (his go).
- Cost: this session's last stretch used 2 web-fetch subagents (~35k tokens each). Earlier: throw preview side session ~40M tokens (Opus, mostly cache; it should have been Fable 5.2, my miss), throw build session on Fable 5.2 (cost not reported), Gemini videos about $1. Alan bought Mirelo sound credits himself. Primary context about 50% at handoff.

## NEXT ACTION + PLAN
1. Ask Alan for his first-visit notes (arrows at Play, Switch to presets, Fighter, LAUNCH). Fix what he names; check the fix on a Play screenshot (his go for a muted Play run).
2. Pieces 4-5 (hints you can ignore: edge arrow to the nearest enemy, fan, or desk; one goal note "Fold a plane", then "Finish the match"): preview pictures to Alan first, build after his OK.
3. Then piece 6b fold cam, 6c first fold (the Paper gift amount is still open), piece 7 (report card → Gift Calendar → "What next?"; what "explore" means is still open).
4. Room moves and friends-first only work published: when Alan publishes, check one beginner join, one regular join (one longer loading screen, not two) and one friend follow.
- **Card waiting:** "Launch throw: hide the real plane during the throw" (task_9d7d3808, expires 2026-12-10). Alan wants throw work on Fable 5.2: after starting it, `get_session`, then `set_session_model` if it's wrong.
- **Holds (Alan's explicit go, each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (this session)
- **Every public room is a beginners' room;** anyone else moves during their first loading screen; friends first, whatever the level ([decision](../../docs/decisions/2026-12-03-beginners-rooms-and-friends-first.md)). Roblox's custom matchmaking was built, then removed: it can't open a room.
- **Not switched by player counts** (Alan asked). One rule is simpler; regulars pay a few seconds of extra load.
- **A move made on arrival lands on the menu; a move from Play lands at the desk** (`{play=true}`).
- **First visit:** each note placed by hand and turned (Alan drew the menu's spot by the title's star). Presets wording: "Presets let you try weapons you don't own yet" (Alan: loadouts are fine too; presets let you try unowned weapons).
- **Gift Calendar on a first visit** waits until 3 s after the first report card is read (`CardRead`), over the game.
- **Bots only fill empty seats** (Alan's correction). Later: bots spawn around the players' average skill (backlog I4).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md rules; memories named above. A help note never moves the screen. White letters with a dark edge on paper. Bots are seat-fillers, not the room.

## CARRY NOTES / GOTCHAS
- Studio Edit caches `require` across MCP calls: test fresh code by cloning (docs/workshop/lessons.md, "Studio and the place file").
- `state/STATE.md` is 64 lines (rule: under 60); the "Waiting on Alan" lists are old and long. Trim when they're answered.
- Not checked: phone size of the arrows; pressing the desk buttons for real; the gift-after-first-card in a real first match.
- The throw preview session ran on Opus, not Fable: check the model of any throw session right after it starts.

## WHAT SHIPPED / OTHER QUEUED
Shipped (30 commits since 522ca2a8c, oldest last):
- f45c85afc First visit: the presets note says why; the throw's real-plane fault noted
- 7a45fcbeb First visit notes: words on the note, placed by hand and turned; the menu's up by the title's star
- 0753dead6 Beginners' rooms: every public room is one, others move during loading; friends first
- 63d5dd505 First visit pieces 1-3: arrows from Play to LAUNCH, no tutorial question, matchmaking (later reworked)
- 8bbb0289f Launch throw: sounds heard and fine, the Off switch checked by Alan, licence settled
- 3d8542b22 Launch throw approved by Alan in Play; room liveliness on the backlog (H8)
- c3bfbc173 Launch throw: Alan's own five sounds in; try-out dev buttons gone
- 72e2a5528 Launch throw preview: a real-pace option
- c394c4d86 Launch throw sounds: Alan's three picks in; five candidates each for pull-back and slam
- cece49d6f Launch throw: three candidates for each sound behind dev buttons
- 609acee55 Launch throw sounds after Alan's second Play
- 0d7b3b9a7 Launch throw drama (Alan's picks): music off, five sounds, held beats, slam
- 285595c37 Launch throw after Alan's first Play: hangar stays, back opens (door pieces uploaded)
- 10c58a58e Launch throw: hangar cut in three for the doors; decision note
- 337086236 Launch throw: Settings switch and tests for the moves
- 5e49dc0f3 Launch throw in the game: LAUNCH plays the throw over the takeoff
- 4d4977580 Launch throw preview: hats and hair sit on the body, fade when they block the plane
- ae4bd19be Launch throw preview: reviewer's fixes
- 06d754f5a Launch throw: hand-made preview with two-joint reach on six bodies (method 3)
- fa11883d7 Launch throw: desk view checked in Play; second-round videos logged
- 328ee3863 Launch throw: dramatic shot card from Alan's staging
- 9a8dda611 Launch throw: kids do sit at the desks; generator second try
- 065c4ea15 Launch throw: stage measured, shot card, Gemini prompt; Roblox's generator tried
- d2ce4cfe4 First visit approved: guided arrows, ignorable hints, lively moments; bake-off go
- f2c966aca First minutes: video-to-animation tool marked unchecked
- 924184d85 First minutes: throw, fold cam and first fold OK'd; animation bake-off planned
- fc469b92a First minutes: third note, guided arrows and lively moments
- 537b4a100 First minutes: second note, straight into the game with ignorable hints
- 14aa8613a First minutes research: tutorials, side goals, beginners' rooms at the door
- efb2dd723 First three minutes: how-it-works note for Alan's OK

Queued, in Alan's order: rest of the first visit; plane mastery; weekly and surprise events; come-back reminders. Backlog adds: H8 room liveliness, I4 bots around average skill.

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md: first visit and beginners' rooms (where it stands, code table). docs/systems/bots.md: friends-first line. docs/systems/desks-and-service.md: throw's known fault.
- docs/decisions/2026-12-03-beginners-rooms-and-friends-first.md (+ README). docs/playtests/2026-12-03-first-visit-screens-and-throw-fault.md (+ README).
- docs/plan/FIRST-MINUTES-PLAN.md status and piece 2; RELEASE-BACKLOG I4; workshop/lessons.md: Edit require cache, matchmaking can't open rooms.
- Memory: bots-only-fill-empty-seats. Checker: `python tools/check_docs.py` OK (316 pages).

## POINTERS
- Pictures: `.planning/first-visit/first-visit-steps.jpg` (and 1-4). Throw log: docs/workshop/launch-throw.md.
- Code: src/client/FirstVisit.luau (steps, placement), src/server/Matchmaking.luau (`arrived`, `admit`), src/client/Loading.luau (`moving`).
