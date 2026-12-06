# HANDOFF — 2026-12-05 — Weapons tape words fit the visible paper; rule in the design skill; next the mastery plan

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/client/HangarCustomize.luau, .claude/skills/design-theory/SKILL.md, docs/workshop/lessons.md
**Time:** 2026-12-05 22:25 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts. Next: write the **weapon mastery plan** (a how-it-works note for Alan's OK, no code: each weapon levels from the folds it lands; levels change only how it fires, range, drop-off, shot speed, never look or sound). Done when Alan OKs it. Then the beta musts on the roadmap.

> This follows `handoff-2026-12-05-beta-lane-looks-robux-prices-tape.md` (read it for the session's decisions: looks Robux only or chests, the look prices, emotes Robux only for the beta, the telemetry rule). Read on demand: CLAUDE.md → AGENTS.md → both handoffs; `docs/plan/BETA-ROADMAP.md`, `docs/plan/PROGRESS-EVERY-DAY-PLAN.md`. Memories: plan-before-building-features, play-runs-to-check-are-authorized, text-fits-its-box.

## STATE (verify before acting)
- HEAD `4d30baeeb` + this handoff's commit (main), pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests: 855/855 in Play (2026-12-05); later changes are client layout only. Re-run: Play, then Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-…` in Edit, DevMute cleared, every file pushed. Place NOT saved since v1433 (his go). If the Studio MCP tools are missing, `tools/studio_cli.py` works.
- Cost since the last handoff: 4 muted Play checks, no agents.

## NEXT ACTION + PLAN
1. Weapon mastery plan (above), with an honest pace for an average player and other games' mastery for scale; player-psychology skill first.
2. Beta musts (roadmap §1): shop live (products on Roblox with pictures, Plus prices, skip-level products, the 39 look products), buying safety check, carry-over record, telemetry list, store page, cheater plan.
- HOLDS (his go each): any new mechanic or number; uploads (preview first); place saves; publish (his); going public. Play runs to check my own changes need no go (muted, never stop his Play).

## DECISIONS & WHY (this session, since the last handoff)
- Alan caught words hanging off the bottom of the Weapons tape (Spitball Straw + price line). Fix: tape 540 x 126, words' box 480 x 86 inset inside the visible paper, scaling down to fit; checked on the three longest texts and on a locked part's line on the parts tape (fits).
- His rule, now in the design-theory skill house rules: words sit inside the paper you can SEE (torn edges and clear margins take 10-20% of the picture); grow the paper first, then scale the words down; check the LONGEST text a box can get.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every screen (house rules updated); memories above.

## CARRY NOTES / GOTCHAS
- The Weapons tape is the tape art stretched taller (like the tier dividers); if Alan dislikes the stretched edges, a taller torn-paper picture is the fix.
- All carries in the previous handoff stand.

## WHAT SHIPPED / OTHER QUEUED
- 1e4cad26e previous handoff · 4d30baeeb Weapons tape fit + design rule · this handoff.
- Queued: as in the previous handoff.

## KNOWLEDGE UPDATED
- design-theory SKILL.md (rule 3.3 and house rules: visible paper, scale to fit, longest text); workshop/lessons.md (the fit numbers); memory text-fits-its-box (the repeat). Checker: OK.

## POINTERS
- `src/client/HangarCustomize.luau` (gear tape, `lookControls`); `.planning/weapons-tape-after.png` (the three longest texts).
