# HANDOFF — 2026-12-02 — Desk carving and bots' tallies approved in Play; saving review done; place saved

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/TallyMarks.luau, src/client/DeskTally.luau, src/server/FlightService.luau, src/server/BotService.luau, src/server/RoundRuntime.luau, src/shared/EconomyRules.luau, config/economy.json, tests/unit
**Time:** 2026-12-02 18:39 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (hours of play, back every day). Everything from the last resume is done: desk carving and bots' tally marks approved in Play, saving review done (one fix), 837/837 tests, place saved (v1321). Next: **the first three minutes** (charts pick 3, "next after the calendars", Alan): a plain how-it-works note of what a new player meets in their first one and three minutes, for Alan's OK before any building. Done when he OKs the note.

> Read on demand: AGENTS.md → this file; then [charts plan, pick 3](../../docs/plan/CHARTS-RESEARCH-PLAN.md#results-what-we-change-2026-12-01-alans-picks) and the `player-psychology` skill (before planning). Memories: plan-before-building-features, prices-need-other-games-first, not-just-for-kids, playtest-notes-before-handoff.

## STATE (verify before acting)
- HEAD `2df497477` + this handoff's commit (main), pushed to GitHub by the commit hook. Confirm: `git log --oneline -3`.
- Tests: 837 passed, 0 failed, in Play (Server): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`, with DevMute on before Play, cleared after.
- Studio "FlyFightPaper(First Fold)" (id e41295e4-…): Edit, matches HEAD, **saved to Roblox v1321** (Alan's go). DevMute cleared. Rojo `serve serve.project.json` was running on 34872 (stops with this session; reconnect next time).
- Cost this session: no subagents, no Codex. About 25 Edit captures (carving pictures), 2 Play runs by me for the carving's first look, 5 Play test runs (muted), 2 place saves. The saving review was done by me directly (~400 changed lines).

## NEXT ACTION + PLAN
1. **First three minutes note** (Alan's OK first): what a brand-new player sees and does at 0-60 s and 60-180 s today (load → menu → first flight → first fold), what's missing against Roblox's own advice (fun fast, essentials taught, goals on screen, a moment of joy, a starter gift; [research](../../docs/research/ROBLOX-DISCOVERY-2026-12-01.md)), and the few changes proposed. The funnel counter already counts these steps ([measurement](../../docs/systems/economy-and-shop.md#measurement)). Proof: his OK on the note.
2. Then the queue below, in his order.
- **Stop rule:** one reviewer pass per new picture; trade-offs go to Alan as a list.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY
- **Desk carving** (Alan: "cut look in the 2x2 block"; approved in Play: "the tallys look good"): only the marks held, cut into the desk top on the pilot's left of the runway, every desk its own scratches (seed from the desk's name). One path for everyone: the server sets the desk's `TallyMarks` attribute (player's own, or a bot's); `DeskTally` draws it.
- **Bots carry marks** so they look like real players (Alan's numbers: a third none, the rest 1-19, small numbers most often; then they earn by the players' rule; desk only, nothing saved or paid). Confirmed in Play: "bots have tallies". Training's Paper Pal and drill targets get none.
- **Saving review fix:** the save's last-seen time (`seenAt`, for "15 minutes away") only moved on join and leave; a server crash looked like a long absence (marks rubbed out, map restarted; earned stops still paid). Now every playtime save carries `at` (the field already existed; no caller sent it). Plus a guard on the report card's tally Paper after a late reward retry (display only; already caught by pcall).
- Reviewed and found fine: daily gift (server picks the day, Claim/Save/No thanks; paid saves refused until the Robux products exist), map start-over and treasure order, tally op limits, Studio-only clock (`DevClock`, mock saves only) and dev buttons, schema 19→20 migration.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `player-psychology` before planning rewards or first-minute hooks; `design-theory` before any screen or picture; memories above.

## CARRY NOTES / GOTCHAS
- Existing players' saves have `seenAt` 0 after the update, so their first join restarts the playtime map (earned stops paid first) and they may see the missed-days question: expected.
- New SurfaceGuis can stay blank in an Edit capture until poked in a separate call (lessons).
- STATE.md is still over 60 lines: trim at the next full rewrite.
- ` M src/client/ShopScreen.luau` in git status is line endings only; left alone.
- Phone sizes still unchecked: Gift Calendar; ranks.

## WHAT SHIPPED / OTHER QUEUED
- `c189b3711` Desk carving: rough scratched tally marks, picture for Alan
- `3a9a0fb74` Desk carving built: each player's tally marks scratched into their desk
- `d23127a53` Desk carving approved; bots to get tally marks
- `9ee097775` Bots carry tally marks on their desks, so they look like real players
- `5d98e7607` Bot tally marks skip matches settled without planes (tests); 837 pass, place saved
- `2df497477` Playing time keeps the save's last-seen time fresh, so a server crash isn't 15 minutes away
- This handoff's commit (STATE, lessons, LATEST).
- Queued: plane mastery; weekly and surprise events; come-back reminders ([plan](../../docs/plan/COMEBACK-REMINDERS-PLAN.md), waits on his OK); launch plan after the tracker ends 2026-12-15; Alan's 7 saved-day products in the Creator Dashboard (then wire paid saves).

## KNOWLEDGE UPDATED
- systems/desks-and-service.md: carving + `DeskTally` row (earlier this session). systems/economy-and-shop.md: `carve` (the "seenAt … with playtime" line is now true). decisions/2026-12-01-aim-for-the-charts-loop.md: carving pick, Play approval, bots' numbers. plan/TALLY-MARKS-PLAN.md: item 6 built. workshop/lessons.md: SurfaceGui blank in Edit captures; RoundRuntime specs have no planes. state/STATE.md: top bullet. Checker: OK.

## POINTERS
- Code: `src/shared/TallyMarks.luau` (`carve`), `src/client/DeskTally.luau`, `src/server/FlightService.luau` (`add`/`remove`), `src/server/RoundRuntime.luau` (`queueSettlement`, `flushPlaytime`), `src/shared/EconomyRules.luau` (`botTallyStart`).
- Pictures: `.planning/tally-marks/4-desk-carving.jpg`.
- Previous: `handoff-2026-12-02-1654-beta-lane-spin-and-tally-approved.md`.
