# HANDOFF — 2026-12-22 — the ring, the aim circle and the pellet's arc are built and Alan likes them; next: publish FFP Test

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/shared/CombatRules.luau, src/shared/ServiceRules.luau, src/client/FlightHUD.luau, src/client/CombatEffects.luau, src/server/BotService.luau, src/server/FlightService.luau, config/catalog.json, tools/balance_sim.py
**Time:** 2026-12-22 23:00 -05:00

★ START HERE: Get one publish of **FFP Test** (his private game) with everything in it: the ring, the aim circle, the pellet, the beginner bots. Alan was asked whether he clicks File > Publish to Roblox in that window or lends his mouse for a minute; he answered "It works better now" and did not say which, so ask again first. Done when `python tools/place_versions.py 134748327517583` shows a published version newer than 5 and he has flown the beginner bots there.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the decision page](../../docs/decisions/2026-12-22-no-target-you-cannot-reach.md). Memories: look-up-roblox-ui-steps, studio-play-is-shared, check-where-he-played, no-surprise-desktop-control.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed"). The growth lane commits to main too.
- **Public game** (place 132768925825316): **2428 live** since 21:10, none of this. Check: `python tools/place_versions.py`.
- **FFP Test** (place 134748327517583): published is still version 5 of 17:45. Its newer "saves" are Studio's own, not publishes.
- Both Studio windows (Edit, mute off, no probes) hold all code of `f1b21815c`. Ids change when a window reopens: read the place id first.
- Tests: **1,167 passed, 0 failed** in a muted Play of FFP Test. Fast check: `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py` (25 s; its one failure, `FlightService.spec` Shapecast, is the Steam engine's).
- Cost last session: no helper agents; one session on Opus 5.6, about an hour, past 40% full; five short muted Plays.

## NEXT ACTION + PLAN
1. **The publish above** (his go, and who clicks).
2. **He tries the beginner bots there:** Dev > Match > **Beginner bots** (easiest, middle, normal, off). Does anything look handed over on easiest, and does he feel the jump at the 5th takedown?
3. **Then his go for the public game,** and read the first strangers after it: `python tools/read_matches.py --since DAY`; before: 23% of first-timers took a plane down, 38% were there at 3 minutes, 0.98 crashes a minute, 7.6% of shots hit.
4. **Step 5 of the [beginner plan](../../docs/plan/BEGINNER-WINS-PLAN.md):** up to 4 beginners, strangers too, on one team. Needs a live test.
5. **Player against player ramming** (step 3 of the [collision plan](../../docs/plan/PLANE-COLLISION-PLAN.md)), with its stop rule. He still has to ram a few bots in the real game.
6. **Backlog** ([roadmap 35](../../docs/plan/BETA-ROADMAP.md)): the menu isn't leaving the match, more ways into the shop, Stubby Crayon bots, the Dragon skin. Hits you can feel is the growth lane's and still being talked through.
7. **Dated:** 2026-12-23 his footage, then one gameplay video of about 25 s. 2026-12-25 the ad's count: 30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes.

**Holds, his explicit go for each:** any recording on his PC, taking his screen or mouse, uploads, publish (say which game), place saves by hand, account or page changes (a Configs entry too), spending or setting up an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** the pellet's curve C; the circle follows the whole arc and shows wherever a shot can hit ("even at 500 studs").
- **Claude's, told to him, no objection:** any angle counts for your **own** ring only (teammates' and shared desks still want you lined up, or a chase past one would end in a landing); the circle ends where a shot falls faster than it flies forward (Pellet about 750 studs); the Fold at a Distance bonus stays though about 1 Pellet takedown in 7 would now earn it.
- **All guns, not only the Pellet,** follow the arc; the 1,000 stud top stays, except the Paperclip.
- **Simulated:** the four curves played the same (57 to 58%); with the longer circle three Pellets win 59% (people) and 58% (bots), a first-timer takes down about 6.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **Watch after the public publish:** newcomers' share of hits (the circle may raise it: then run `py -3.11 tools/balance_sim.py beginner` with their numbers before touching the beginner table), three-Pellet planes in the live records (near the 60% top), and how often bots repair (their ring is wider now too; it was 0.02 a minute, likely `BotService:decide`, `lined`, the last 80 studs).
- The small orange dots over far planes stay on purpose. If they were his "orange square", he will say so.
- The Dev menu's numbers on trial (Staple kick) now stay into the next matches of that server (`self.trial`, `RoundRuntime`).
- A test Play that shoots: launch with the Return key, not the remote, and aim from the camera (lessons page). `tools/studio_cli.py` writes pictures relative to the project folder: give a full path.
- `docs/plan/MARKETING-PLAN.md` shows as changed: another lane's (or line endings). Commit by exact path. `.planning/ram-probe/` stays until player against player is done.

## WHAT SHIPPED / OTHER QUEUED
- `8b3cfd4d4` Your own ring takes you in from any angle; no aim mark out of reach, for bots too; an even pellet arc with a Dev button
- `d6b8d5759` Correct a count in the three notes' page
- `f1b21815c` The aim circle follows a shot's whole falling arc, out to where it can really hit; the Pellet flies the flat arc Alan picked
- Then this handoff's commit. Queued: the plan above.

## KNOWLEDGE UPDATED
- The decision page (what was built, his ruling, his "It works better now"), weapons (the mark, each gun's distance), desks and service (the ring), bots (firing), testing (count), lessons (two), decisions README, STATE. `tools/check_docs.py`: OK.

## POINTERS
- Aim: `CombatRules.lead`, `flightTime`, `shotFall`, `marked`; `FlightHUD` `markFor`; `BotService:gunAim`, `leadWith`. Ring: `ServiceRules.entersRing`. Tests: `ShotBallistics.spec`, `RangeAccuracy.spec`, `Service.spec`. Way back from a bad publish: [how](../../docs/workshop/studio-and-rojo.md#going-back-if-a-publish-goes-wrong).
