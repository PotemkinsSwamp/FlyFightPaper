# HANDOFF — 2026-12-05 — Beta roadmap approved; Paper earning halved; next a confirming test run, then look prices and buttons

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=docs/plan/BETA-ROADMAP.md, config, src/generated, src/client/HangarCustomize.luau, src/client/DeskHangar.luau, src/server/HangarService.luau, src/server/DeskService.luau, tests, tools/pacing.py, .claude/hooks, .claude/skills/design-theory
**Time:** 2026-12-05 19:46 -05:00

★ START HERE: Ask Alan's go for one Play run (DevMute on first, off after) to run the full test suite on the Server; done when all 855 pass (the 10 server-only save tests were updated to the halved Paper but not yet re-run). Then the next item on his list: an exact skin/trail/emote's Paper price (with other games' numbers).

> Read on demand: CLAUDE.md → AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md`, `docs/decisions/2026-12-05-beta-own-game-robux-carry-over.md`. Memories: prices-need-other-games-first, plan-before-building-features, side-session-notes-stay-there, mute-studio-tests.

## STATE (verify before acting)
- HEAD `11dedd1a3` + this handoff's commit (main), pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests: Play run 845 pass / 10 fail; the 10 (ProfilePersistence ProfileStore case, ProfileRuntime x4, ShopSave x5) then got new expected values (0e6e1030d), not re-run. Re-run: Play, then Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-3a39-4556-a7cb-f2fedc562169` (FlyFightPaper, Edit): every changed script and test pushed (`tools/studio_push.py`, target `game.` …). DevMute cleared. Place NOT saved since v1433 (his go).
- Cost this session: 1 Sonnet subagent (test expectations, ~78k tokens); 1 side session started (second map, Codex ~112k tokens on Alan's ChatGPT plan, 0 Tripo credits so far); 1 Play run; a few Roblox doc fetches. Primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. Confirming suite run (above). If a failure remains, it is a test expectation tied to the halved Paper (check the arithmetic: Paper = points × 0.182, floored for attributes), not game code.
2. Alan's order: an exact look's Paper price (much higher than its Robux price, or Robux only; show other games' numbers first) → skin/trail buy buttons in the Hangar → the weapon mastery plan (its own plan; changes range, drop-off, shot speed).
3. Then the beta musts (roadmap §1): shop live (products on Roblox with pictures, Plus prices, skip-level products), a buying safety check (receipt-misuse + Codex second opinion), a Robux purchase record readable from outside the game (carry-over), the telemetry list (§3), store page, cheater plan; Roblox's rules on a second copy of a game checked.
- HOLDS (his go each): any new mechanic or number in the game; uploads (preview first); place saves; publish (his); each Studio Play run of mine; no screen control; going public.

## DECISIONS & WHY (this session)
- What exists today = the beta; anything talked about but not built = Update 1; weather events + second map = Update 2 (Alan). Roadmap approved ("yes to all").
- The beta is its own Roblox game; the full game later starts fresh. Every Robux purchase in the beta carries into the full game, with equal value if an item changed (Alan). Beta tester reward idea: an "old Roblox" secret skin above Mythical.
- Earning halved to his go ([decision](../../docs/decisions/2026-12-05-beta-own-game-robux-carry-over.md)): `paper_per_point` 0.182 (not 0.1815: three decimals only), completion 45, win 20, podium 15/10/5, map boxes / daily gift / weekly Paper halved, treasure 2,000 and daily missions kept, refold 60, refund 5%, jar 5,000 / 1,500 at 199 R$ (kept).
- Analytics are read through Open Cloud's Analytics Query API (`universe.analytics:read`); Alan makes the key when the beta game exists.
- Customize's line under the part cards sits on a torn tape strip, lettered like the cards (Alan: "looks fine").

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; design-theory skill (house rules now listed in its checklist) and the new PostToolUse hook (`.claude/hooks/ui_reminder.py`) on client screen edits.

## CARRY NOTES / GOTCHAS
- Don't relay the second-map side session's "waiting on Alan" notes; he answers there (memory side-session-notes-stay-there).
- `economy.json`'s `full_refold_cost_paper` is unused; the real refold price is `gameplay.json` `service.full_refold_paper`.
- Weapons and Skins/Trails pages still use the old green line under their info box (only parts pages got the tape).
- "Progress every day" still fails after the cut (average player up to 3 days without anything new in month 1, 9 days after level 50): Update 1's level rewards and mastery are the fix.

## WHAT SHIPPED / OTHER QUEUED
- 796f7c445 Beta roadmap draft · af72ff458 roadmap: built = beta, fuller telemetry · 5337f9fa6 beta as own game, Update 2, house UI rules in design-theory · c8868f302 hook: design checklist reminder · 65bb6aa19 Customize line on torn tape · 87bda9a33 pacing test shows where the longest wait starts · 558846f7c decision: beta own game, Robux carry-over · 6c0113303 Paper earning halved, messages read config · 0e6e1030d server-only tests expect halved Paper · 11dedd1a3 roadmap approved, jar kept · this handoff. Second-map session's own commits: 55529d0e7, 86388eb0f, 123cea199, b89c369db.
- Queued: confirming test run; look Paper price; look buy buttons; mastery plan; beta musts.

## KNOWLEDGE UPDATED
- plan: BETA-ROADMAP (new, HOME), RELEASE-BACKLOG J1-J4 + J2a. decisions: beta own game + Robux carry-over + earning (README). systems: economy-and-shop "Where it stands" (halved numbers). workshop/lessons.md: three-decimal rates, prices in messages, Edit test runs. Skill design-theory: house rules checklist. STATE rewritten top and Waiting. Checker: OK.

## POINTERS
- `tools/pacing.py` (now prints where the longest wait starts); `config/economy.json`, `missions.json`, `looks.json`, `gameplay.json`; Edit test run pattern in lessons.md (clone-swap Generated, Shared, server and tests folders).
