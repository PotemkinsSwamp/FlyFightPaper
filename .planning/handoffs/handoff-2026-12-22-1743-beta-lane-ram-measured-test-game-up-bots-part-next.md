# HANDOFF — 2026-12-22 — ramming is measured (go on), lost kills fixed, a private test game is up; next: ramming against bots

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/server/RoundRuntime.luau, tests/unit/RoundRuntime.spec.luau, docs/plan/PLANE-COLLISION-PLAN.md, docs/workshop/studio-and-rojo.md, .planning/ram-probe
**Time:** 2026-12-22 17:43 -05:00

★ START HERE: Build the first half of the new ramming rule: **the player against bots**, where the player's own screen decides, behind an on/off switch that is **off in the public game**. This is step 2 of the [plane into plane plan](../../docs/plan/PLANE-COLLISION-PLAN.md): first silent, beside today's rule, on the same measured flights. Done when, on those flights, no ram is called with air between the planes on the player's screen, no touch he can see is missed, and shots and the aim ring read the same as before. Then he flies it.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the plan. Memories: plan-before-building-features, play-runs-to-check-are-authorized, mute-studio-tests, ask-alan-for-his-one-click, work-from-first-fold-place, dev-button-not-workspace-switch.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed"). `git status -sb` shows no upstream: normal.
- **Public game** (universe 10771424231, place 132768925825316): live is **2414**; its newest save 2420 holds the forgiving walls and the lost-kills fix, not published. Check: `python tools/place_versions.py`.
- **FFP Test** (universe 10793011117, place 134748327517583): private, version 2 published, the same content as 2420. Not yet played by Alan on real Roblox. [How it is used](../../docs/workshop/studio-and-rojo.md#the-private-test-game-ffp-test).
- Both are open in Studio in Edit, mute off, no test switches or probes, network delay at 0. Also open and not ours: Chum-a-Chum and Codex's `ThreeMaps-FlightTest`. Read the place id before touching a window; Studio ids change when a window reopens.
- Tests: **1,126 passed, 0 failed** (21 s) in the public place's Play. Re-run in a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Cost last session: no helper agents; one session on Opus 5.6, past 40% full at the end (tool lists and screenshots were a large share); seven short Plays.

## NEXT ACTION + PLAN
1. **The step above.** His go covers it: "lost kills first, then you against the bots, then player against the player". The switch: his worry is that collisions he may not like would block other publishes, so nothing about them may be on in the public game until he says.
2. **Player against player** (plan step 3): both screens, head-on, side and behind, then he flies it. Stop rule: if the pull looks wrong from the side or behind, leave player rams out and keep the bots part (he was told this).
3. **Waiting on Alan, not blocking:** he plays FFP Test (bounce off a tower as a new player; down a plane or two, leave early, see them on the profile). When he says it is good, ask for his go and publish the walls and the lost-kills fix to the public game before any collision code is on anywhere public. He was asked and chose to move on; no answer yet.
4. **Then the backlog** ([roadmap 35](../../docs/plan/BETA-ROADMAP.md)): going to the menu must not count as leaving the match (the rule he read is written there); more ways into the shop (a short plan with a picture first); bots with the Stubby Crayon; the Dragon skin (ask what he wants changed).
5. **Dated:** 2026-12-23 he records footage, then one plain gameplay video of about 25 s replaces Street Race (he uploads). 2026-12-25 read the ad's count: 30 or more let it run; 10 to 29 let it run, expect to need more than $100; under 10 pause and fix the first minutes ([ads page](../../docs/research/ROBLOX-ADS-2026-12-22.md)).

**Holds, his explicit go for each (his list):** any recording on his PC, uploads, publish (both games: say which), place saves by hand, account or page changes, spending or setting up an ad, gun or part numbers beyond the decision page, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for (the ram weapon gets its own plan first), taking his screen or mouse. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- [A private test game](../../docs/decisions/2026-12-22-private-test-game.md): updates are played on real Roblox first; the public game keeps its numbers, ads and saves because an update replaces only the file. He feared losing them: say it plainly each time.
- **Bots before players:** a bot has no screen, so nobody sees another picture. It is not about distance: bots live on Roblox's servers and are drawn late too (he raised this, rightly).
- **Missions, a win and the finish bonus still need the match played to its end;** only kills and deaths are saved on leaving. The backlog's menu change alters that for the menu.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player, safe downloads), the memories above.

## CARRY NOTES / GOTCHAS
- **Say which version you mean:** "live now", "built, not published" or "not built". "Today's version" confused him. For collisions he sees planes phasing through each other (the 92% missed), not the few wrong folds.
- **Measured:** the player's plane reaches the server 0.17 s late at 50 ms ping and 0.20 s at 110; bots are drawn 0.20 to 0.23 s late. A server check of the player's claim must allow for both; `combat.max_rewind_seconds` is 0.33. The plan's pull distances left the first part out and are likely too short from the side and behind.
- **The measuring scripts are kept in `.planning/ram-probe/`** (`run.py` flies and saves, `join.py` prints the table; `drive.py` holds the Studio id: change it). They fly real bots past the player's plane, switch damage off and log the real rule. Leave them until step 3 is done, then delete.
- Start the autopilot lap from the desk's own corner: the straight line from the desk hits the hanging planets and the plane sticks there.
- The public matches so far: 5 of 108 times a person went down were rams, 77 crashes. Ramming matters to Alan, but walls are what new players leave over.
- Studio's File menu takes a real mouse only (computer use, full control, his yes each time). Two Studio installs exist: ask access for the one that is running.
- FFP Test has no `balance` or `testers` live config and no Robux products.
- Not checked: the other player's screen; a real phone with the forgiving walls; `RoomMove` in analytics; the pre-roll ad behind a beginner's move; Manage Audience "Mild". Phones: middle frame rate 25 for new players, not worked on.
- The Steam lane's edits belong to it; commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- `4242e94a8` Plane into plane, step 1 measured: nine in ten of today's collisions show air between the planes on your screen; go on
- `a71ef2f74` Backlog: leaving a match early must update your profile; more ways into the shop
- `7352bbfdd` Leaving a match early saves your kills and deaths at once, instead of losing them when the room closes
- `20aca5a74` Backlog: the menu isn't leaving the match; the private test game has his go
- `41d8e46b9` FFP Test, the private test game, is made: how it was done, what differs, how it goes into the public game
- Then this handoff's commit: the measuring scripts and two lessons.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New: the test game decision; "The private test game" in studio-and-rojo; "Leaving a match early" in saving. Updated: the plan (measured table), damage-and-deaths, roadmap 35, STATE, lessons (scripts inside a running Play; cut-off text). Memories: ask-alan-for-his-one-click, work-from-first-fold-place. `tools/check_docs.py`: OK.

## POINTERS
- `src/server/FlightService.luau` (`ram`, `touching`, the pair loop in `step`), `CombatService` (`info.track`), `CombatRules.sample`, `src/client/FlightController.luau` (how a wall crash is told to the server: the pattern to follow), `config/gameplay.json` `combat`.
