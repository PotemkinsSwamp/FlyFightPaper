# HANDOFF — 2026-12-22 — next: more frames on weak devices, and a nose that feels smooth to fly

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=tools/read_matches.py, docs/decisions, docs/systems/performance.md
**Time:** 2026-12-22 23:20 -05:00

★ START HERE: Alan's new first job: raise the frame rate on lower-end devices "without it looking horrible", and make flying smoother at the same time ([his words, the numbers, what the code does](../../docs/decisions/2026-12-22-weak-devices-may-look-plainer.md)). Open with a short plan in plain words for his yes, numbers included. Done when, after it is live, the slowest quarter of phones is well over today's 24 frames a second and under-30 phones hit clearly more than today's 1 to 3% of shots; and he has flown the smoother nose and likes it.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the decision page above. The build that waits for a publish: [the 23:00 handoff](handoff-2026-12-22-2300-beta-lane-ring-circle-arc-built-publish-ffp-test-next.md). Skill: roblox-optimization. Memories: no-measuring-chores-for-alan, plan-before-building-features, visual-qa-before-showing, camera-work-on-fable.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes. The growth lane commits to main too.
- **Public game: 2428 live. FFP Test: published version 5, old.** Checks: `python tools/place_versions.py`, and with `134748327517583`.
- **Built, not published,** in both Studio windows: the ring from any angle, the aim circle on the whole arc, the pellet's flat arc, the beginner bots. Alan: "It works better now", "the things you just did looked fine".
- Tests: 1,167 passed, 0 failed at `f1b21815c`; no game code changed since. Fast check: `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py` (its one failure, Shapecast, is the Steam engine's).
- Cost of this piece: no helper agents, about 20 minutes, no Play.

## NEXT ACTION + PLAN
1. **The plan for his yes.** Two jobs: frames on weak devices; and the nose, for everybody. A likely order (yours to change):
   a. **Know what slows the phones:** the match record keeps only the average and worst second. Add what tells drawing from scripts, and the graphics level. No chores for Alan: strangers' phones report it.
   b. **Lighter graphics picked by the game when a device is slow,** and never for one that isn't. Today every new player starts on High, weak phones too. Show him what the lightest looks like, side by side, before it ships.
   c. **The nose:** it trails the cursor by about 155 ms at any frame rate by design (worked out, not measured). Let him feel 2 or 3 settings from a Dev button, as with the pellet.
2. **One publish of FFP Test** carrying what is built (he hasn't said who clicks; ask again) and step a if it is ready: the sooner a is live, the sooner the ad's strangers measure it. Then his go for the public game.
3. Then, as before: he tries the beginner bots in FFP Test; the first strangers after the public publish; beginners together on one team; player against player ramming; the backlog. Details in the 23:00 handoff.
4. **Dated:** 2026-12-23 his footage, then one gameplay video of about 25 s. 2026-12-25 the ad's count: 30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes.

**Holds, his explicit go for each:** any recording on his PC, taking his screen or mouse, uploads, publish (say which game), place saves by hand, account or page changes (a Configs entry too), spending or setting up an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** slow devices may look a little plainer. Before, no speed work could change the look at all (2026-10-10); that still holds for every device that is fast enough.
- **Told to him plainly:** the records show slow phones spoil the aim, but not yet that they make people leave.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- Studio's device simulator shows the shape of a phone, not its speed: only the live records tell a phone's frame rate.
- The nose's turning also decides fights and what the server allows (`Rules.turnAllowed`), bots use `Rules.autopilot` too, and the aim guide and speed match on phones sit on top of it: a quicker nose changes balance. The simulator (`tools/balance_sim.py`) has its own copy of the settle number.
- What the slow graphics already do: `Options.applyQuality` (shadows, light rays, glow, haze), fewer scraps and sparks (`CombatEffects`, `FireShot`, `PlaneDeaths`), no pencil lines (`TownLines`).
- The ranked speed fixes of 2026-12-21, with what is still open: [where a frame goes](../../docs/research/WHERE-A-FRAME-GOES-2026-12-21.md).
- `docs/plan/MARKETING-PLAN.md` shows as changed: not ours. Commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- This handoff's commit: the numbers by frame rate in `tools/read_matches.py`, the decision note, this. Before it: `8b3cfd4d4`, `d6b8d5759`, `f1b21815c`, `02a387159` (the 23:00 handoff). Queued: the plan above.

## KNOWLEDGE UPDATED
- New: the decision page. Updated: decisions README, the 2026-10-10 rule's status, performance, STATE. `tools/check_docs.py`: OK.

## POINTERS
- Nose: `src/shared/FlightRules.luau` `autopilot`, `src/client/FlightController.luau` (PreSimulation), `config/gameplay.json` `flight`. View: `src/client/ChaseCamera.luau`. Graphics: `src/client/Options.luau`, `src/shared/ProfileSchema.luau`. Record: `src/server/MatchRecord.luau` `perf`, `src/client/Report.luau`.
