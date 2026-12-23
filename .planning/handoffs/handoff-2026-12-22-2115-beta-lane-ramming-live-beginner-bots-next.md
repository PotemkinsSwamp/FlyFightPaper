# HANDOFF — 2026-12-22 — ramming, bots' eyes and forgiving walls are live (2428); next: bots that new players can beat

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/server/BotService.luau, src/shared/ChaseView.luau, src/client/ChaseCamera.luau, src/shared/Balance.luau, src/server/RoundRuntime.luau, src/client/DevTools.luau, tools/balance_sim.py, tools/push_github.py, tools/read_matches.py
**Time:** 2026-12-22 21:15 -05:00

★ START HERE: Build steps 3 and 4 of the [beginner wins plan](../../docs/plan/BEGINNER-WINS-PLAN.md) (Alan's yes to the table): in beginner rooms the bots meet each player by that player's **own** takedowns, and a beginner stays 3 matches with 15 takedowns, else 5. Done when two players in one beginner room each get their own row of the table (unit test), a scripted beginner who aims like today's (about 8% of shots hit) takes down 5 to 10 in a full match in the simulator or a muted Play, other rooms are unchanged, and all tests pass. Then FFP Test, then his go for the public game.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the plan above → [his rulings](../../docs/decisions/2026-12-22-beginner-wins-feel-earned.md). Memories: wins-must-feel-earned, bots-see-what-a-player-sees, check-where-he-played, studio-play-is-shared, work-from-first-fold-place.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed").
- **Public game** (place 132768925825316): **2428 is live**, published by Alan at 21:10. Check: `python tools/place_versions.py`. No match on it was recorded yet at 21:13; servers already running keep 2414 until they empty.
- **FFP Test** (place 134748327517583): published is still version 5 of 17:45, **without** any of this. Its Studio window has everything (`python tools/place_versions.py 134748327517583`).
- Both Studio windows: Edit, mute off, no probes, all 335 scripts equal to the repo at 21:05; no script changed since. Studio ids change when a window reopens: read the place id first.
- Tests: **1,156 passed, 0 failed**, in both windows. Re-run in a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Cost last session: no helper agents; one session on Opus 5.6, 65 minutes, past 40% full; three short Plays, all with the plane parked so his mouse stayed free.

## NEXT ACTION + PLAN
1. **The step above.** His yes covers the table and step 4. The exact shares behind "misses more, hits softer, turns gently" are Claude's: say them when showing it.
2. **Read the first matches on 2428** (`python tools/read_matches.py --since 2026-12-22`, version 2428 only): do first-timers crash less than 0.98 a minute, how many are there at 3 minutes (38% before), how many take a plane down (23% before), and is anyone rammed oddly.
3. **He rams a few bots in the real game.** He said "the ramming does work" after a Studio flight, where there is no internet delay.
4. **Step 5 of the plan:** up to 4 beginners, strangers too, on one team against the bots. The biggest job; needs a live test.
5. **Player against player ramming** (step 3 of the [collision plan](../../docs/plan/PLANE-COLLISION-PLAN.md)), with its stop rule.
6. **Backlog** ([roadmap 35](../../docs/plan/BETA-ROADMAP.md)): the menu isn't leaving the match, more ways into the shop, Stubby Crayon bots, the Dragon skin.
7. **Dated:** 2026-12-23 his footage, then one gameplay video of about 25 s. 2026-12-25 the ad's count: 30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes.

**Holds, his explicit go for each:** any recording on his PC, taking his screen or mouse, uploads, publish (say which game), place saves by hand, account or page changes (a Configs entry too), spending or setting up an ad, gun or part numbers beyond the decision page, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **Per player, not per room:** his question was "if we do 5, how do we do 3?" A beginner's hits count for more and the bots treat that player softer; the planes are the same for everyone, so sharing a room breaks nothing.
- **No staged win:** an easy plane waiting at takeoff was turned down. Nothing may look handed over: bots still turn, chase and shoot.
- **Bots do not get the player's orange arrows** for planes behind them (told to him; he did not object). The lesson's Pals are not held to the view rule.
- **Ramming is on by default;** the Configs entry `screenRams` = false turns it off without a publish. The bots' eyes have no switch: the way back is version 2414 ([how](../../docs/workshop/studio-and-rojo.md#going-back-if-a-publish-goes-wrong)).
- **GitHub's copy was missing 30 files** since a merge of 2026-11-11 (the copy tool saw a merge as empty). Fixed and repaired; the tag `live-2414` is exact.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- A player's lifetime takedowns are already saved: `profile.statistics.eliminations`. "After 2 matches" is `bots.rookie_qualifying_matches`; saves are checked against it (`ProfileSchema`).
- Hits that count for more must not leak into missions ("Deal 1,800 damage"), Paper, the match record's damage or the pilot rating, or the bots after graduating come too strong.
- Beginner rooms only: `Root` attribute `RoomClass` = "rookie" (Dev > Match > **Beginner walls** sets it in Studio and FFP Test).
- `tools/balance_sim.py` holds the bots' new view; its bots-only result moved from 61 to 56 folds a match (real: 56), bots ramming each other from 1.2 to 1.8.
- Before a Play: list the Studios, and check in the newest Roblox player log that he is not in a game.
- `.planning/ram-probe/` scripts stay until player against player is done.
- `docs/plan/MARKETING-PLAN.md` has the marketing lane's uncommitted change: not ours.

## WHAT SHIPPED / OTHER QUEUED
- `9926d46c9` Bots see only what a player's camera would show from their plane
- `fbd3f83b7` Dev menu: Cardboard bots fills the lobby with bare Cardboard Gunships to ram
- `56dc8d52f` The beginner wins plan, with what 117 first matches show; the match report counts first takedowns right
- `5ffb08fdf` The new ramming is on in the public game's code, with a live way back
- `8d2d10802` GitHub's copy no longer misses what a merge brings in
- Then this handoff's commit: the publish and his rulings. Queued: the plan above.

## KNOWLEDGE UPDATED
- New: beginner wins plan and decision, "Going back if a publish goes wrong" (studio-and-rojo). Updated: bots, flight, planes-and-hangar, damage-and-deaths, the bot-view, ramming and forgiving-walls decisions, the first strangers' playtest, lessons, STATE. Memory: wins-must-feel-earned (new). `tools/check_docs.py`: OK, 544 pages.

## POINTERS
- `src/server/BotService.luau` (`sees`, `dodges`, `steer`, `deal`), `src/server/CombatService.luau` (a hit's damage), `src/server/Matchmaking.luau` (`classFor`, who shares a room), `tests/unit/BotView.spec.luau` (a whole bot brain in a test), `config/gameplay.json` `bots`.
