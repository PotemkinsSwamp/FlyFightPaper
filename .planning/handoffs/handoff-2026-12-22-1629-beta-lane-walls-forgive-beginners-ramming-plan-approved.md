# HANDOFF — 2026-12-22 — beginner rooms forgive walls (built, not published); the ramming plan is approved, measuring comes first

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/shared/FlightRules.luau, src/server/FlightService.luau, src/client/FlightController.luau, src/client/MatchTips.luau, src/client/TouchControls.luau, src/server/MatchRecord.luau, tools/read_matches.py, docs/plan/PLANE-COLLISION-PLAN.md
**Time:** 2026-12-22 16:29 -05:00

★ START HERE: Alan wants ramming to be a real attack that works on players, and approved the [plane into plane plan](../../docs/plan/PLANE-COLLISION-PLAN.md) ("lets do it after the handoff"). Do its **step 1: measure, change nothing.** In Studio with added internet delay, for every collision today's rule calls, write down how far apart the two planes were on the player's screen, and count the touches on screen it missed. Done when he has those numbers in plain words beside the plan's simulated table, with a clear "go on to step 2" or "stop, the idea is wrong".

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the plan; then only what the step touches. Memories: plan-before-building-features, play-runs-to-check-are-authorized, mute-studio-tests, busy-pc-breaks-play-tests, look-outside-the-genre, dev-button-not-workspace-switch.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; pushing happens in the commit hook ("github: pushed"). `git status -sb` shows no upstream and `origin/main` has other history (it began as a snapshot): that is normal.
- Live: **2414**. Newer saves 2415 (16:01) and 2416 (16:05), not made by Claude and not published; whether they hold today's code was not checked. `python tools/place_versions.py`.
- First Fold (place 132768925825316) is open in Edit with today's code in it (checked 16:29), mute off, test switches clear. If it was closed without a save, push the changed files again with `python tools/studio_push.py ID FILE...`.
- Tests: 1,124 passed and 1 failed in the last full Play run; the failing message was reworded and its spec then passed (6 of 6) in Edit. A full run of 1,125 has not been seen green. Re-run in a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in a `task.spawn`.
- Cost last session: three Sonnet web helpers (202k, 176k and 166k tokens, about 2 minutes each); the rest one session on Opus 5.6, over 41% full at the end.

## NEXT ACTION + PLAN
1. **Step 1 above.** Needs no go. Only for measuring: no game file changes, no new rule.
2. **Steps 2 to 4 of the plan,** each with its own stop: the new rule silent beside the old one; the pull seen from both screens, then Alan flies it with a dev button; publish on his go. Stop rule: build on when step 1 confirms that most of today's calls had air between the planes on screen; if not, tell him and stop.
3. **Waiting on Alan:** publishing the forgiving walls ("bounce feels right"). After a day of new players: `python tools/read_matches.py --since <publish day>`, "first match ever" (before: 90% left before its end, 0.82 crashes a minute of flying) and "WHAT THEY CRASHED INTO".
4. **Then the backlog** ([roadmap 35](../../docs/plan/BETA-ROADMAP.md)): bots with the Stubby Crayon (2 of 80 downs on 2026-12-22: too few to judge); the Dragon skin made again (ask what he wants changed; he had more ideas that slipped his mind). He never objected to this order, nor said yes to it.
5. **Dated:** 2026-12-23 he records footage, then one plain gameplay video of about 25 s replaces Street Race (he uploads). 2026-12-25 read the ad's count: 30 or more let it run; 10 to 29 let it run, expect to need more than $100; under 10 pause and fix the first minutes ([ads page](../../docs/research/ROBLOX-ADS-2026-12-22.md)).

**Holds, his explicit go for each (his list):** any recording on his PC, uploads, publish, place saves by hand, account or page changes, spending or setting up an ad, gun or part numbers beyond the decision page, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for (the ram weapon included: its own plan first). Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- [Beginner rooms are more forgiving](../../docs/decisions/2026-12-22-beginner-rooms-forgive-walls.md): Alan wanted folding to stay real, so a hit costs a quarter to half of full health by its angle, not a flat quarter.
- [Ramming: the rammer's screen decides](../../docs/decisions/2026-12-22-ramming-the-rammers-screen-decides.md): both planes take it, and the other screen pulls the two together. The first plan (each player pays only for their own screen) is dead: it made ramming players pointless.
- The aim ring and shots must not change at all. Drawing planes where they are guessed to be now is what broke them on 2026-12-04; Roblox's Server Authority is out for the same reason.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player, safe downloads), the memories above.

## CARRY NOTES / GOTCHAS
- The plan's tables come from a small simulation: boxes 15 x 3 x 15 studs, Roblox's smoothing 0.18 s (measured on 2026-12-04), pings of 50 and 110 ms, speeds 106 to 150. It was a throwaway script and is gone.
- Other planes' poses on a client are only what is drawn if read in PreRender or in a render step after the camera ([lessons](../../docs/workshop/lessons.md#planes-where-they-are-now-dead-reckoning-2026-12-04)). Studio throttles an unfocused window; the processor was at 86% with four Studios open.
- The server already keeps where every plane was, for shots (`CombatService`, `info.track`, `Rules.sample`): the plan's server check reuses it.
- Rookie rooms are told apart by `RoomClass` "rookie". In Studio: Dev > Match > Beginner walls.
- Forgiving walls not seen: a real phone, a real thumb on the faint stick, a phone's screen size, the train's side in a real hit (only its signal was faked).
- Event lines may not use sound words ("bonk", "ouch") or numbers; `Lines.spec` holds the list.
- The ideas list for the ram weapon is in the plan only (wind-up of about a third of a second, then the charge).
- Phones: middle frame rate 25 for new players; not worked on. `RoomMove` in analytics, the pre-roll ad behind a beginner's move and Manage Audience "Mild" are still unchecked.
- The Steam lane's edits belong to it; commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- `647a2e6e8` Why the first strangers crash: one touch ends a full-health plane and something solid is always near
- `3fcee639d` Beginner rooms forgive walls: a head-on hit costs a quarter to half your health and turns you away; a steering note; crashes keep what was hit
- `2e29e77c2` Plane into plane: the plan, your own screen decides what you hit; the bounce feels right to Alan
- `88dc666e5` Plane into plane plan, second version: the rammer's screen decides and the other screen shows the same crash; what other games do
- Then this handoff's commit: his go on the plan, recorded.
- Queued: steps 2 to 4, the backlog and the dated steps above.

## KNOWLEDGE UPDATED
- New: two decisions (above) and the plan, listed in their indexes. Updated: damage-and-deaths, tutorial, the first-strangers page (the cause), telemetry plan (what a crash keeps), roadmap 35, STATE. Memory: look-outside-the-genre. `tools/check_docs.py`: OK.

## POINTERS
- `src/server/FlightService.luau` (`ram`, `touching`, the pair loop in `step`), `Rules.closestPass`, `config/gameplay.json` `combat.ram_*`, `view_delay_seconds`, `max_rewind_seconds`. Roblox's network simulator skill: `rbx-network-simulator`.
