# HANDOFF — 2026-12-16 — Giant hands is out, Most Wanted is in; next, talk through fast-plane voice and the missing bonus points

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=docs/plan/PLAYER-INTERACTION-PLAN.md, docs/decisions/2026-12-15-players-interact-and-the-break.md
**Time:** 2026-12-16 00:03 -05:00

★ START HERE: Goal: players who meet each other in ways worth sharing. Opening action: talk the [interaction plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md) through
with Alan, in this order: how Most Wanted works, a list of bonus points to pick from, then voice when planes are this fast. Done when he has OK'd how Most Wanted works, picked the
bonuses, and said how voice should open and close, all in the plan.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → the plan. Everything else about the night before (tests, the aim hook, First Fold, costs, gotchas) is in the
> [previous handoff](handoff-2026-12-15-2339-beta-lane-first-fold-ready-hook-off-interaction-plan.md); its START HERE (giant hands) is answered: **no**.
> Memories: plan-before-building-features, bots-are-the-balance-test, prices-need-other-games-first. Skill: player-psychology before proposing any bonus.

## STATE (verify before acting: state drifts between sessions)
- Code HEAD `802235464` on main (only docs since), pushed. Confirm: `git rev-parse --short HEAD`, `git status -sb`. Tests 977 passed, 0 failed on it.
- **First Fold (place 132768925825316):** matched that code at 23:30 on 2026-12-15 and Alan was told it is safe to publish. **The marketing session then took the window again** to refilm
  Outnumbered (Play only, no script changes; `local_1da7f235-a0d2-47c7-9f87-5ccd4d764850`) and says when it's done. Whether he has published is not known: ask.
- Cost since the last handoff: no agents, no money; this chat ended at about 65% of its window.

## NEXT ACTION + PLAN
1. **Most Wanted** (START HERE): a how-it-works note in plain words: who gets marked and when, what folding them pays and how it grows, what the room sees, bots hunting and being hunted. His OK before code.
   How Wings Fight does it: [teardown](../../docs/research/WINGS-FIGHT-TEARDOWN-2026-11-29.md), "Most Wanted (bounty)".
2. **Bonus points:** bring a list he can say yes or no to, names that explain themselves. In the game already: first fold, combo, streak, revenge, finishing shot, fold at a distance, targets. Written down, never built: ram
   someone and live. No other list exists.
3. **Voice with fast planes:** his worry is that they pass too quickly. An idea in the plan, not yet shown to him: open the voice on the chase, not the distance.
4. Still open in the plan: paper balls (explained, no answer), what a challenge's winner gets, what goes in before the beta.
5. Then the earlier plan: his publish and playtest notes, making the aim hook let go, final page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (since the last handoff)
- Giant hands: no. Most Wanted: "definitely", it was meant to come with the combos. Hearing whoever is close: liked, needs talking because planes are fast. He asked to stop there and talk next session.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. New mechanic or number: his OK on a how-it-works note before code. Bonuses stay small and never multiply fold points (the combo and streak rulings,
  [decision](../../docs/decisions/2026-12-08-combo-chain-6s-doubling.md)).

## CARRY NOTES / GOTCHAS
- He dictates: stray lines from a TV or video can land in his messages (federal officials, this time). Ignore them and say so in a few words.
- All gotchas of the previous handoff still hold.

## WHAT SHIPPED / OTHER QUEUED
- `be639ae84` the previous handoff; this one's commit: his notes in the plan, the decision note, the backlog and the roadmap. Queued: the plan above.

## KNOWLEDGE UPDATED
- Updated: PLAYER-INTERACTION-PLAN, decision 2026-12-15-players-interact-and-the-break, backlog B9, roadmap 22. Checker: docs OK.

## POINTERS
- Points today: [modes and scoring](../../docs/systems/modes-and-scoring.md), `config/economy.json` `points`, `src/client/ScorePopups.luau`.
