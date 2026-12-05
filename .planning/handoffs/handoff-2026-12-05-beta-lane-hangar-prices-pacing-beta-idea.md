# HANDOFF — 2026-12-05 — Hangar buy row and skip price built; economy rethought (pacing test, Voxel Wars); next the beta roadmap

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/client/HangarCustomize.luau, src/client/ShopScreen.luau, src/client/FoldOffer.luau, src/shared/CommerceRules.luau, src/server/CommerceService.luau, tests/unit, tools/pacing.py, docs/plan, docs/decisions, docs/research
**Time:** 2026-12-05 18:45 -05:00

★ START HERE: Alan wants to release as a **public beta** to measure real, random players. Write the **beta roadmap**: what the beta must have, what waits for the first update, and the full telemetry list (what we record about what players do, how we read it, within Roblox's rules). A written plan for Alan's OK, no code. Done when he OKs it. First, ask Alan to look at today's two Studio changes (below) if he hasn't.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/decisions/2026-12-05-earning-direction-and-beta-idea.md`, `docs/plan/RELEASE-BACKLOG.md`, `docs/plan/PROGRESS-EVERY-DAY-PLAN.md`. Memories: prices-need-other-games-first, plan-before-building-features, player-psychology skill, beta-feels-finished, bots-only-fill-empty-seats.

## STATE (verify before acting)
- HEAD `3e1bf61ea` + this handoff's commit (main), pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests: Commerce.spec 19/19 and CommerceService.spec 52/52, run in Edit (clone swap; lessons.md 2026-12-05). Full suite (854) NOT run since the server change: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server in Play (Alan's go).
- Studio `952c9d46-d7fb-41de-af3a-5ee58ac92374`: every changed script pushed (`tools/studio_push.py`, target starts with `game.`), Edit mode. Place NOT saved since v1433 (his go).
- Cost: 1 Sonnet subagent (Voxel Wars video frames, ~220k tokens); ~14 web searches; no Codex; no Play runs of mine (I stopped Studio's Play once, after Alan said he had). Primary context ~42%.

## NEXT ACTION + PLAN
1. Ask Alan to look (his own Play): Customize, a locked part, the line "Level 20, or skip it: 999 part + 1,000 skip" fits the page (phone too); the desk hangar's big Save loadout with Save & fly under it.
2. **Beta roadmap** (his pick): sort `RELEASE-BACKLOG.md` + STATE's open items into beta / first update; telemetry list (Roblox analytics: funnels, economy events, custom events; anything kept per player must follow Roblox's data rules); what "go well" means and how fast to the full launch. For his OK.
3. Then (his order unknown): set the earning numbers in config with the pacing test (`python tools/pacing.py --match 0.5 ...`; ~330 Paper a match, playtime treasure 2,000; refold 120, Paper jar and duplicate refunds must shrink with it); an exact look's Paper price; skin/trail buy buttons; weapon mastery's own plan (changes range, drop-off, shot speed; balancing).
- HOLDS (his go each): any new mechanic or number into the game; uploads (preview first); place saves; publish (his); each Studio Play run of mine; no screen control; going public.

## DECISIONS & WHY (decision notes hold the rest)
- Buy row layout A; a locked part's Robux = part + skip (10% a level away, capped at the part; ends in 9); prompt names "+ skip N levels"; server refuses a locked part's product until skip products exist ([decision](../../docs/decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md)). Prestige line waits for Update 1 (prestige is out of the game).
- Parts must NOT get cheaper in Robux; 20 Paper a Robux stays; fix Paper by earning less, not by raising prices. No earned looks nobody sees; start a new player with a Paper chest; mastery changes firing, not looks; level-reward numbers wait for real data ([decision](../../docs/decisions/2026-12-05-earning-direction-and-beta-idea.md)).
- The 2026-12-01 "one-time 28-day window" looks wrong (Roblox Discovery FAQ: 28 days is how long returns are measured).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; prices come with other games' numbers, both sides of an earn rate (lessons.md 2026-12-05).

## CARRY NOTES / GOTCHAS
- Open for Alan: Robux parts bought before Update 1 and prestige re-locking; exact look Paper price.
- Pencil opens at level 40 (Alan thought 48). Weapon gap: Eraser 22 → Pencil 40.
- STATE.md is at 60 lines: trim when next rewritten.
- Starter pack's crossed-out price keeps the wings' plain price (my call, in STATE).

## WHAT SHIPPED / OTHER QUEUED
- a4c56da12 First visit passes Alan's phone check · cff93359c Paper and Robux side by side · 6cc7384ae skip price · 3f3c1749d backlog D9 pacing · 8cb8bcdb6 backlog H9 Mythicals · 6444248fe desk Save buttons · d3639f687 + 5e6fa5b46 pacing test · e28f3cb7f Voxel Wars research · 838ee4286 + 8a37a98a3 progress plan, earning decision · 3e1bf61ea STATE · this handoff.
- Queued: beta roadmap (next); earning numbers into config; look buttons; mastery plan; more skins (H10); publish to beginners' rooms; smarter testing (offered).

## KNOWLEDGE UPDATED
- decisions: hangar buy row + skip price; earning direction + beta idea (README lines). research: VOXEL-WARS-SHOP (HOME). plan: PROGRESS-EVERY-DAY (HOME), RELEASE-BACKLOG D4/D9/H9/H10. systems: planes-and-hangar (buy row), economy-and-shop (skip price, tools/pacing.py). workshop/lessons.md (Edit require cache, last-call values, push target, earn-rate data). playtests: first visit phone pass. Checker: OK.

## POINTERS
- `tools/pacing.py` (settings per earning source; longest wait for something new); `CommerceRules.partRobux`; Alan's Voxel Wars video `C:\Users\gutie\Videos\Roblox\Roblox-2026-12-05T23_04_02.504Z.mp4`.
