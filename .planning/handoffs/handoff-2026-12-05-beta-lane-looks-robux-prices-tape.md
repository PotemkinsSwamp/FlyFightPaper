# HANDOFF — 2026-12-05 — Looks are Robux only or chests; look prices set; buy row and tape lines checked in Play

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=config/looks.json, config/commerce.json, config/emotes.json, src/client/HangarCustomize.luau, src/client/EmoteShop.luau, src/server/HangarService.luau, src/server/ProfileService.luau, src/shared/CommerceRules.luau, src/shared/LooksRules.luau, src/shared/EmoteRules.luau, tests, docs
**Time:** 2026-12-05 22:14 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts. Next: write the **weapon mastery plan** (its own how-it-works note for Alan's OK, no code: each weapon levels from the folds it lands; levels change only how it fires, range, drop-off, shot speed, never look or sound). Done when Alan OKs the plan. Then the beta musts on the roadmap.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md`, `docs/plan/PROGRESS-EVERY-DAY-PLAN.md` (mastery's place), `docs/decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md`. Memories: plan-before-building-features, play-runs-to-check-are-authorized, prices-need-other-games-first, player-psychology skill for anything that rewards.

## STATE (verify before acting)
- HEAD `baca37c80` + this handoff's commit (main), pushed by the commit hook (main → GitHub snapshot). `git rev-parse --short HEAD`.
- Tests: 855/855 in Play (2026-12-05, after the emote change); later changes re-checked by suite in Edit: Looks 21, Commerce 19, CommerceService 52, HangarService 15, MockShop 11, all pass. Full re-run: Play, then Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-3a39-4556-a7cb-f2fedc562169` (Edit, DevMute cleared): every changed script pushed. Place NOT saved since v1433 (his go).
- Studio MCP tools dropped mid-session (3 StudioMCP processes, no Codex); `tools/studio_cli.py` still worked for everything.
- Cost: 1 Sonnet subagent (emote Robux-only server/tests, ~70k tokens); ~8 web searches; ~8 muted Play runs; primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. Weapon mastery plan (above): a note for Alan, with how fast a weapon levels for an average player (honest averages: see DECISIONS) and what each level changes; other games' mastery for scale.
2. Beta musts (roadmap §1): shop live (products on Roblox with pictures, Plus prices, skip-level products, the 39 look products), buying safety check (receipt-misuse + Codex second opinion), a Robux purchase record readable from outside (carry-over), the telemetry list (§3, basic per-match numbers are a given), store page, cheater plan.
- HOLDS (his go each): any new mechanic or number; uploads (preview first); place saves; publish (his); going public. **Play runs to check my own changes need no go** (Alan 2026-12-05); still mute, still never stop his Play.

## DECISIONS & WHY (this session)
- **Paper buys parts and chests only; an exact skin, trail or emote is Robux only** (Option B, Paper = 50x Robux, refused: one look would soak hours meant for chests and parts). Skins/trails were already chest-only for Paper.
- **Look prices (Alan):** skins Common 49 (was 149), Rare 199 (was 299), Legendary 599, Mythical 999; trails Common 49, Rare 149 (was 99), Legendary 449 (was 99, same as Rare); a Mythical's trail comes with it. 400 R$ = $4.99.
- **Emotes Robux only for the beta;** earning them by achievements (draft on EMOTE-SHOP-PLAN, on hold) waits for real per-match averages. Why: Alan counts himself average at 10-11 folds a match; the game's own figures disagree (missions 12, economy reference match 6; all-player average ≈ 6 by arithmetic, but humans also fight bots). Win rate: team rounds 50% average, free-for-all 1 in 12.
- **Telemetry (Alan):** every basic per-match number (folds, assists, damage, zone points, targets, place) is a given; beyond that, predict the use first, then record what it needs. Nothing about matches is recorded today.
- Daily-gift test amounts were wrong after the halving (helper missed five numbers); fixed.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every screen (house rules: no loose lines, words fit, grow paper not shrink words); player-psychology before rewards; memories play-runs-to-check-are-authorized, side-session-notes-stay-there.

## CARRY NOTES / GOTCHAS
- Look products: 23 skins added to `config/commerce.json` (39 look products, all `enabled:false`, no Roblox ids). Studio practice buy grants via `mockProduct` → `lookUnlock` (refused outside practice as `studio_only`).
- `economy.json`'s `full_refold_cost_paper` is unused (the real one is `gameplay.json`).
- The Weapons tape is the tape art stretched to 540x116; if Alan dislikes the stretched edges, a taller torn-paper picture is the fix.
- Second-map work lives in its own session (handoff `7fa3b1b60`); don't relay its waiting notes.

## WHAT SHIPPED / OTHER QUEUED
- 05bccaf0f daily gift tests · 0ae97ac57 decision: looks Robux/chests, emote draft · 478329721 emotes Robux only · 5370c1965 skin/trail Robux buy button · 774042956 Common 49 · e1bb300ea look line on tape · 99c7d8820 Rare 199, trails 149/449 · a6deb343e Find in chests wider · e32285c78 look lines fit · baca37c80 Weapons tape · this handoff. Second-map session's: 93e5520b6, 5eeaf4656, 8fde86bd1, e5462c502, 921ef2455, 080029caa, 52a13fe13, 2db5e9888, 7fa3b1b60, 40df61429, 965b0f2bc.
- Queued: mastery plan; beta musts; emote earning (after beta numbers); missions' "average match" (12 folds) vs real averages (after beta numbers).

## KNOWLEDGE UPDATED
- decisions: 2026-12-05-looks-robux-or-chests-emotes-earned (new, README). systems: economy-and-shop (emotes Robux only, buying looks), planes-and-hangar (Weapons tape). plan: BETA-ROADMAP (telemetry rule, per-match numbers), EMOTE-SHOP-PLAN (earning draft, on hold), SKINS-PLAN (prices). workshop/lessons.md: lines on tape, studio_cli, push in Edit only. STATE rewritten top. Memory: play-runs-to-check-are-authorized. Checker: OK.

## POINTERS
- `src/client/HangarCustomize.luau` (`lookControls`, the gear tape); `config/looks.json` tiers; screenshots `.planning/skin-buy-row-*.png`, `.planning/weapons-tape-after.png`; Play-check scripts pattern in lessons.md.
