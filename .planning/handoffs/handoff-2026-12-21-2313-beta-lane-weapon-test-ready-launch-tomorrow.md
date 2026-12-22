# HANDOFF — 2026-12-21 — the beta opens tomorrow; the loading note is in, the weapon test is written and has not run yet

**Labels:** kind=product+infra · lane=beta-lane · branch=main · issues=none · areas=src/client/Loading, src/server/BotService, src/server/RoundRuntime, tools/weapon_test.py, docs
**Time:** 2026-12-21 23:13 -05:00

★ START HERE: Alan opens the game to strangers on 2026-12-22, early afternoon. Find out with bots whether the Paper Pellet Gun (and the Paperclip) is too strong, and put one plain proposal to him tonight. First action: `python tools/weapon_test.py one-gun 1` (one muted match, about 9.5 min, in the background). Done when he has a table of who wins at equal planes and skill, and one set of new numbers to say yes or no to.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS; then only what the step touches. Memories: bots-are-the-balance-test, plan-before-building-features, mute-studio-tests, prove-with-the-real-thing.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main, pushed. Confirm: `git rev-parse --short HEAD`; `git status -sb`.
- Live: version 2393 (his publish, 2026-12-21 22:50): `python tools/place_versions.py`. It does not hold tonight's three script changes.
- Tests: 1,109 passed on the code before tonight's three script changes (`Loading`, `BotService`, `RoundRuntime`). **Not re-run since.** In a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio First Fold: open, Edit, unmuted, id `35312c13-cfa7-4cbf-8647-61919b15c02b`, already holds the three scripts (byte for byte). Rojo isn't serving; use `tools/studio_push.py`, one file at a time. Nothing of mine is running. `ThreeMaps-FlightTest` is Codex's; the Chum-a-Chum Studio isn't ours.
- Cost last session: no agents; one session on Opus 5.6, wrapped at the 40% context hook.

## NEXT ACTION + PLAN
1. **Weapon test.** `one-gun` first, one match to prove the tool (never run yet: the sampling, the record's copy and the table are untested), then 4 or more. Then `big` (three Paperclips on the Toilet Roll) and `full`. Then the same set with trial numbers (`--balance`), until no gun wins far more than half. His go to use bots for this is given ("we can use like the bots to check for balancing"). **No shipped number changes without his yes.**
2. **Loading note:** built and checked by numbers in Play (it swaps in at 5 s, fits, 13 px clear of the card's edge on a PC). Not yet photographed: take a picture (`screen_capture` wants `datamodel_type`), look at it, show him.
3. **Ask him again (put to him, not answered):** may I add a time limit to a room move, so one that hangs ends in the menu? And who joined on a phone at 16:16 on 2026-12-21, and did it hang or did they quit?
4. Run the full tests, commit, then his morning: publish, restart, join once. Early afternoon: public (his click), then the Street Race video, clips, about $100 of ads on "Roblox Kids and Select". Evening: read the live records.

## DECISIONS & WHY (this session)
- [The beta opens 2026-12-22](../../docs/decisions/2026-12-21-the-beta-opens-on-2026-12-22.md): under-16s get in only after 100 highly engaged 16+ players, and that count starts once public.
- Note's words, mine: "On a device low on storage, loading can take up to 30 seconds." It replaces "The first load is the longest" after 5 s, in the same spot, so nothing new can overlap.
- The test gives every bot the same plane and skill, only the guns differ: the live records' planes differ too, so they can't settle it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. Strong build = fix the weapon, never weaken the bot. Mute Studio Plays; commit by exact path (the Steam lane has its own uncommitted edits in `docs/plan/STEAM-PLAN.md` and `docs/workshop/lessons.md`: leave them).

## CARRY NOTES / GOTCHAS
- **What is known about the guns so far.** Damage a second per point of weight, reloads counted (worked out from `config/catalog.json`): Pellet 13.3; Popper 11.7 (to ~100 studs); Rubber 8.2; Staple 6.7; Spitball 6 plus soaking; Crayon 5; Thumbtack 9 close, 4.5 at 300; Paperclip 3.4 close, 6.9 at 500, 10.3 at 1,000, 17 at 2,400; Pencil 13; Eraser 2.5. The Pellet is free and level 1.
- Live and bot records (`python tools/read_matches.py --bots`, 32 matches, nearly all bots, planes not equal): Pellet won 71% where skill said 49, Thumbtack 59/50, Crayon 52/49, Popper 42/51, Rubber 34/50, Spitball 29/51. The Paperclip has 2 fights: no bot carries it by rule (`BotBuilds`), and bots never snipe on purpose, so a bot test understates it.
- Live numbers can be changed without a publish through the Configs entry `balance` (half to double): [how](../../docs/systems/weapons.md#tuning-numbers). His go, and useful after launch.
- Room moves: of three beginner moves recorded 2026-12-21 two arrived (7 s, 20 s), one never did (16:16:49, saved, no error). After a send without an error nothing watches the move (`Matchmaking.luau`, `transferPlayer`).
- `read_telemetry.py` shows no RoomMove in 7 days though moves happened: look at why, or read the `LoadTimes` diary.
- Not seen live: Mute, Mute all, team voice; a tester paid after switching back; the freeze's `PutBack` record. STATE.md is far over 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `f79445e05` A tester back from the test account is paid for matches again
- `0675254b1` The microphones are Roblox's own again (heard live by two phones)
- `a83b83085` On arriving in another room the loading screen comes out of Roblox's own layer (live, "All right, it works")
- `68176b1bc` Checkpoint: the beta opens tomorrow
- This commit: the loading note, the weapon test and its two Studio-only switches, this handoff
- Queued: [roadmap](../../docs/plan/BETA-ROADMAP.md) items 27 and 28; Update 1 after the beta.

## KNOWLEDGE UPDATED
- `docs/systems/weapons.md` (the weapon test, how to run it), `docs/systems/menus-and-hud.md` (the loading note), STATE, LATEST. No new lesson. Checker: OK (runs with the commit).

## POINTERS
- `tools/weapon_test.py`, `tools/run_bot_matches.py`, `tools/read_matches.py`; `src/shared/BotBuilds.luau`, `Balance.luau`; `config/catalog.json`; [weapons](../../docs/systems/weapons.md); [the big bodies' last balance test](../../docs/decisions/2026-11-12-big-bodies-three-mounts.md).
