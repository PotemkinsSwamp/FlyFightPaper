# HANDOFF — 2026-12-22 — ramming bots is built (off in the public game); next: bots see only what a player's camera shows

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/client/PlaneRams.luau, src/server/FlightService.luau, src/server/BotService.luau, src/shared/FlightRules.luau, src/client/DevTools.luau, .planning/ram-probe
**Time:** 2026-12-22 20:15 -05:00

★ START HERE: Make bots see **exactly what a player's camera would show from their plane**: not behind it, not through walls ([his words and the camera's numbers](../../docs/decisions/2026-12-22-bots-see-what-a-player-sees.md)). Done when every use a bot makes of another plane's place passes that one view test or comes from something a player is told too (a hit marker, a lock warning), a unit test proves it with the real camera numbers, and the full suite passes. Then ask for one publish of **FFP Test**, where he flies it.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the decision above. Memories: bots-see-what-a-player-sees, studio-play-is-shared, work-from-first-fold-place, ask-alan-for-his-one-click, bots-are-the-balance-test.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed").
- **Public game** (place 132768925825316): live is **2414**, unchanged. Its newest save (2426) holds the forgiving walls, the lost-kills fix **and now the ramming code with its switch off**: Studio's autosave put it there, nobody saved by hand. Check: `python tools/place_versions.py`.
- **FFP Test** (place 134748327517583): published is version 5 of 17:45, **without** the ramming. The new code and Dev controls are in its Studio window (autosaved to version 10 or later), not published.
- Both windows are in Edit, mute off, no delay, no probes, all 327 scripts equal to the repo. Chum-a-Chum (in Play) and Codex's `ThreeMaps-FlightTest` are open and not ours. Studio ids change when a window reopens: read the place id first.
- Tests: **1,129 passed, 0 failed** on the final code, in FFP Test's Play. Re-run in a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Cost last session: no helper agents; one session on Opus 5.6, 2.5 hours, well past 40% full; about 25 short Plays, of which nine went on two test pilots that never worked.

## NEXT ACTION + PLAN
1. **The step above.** His go covers it ("Full stop"). Where bots know too much today, all in `BotService`: `sees` (60 degrees every way from the nose, 900 studs, walls checked); the swerve loop in `steer` (every plane, everywhere, except a player's while the new ramming is on: `dodges`); `lead` and the chase and ram goals for rookies and regulars, who have no `tracks_in_view` and follow a target out of view; `run.threat`; the brake gap.
2. **One publish of FFP Test**, waiting on him: he was asked whether he clicks File > Publish to Roblox in that window or lets Claude take the mouse; no answer yet.
3. **He flies it online:** Dev > Account > Unlock everything (test) at the main menu, join, Dev > Bots > Bots fly straight, ram a few, then normal bots; Dev > Match > Send a bot at me works only in open air. It starts on the new rule. Ask him then whether his Studio flight was on the old rule (it ignores nine in ten touches).
4. **Player against player** (step 3 of the [plan](../../docs/plan/PLANE-COLLISION-PLAN.md)): both screens, head-on, side, behind. Stop rule: if the pull looks wrong from the side or behind, leave player rams out and keep the bots part.
5. **Public publish** of the walls and the lost-kills fix, once he has played FFP Test and says go. The ramming goes along switched off; say so.
6. **Backlog** ([roadmap 35](../../docs/plan/BETA-ROADMAP.md)): the menu isn't leaving the match, more ways into the shop, Stubby Crayon bots, the Dragon skin.
7. **Dated:** 2026-12-23 his footage, then one gameplay video of about 25 s. 2026-12-25 the ad's count: 30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes.

**Holds, his explicit go for each:** any recording on his PC, taking his screen or mouse, uploads, publish (say which game), place saves by hand, account or page changes, spending or setting up an ad, gun or part numbers beyond the decision page, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for (the ram weapon gets its own plan first). Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **Tell him this before or with the build:** far away a player's camera is *narrower* (about 52 degrees to each side on a wide screen) than what bots see now (60), so the rule also makes bots lose planes at the sides. He believes the view is wide; it is wide only close by, because the camera hangs 24 studs back.
- **Not decided:** whether the view rule goes to the public game at once or behind a switch. Claude's reading of "Full stop" is everywhere; it changes how hard bots are there, so say it when asking for the public publish.
- **The switch** is the root attribute `ScreenRams`: off unless the public game's Configs entry `screenRams` is true; Studio and FFP Test follow the Dev menu, and FFP Test starts on.
- **Dev match tools** open in FFP Test by its game id (`ServiceRules.testing`), never in the public game. Rows that need pretend saves stay Studio only.
- **A player's client may only claim its own plane** touched a bot; the server agrees within the 0.33 s limit shots use, plus 15 studs (107 of 107 agreed at up to 116 ms ping; the slack is for worse lines, not measured).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player, safe downloads), the memories above.

## CARRY NOTES / GOTCHAS
- **Anything about delay or hits is handed to him in FFP Test**, never as a Studio test: in Studio the bots run on his PC.
- **Before every Play, in any window,** list the Studios and the Roblox player app. A test of mine made his own game freeze.
- **How hard bots should be to ram is open.** Scripted rammers with a person's reaction hit rookies 28% of tries with the new dodge, 19% with the old, 24% with none, 55% flying straight. The first three are too close to call: don't tell him the dodge was the cause.
- `Shapecast` hits its own part whatever the filter says; cast a parked copy ([lessons](../../docs/workshop/lessons.md)).
- Measuring scripts, all in `.planning/ram-probe/`: `go.sh SECONDS TAG` (old and new rule on staged flights), `same.py` (aim ring and shots, switch flipped), `live.py` (bots sent at the plane), `dodge.py STUDIO_ID 1 SECONDS [straight]`. `drive.py` holds the public window's id. Delete them after step 3 of the plan.
- The touch check costs about 1.4 ms, only with a plane within reach. Not tried: a phone, a ping over 120 ms, real Roblox.
- "Send a bot at me" near the desks sends the bot into buildings.
- His wide monitor runs at 60 a second and can do 85 by Windows' word; he was told, nothing changed.
- From before: Studio's File menu takes a real mouse only; FFP Test has no Robux products, `balance` or `testers` config; phones run at about 25 frames a second for new players, not worked on.

## WHAT SHIPPED / OTHER QUEUED
- `6b71bf6d7` Ramming bots: your own screen decides, behind a switch that is off in the public game
- `3a269b460` FFP Test gets the Dev match tools and starts on the new ramming; the public game stays as it is
- `5ac8ecd14` Bots no longer dodge a player's plane by magic with the new ramming on, and a Dev switch makes them fly straight
- Then this handoff's commit: the view decision and the playtest note. (`07c915d8a` is the marketing lane's.)
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New: the bot-view decision, the playtest note. Updated: the collision plan (step 2's table), damage-and-deaths, bots, studio-and-rojo (FFP Test's Dev menu), lessons (Shapecast, a Play of mine beside his), roadmap 35, STATE. Memories: bots-see-what-a-player-sees (new), work-from-first-fold-place, studio-play-is-shared. `tools/check_docs.py`: OK, 542 pages.

## POINTERS
- `src/client/ChaseCamera.luau` (the view), `src/client/InView.luau` (the same test for a client), `src/server/BotService.luau` (`sees`, `dodges`, `steer`, `lead`), `src/shared/BotTactics.luau`, `config/gameplay.json` `bots.profiles`.
