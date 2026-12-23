# HANDOFF — 2026-12-22 — beginner bots built (not published); next: the ring, the aim mark and the pellet's arc

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/shared/BeginnerRules.luau, src/server/BotService.luau, src/server/CombatService.luau, src/server/RoundRuntime.luau, src/client/DevTools.luau, tools/balance_sim.py, docs/decisions
**Time:** 2026-12-22 22:00 -05:00

★ START HERE: Fix Alan's three notes of tonight ([his words, the cause of each, and what follows](../../docs/decisions/2026-12-22-no-target-you-cannot-reach.md)): **(1)** his own ring pulls him to the desk from any angle; **(2)** no aim mark on a plane the gun can't reach, and the mark is right about the drop everywhere it shows; **(3)** the pellet's arc no longer looks like it hits a wall and falls. Done when unit tests cover: every angle into the ring from outside lands and flying out never does; for every gun the mark shows only where a shot aimed at it really hits, and bots fire by the same rule; and he has picked the pellet's curve by feel (a Dev button that steps through 2 or 3 curves, same damage, about the same reach). Then one publish of FFP Test with all of it.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the decision above. Memories: weapons-need-no-explaining, bots-see-what-a-player-sees, fix-the-annoyance-only, studio-play-is-shared, dev-button-not-workspace-switch.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed").
- **Public game** (place 132768925825316): **2428 live** since 21:10, none of tonight's later work. Check: `python tools/place_versions.py`.
- **FFP Test** (place 134748327517583): published is version 5 of 17:45, **without** the ramming, the bots' eyes or the beginner bots. Check: `python tools/place_versions.py 134748327517583`.
- Both Studio windows (Edit, mute off, no probes) hold everything committed in `579eaab73`. Studio ids change when a window reopens: read the place id first. Studio was drawing and Plays worked at 21:50.
- Tests: **1,163 passed, 0 failed** in a muted Play of FFP Test (35 s). After that only the wording of one Dev button changed. Fast check: `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py` (25 s; its one failure, `FlightService.spec` Shapecast, is the Steam engine's, not ours).
- Cost last session: no helper agents; one session on Opus 5.6, about 40 minutes, past 40% full at the end; four short muted Plays.

## NEXT ACTION + PLAN
1. **The step above.** The three fixes are his ask, so no new go to build them. The pellet's curve is a gun number: show it, he picks.
2. **FFP Test's publish:** File > Publish to Roblox in that window. He was asked whether he clicks it or lends his mouse, and answered with the three notes instead. Ask again once the fixes are in, so one publish carries all.
3. **He tries the beginner bots there:** Dev > Match > **Beginner bots** (easiest, middle, normal, off; the number is his takedowns). What to look for: does anything look handed over on easiest, and does he feel the jump at the 5th takedown.
4. **Then his go for the public game** (beginner bots plus the three fixes), and read the first strangers after it: `python tools/read_matches.py --since DAY`; before: 23% of first-timers took a plane down, 38% were there at 3 minutes, 0.98 crashes a minute. On 2428 nobody new had played yet at 21:35 (2 people, both in ordinary rooms).
5. **Step 5 of the [beginner plan](../../docs/plan/BEGINNER-WINS-PLAN.md):** up to 4 beginners, strangers too, on one team. Needs a live test.
6. **Player against player ramming** (step 3 of the [collision plan](../../docs/plan/PLANE-COLLISION-PLAN.md)), with its stop rule. He still has to ram a few bots in the real game.
7. **Backlog** ([roadmap 35](../../docs/plan/BETA-ROADMAP.md)): the menu isn't leaving the match, more ways into the shop, Stubby Crayon bots, the Dragon skin.
8. **Dated:** 2026-12-23 his footage, then one gameplay video of about 25 s. 2026-12-25 the ad's count: 30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes.

**Holds, his explicit go for each:** any recording on his PC, taking his screen or mouse, uploads, publish (say which game), place saves by hand, account or page changes (a Configs entry too), spending or setting up an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **The shares behind his table are Claude's** (60% and 80% of a bot's turning, a dodge 1 in 4 and 6 in 10, aim 1.5 and 1.25 times wider, half and three quarter damage): gentler turning gave no more takedowns in the simulator, so it was not made more obvious. Told to him; he did not object.
- **Simulated, 7.6% of shots hitting:** 6.0 takedowns in a first match (from 1.2), 3.5 a match after the 5th. "Three times" instead of "double" would give 4.5: his number, not changed. The middle first-timer hits half as often: about 3.7.
- **A finished match counts toward leaving beginner rooms** even when too quiet for the old count (2 minutes and 3 fights), or a weak beginner would never reach 5. Somebody who left with 2 comes back for the rest.
- **A match any of it was made easier for does not move the pilot rating at all** (folds, deaths and place), not only its takedowns.
- **No live switch:** the way back is version 2428 ([how](../../docs/workshop/studio-and-rojo.md#going-back-if-a-publish-goes-wrong)).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **The mark may be why newcomers hit 3.8%:** they fire at a mark up to 1,000 studs away with a gun that reaches 341. Once it is honest they may hit more, and "four times" may become too easy: run `py -3.11 tools/balance_sim.py beginner` with their new hit share before touching the table.
- The fall after a shot's reach (`shot_fall_drag`, `shot_fall_gravity`) is shared by every gun, and the "far" fold bonus pays for a hit past it: change the pellet without changing the rest. `balance_sim.py` has its own copy of that fall.
- The ring's angle rule also decides for bots, who hardly ever land for a repair (0.02 a minute; likely `BotService:decide`, `lined`, the last 80 studs). A wider ring may let them repair more, which makes them harder: look at it after.
- The first strangers' damage per takedown is 150 live and in the simulator since tonight's repair fix; its folds a match are now too many (70 against 55).
- A probe in Play must be a Script put into the running game: a tool call's `require` gets its own copy of the modules.
- Another session was writing `docs/research` and `docs/plan/MARKETING-PLAN.md` at the same time: commit by exact path; an unlinked page of theirs can stop our commit for a minute.
- `.planning/ram-probe/` stays until player against player is done.

## WHAT SHIPPED / OTHER QUEUED
- `da8c5efad` In beginner rooms the bots meet each player by their own takedowns; beginners stay 3 matches with 15 takedowns, else 5; the simulator flies a beginner and repairs as rarely as live
- `579eaab73` Dev menu: Beginner bots sets your takedowns to 0, 5 or 15, in Studio and FFP Test
- Then this handoff's commit: his three notes with their causes. Queued: the plan above. (`b547fd914` is the marketing lane's.)

## KNOWLEDGE UPDATED
- New: the decision page above; `BeginnerRules` on the bots page. Updated: beginner wins plan (shares, what they give, how to try it), bots, tutorial (graduation), weapons (the simulator), testing, matchmaking-mix decision, lessons (one), STATE. `tools/check_docs.py`: OK.

## POINTERS
- Ring: `src/shared/ServiceRules.luau` `linedUp`, `config/gameplay.json` `service`. Mark: `src/client/FlightHUD.luau` (`reach`, the pippers), `src/shared/CombatRules.luau` (`lead`, `travelTime`, `shotOffset`), `src/shared/AimHelp.luau`. Bots' trigger: `src/server/BotService.luau` `RING_STUDS`. Tests to copy: `tests/unit/RangeAccuracy.spec.luau`, `tests/unit/Beginner.spec.luau`.
