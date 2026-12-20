# HANDOFF — 2026-12-20 — Beta lane checkpoint: chalkboard leaderboard built; its lettering going hand-written chalk; Alan wants a Roblox-matchmaking mix

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/ChalkLeaderboard.luau, src/server/Leaderboards.luau, src/shared/TopPilots.luau, tools/chalkboard_bigger.lua
**Time:** 2026-12-20 19:00 -05:00

★ START HERE: Goal: the beta is ready for strangers. Opening action: finish the chalk lettering on the chalkboard leaderboard (uncommitted edits in `src/client/ChalkLeaderboard.luau`, `src/server/Leaderboards.luau`, `src/server/ProfileRuntime.luau`, `tests/unit/Leaderboards.spec.luau`): every word hand-written letter by letter in Roblox's free fonts Rubik Marker Hatch (words, numbers) and Finger Paint (names), lines bent like chalk, empty rows = grey silhouette + no name + "0". Done when a muted Play shows it from the front desks, tests pass, it's committed, and Alan has the picture. Then answer his matchmaking question (below) for his go.

> Read on demand: AGENTS.md → this file → [decision](../../docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md) → the [previous handoff](handoff-2026-12-20-1815-beta-lane-chalkboard-leaderboard-approved-build-next.md). Memories: text-fits-its-box, world-boards-are-3d-objects, no-more-uploads-roblox-parts, plan-before-building-features, bots-only-fill-empty-seats.

## STATE (verify before acting)
- HEAD `90fb50135` (main), pushed through the GitHub hook (`git log --oneline -3`). The four files above are edited, not committed, not yet seen in Play.
- Tests: 1,090 passed, 0 failed at `8bb7758b4` (in `D:/FlyFightSteam`: delete `build/tests.log`, then `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`). Re-run after the edits.
- Studio First Fold (id 132768925825316) in Edit, DevMute off, Edit camera restored. In Edit (autosaved by Studio, not published): the chalkboard 1.5x bigger (`tools/chalkboard_bigger.lua`, run once), pictures moved, the writing face tagged `ChalkLeaderboard`, "Paper Flight 101" art removed. Live is still 2322.
- Cost this session: no helper agents, no Codex/Astra; about 8 muted Plays; context at 40%.

## NEXT ACTION + PLAN
1. Play-check the lettering (mute, join a match, `DevCamera` at (0,360,-480)→(0,345,-1094), hide ScreenGuis, capture; crop columns). In Studio the board now reads the live stores read-only (empty until publish): every row a silhouette and 0. For the fit test set workspace `DevPretendBoard` in Edit before Play (and clear it after). Check the hatch font stays readable at row size; if not, names/numbers in Finger Paint. Commit by exact path; send Alan the picture beside the approved concept.
2. Tell Alan plainly: pretend names are Studio-only; live shows real players only after his publish, each written when they next join (the three who played before appear when they come back); empty rows show a silhouette and 0.
3. **Matchmaking mix — answer, then wait for his go (plan first, no build):** Alan wants Roblox's custom matchmaking ("what Roblox does better than ours is actually extremely good ... we kind of need that"), with voice chat and device type pulling players together, plus bot rooms: a beginner playing alone always goes to a room with bots (like Fortnite's bot lobbies) to build confidence; with a friend, with the friend. Proposed mix: public servers = everyone past beginner, picked by Roblox's scoring (Friends kept highest, e.g. 40, above all others summed; custom "Experience" signal from level ~10; Latency ~6; Voice Chat ~5; Device Type ~5; Occupancy ~3; Text Chat 3; Language 2; Age 1). A beginner who arrives alone is moved (during the first loading screen, as today's code does for regulars) to a reserved bot room; regular reserved rooms go away; the practice room stays. Ask him: one beginner per bot room, or beginners share with other beginners plus bots? And when a beginner graduates (5 matches), move them mid-session or on next join? Both are product choices. His go needed for the Creator Hub page (Configurations > Custom matchmaking) and the build.
4. Then: his publish (go) of everything built; the skin-count rows `0:*`..`6:*` + `backfill` delete (go); 12-plane frame rate; live test with a second person; going public.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change (Configs, Alerts, custom matchmaking), deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- Board grows from a point on the wall (y 248) so the tray stays above the chair rail; top at y 525, banner moved to y 572 (ceiling 620). Pictures moved clear of the door at x 765.
- Server reads each store's top 1000 every 5 min (one shared read, not per player) for places; top 5 + names to clients as workspace attribute `TopPilots`.
- Alan, after the first build: "Don't worry about the Jupiter" (it covers part of the board from the back corner); "the font ... needs to look like it was written by hand with chalk. All of it does" (FredokaOne read as computer type).
- No new uploads: the chalk fonts are Roblox's own free font assets (Rubik Marker Hatch 12187367066, Finger Paint 12187375716); 16 hand fonts were tried on the real board.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commit by exact path; design-theory checklist on screenshots; [match-the-approved-concept]; [plan-before-building-features]; [bots-only-fill-empty-seats].

## CARRY NOTES / GOTCHAS
- SurfaceGuis don't draw in Edit captures: check the board in Play only.
- `screen_capture` in Edit moves Alan's Edit camera: save and restore its CFrame.
- The match HUD's pencil bar and match tips draw over the board top in captures; ScreenGuis re-enable a second later, hide twice.
- GetTextBoundsAsync yields: the board's draw functions run in their own threads.

## WHAT SHIPPED / OTHER QUEUED
- `8bb7758b4` The leaderboard is on the chalkboard: top 5 for wins, folds, Paper and level with pinned photos, and your own place
- `90fb50135` STATE: the chalkboard leaderboard is built; your look and the Jupiter question
- this checkpoint's commit

## KNOWLEDGE UPDATED
- docs/world/classroom.md (the board, where it lives), docs/systems/saving.md (Leaderboards reading, TopPilots), docs/workshop/tools.md (chalkboard_bigger.lua), STATE. Checker: docs OK.

## POINTERS
- `.planning/chalkboard-board/concept-c-near.png` (approved), `built-near-beside-concept.jpg`, `built-far.jpg`; Roblox docs: create.roblox.com/docs/matchmaking (scoring, attributes-and-signals, customize-matchmaking).
