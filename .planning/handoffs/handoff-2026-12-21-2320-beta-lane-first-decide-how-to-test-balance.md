# HANDOFF — 2026-12-21 — first decide with Alan how to test balance, guns and whole planes together; nothing runs before that

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=docs, tools/weapon_test.py
**Time:** 2026-12-21 23:20 -05:00

★ START HERE: Alan opens the game to strangers on 2026-12-22, early afternoon, and wants balance checked first. Compare the ways to test it, guns AND plane builds together, simulation against live matches, and talk it through with him in plain words with one recommendation. Done when he has picked the way. No test runs and no numbers are proposed before his pick.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the 23:13 handoff](handoff-2026-12-21-2313-beta-lane-weapon-test-ready-launch-tomorrow.md) for everything else (state, gun numbers, gotchas). This one replaces only its next step.

## STATE (verify before acting — state drifts between sessions)
- As in the 23:13 handoff: live 2393; tests 1,109 before tonight's last three script changes, not re-run since; First Fold open in Edit, unmuted; nothing running.
- HEAD: this handoff's commit, main, pushed. Confirm: `git rev-parse --short HEAD`.
- Cost since the last handoff: a few minutes, no agents.

## NEXT ACTION + PLAN
1. **The talk:** which way, or which mix, finds a too-strong gun, part or whole build, how long each takes, what each can't see. Read or research what the comparison needs, then bring it to him short. Done when he picks.
2. Then what he picked, then one set of new numbers for his yes.
3. Then the rest of the 23:13 plan: a picture of the loading note, his answer on a time limit for room moves, the full tests, his publish, public in the early afternoon.
- If time runs short tomorrow, say so early: the launch needn't wait on balance, because numbers can change live through the Configs entry `balance`. His call.

## DECISIONS & WHY (this session)
- Alan, 23:15, turned down running the gun test next: "we didn't even discuss the best test for testing weapon and part optimization. ... it's not just about the weapons; it's also about the plane builds ... possible like simulations versus live tests."
- Claude's miss: a guns-only bot test was built before the way of testing was agreed.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories plan-before-building-features, bots-are-the-balance-test, explain-plans-in-text.

## CARRY NOTES / GOTCHAS
- **How big it is** (counted from `config/catalog.json`): 6 bodies, 216 nose, wing and tail mixes, 54 to 149 gun sets a body with at most two kinds of gun: **about 134,000 legal planes**, before boosters. A match has 11 bots and takes 8 minutes, so live matches can only check a shortlist.
- Things to weigh, not conclusions: sums over every plane (instant; blind to flying and aiming); a fast fight simulation outside Studio with the game's own rules (`CombatRules`, `Catalog:deriveStats`; thousands of fights, only as true as its flying); bot matches in Studio (the real game, slow, bots fly as told and never snipe); real players' match records after launch (the truth, needs players). What unlocks when matters too: the Pellet is free at level 1.
- `tools/weapon_test.py` and its Studio switches (`DevBotBuilds`, `DevBalance`) exist, never run. They take any whole plane, not only guns: keep, change or delete them by what he picks.

## WHAT SHIPPED / OTHER QUEUED
- `a11cb6326` The loading note, the weapon test tool, the 23:13 handoff. This commit: this handoff. Queued: as in the 23:13 one.

## KNOWLEDGE UPDATED
- `docs/systems/weapons.md` (the test tool waits on the way of testing), STATE, LATEST. Checker: OK (runs with the commit).

## POINTERS
- `config/catalog.json`, `src/shared/Catalog.luau` (`deriveStats`), `CombatRules.luau`, `BotBuilds.luau`; `tools/read_matches.py`; [planes and hangar](../../docs/systems/planes-and-hangar.md); [the last build balance test](../../docs/decisions/2026-11-12-big-bodies-three-mounts.md).
