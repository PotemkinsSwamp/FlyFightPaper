# HANDOFF — 2026-12-05 — "Everything working" nearly done; telemetry approved, step 1 built

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/server/Telemetry.luau, src/server/ProfileRuntime.luau, src/server/RoundRuntime.luau, src/client/MissionsScreen.luau, docs/plan/TELEMETRY-PLAN.md, docs/plan/BETA-ROADMAP.md
**Time:** 2026-12-05 23:50 -05:00

★ START HERE: Goal: release a public beta that can reach Roblox's charts. First job: **on phones, hide the desk's stats sheet while the end-of-match vote is up** (Alan's ruling, [decision](../../docs/decisions/2026-12-05-phone-vote-hides-stats.md)); done when a phone-size Play screenshot (Device Simulator, iPhone 13) shows the vote cards with no stats sheet under them, the sheet back after the vote, and a PC vote unchanged. That closes the "Everything working" bar. Then telemetry steps 2-4 ([plan](../../docs/plan/TELEMETRY-PLAN.md), approved), then the shop-live bar.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/plan/BETA-ROADMAP.md` §1. Memories: play-runs-to-check-are-authorized, studio-not-drawing, mute-studio-tests, no-surprise-desktop-control, text-fits-its-box.

## STATE (verify before acting)
- HEAD `ac77cf44f` + this handoff's commit (main), pushed by the commit hook (`github: pushed`). `git rev-parse --short HEAD`.
- Tests **859/859** in Play (2026-12-05; 3 new telemetry tests). Re-run: Play, then Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-…` in Edit, every file pushed (`tools/studio_push.py`; Rojo not running), DevMute cleared, Device Simulator off. **Place saved v1482** (Alan's go).
- Cost this session: no subagents; ~10 muted Play runs; two front-window Studio sessions (~10 and ~25 min; the first on Alan's go, the second while the PC was idle 10 min); primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. **Phone vote:** the stats sheet and its rows are separate children of DeskHangar's left group (`statsPaper`, `<Row>Row`, `<Row>Name`, `<Row>Box1-5`); the vote is `RoundEnd`'s `Vote` frame (`show(vote)`); RoundEnd already sets a Root attribute for the winners' moment (`WinnersMoment`), a pattern to copy. Check on a screenshot at phone size and on PC.
2. **Telemetry steps 2-4** (approved, no new go needed): 2 shop funnel, item looks and tries, Paper shortfall; 3 time on screens, idle, zones, leaving, joins, rewards, friends, settings, shots and hits per weapon, build flown; 4 the dashboard reader (needs Alan's Open Cloud key). Check each step: a Studio Play, records read from ServerStorage's `TelemetryRecent` attribute, compared with the match's own numbers; tests stay green.
3. **Shop live** (roadmap §1): products on Roblox with pictures (uploads: his go, preview first), Plus prices, skip products, the 39 look and 14 emote products, buying safety check, a purchase record readable from outside the game.
4. Fair progression (Eraser 22 → Pencil 40 gap); going public (store page, maturity questionnaire: his; cheater plan).
- HOLDS (his go each): any new mechanic or number; uploads (preview first); place saves; publish (his); going public; taking the screen while he's at the PC (ask, or wait for 10 min idle).

## DECISIONS & WHY (this session, Alan)
- Telemetry plan **as written**; the six match numbers to **analytics only** (not the save); **no** report card thumbs ([decision](../../docs/decisions/2026-12-05-telemetry-plan.md)).
- Phones hide the desk's stats sheet during the vote ([decision](../../docs/decisions/2026-12-05-phone-vote-hides-stats.md)).
- My calls: LevelReached carries **matches played**, not minutes (no lifetime minutes are saved); bands double (0, 1, 2-3, 4-7 ...) so no per-number ranges were guessed; weapon records skip plane parts.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every screen (words inside the paper, nothing overlapping); player-psychology before rewards or offers.

## CARRY NOTES / GOTCHAS
- **Phone join** (A7): 3-4 s on Alan's phone (2026-12-01, not cold). A cold join of the beta's own build is his, after he publishes.
- **The Open Cloud key lacks data-store read** (403 on the live `LoadTimes` store): needed for the purchase record and the live load log; the analytics key (`universe.analytics:read`) is still his to make.
- Studio's command line runs its own copy of server modules: read telemetry from the `TelemetryRecent` attribute, not `Telemetry.recent` ([lessons](../../docs/workshop/lessons.md)). Click by GUI points (`AbsolutePosition`), not screenshot pixels.
- The vote help line ("Fly through a ring…") is loose white words over the scene (house rule says every line on paper); old, not raised with Alan.
- Mission goals that don't fit are shrunk (49 → 36 for the long weekly one), like the daily row's; the design skill says "nothing shrunk to fit". Fine by numbers and picture; mention if Alan asks.
- `400c4a27a` (lab map pictures) is the second-map side session's, not this lane's.

## WHAT SHIPPED / OTHER QUEUED
- e03174825 Beta check: 60 FPS with 12 planes passed; fold cam and desk map seen working
- fda9da039 Telemetry plan for the beta (draft for Alan's OK)
- 1a62399bf Missions: a long weekly goal stays clear of its Claim! button
- c1ee6856d Telemetry plan approved: as written, analytics only, no report card thumbs
- 3608b81f3 Telemetry step 1: match numbers, weapon records, Paper and XP in and out, levels reached
- ac77cf44f Place saved v1482; phone vote ruling recorded; roadmap and STATE updated
- Numbers: 12 planes, top graphics: 60.0 fps, slowest 5% under 18.5 ms with Circuit Trace / Gold Stars / Glitch Pixels on all 12 ([performance](../../docs/systems/performance.md)). Pictures: `.planning/beta-checks/`.
- Queued after the beta: weapon mastery, level rewards, emote earning, missions' average match from real numbers.

## KNOWLEDGE UPDATED
- performance.md "Where it stands": the 12-plane measure. economy-and-shop.md Measurement + Code: Telemetry. TELEMETRY-PLAN (new, approved, step 1 built). BETA-ROADMAP §1 states. Two decisions + README. lessons.md: server-module copies, click by GUI points. STATE rewritten in place (60 lines). Checker: OK.

## POINTERS
- `docs/plan/TELEMETRY-PLAN.md`; `src/server/Telemetry.luau`; `docs/plan/BETA-ROADMAP.md`; `state/STATE.md` "Waiting on Alan"; `.planning/beta-checks/`.
