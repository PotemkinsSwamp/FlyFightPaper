# HANDOFF: 2026-12-25: part upgrades steps 1 and 2 built (rules, saving, flying); next the Customize board

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=src/shared,src/server,src/client,config,tests,tools
**Time:** 2026-12-25 18:47 -05:00

★ START HERE: build step 3 of [the plan](../../docs/plan/PART-UPGRADES-PLAN.md), the Customize board, in `D:/FlyFightPaper-upgrades` (branch `part-upgrades`). Done = every part card shows its condition and three boxes, Stronger / Steadier / Better, Quick build and Unfold work off-centre on PC and phone in FFP Test's Studio, like [the picture](../upgrade-screens/1-customize.jpg).

> Read on demand: AGENTS.md; the plan; [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md).

## STATE
- Branch `part-upgrades` at `33496099b`, backed up on GitHub (`git log -1 --format=%s origin/part-upgrades`). main has only words since 2509.
- Tests on the branch: 1,249 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades WIDE=300 python tools/run_tests.py`.
- Public game live on **2509**. FFP Test (134748327517583) is not open in Studio and has none of this yet; no Play has been run on it.
- Cost since the last checkpoint: no agents, no Codex, no uploads; 6 minutes of simulator.

## NEXT ACTION + PLAN
1. Step 3: `HangarParts` (cards, footer), `HangarPartsBoard` (boxes on cards, two green buttons), `Hangar.drawBoard` (Tokens plate, Quick build row, Unfold).
2. Step 4: shop, level-up, pit stop, starter pack picture, "Next" lines, every sentence about buying a part (`PartBuyNote`, `LevelBar`, `ProfileCard`, `UnlockMoment`, `ShopScreen`).
3. Step 5: the four condition models of one plane, his yes, a real slow phone. Then 6 and 7.
- Alan's go, each: the two new Robux products, taking the 20 part products off sale, uploading models, bot matches, saving or publishing FFP Test, the public game, a Play while he is at the PC.

## DECISIONS & WHY
- Free tokens are never saved (they are the level), so no save can be out of step with them; a save with too many upgrades gets them all back as tokens and loads.
- A part already in `ownership` (bought) is Mint and has three upgrades of its own that cost no token; free parts can no longer be bought (`free_item`), or that would be free upgrades.
- A paid Unfold with nothing to take back makes the next one free, so it is never lost.
- After a prestige, plane parts whose Robux receipt is in the save stay, Mint; everything else about upgrades starts over.
- `deriveStats(loadout, upgrades)`: without upgrades a plane is Crumpled, so bots needed no change.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories built-work-goes-in-his-game, no-quality-cuts-for-fps, click-check-like-a-player, words fit their paper, transition-sounds-on-every-ui.

## CARRY NOTES / GOTCHAS
- Built numbers in the simulator: Mint 54.6 of 100 against none, 53.0 against one upgrade a part; bodies at level 1 from 40 (Racing) to 55 (Courier): `py -3.11 .planning/part-upgrades/built_check.py`.
- The branch folder has copies of never-committed pictures so the docs check passes: do not commit them.
- `tools/push_github.py` pushes a branch of ours once `github-<name>` exists; the change is on the branch only.
- Products `upgrade_token` and `unfold` have no Roblox id: online they say the shop is closed, in Studio they are practice buys.
- `ServerScriptService.EarnaldoTracker` lives only in the public place.
- Rams on 2509 against the numbers before (365 and 523 in 2,747 minutes): still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `33496099b` on `part-upgrades`. Queued: black plane at the start, phone lag, `SkinShadow` error, the open list's rest.

## KNOWLEDGE UPDATED
- On the branch: plan, economy, saving and telemetry pages. Checker OK.

## POINTERS
- `src/shared/PartUpgrades.luau`, `HangarService:upgrade/useWanted/buyUpgrade`, `FlightService:derive`, `tests/unit/PartUpgrades.spec.luau`.
