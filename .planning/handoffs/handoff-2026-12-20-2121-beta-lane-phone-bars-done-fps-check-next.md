# HANDOFF — 2026-12-20 — Beta lane: matchmaking live (2340), phone bars under the plane; next, the frame-rate check when Alan says ready

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/server/Matchmaking.luau, src/server/MatchmakingAdapter.luau, src/client/BeginnerMatch.luau, src/client/FlightHUD.luau, src/client/Bootstrap.client.luau, src/server/Leaderboards.luau, docs/plan/BETA-ROADMAP.md
**Time:** 2026-12-20 21:21 -05:00

★ START HERE: Goal: the beta is ready for strangers. **Wait for Alan's "ready"** (he restarts his PC once ChatGPT/Codex finishes its job). Then two 12-plane frame-rate runs with Studio in front on his PC: (1) a baseline match; (2) the same with every bot in the most expensive skin (most triangles) and the most expensive trail. Done when both runs' numbers (average frame rate, slowest 5% of frames, frames over 20 and 33 ms) are on the [performance page](../../docs/systems/performance.md) beside the earlier runs, and Alan has heard the drop in plain words.

> Read on demand: AGENTS.md → this file → [performance](../../docs/systems/performance.md) (how earlier 12-plane runs were measured) → [beta roadmap](../../docs/plan/BETA-ROADMAP.md) 1b (the standing what's-left list). Memories: busy-pc-breaks-play-tests, mute-studio-tests, studio-play-grabs-mouse, play-runs-to-check-are-authorized, no-quality-cuts-for-fps.

## STATE (verify before acting)
- HEAD after this handoff's commit, main (the Steam lane commits here too), pushed through the GitHub hook. `git log --oneline -5`.
- Tests 1,097 passed, 0 failed. Re-run: in `D:/FlyFightSteam` delete `build/tests.log`, then `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- **Live is 2340** (Alan's publish 20:27; save 26: never roll back). `python tools/place_versions.py`. Since 2340, in First Fold's code, **not published**: the phone bars under the plane (`905797dcd`; Alan: "works good").
- Studio: First Fold in Edit, DevMute off, Device Simulator off, no Dev switches on. Rojo serve running.
- Cost this session: no helper agents, no Codex/Astra; about 8 muted Plays; 1 web search; 6 test runs; Chrome for the Creator Hub pages; context about 53%.

## NEXT ACTION + PLAN
1. The two frame-rate runs above (Alan's plan, 2026-12-20 21:20). Check the PC isn't busy first; pick the heaviest skin by triangle count and the heaviest trail from the data, not memory.
2. Then from the roadmap's what's-left (put to Alan tonight): his publish of the phone bars; a live test with a second person and two mics (matchmaking moves, friend message, beginner friends sharing, graduate move to public, voice, bounties, challenges); mine: the last 12 of 64 telemetry records and the `PutBack` records (the tester's "wobbled and got straightened out" freeze); his four owed looks (first-buy Paper pack cards, first visit's order, four tips, backpack on a new level) and kept boosts, unless he says they're done; the old skin-count rows delete; going public, then the Street Race video and the marketing plan's four answers. After launch: the bug-report cleanup.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- Matchmaking: public rooms are players' rooms (Roblox's matchmaking with his weights, applied); a lone beginner gets a reserved room; **only friends share a beginner's room** (his ruling); a beginner with a friend in a players' room gets "We recommend playing one beginner match" (Play beginner match / Join friend); graduation after 2. My calls, his to reverse, are in the [decision](../../docs/decisions/2026-12-20-matchmaking-mix.md).
- Phone bars: his pick "move them under the plane and also make them slightly slimmer. And shorter if we can": bottom middle, 52-tall strips, 540 wide, words kept at size (already a phone's smallest). PC unchanged.
- The frame-rate check is two runs (baseline, then worst case of skins and trails), his plan.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commit by exact path; design-theory checklist on screenshots; no-quality-cuts-for-fps (a slow worst case means making things cheaper without changing the look).

## CARRY NOTES / GOTCHAS
- Studio Device Simulator: set the device before Play (setters fail in Play); orientation only after a phone device is set.
- The HUD's bars come twice now (`Bars` for PC, `BarsTouch` for touch): anything that finds a strip by name must take the one whose parent is visible (Tutorial `findGui` and MatchTips do).
- Creator Hub matchmaking page: adding a custom signal resets the weights; a weight typed last may not save; reopen and read back.
- STATE.md is ~64 KB (rule: under 60 lines); only the beta bullet was updated. A rewrite is its own job.

## WHAT SHIPPED / OTHER QUEUED
- `ea82c0aa2` Matchmaking mix: public rooms are players' rooms; a lone beginner gets a room of their own; a beginner with a friend is asked; graduate after 2 matches
- `207079257` The friend message: a beginner with a friend here is asked to play one beginner match first (Play beginner match / Join friend)
- `1552cf6a3` Each player's level goes to a plain store for Roblox's matchmaking; the Creator Hub settings written for Alan's go
- `ac5bcb140` Only friends share a beginner's room: a lone beginner joins a friend already in one, with no question
- `40ebf82a6` Creator Hub matchmaking set up: MatchLevel deletion template, the Level attribute, Fly Fight mix with Alan's weights
- `b773e08c4` Checkpoint, beta lane: the matchmaking mix is live (2340); the phone HUD next
- `905797dcd` On phones Health, Lift and Boost sit under the plane, slimmer and shorter, out of the view
- this handoff's commit (roadmap items 18 and 20, STATE, LATEST)

## KNOWLEDGE UPDATED
- docs/systems/menus-and-hud.md (touch bars), docs/playtests/2026-12-20-live-2340-first-look.md (found and built), docs/plan/BETA-ROADMAP.md (18 struck: aim guide done; 20: Alan's two-run plan), STATE beta bullet; earlier this session: tutorial.md, bots.md, saving.md, the matchmaking decision. Checker: docs OK.

## POINTERS
- `.planning/phone-bars-after.png` (the bars in Play at iPhone size); `.planning/friend-message-play.png`; the checkpoint handoff `handoff-2026-12-20-2055-beta-lane-checkpoint-matchmaking-live-2340-phone-hud-next.md`.
