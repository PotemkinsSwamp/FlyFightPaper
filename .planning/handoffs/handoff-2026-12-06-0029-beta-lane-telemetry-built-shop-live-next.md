# HANDOFF — 2026-12-06 — "Everything working" done, telemetry steps 1-4 built; next the shop-live bar

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/server/Telemetry.luau, src/client/Report.luau, src/client/DeskHangar.luau, src/client/RoundEnd.luau, src/server/RoundRuntime.luau, src/server/HangarService.luau, tools/read_telemetry.py, docs/plan/TELEMETRY-PLAN.md
**Time:** 2026-12-06 00:29 -05:00

★ START HERE: Goal: release a public beta that can reach Roblox's charts. Next bar: **shop live** ([roadmap](../../docs/plan/BETA-ROADMAP.md) §1). First step: a short plan for Alan's OK listing every product to put on Roblox (the 39 looks, 14 emotes, part skips, Plus prices, packs), each with its price beside what comparable items cost in other games (R$ and dollars), and the picture each needs; done when Alan OKs the list. Nothing is uploaded or priced before his go.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/plan/BETA-ROADMAP.md` §1. Memories: prices-need-other-games-first, plan-before-building-features, assembled-preview-before-upload, look-at-textures-before-upload, play-runs-to-check-are-authorized, mute-studio-tests.

## STATE (verify before acting)
- HEAD `1af6c9ed6` + this handoff's commit (main), pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests **868/868** in Play (2026-12-06). Re-run: Play, then Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-3a39-4556-a7cb-f2fedc562169` in Edit, every file pushed (`tools/studio_push.py`; Rojo not running), DevMute cleared, Device Simulator left on `hd_1080` from the last check (harmless; `StopSimulationAsync()` in Edit if it gets in the way). **Place saved v1488** (Alan's go).
- Cost this session: no subagents; 6 muted Play runs; one AskUserQuestion each for the PC vote and the place save; primary context ~42% at handoff.

## NEXT ACTION + PLAN
1. **Shop live, the plan** (above). Check: Alan's OK on the product list and prices.
2. Then build: products made on Roblox (Open Cloud), pictures previewed assembled before any upload, Plus prices, skip products, the buying safety check (second opinion on receipts), a purchase record readable from outside (needs data-store read on a key).
3. Fair progression (Eraser 22 → Pencil 40 gap). 4. Going public (store page, maturity questionnaire: his; cheater plan).
- **Alan's to-do (account, only he can):** an Open Cloud key for the beta game with `universe.analytics:read` (+ data-store read for the purchase record and the live load log), saved in `.env` as `ROBLOX_ANALYTICS_API`. Then `python tools/read_telemetry.py UNIVERSE_ID EVENT [DAYS]` reads any record (today's key gets "Scope not authorized": the request is right). Nothing arrives until he publishes.
- HOLDS (his go each): any new mechanic or number (prices are numbers); uploads (preview first); place saves; publish (his); going public; taking the screen while he's at the PC.

## DECISIONS & WHY (this session)
- **Stats sheet steps away during the vote on every screen** (Alan, widened from phones only): Play at 1366 x 768 and 1920 x 1080 showed the Free-for-all card over Health and Speed too ([decision](../../docs/decisions/2026-12-05-phone-vote-hides-stats.md)).
- My calls on the telemetry build ([what is sent](../../docs/systems/economy-and-shop.md#measurement)): the Shop funnel has 4 steps and Roblox's box is the **RobuxBox** event (Paper buys never show the box, and a skipped funnel step counts as done); a shop visit = shop board, Customize or chests open; buys outside a visit stay out of the funnel. **Friends** and **FoldOffer** are events, not funnels (steps belong to different players or need no order; funnel slots stay free). The starter pack has nothing new: shop visits + its RobuxBox. "Looked at" = an unowned card tried on in Customize; "tried" = a Range flight with unowned parts. Zones = the town's named Airspace Control spots, else "Open air". In Free-for-all MatchEnd says "Won" on a tie for most folds (the game's own rule; a 0-fold tie is everyone).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every screen; player-psychology before rewards or offers; prices-need-other-games-first.

## CARRY NOTES / GOTCHAS
- Shots and hits per weapon were not seen in Play (the autopilot crashed before firing): unit-tested only. Check them in the first match Alan plays after publishing, or a Studio match where the plane fires.
- Client reports go through the `TelemetryReport` remote (server checks names and items, 40 a minute a player). Read Studio records from ServerStorage's `TelemetryRecent` attribute.
- Event names used: 38 of Roblox's 100; funnels: 2 of 10 (first minutes, Shop).
- Python on this PC needs the Norton certificate bundle for Roblox's APIs ([lessons](../../docs/workshop/lessons.md)); `.env` lines have spaces around `=`.
- From before, unchanged: the vote help line is loose white words over the scene (house rule: every line on paper), not raised with Alan; phone cold join of the beta build is his after publishing.

## WHAT SHIPPED / OTHER QUEUED
- 46970a972 The desk's stats sheet steps away while the vote is up, on every screen
- 811e884eb Telemetry step 2: shop funnel, items looked at and tried, Paper short, seconds on menu screens
- e1635dc78 Telemetry step 3, first part: match-end extras, leaving, idle, join times, lessons, settings
- ce880aa35 Telemetry step 3, second part: map zones, rewards, friends, fold card offer, report card and fold cam time
- c3e127799 Telemetry step 4: a reader for the dashboard numbers (waits for an analytics key)
- 1af6c9ed6 Place saved v1488; everything-working bar done
- (35563e1ba Lab map pictures: the second-map side session's, not this lane's.)
- Queued after the beta: weapon mastery, level rewards, emote earning, missions' average match from real numbers (the telemetry now records what these need).

## KNOWLEDGE UPDATED
- Decision note widened to every screen + README line; menus-and-hud.md (the vote hides the stats sheet); economy-and-shop.md Measurement (steps 2-3 records) + Code table (`Report.luau`); TELEMETRY-PLAN.md steps 2-4 built; BETA-ROADMAP "Everything working" done; STATE.md updated in place; lessons.md: screen claims name the sizes checked, `.env` spacing. Checker: OK.

## POINTERS
- `docs/plan/BETA-ROADMAP.md` §1; `docs/plan/TELEMETRY-PLAN.md`; `src/server/Telemetry.luau`; `tools/read_telemetry.py`; `src/server/CommerceService.luau` (products, prompts, receipts); `.planning/beta-checks/` (vote pictures).
