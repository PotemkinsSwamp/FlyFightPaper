# HANDOFF — 2026-12-01 — Calendar, 64-minute map and tally marks approved and built on the server; screens wait on pictures

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=config/economy.json, src/shared/{CommerceRules,PlaytimeRules,EconomyRules,ProfileSchema}.luau, src/server/{ProfileService,ProfileRuntime,RoundRuntime,HangarService}.luau, src/client/{PickOne,TreasureMap,HangarChests,ShopScreen}.luau, tests/unit, docs/plan, docs/systems/economy-and-shop.md
**Time:** 2026-12-01 23:40 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (players playing for hours and coming back daily). The three reward systems are approved and their server side is built and tested; nothing shows on screen yet. First: pictures for Alan's OK of the screen pieces (load `design-theory` first): the daily gift's week row on Rewards + the "save your streak?" note, the tally line on the report card + the marks on the desk, and the wheel face's new slice sizes. Done when Alan OKs each picture; then build each from loaded art.

> Read on demand: AGENTS.md → this file; the three plans ([daily gift](../../docs/plan/DAILY-GIFT-PLAN.md), [playtime map](../../docs/plan/PLAYTIME-REWARDS-PLAN.md), [tally marks](../../docs/plan/TALLY-MARKS-PLAN.md)); [decision](../../docs/decisions/2026-12-01-aim-for-the-charts-loop.md) (sixth and seventh rounds). Memories: plan-before-building-features, explain-plans-in-text, load-first-reuse-art, assembled-preview-before-upload, text-fits-its-box, alan-does-play-checks, mute-studio-tests.

## STATE (verify before acting)
- HEAD `055045b47` + this handoff's commit on `main`, pushed (the commit hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: 836/836, 57 suites, in Claude's muted Play with Alan's go, 2026-12-01. Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Play server (task.spawn + workspace attribute, then read it).
- Studio: FlyFightPaper (id changes per launch; find "FlyFightPaper(First Fold)" in `list_roblox_studios`) in Edit. **Rojo's plugin is NOT connected**: this session's code went in with `tools/studio_push.py` (all changed files pushed, Studio matches HEAD). Place NOT saved (Alan's go). DevMute cleared. Never touch Alan's Chum-a-Chum Studio.
- Chart tracker: scheduled task saves `.planning/charts/YYYY-MM-DD.json` daily ~6 pm until 2026-12-15.
- Cost this session: no agents, no Codex, no web, no uploads; one Studio Play run (~5 min, Alan's go); ~13 script pushes. Primary context ~47% at handoff.

## NEXT ACTION + PLAN
1. Screen pictures (above), one at a time, each shown assembled in the scene before any upload. The wheel face: `.planning/playtime/wheel_face.py` redraws it from `config/economy.json` (PickOne warns "the wheel's picture is out of date" until then); preview → Alan's go → upload → swap the id.
2. A read-only review of the saving changes before go-live (reviewer of choice, one pass on the diff `403b7bdda..055045b47` server/shared files): the new save version 20, the `seen`/`tally`/`dailyGift` operations, the join-time map decision in `ProfileRuntime:load`.
3. Alan's playtest once screens exist (what to try: a proper match opens the gift; leave 15+ minutes and the marks/map reset; the treasure starts a new map).
4. Then: the first three minutes; plane mastery; the weekly and surprise events; come-back reminders; the launch plan after 2026-12-15.
- **Later, Alan's step:** 7 saved-day products (25-175 R$) in the Creator Dashboard; until then a save needing Robux answers `robux_needed`.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (this session; full words in the decision note)
- **Calendar:** the 28-day table approved; after day 28 round weeks 3-4 (`next` 29 = upcoming day 15, so the day just opened stays readable). Missed days are counted in plain days and the fall depends on prestige (none: day 1; 1: 21; 2: 14; 3+: 7) and the free save comes every 14 days (rank 5: 10, rank 10: 7). Alan: the rule must be upgradable through prestige.
- **Gift opens at match end** (`RoundRuntime`, `row.completion`), not on a button; the Shop's claim button now only answers "save"/"drop". Missed days wait for an answer; more than 7 are dropped automatically at the next match.
- **Map:** the drawn 16 stops kept (Alan chose it over a 12-stop rebuild): every 4 minutes, treasure at 64; **times in minutes only, never hours** (Alan). Treasure 2,000 Paper | spin | 30 + 30 min (Alan: 15 was "a stark drop-off"). `day` in the save is now the map's number (no migration). The treasure can't be taken while stops wait (the server queues them first), and time past it carries to the next map.
- **Tally marks:** second mark for the top half of the scoreboard by personal score (Alan: top 3 punishes weaker players; a good player on a losing team shouldn't lose it). Marks last 15 minutes away, not all day (Alan agreed: staying feeds players-online; a same-day return adds little to Roblox's counts).
- **Friends' bonus stacking stays** (+70% with tally): Roblox rewards friends playing together (Alan).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `player-psychology` for reward changes, `design-theory` before any screen; memories above.

## CARRY NOTES / GOTCHAS
- Rojo plugin disconnected: push files with `python tools/studio_push.py <studio id> <file> 'game.<path>'` (brackets for `.spec` names; it can't create scripts). Stop and restart Play after pushing.
- Edit-mode test runs: skip SkinFit (hangs) plus the five Play-only suites ([lessons](../../docs/workshop/lessons.md)).
- Python text writes on Windows leave CRLF in the working copy; git normalises on commit (harmless).
- The report card already receives `tally` = {marks, paper, added}; the client doesn't show it yet. `DailyGiftOpened` (player attribute, JSON) is set when a match opens the gift: a hook for the report-card line.
- STATE.md is still far over 60 lines: trim at the next full rewrite.

## WHAT SHIPPED / OTHER QUEUED
- `247ffd966` Numbers for Alan's OK: 28-day calendar rules, the 1-hour map, tally marks
- `121d31591` Alan's changes: prestige softens a missed day, even 5-minute map stops, 30-minute treasure boosts, top-half tally marks
- `093b6edc6` Alan approves the calendar, the 64-minute map and tally marks; times in minutes only; friends' stacking allowed
- `5afba8e04` Daily gift opened by a played match over 28 climbing days, the 64-minute map that starts over, tally marks (server and rules; screens wait on pictures)
- `055045b47` Tests pass in Play (836): map number guard for stand-in players; tally and leave-time cases in the runtime tests
- This handoff's commit. Queued: phone sizes of ranks; time the first minutes on a phone; an invite to a brand-new account; skins' phone check after a publish.

## KNOWLEDGE UPDATED
- plan/DAILY-GIFT-PLAN.md, plan/PLAYTIME-REWARDS-PLAN.md: approved numbers; new plan/TALLY-MARKS-PLAN.md (linked from HOME); decisions/2026-12-01-aim-for-the-charts-loop.md: sixth and seventh rounds; systems/economy-and-shop.md: gift, tally, map paragraphs + Code table (DailyGift.spec); workshop/testing.md: 836 count; workshop/lessons.md: Edit-run and push-path lesson; state/STATE.md: top bullet and Waiting on Alan. Memory: plan-before-building-features (Alan's levers in, examples match words). Checker: OK.

## POINTERS
- Previous: `handoff-2026-12-01-beta-lane-charts-research-rewards-direction.md`.
- Code: `CommerceRules.giftAfter/giftSaved/giftDropped`, `PlaytimeRules.startsOver/take`, `EconomyRules.tallyBonusPaper/tallyAdd`, `ProfileService` (`giftOutcome`, attach's away check), `RoundRuntime:queueSettlement`.
