# HANDOFF — 2026-12-22 — six guns are live, Alan's changes to them wait for his publish; now the launch, then Roblox ads

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/server/Matchmaking.luau, src/server/CombatService.luau, src/client/MenuController.luau, config/catalog.json, docs/plan/STORE-PAGE-PLAN.md, docs/plan/MARKETING-PLAN.md
**Time:** 2026-12-22 04:06 -05:00

★ START HERE: Get the beta ready to open today, 2026-12-22, early afternoon. First build the one missing piece, [a stuck move between servers tries once more, then shows the menu](../../docs/decisions/2026-12-22-a-stuck-move-retries-once-then-the-menu.md) (his yes is given; the page holds the plan), so he publishes once. Done when its tests and the full tests pass and it is in First Fold. Then the research he asked for: Roblox ads, the page's description, and whether to make a gameplay video.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the decision page; then only what the step touches. The launch order is in [the 23:13 handoff](handoff-2026-12-21-2313-beta-lane-weapon-test-ready-launch-tomorrow.md). Memories: mute-studio-tests, prices-need-other-games-first, store-pictures-show-the-fight, clips-scripts-first, check-where-he-played.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main, pushed by the commit hook. Confirm: `git rev-parse --short HEAD`.
- Live: **2403** (his publish, 02:43): the six guns as first built. Newer saves (2407 at 03:51 the last seen) came with my Play runs; nothing of the later changes is published. `python tools/place_versions.py`.
- **Waiting for his publish:** Popper (140 studs, 14 leads of 2.5, 1.4 s), Paperclip aim help 2.5 degrees, bots' Staples stray more, no flash of the Hangar after Play.
- Tests: 1,117 passed, 0 failed, on this code (04:03). Re-run in a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in a `task.spawn`, 20 s.
- Studio First Fold: open, Edit, test switches cleared, id by placeId 132768925825316; it holds all of the above. Rojo isn't serving; `python tools/studio_push.py ID FILE...` now takes many files at once.
- Cost last session: no agents; one session on Opus 5.6, about 3 hours, some 75 minutes of it bot matches; past the 60% context hook.

## NEXT ACTION + PLAN
1. **The retry** (above). Pure logic with a pretend platform and clock in `tests/unit/Matchmaking.spec.luau`; Studio can't move players.
2. **A picture of the loading note** for him (swaps in after 5 s; built, never photographed).
3. **His:** publish, restart, join once, and one join on the second account so a real move between servers is seen working. Then public (his click), early afternoon.
4. **The research he asked for** (his words, 04:00): "do research into Roblox ads and the best method", "our description could probably use some work ... it's not optimized for engagement", "talk about if we should do a gameplay trailer, like some gameplay video ... because I saw the thing on the ads", "we're going to set up ads immediately once we launch". Done when he has: one recommended ads set-up he can type in (what to pick on each screen, money a day, who, how long, what to watch and when to stop), a new description beside the one up now, and a yes-or-no with a reason on the gameplay video. It can run while he publishes. Everything on Roblox's ads screens changes often: check today's official pages, don't trust ours from 2026-12-14.
5. After opening: read the live records (`tools/read_matches.py`), above all the three-Pellet plane.

## DECISIONS & WHY (this session)
- Guns, his changes after flying, and every match result: [the decision](../../docs/decisions/2026-12-22-paperclip-bolt-action-pellet-weaker.md). His own three live matches: [the playtest](../../docs/playtests/2026-12-22-three-live-matches-with-the-new-guns.md).
- "We're not going to redo the bot matches": he stopped them. Don't start more unasked.
- A person's Staple kick is 0.75 degrees, a bot's 2.5 times that: at the person's size bots hit as if there were none.
- **Already settled about the page and ads, which his new request reopens only in part:** about $100 of Roblox ads first, creators after two weeks if needed ([money](../../docs/decisions/2026-12-14-marketing-budget-small.md)); title and pictures final, no emojis, no beta end date ([page](../../docs/decisions/2026-12-15-experience-page-starts-now.md)); Street Race is the page's video ([videos](../../docs/decisions/2026-12-16-page-videos-are-our-clips.md)). The description and an extra gameplay video are open again.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. His explicit go, each: any recording on his PC, uploads, publish, place saves by hand, account or page changes, spending or setting up an ad, gun or part numbers beyond the decision page, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics, going public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## CARRY NOTES / GOTCHAS
- **Under-16s can't come in at first:** the game opens to all ages after 100 engaged 16+ players, so ads must reach 16+ ([marketing plan](../../docs/plan/MARKETING-PLAN.md)).
- **Three Pellets won 61% and 68%** in the last three bot matches (the simulation: 52 to 59%). Its damage can be turned down live through the Configs entry `balance`, no publish. Not changed: his call, best on live records.
- Rubber Bands + Spitballs fell to about 32% in the same matches; those guns weren't touched. Two Poppers about 40% before the 1.4 s reload.
- Not seen in the air: the Paperclip's 120 damage past 1,000 studs (unit tests only).
- When he says he is playing, look at the live records first: he was on the live game, not in Studio.
- Studio's `execute_luau` sets the camera's type back to Fixed after each call: camera readings taken over several calls mislead. Log at the end of the frame (`BindToRenderStep`, 3000).
- `DevShotLog` can't be cleared from the client: count `CombatCosmetics` shot events instead.
- The Steam lane has uncommitted edits in `docs/workshop/lessons.md` and `docs/playtests/README.md`: leave them; commit by exact path. Tonight's playtest note is linked from the decision page only; add its line to that README once they are committed.

## WHAT SHIPPED / OTHER QUEUED
- `1a8896a11` Six guns as ruled; too-heavy saved planes lose a gun
- `2d77e3724` Staple kicks half as hard; Pellets curve down in an arc
- `bbfa5f981` Bots allow for a shot's fall by its flight time only (their Pellets flew over everyone)
- `cff6b1686` The six guns' match results
- `7c2d38603` Popper 140 studs and 14 leads, easier Paperclip aim, the menu stays until the plane is there
- `15f33a3a4` Bots' Staples stray 2.5 times as much as a person's
- `e05008677` Popper reloads in 1.4 s
- `0db6c8f92` Alan's ruling on a stuck move
- This commit: the playtest note, the last match results, many files at once in `studio_push.py`, this handoff.
- Queued: [roadmap](../../docs/plan/BETA-ROADMAP.md) items 27 and 28; Update 1 after the beta.

## KNOWLEDGE UPDATED
- `docs/systems/weapons.md` (table, recoil, wet paper, bots' kick, how balance is tested), `docs/systems/tutorial.md` (targets moved in), `docs/workshop/tools.md`, two decision notes, one playtest note, STATE. Checker: OK (runs with the commit).

## POINTERS
- Page and ads: `docs/plan/STORE-PAGE-PLAN.md` (the description at line 98), `docs/plan/MARKETING-PLAN.md`, `docs/research/MARKETING-RESEARCH-2026-12-14.md`, `docs/research/STORE-TILE-RESEARCH-2026-12-15.md`, `docs/research/ROBLOX-DISCOVERY-2026-12-01.md`; skills `clip-craft`, `player-psychology`.
- Moves: `src/server/Matchmaking.luau` (`transferPlayer`, `failed`), `src/server/MatchmakingAdapter.luau`, `src/client/Loading.luau` (`Loading.moving`).
