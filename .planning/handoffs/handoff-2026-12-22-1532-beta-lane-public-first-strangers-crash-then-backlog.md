# HANDOFF — 2026-12-22 — the beta is public; the first strangers crash and leave; now the after-launch backlog

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/server/Matchmaking.luau, src/client/Loading.luau, src/client/MenuBoard.luau, src/server/RoundRuntime.luau, docs/plan/BETA-ROADMAP.md, docs/research/ROBLOX-ADS-2026-12-22.md, docs/playtests/
**Time:** 2026-12-22 15:32 -05:00

★ START HERE: Alan wants to work on the after-launch backlog ([roadmap item 35](../../docs/plan/BETA-ROADMAP.md)). Open by telling him what the first strangers' records say ([the numbers](../../docs/playtests/2026-12-22-the-first-strangers.md)): 48 of their 51 downs were crashes and 25 of 29 left before their first match ended. Recommend finding out what they hit before the other items. Done when he has picked the order and the first item's cause is shown from the code or the records, with a proposed fix for his yes.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the playtest page; then only what the picked item touches. Memories: ask-what-his-problem-is, plan-before-building-features, bots-are-the-balance-test, nerf-by-behaviour-on-theme, match-the-approved-concept, no-second-account, mute-studio-tests.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main, pushed. Confirm: `git fetch; git status -sb`.
- Live: **2414**, public since about 05:00 on 2026-12-22; no newer save at 15:31. `python tools/place_versions.py`. Nothing waits for a publish.
- Tests: 1,121 passed, 0 failed, on this game code (before the launch publish). Re-run in a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in a `task.spawn`.
- Studio First Fold: left open in Edit with test switches cleared (not looked at again this afternoon); place 132768925825316. Rojo isn't serving; `python tools/studio_push.py ID FILE...`.
- Page, read about 05:02: description and five pictures up; the Street Race video not listed yet. The ad: Alan says it is in; whether it is approved or running was not seen.
- Cost last session: no agents; one session on Opus 5.6, compacted once.

## NEXT ACTION + PLAN
1. **The crashes** (my proposal; his yes to put it first is not given). Reading code and records needs no go. "Open air" holds 27 of the 48 and has not been traced: what that label covers is the first question. Check: the cause is shown, not guessed.
2. **Plane into plane.** His words: "we have a very unreliable collision system right now". The [2026-12-04 rollback](../../docs/decisions/2026-12-04-plane-collisions-rolled-back.md) asks for a written plan for his OK before any code, with the aim ring and shots left exactly as they are.
3. **Bots with the Stubby Crayon**, "a little too powerful". Records before any number. Since launch day the crayon made 2 of people's 72 downs, too few to prove anything.
4. **The Dragon skin made again**, "since Opus 5.6 came out". He hasn't said what he wants changed; ask. He also had more ideas that slipped his mind.
5. **Dated:** 2026-12-23 he records footage, then one plain gameplay video of about 25 s replaces Street Race (he uploads). 2026-12-25 read the ad's count: 30 or more let it run; 10 to 29 let it run, expect to need more than $100; under 10 pause and fix the first minutes ([ads page](../../docs/research/ROBLOX-ADS-2026-12-22.md)).

**Holds, his explicit go for each (his list):** any recording on his PC, uploads, publish, place saves by hand, account or page changes, spending or setting up an ad, gun or part numbers beyond the decision page, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- A stuck move between servers goes once more, then the menu ([decision](../../docs/decisions/2026-12-22-a-stuck-move-retries-once-then-the-menu.md)). A friend's room is never swapped for a fresh one.
- The "Let enemies hear you?" pop-up is gone at his yes; the switch stays in Settings > Sound, on by default.
- One ad campaign, Kids and Select, at most $96, unchanged for its first day: it counts toward the 100 players that open the game to under-16s.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player, safe downloads), the memories above.

## CARRY NOTES / GOTCHAS
- In the match records a fold's `v` and `b` count seats from 1. `left.state` said DESTROYED for all 25 leavers, 0 downs or not, so it proves nothing. "left mid-match" in the report counts everyone, not only first matches.
- Phones: 5 of 8 new phone players ran under 30 frames a second (middle 25). The speed skill is roblox-optimization.
- The second try of a server move is proven by tests only. Real moves into Training and back worked first try.
- `RoomMove` now shows in analytics (one count, to a beginner room, at 15:31); the old "never arrives" question is mostly a day's delay. Look again before touching it.
- Not checked: what a phone's opening video ad does to a beginner being moved behind it. Alan hasn't confirmed that Manage Audience says Mild.
- Cash-out starts at 30,000 earned Robux. Keep Premium until all ages are open.
- The Steam lane's edits belong to it; commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- `ee1b9ab32` A stuck or refused move between servers goes once more, then the menu with a readable note; the loading card fits its words
- `129dc9b56` Roblox ads researched for the launch: one campaign screen by screen, a new description, one plain gameplay video proposed
- `caffbb835` STATE: version 2410 is published with the gun changes; only the retry and the two notes wait
- `90bcc83f9` New page description picked; what $16 a day of ads buys; three items for after the launch
- `3bc31f7c6` No more voice pop-up: enemies hear you for 5 s after a fold unless you switch it off in Settings
- `a7ef09ec8` A real server move is tested through Training: Alan has one account
- `cac7a59c8` Backlog for after the launch: the Dragon skin made again
- `c998a0187` The beta is public
- Then this handoff's commit: the first-strangers page, roadmap 35, STATE.
- Queued: item 35 and the dated steps above.

## KNOWLEDGE UPDATED
- New: [the first strangers](../../docs/playtests/2026-12-22-the-first-strangers.md), listed in the playtests README. Roadmap 35 (the crashes proposed first) and STATE updated. Earlier this session: the retry decision, the ads page, menus-and-hud, modes-and-scoring, telemetry and store-page plans. `tools/check_docs.py`: OK.

## POINTERS
- `python tools/read_matches.py --since 2026-12-22`, `python tools/read_telemetry.py 10771424231 EVENT DAYS`, `python tools/read_feedback.py` (0 new reports at 15:31); [telemetry plan](../../docs/plan/TELEMETRY-PLAN.md); `src/server/MatchRecord.luau`.
