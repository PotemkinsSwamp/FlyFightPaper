# HANDOFF — 2026-12-20 — Beta lane: the chalkboard leaderboard is done ("looks good"); build the matchmaking mix next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/ChalkLeaderboard.luau, src/server/Leaderboards.luau, src/shared/TopPilots.luau, tools/chalkboard_bigger.lua, docs/decisions
**Time:** 2026-12-20 19:45 -05:00

★ START HERE: Goal: the beta is ready for strangers. Opening action: build the matchmaking mix Alan decided ([decision](../../docs/decisions/2026-12-20-matchmaking-mix.md)): everyone past beginner joins public servers picked by Roblox's custom matchmaking; a beginner alone is moved to a reserved room alone with bots; a beginner who came for a friend sees "we recommend playing one beginner match..." in the friend's server with "join friend" / "play beginner match"; graduating after 2 matches. Done when the routing is unit-tested, the message is seen and pressed in a muted Play, and Alan has a plan of the Creator Hub settings for his go.

> Read on demand: AGENTS.md → this file → the [decision](../../docs/decisions/2026-12-20-matchmaking-mix.md) → `src/server/Matchmaking.luau`, `src/server/MatchmakingAdapter.luau`. Memories: plan-before-building-features, bots-only-fill-empty-seats, overlays-catch-taps, pop-ups-fit-the-screen-no-scroll, fewest-steps-to-any-goal, click-check-like-a-player.

## STATE (verify before acting)
- HEAD after this handoff's commit, main, pushed through the GitHub hook (`git log --oneline -5`; the Steam lane commits here too).
- Tests 1,090 passed, 0 failed (in `D:/FlyFightSteam`: delete `build/tests.log`, then `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`).
- Live is 2322 (save 26: never roll back). In First Fold, not published: deletion requests, the four ordered stores, Paper per match, live balance, the chalkboard leaderboard (code + Edit changes Studio autosaved: board 1.5x, pictures moved, `ChalkLeaderboard` tag, two collision blocks). DevMute and DevPretendBoard off; Alan's Edit camera restored.
- Cost this session: no helper agents, no Codex/Astra; about 12 muted Plays; context about 55%.

## NEXT ACTION + PLAN
1. **Matchmaking mix (Alan's go on the build given; the Creator Hub page needs his go when set up):**
   - Today public rooms are beginners' rooms and regulars are moved to reserved rooms; turn it round: public = past beginner (no move), beginner alone → a new reserved room of their own (`ReserveServerAsync`, never shared), two beginner friends together, practice room unchanged. Friend found by `cameFor` (follow or invite).
   - The friend message: in the friend's server, a pop-up in the game's paper style (design-theory checklist; one sheet, X/buttons in usual places); "Play beginner match" moves them to their bot room, "join friend" keeps them.
   - Graduation 5 → 2: `bots.rookie_qualifying_matches` (config/gameplay.json) also decides PilotBeginner bots, the qualification cap and the save check in `ProfileSchema.luau:307` (count <= the number): saves already at 3–5 must stay valid (clamp or loosen the check) — test it.
   - Roblox side (his go): custom player attribute for level (read from the save's data store with a value path, or a tiny store — a new store needs a deletion template), signal "Experience" (player numerical), weights Friends 40, Experience 10, Latency 6, Voice Chat 5, Device Type 5, Occupancy 3, Text Chat 3, Language 2, Age 1. Can't be tested in Studio: say so, test live with a second person.
2. Then his publish (go) of everything built; the skin-count rows `0:*`..`6:*` + `backfill` delete (go); 12-plane frame rate; live test with a second person; going public.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change (Configs, Alerts, custom matchmaking), deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- Chalkboard: the game's own Kalam written letter by letter in chalk (Alan's call over two Roblox chalk fonts tried); empty places a silhouette and 0; board solid; Jupiter left where it is. [Decision](../../docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md), [playtest](../../docs/playtests/2026-12-20-chalkboard-leaderboard.md).
- Numbers are never cut; names take what the number leaves (both stay right-aligned, so the column still reads).
- Studio reads the live boards read-only, so it shows what the live game will; `DevPretendBoard` (workspace, Edit, before Play) swaps in test rows.
- Matchmaking: his words and the weights are in the [decision](../../docs/decisions/2026-12-20-matchmaking-mix.md).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commit by exact path; design-theory checklist on screenshots; [plan-before-building-features]; [bots-only-fill-empty-seats].

## CARRY NOTES / GOTCHAS
- SurfaceGuis don't draw in Edit captures: check boards in Play. `screen_capture` in Edit moves Alan's Edit camera: save and restore it.
- Captures in a match: `DevCamera` (player attribute, CFrame), hide ScreenGuis twice (they come back a second later).
- Teleports and reserved servers don't run in Studio (`Matchmaking` mock): unit-test the routing, prove live.
- Roblox's matchmaking skips reserved servers by design: beginners' rooms stay ours.

## WHAT SHIPPED / OTHER QUEUED
- `8bb7758b4` The leaderboard is on the chalkboard: top 5 for wins, folds, Paper and level with pinned photos, and your own place
- `90fb50135` STATE: the chalkboard leaderboard is built; your look and the Jupiter question
- `c75a16d7d` Checkpoint handoff, beta lane
- `f91fc3833` The chalkboard is written in our own lettering in chalk; empty places show a silhouette and 0
- `abe85dea0` Planes can no longer fly through the chalkboard; decision: the matchmaking mix
- `06864da3c` Decision: a lone beginner plays alone with bots; the friend message shows in the friend's server
- this handoff's commit (playtest note, STATE, LATEST)

## KNOWLEDGE UPDATED
- docs/world/classroom.md (board, lettering, where it lives), docs/systems/saving.md (Leaderboards, TopPilots), docs/workshop/tools.md, decisions (chalkboard update, matchmaking mix), playtest note, STATE. Checker: docs OK.

## POINTERS
- `.planning/chalkboard-board/built-chalk-beside-concept.jpg`, `built-one-player.jpg`; Roblox docs create.roblox.com/docs/matchmaking (scoring, attributes-and-signals, customize-matchmaking).
