# HANDOFF — 2026-12-20 — Beta lane: the chalkboard leaderboard is approved (chalk, photos, top 5, your own row, a bigger board); build it next; then the matchmaking talk

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=docs/decisions, state/STATE.md, .planning/chalkboard-board
**Time:** 2026-12-20 18:15 -05:00

★ START HERE: Goal: the beta is ready for strangers. Opening action: build the chalkboard leaderboard Alan approved, from the picture `.planning/chalkboard-board/concept-c-near.png` ([decision](../../docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md)). Done when, in a muted Play, the bigger board shows the top 5 of all four numbers with pinned avatar photos, your own row at the bottom of each column, a 20-letter name and a 1.2M number fitting their rows, seen from the front desks and from across the room; Alan's look before any save or publish.

> Read on demand: AGENTS.md → this file → the [decision](../../docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md) → the [checkpoint handoff](handoff-2026-12-20-1735-beta-lane-checkpoint-live-tools-built-chalkboard-concepts-next.md) (what was built today, the stores, the gotchas). Memories: world-boards-are-3d-objects, no-more-uploads-roblox-parts, size-by-the-rooms-furniture, text-fits-its-box, written-on-the-paper, match-the-approved-concept, click-check-like-a-player.

## STATE (verify before acting)
- HEAD `89bd8c264` plus this handoff's commit, main, pushed (`git log --oneline -3`). The Steam lane commits here too.
- Tests **1,086 passed, 0 failed** (in `D:/FlyFightSteam`: `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`, delete `build/tests.log` first).
- **Live is 2322.** In First Fold's code, not published: deletion requests, the four ordered stores (`Wins`, `Folds`, `PaperEarned`, `HighestLevel`, key = account number, written by `src/server/Leaderboards.luau`), Paper per match, live balance (`src/shared/Balance.luau`). The eight deletion templates are in on Creator Hub. Save number 26. DevMute off; Alan's Edit camera restored.
- Cost this session: no helper agents; four muted Plays; 7 Codex pictures (gpt-6.3-astra, ~36k tokens each, Alan's ChatGPT plan); context at about half.

## NEXT ACTION + PLAN
1. **Build the chalkboard leaderboard** (the approved picture is the reference; build from it, show the result beside it):
   - The board about 1.5 times wider and taller, same centre, same frame (`Workspace.Arena.Chalkboard*`, now about 650 × 230 studs, front wall at z ≈ -1098); the alphabet banner (`ClassroomDecor.PictureAlphabetBanner`) up, the drawings and Class Rules poster moved out so nothing overlaps; the "Paper Flight 101" art (`PictureChalkArt`) replaced.
   - "TOP PILOTS" and four columns in chalk lettering: WINS (yellow, star), FOLDS (pink, plane), PAPER (light blue, paper stack), LEVEL (green, badge). Five rows each: place, a pinned avatar photo (Roblox's headshot, `rbxthumb://type=AvatarHeadShot`), name, number; first place a little bigger. Pins and photos as real 3D pieces; words may be SurfaceGui.
   - **Fit rule (Alan's worry):** numbers in full up to 99,999, then 120K / 1.2M / 3.4B (at most six characters, fixed column); names take the rest, shrink to a smallest readable size, then "…". Test with a 20-letter name and 1.2M.
   - **YOU row per column**, drawn on each player's own screen only: their place and number. Place = count of entries above (exact under 1,000 ahead, then "1000+").
   - Data: the server reads the top 5 of each store every few minutes (Studio has no live writes: give it pretend rows); names and photos for the top ids.
   - The same board must fit later maps' chalkboards (Flight Lab).
2. **His publish** (go) of what's built; then, with his go, delete the skin count's old rows `0:*`..`6:*` and `backfill` in `PPD_ProfileStore_DEV_v1_LookOwners1`.
3. **The matchmaking talk, before any build** (his words: "all the settings it has, all the weights it has, and what's beneficial using it over what we currently have"). He leans to Roblox's custom matchmaking ("going through actual Roblox servers; ours is forcing them"). Bring: every Roblox signal and weight, custom attributes and signals (2 signals, 5 player and 5 server attributes), how scoring works ([docs](https://create.roblox.com/docs/matchmaking/customize-matchmaking), its attributes-and-signals and scoring pages), and plainly what changes if we move: ours (`src/server/Matchmaking.luau`, `MatchmakingAdapter.luau`) moves players into reserved rooms by level; Roblox's only places joins among public servers.
4. Then the 12-plane frame rate, the live test with a second person, going public, the Street Race video. When Alan plays a live match: `python tools/read_matches.py`.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change (Configs publishing, Alerts, custom matchmaking), deleting the old owner rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY
- The look: concept B's chalk and photos, top 5, your own row (his words in the [decision](../../docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md)). The bigger board because, at today's size, faces and names are specks from across the room (the far concepts showed it).
- Roblox's own leaderboard skipped: it lives in the player list the game hides (Tab = our standings).
- Matchmaking: talk only, after the chalkboard.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commit by exact path; design-theory checklist on screenshots; [world-boards-are-3d-objects]; [no-more-uploads-roblox-parts]; [match-the-approved-concept].

## CARRY NOTES / GOTCHAS
- `execute_luau`'s `require` is its own copy: prove changes through the place (attributes), not module state.
- Codex pictures: `codex exec --skip-git-repo-check -m gpt-6.3-astra -c model_reasoning_effort=high -C <folder> -i <pic> - < brief.txt`, then the newest file under `~/.codex/generated_images/`. Its edits zoom the scene slightly and sometimes drop rows (the far top-5 picture lost row 5 and the YOU rows).
- Studio Edit screenshots: `screen_capture` with camera_position (0,340,-560) → (0,316,-1094) for the front desks; (-520,420,650) for across the room. Crop to 16:9.

## WHAT SHIPPED / OTHER QUEUED
- Before the checkpoint: see the [checkpoint handoff](handoff-2026-12-20-1735-beta-lane-checkpoint-live-tools-built-chalkboard-concepts-next.md) (`d7d9a0c8a` … `591353d53`).
- `4c3d46cc2` Decision: chalk with photos, top 5, your own place
- `89bd8c264` Decision: build it; how long names and big numbers fit
- this handoff's commit (rulings: Roblox's board skipped, matchmaking talk next; STATE; LATEST)

## KNOWLEDGE UPDATED
- Decisions: the chalkboard leaderboard note (look, build go, fit rule, Roblox's board skipped, matchmaking talk). STATE. Concept pictures in `.planning/chalkboard-board/` (not committed, like other planning pictures). Checker: docs OK.

## POINTERS
- `.planning/chalkboard-board/concept-c-near.png` (approved), `concept-c-far.png`, `chalkboard-concepts-sheet.jpg`, `near-now.png` / `far-now.png` (the real board today).

## AAR
- Planned (after the checkpoint): concept pictures. Actual: two concepts, honest far views, a bigger-board version, then the top-5 version he approved; templates made at his ask.
- Went right: drawing each concept from across the room at true size showed the board was too small before any build.
- Cost check: right size; 7 pictures on his ChatGPT plan, no Claude helpers.
