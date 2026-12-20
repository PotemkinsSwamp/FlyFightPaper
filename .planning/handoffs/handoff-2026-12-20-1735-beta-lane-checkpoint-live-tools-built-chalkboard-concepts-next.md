# HANDOFF — 2026-12-20 — Beta lane checkpoint (40%): deletion requests, the four leaderboard numbers, Paper per match and live balance are built (not published); the eight deletion templates are in; next, chalkboard leaderboard concept pictures

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/server/Leaderboards.luau, src/shared/Balance.luau, src/server/CosmeticOwners.luau, src/server/Feedback.luau, src/server/LoadLog.luau, src/server/MatchRecord.luau, src/server/ProfileRuntime.luau, src/server/RoundRuntime.luau, tools/read_feedback.py, tools/read_matches.py, docs/systems, docs/decisions
**Time:** 2026-12-20 17:35 -05:00

★ START HERE: Goal: the beta is ready for strangers. Opening action: concept pictures of the four leaderboards on the classroom chalkboard (wins, folds, Paper earned, highest level; the mini profile's avatar picture; large enough to read from across the room; not covering the whole board), drawn over a real screenshot of the board, for Alan's look. Done when he has picked one; the build comes after his OK.

> Read on demand: AGENTS.md → this file → [decision](../../docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md). Memories: concept-on-the-real-screenshot, world-boards-are-3d-objects, size-by-the-rooms-furniture, codex-only-when-alan-asks (pictures are Codex's), idea-in-words-before-concepts, avoid-sticky-note-and-tape, no-flat-paper-edges.

## STATE (verify before acting)
- HEAD `fc011a587` plus this handoff's commit, on main, pushed (`git log --oneline -3`). The Steam lane commits here too.
- Tests **1,086 passed, 0 failed**: in `D:/FlyFightSteam`, `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` (delete `build/tests.log` first).
- **Live is still 2322.** Everything below is in First Fold's code (Rojo synced), **not published**. Save number stays 26 (no schema change). DevMute is off.
- Data Stores Manager > RTBF Deletion: **8 templates in**, each preview checked (list on the [saving page](../../docs/systems/saving.md#deletion-requests-robloxs-right-to-be-forgotten-2026-12-20)). Alan may still have his own half-filled template dialog open in Chrome: he presses Cancel.
- Cost so far: no helper agents; four muted Plays; five dashboard pages read in his Chrome plus the eight templates; context at 40%.

## NEXT ACTION + PLAN
1. **Chalkboard concepts** (above). The board: front (north) wall, about 650 × 230 studs (15 × 5 feet by the desks), "Paper Flight 101" chalk art on it now (`PictureChalkArt`). From the back half of the room the bell tower hides it. Screenshot spots that worked: camera (0,330,-620) looking at (0,316,-1094); the far view (0,330,300). Restore Alan's Edit camera after any capture.
2. **His publish** (go) of what's built, then after live has run: delete the skin count's old rows `0:*`..`6:*` and `backfill` in `PPD_ProfileStore_DEV_v1_LookOwners1` (held account numbers; about 12 keys) with his go.
3. **Build the chalkboard leaderboard** after his OK on a picture: reads the four ordered stores (`Wins`, `Folds`, `PaperEarned`, `HighestLevel`, top N, refresh every few minutes), real 3D pieces, the avatar headshot from Roblox (no upload).
4. **His answers still open:** skip Roblox's own leaderboard (it shows only in the player list the game hides; my pick: skip)? Matchmaking tie-breakers in our room picker (language, controls, a nearby server; never walls)? All-time numbers for now?
5. Then the 12-plane frame rate, the live test with a second person, going public, the Street Race video. When Alan plays a live match: `python tools/read_matches.py` (now also prints Paper per match).

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change (Configs publishing, Alerts, leaderboard registration, custom matchmaking), deleting the old owner rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY
- **Paper earned = the save's `earnedPaperMilli`** (contribution + final bonuses, kept since saves began): no new field, no save 27. The match record's `paper` is the report card's number; a Studio dev "win" overstates it (pretend points), a real match doesn't.
- **Live balance = one JSON Configs entry `balance`** with dotted paths, applied as each match starts (server and every player's game through the root's `Balance` attribute), refused outside half to double or off the list. One key, because a PvP match must share one balance (per-player experiments make no sense here).
- **Skin count: a random owner code** kept under `Owner_<id>` (deleted by template), rows now `c<level>:<bucket>`, backfill state `backfillC`; WeeklyDeals reads `c6:0`. Feedback: one store per player `BugReports_<id>`.
- **Alerts:** locked by Roblox until 100+ players a day (seen on the real page). Roblox's leaderboard lives in the player list we hide (Tab = our standings).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commit by exact path; [plan-before-building-features], [idea-in-words-before-concepts], [concept-on-the-real-screenshot], [design-theory skill before any picture], [look-up-roblox-ui-steps].

## CARRY NOTES / GOTCHAS
- `execute_luau`'s `require` is its own copy: prove live changes through the place (attributes, `RefoldAt`), not module state ([lessons](../../docs/workshop/lessons.md#telemetry-and-the-live-games-tools-2026-12-20)).
- The API key in `.env` can't read ordered data stores (403) and may not delete in `BugReports_<id>` stores; Studio Edit can read live stores.
- Python `write_text` on this PC writes CRLF; pass `newline="\n"`.

## WHAT SHIPPED / OTHER QUEUED
- `d7d9a0c8a` Deletion requests: stores keep account numbers where templates find them; load times and the skin count keep none; wins to an ordered store
- `cd32d246d` STATE: deletion requests ready; Alerts locked; four questions
- `60b5f5adf` The leaderboards' four numbers to ordered stores; each match record keeps every pilot's Paper; the reader reports pay by level
- `863fcf236` Live balance through a Configs entry, half to double, from the next match
- `5ff4ca40a` STATE: ready for a publish; the leaderboard moves to the chalkboard
- `fc011a587` The eight deletion templates are in
- this checkpoint's commit (decision, lessons, handoff, LATEST)

## KNOWLEDGE UPDATED
- Systems: saving (deletion requests table, templates in, Leaderboards file), weapons (live balance under Tuning numbers). Plans: telemetry (Paper in the match record). Decisions: chalkboard leaderboard and live balance (new, listed). Workshop: lessons (two). STATE. Checker: docs OK.

## POINTERS
- `src/shared/Balance.luau` (the allowed list), `src/server/Leaderboards.luau`, `tools/read_matches.py` (`paper_lines`), the chalkboard parts `Workspace.Arena.Chalkboard*` and `ClassroomDecor.PictureChalkArt`.

## AAR
- Planned: deletion requests, Configs, Alerts, Roblox's wins board, two talks. Actual: all built or settled; Alerts locked by Roblox; Roblox's board blocked by our hidden player list; Paper earned already in the save.
- Went wrong: the `and nil or` slip (caught by the new test); my test tool reading its own module copy cost three calls before measuring through `RefoldAt`.
- Cost check: right size; every check was a short muted Play or a unit test.
