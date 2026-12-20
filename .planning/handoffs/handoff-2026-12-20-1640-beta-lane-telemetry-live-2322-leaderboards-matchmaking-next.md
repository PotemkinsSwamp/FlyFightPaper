# HANDOFF — 2026-12-20 — Beta lane: telemetry for balance and experience is live (2322); next, deletion requests, live Configs, Alerts, Roblox's wins board, then the physical leaderboard and matchmaking talks

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/server/MatchRecord.luau, src/server/Telemetry.luau, src/server/RoundRuntime.luau, src/shared/ProfileSchema.luau, src/shared/Lines.luau, src/client/Report.luau, tools/read_matches.py, docs/plan/TELEMETRY-PLAN.md, docs/decisions, docs/playtests
**Time:** 2026-12-20 16:40 -05:00

★ START HERE: Goal: the beta is ready for strangers. Opening action: build the three tools Alan said yes to (deletion requests, live Configs, Alerts) and Roblox's leaderboard showing wins, and talk him through the physical leaderboard and deeper matchmaking in words before any build. Done when each is seen working in a muted Play (Configs: a number changed on the dashboard reaches a running match) and his clicks on the dashboard are listed for him.

> Read on demand: AGENTS.md → this file → [decision](../../docs/decisions/2026-12-20-leaderboards-matchmaking-and-live-tools.md), [telemetry plan](../../docs/plan/TELEMETRY-PLAN.md) (the match record, the seven records), `src/server/MatchRecord.luau`. Memories: plan-before-building-features, idea-in-words-before-concepts, look-up-roblox-ui-steps, world-boards-are-3d-objects, honest-time-estimates.

## STATE (verify before acting)
- HEAD after `8985f31d0` plus this handoff's commit, on main; the Steam lane commits here too (`203ce4563`). `git log --oneline -5`.
- Tests **1,083 passed, 0 failed**: in `D:/FlyFightSteam`, `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` (delete `build/tests.log` first).
- **Live is version 2322 (Alan's publish, 16:22), whole:** everything below. No servers were running, so no restart was needed (Monitoring > Observability > Server management showed 0). `python tools/place_versions.py`. The save is at **number 26: never roll back.**
- Studio: First Fold was reopened by someone mid-session (new studio id); Rojo reconnected and in sync. Saves 2317-2320 were not mine. DevMute and DevAccountLevel are off.
- Cost: four small web-reading helpers (Roblox docs: limits, restart steps, matchmaking/configs, ~30-70k tokens each); about ten short muted Plays; context a little over half.

## NEXT ACTION + PLAN
1. **Alan plays one full match live** (not dev-ended) → `python tools/read_matches.py` the same day: the first live match record. Roblox's charts (`python tools/read_telemetry.py 10771424231 --all`) from about 2026-12-22, which also brings the freeze's `PutBack` record and the seven new events.
2. **Deletion requests:** the main save is store `PPD_ProfileStore_DEV_v1`, key `Player_{UserId}` (his click: Data Stores Manager > RTBF Deletion). Fix in code the stores that hold account numbers where a template can't reach: `LoadTimes` (one key "recent" with user ids), `BugReports` (keys `<day>_<userId>`), the skin owners (`..._LookOwners1`, `CosmeticOwners`). Check each before changing.
3. **Configs:** balance numbers (weapon damage, reload, health, speed) read from ConfigService with today's config as the fallback; servers must call `ConfigSnapshot:Refresh()` on `UpdateAvailable` ([docs](https://create.roblox.com/docs/production/configs)); the `rbx-configs-experimentation` skill. Which numbers: say them to Alan first.
4. **Alerts:** his clicks; list them from the real dashboard page.
5. **Roblox's leaderboard: wins** (one board only): an OrderedDataStore keyed by user id, written by the server; his click to register and switch it on ([docs](https://create.roblox.com/docs/players/leaderboards)). Its keys hold user ids: add it to the deletion templates.
6. **Talk first, no build:** the physical leaderboard (folds, wins, Paper earned, highest level; bell tower's third block stack under the clocks, or banners over the arches; world boards are real 3D objects) and deeper matchmaking (Roblox's signals: age, device, friends, latency, language, occupancy, play history, voice, text chat; 2 custom signals, 5 player and 5 server attributes; [docs](https://create.roblox.com/docs/matchmaking/customize-matchmaking)). Our own matchmaking moves players between public beginner rooms and reserved regular rooms by experience; Roblox's custom matchmaking only picks among public servers.
7. Then the 12-plane frame rate, the live test with a second person, going public, the Street Race video.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change (the RTBF templates, Configs publishing, Alerts, leaderboard registration are his clicks or his go), the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY
- **One record per match** in the data store `MatchRecords`, no names or account numbers (a throwaway code per visit) ([decision](../../docs/decisions/2026-12-20-one-record-per-match.md)). Roblox's charts can't hold combinations. "LOOK" needs 100 fights, 10 people, 5 points and 3 standard errors.
- **The seven records and the save stamp** (Alan's yes): FirstMatch/CameBack, LessonLeft, SettingChanged values, DeadTaps, RoomMove, ModeVote, FirstPart ([plan](../../docs/plan/TELEMETRY-PLAN.md)). The stamp made the save number 26.
- **Roblox's leaderboard shows wins** (one board allowed); the physical one shows four numbers ([decision](../../docs/decisions/2026-12-20-leaderboards-matchmaking-and-live-tools.md)).
- **Custom matchmaking: Alan wants more than level** (language, device...). My view, already told him: ours works; Roblox's only weighs public servers. To be talked through, not decided.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commits by exact path; [plan-before-building-features], [idea-in-words-before-concepts], [world-boards-are-3d-objects], [look-up-roblox-ui-steps] (and look at the real page: the guide was behind).

## CARRY NOTES / GOTCHAS
- Not seen in a Play: RoomMove (Studio can't move rooms), CameBack (needs a later day), FirstPart (unit test), the eraser's lock in a fold, landings and repairs in the match record. The live read covers them.
- The three doubled street lamps were removed in Studio before his publish, so they're live; `tools/rug.py` now skips a lamp within 12 studs of another.
- [lessons](../../docs/workshop/lessons.md#telemetry-and-the-live-games-tools-2026-12-20): labels with commas are dropped; blockers are TextButtons; mid-line comments.
- The freeze (PutBack) is still unsolved; its record reads from about 2026-12-22.

## WHAT SHIPPED / OTHER QUEUED
- `e0bdc0cbd` One record per match for balance: every pilot, plane, fold and escape; four faults in the older numbers fixed
- `098ff93e6` Seven more records for the players' experience (save 26)
- `8985f31d0` A lamp crash says street lamp, not tree; one lamp where two streets meet (a playtester's note)
- this handoff's commit (decision, lessons, STATE, LATEST). Queued: the plan above.

## KNOWLEDGE UPDATED
- Plans: telemetry (the match record, the seven, live 2322). Systems: economy-and-shop (MatchRecord, the fixes), saving (schema 26). Decisions: one record per match; leaderboards, matchmaking, live tools. Playtests: the tester's lamp notes. Workshop: tools (read_matches), lessons (five). STATE, LATEST. Checker: docs OK.

## POINTERS
- `tools/read_matches.py` (`--check`, `--file`, `--since`, `--bots`), `match-records/` (fetched, never on GitHub), `src/server/MatchRecord.luau` header (the short keys).

## AAR
- Planned: a list of what the telemetry can't answer. Actual: the match record, four fixes, seven more records, two tester bugs, all live by evening.
- Went wrong: the comma would have dropped FirstMatch live (caught in Studio's Output); the first dead-tap rule couldn't see behind blockers (caught in Play); a test lesson left Studio's tutorial room on (four wasted calls); a mid-line comment broke `Lines` in Studio for about a minute, fixed 40 s before his publish.
- Cost check: right size; the Plays found two real bugs the tests couldn't.
