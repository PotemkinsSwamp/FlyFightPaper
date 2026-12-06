# HANDOFF — 2026-12-05 — Next is everything the beta needs before release (not mastery)

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=docs/plan/BETA-ROADMAP.md, state/STATE.md
**Time:** 2026-12-05 22:35 -05:00

★ START HERE: Goal: release a public beta that can reach Roblox's charts. Next: work down the beta's must-have bars on `docs/plan/BETA-ROADMAP.md` §1, one at a time, starting with **"Everything working"** (the open Play checks in STATE that a script can do, 60 FPS with 12 planes, the phone join time, then the place save on Alan's go). Done for that bar when each item is checked in Play with numbers or screenshots and the bar's State column says so. **Weapon mastery is NOT next** (Alan 2026-12-05: it is Update 1, after the beta).

> Corrects the "next" in `handoff-2026-12-05-2225-beta-lane-weapons-tape-fit-mastery-next.md` and `handoff-2026-12-05-beta-lane-looks-robux-prices-tape.md` (read those for the session's decisions: looks Robux only or chests, the look prices, emotes Robux only for the beta, the telemetry rule, words inside the visible paper). Read on demand: CLAUDE.md → AGENTS.md → this file → the roadmap. Memories: play-runs-to-check-are-authorized, plan-before-building-features, text-fits-its-box.

## STATE (verify before acting)
- HEAD `9eb8747db` + this handoff's commit (main), pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests 855/855 in Play (2026-12-05). Re-run: Play, then Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-…` in Edit, every file pushed; place NOT saved since v1433 (his go). `tools/studio_cli.py` works if the Studio MCP tools are missing.
- Cost this session overall: 1 Sonnet subagent (~70k tokens), ~8 web searches, ~13 muted Play runs; primary context ~50%.

## NEXT ACTION + PLAN (the beta's bars, roadmap §1)
1. **Everything working:** open Play checks a script can do (chests, map, emotes, trails, menus), 60 FPS with 12 planes, phone join (A7); place save (his go). Items only Alan can judge (feel, sound) go on his "what to try" list.
2. **Telemetry** (roadmap §3): basic per-match numbers per player are a given (folds, assists, damage, zone points, targets, place); beyond that, predict each record's use first. Plan for his OK before building (new mechanic rule).
3. **Prices that work / shop live:** products on Roblox with pictures (uploads: his go, preview first), Plus prices, skip-level products, the 39 look and 14 emote products, buying safety check (receipt-misuse + Codex second opinion), a Robux purchase record readable from outside the game (carry-over).
4. **Fair progression:** every level reachable at a fair pace; Eraser 22 → Pencil 40 gap (pacing test).
5. **Going public:** store page (his rule, last), maturity questionnaire (his), cheater plan (I2); Roblox's rules on a second copy of a game.
- Enough content: his judgement. Already done: first three minutes, fair prices (earning halved, look prices set), replayability.
- HOLDS (his go each): any new mechanic or number; uploads (preview first); place saves; publish (his); going public. Play runs to check my own changes need no go (muted, never stop his Play).

## DECISIONS & WHY (since the last handoff)
- Alan: "We're not working on weapon mastery next … We're working on everything that needs to be done before the beta can be released." Mastery stays in Update 1 (roadmap §2).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every screen (words inside the visible paper, longest text checked); player-psychology before rewards or offers.

## CARRY NOTES / GOTCHAS
- All carries in the two earlier 2026-12-05 beta handoffs stand.

## WHAT SHIPPED / OTHER QUEUED
- 9eb8747db previous handoff · this handoff (STATE "Next" and roadmap State column updated).
- Queued after the beta: weapon mastery, level rewards, emote earning, missions' average match from real numbers.

## KNOWLEDGE UPDATED
- BETA-ROADMAP State column (everything working: suite passes, my own Play checks need no go; fair prices: done). STATE "Next" line. Checker: OK.

## POINTERS
- `docs/plan/BETA-ROADMAP.md` (§1 bars, §3 telemetry); `state/STATE.md` "Waiting on Alan" (the open Play checks).
