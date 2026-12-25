# HANDOFF: 2026-12-25: every part free and upgraded: planned, agreed, building starts on its own branch

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=docs/plan,docs/decisions,.planning/upgrade-screens,.planning/part-upgrades,state
**Time:** 2026-12-25 18:18 -05:00

★ START HERE: build step 1 of [the plan](../../docs/plan/PART-UPGRADES-PLAN.md) (rules and saving) in `D:/FlyFightPaper-upgrades`, branch `part-upgrades`. Done = the plan's table is in `config/catalog.json`, tokens, upgrades, Unfold and old buyers are saved and tested, and the whole test run is as green as main's (1,238 passed, 1 known failure).

> Read on demand: AGENTS.md; the plan; [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md).

## STATE
- main: the commit before this file; only words, pictures and simulator scripts since the last checkpoint. No game code changed, nothing uploaded, no Play run.
- Public game live on **2509** (`python tools/place_versions.py`). FFP Test is place 134748327517583, its own save data; its Studio window is not open.
- Tests on the branch: `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades WIDE=300 python tools/run_tests.py`.
- The branch's working copy was still being filled when this was written: `git -C D:/FlyFightPaper-upgrades status -sb`.
- Cost since the last checkpoint: 10 Codex picture runs (his ChatGPT plan), about 25 minutes of simulator time, no agents.

## NEXT ACTION + PLAN
1. Rules and saving. 2. Flying. 3. Customize, Unfold, Quick build. 4. Shop, level-up, pit stop, starter pack, words. 5. The looks, one plane first, then a real slow phone. 6. Play-through. 7. Alan plays FFP Test.
- Alan's go, each: the two new Robux products, taking the 20 part products off sale, uploading models, bot matches, saving or publishing FFP Test, the public game, a Play while he is at the PC. Never press a Robux button.

## DECISIONS & WHY
- The catalog will hold the un-upgraded numbers, upgrades only add: no offsets in the game's code.
- An un-upgraded starter is exactly today's starter, so the tuned first match does not change. Mint wins 54 to 55 of 100 against none.
- Free tokens are not saved: they are your level. Saved: upgrades a part, tokens bought, Unfolds done, and which parts were bought before (Mint, never unfolded away).
- Plane parts become free in the catalog (price 0, level 1), so `Catalog:owns` needs no new rule.
- Bent copies, not pictures: 30 skins x 83 pieces would each need their own wrinkled picture. Frame rate wins every tie (his word).
- A separate branch, so a fix for the public game never carries half of this along.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories built-work-goes-in-his-game, no-quality-cuts-for-fps, nerf-by-behaviour-on-theme, click-check-like-a-player, say-when-a-checkpoint-is-written.

## CARRY NOTES / GOTCHAS
- `tools/push_github.py` copies only main: the branch is on this PC only until it learns to push it.
- `ServerScriptService.EarnaldoTracker` lives only in the public place: never copy it here, never "Publish As" over the public place.
- The concept pictures' wrinkles are stronger than the version he called fine; the game follows `.planning/part-materials/crumpled-softer.png`.
- 197 of 5,184 last upgrades hit the speed limit: grey button, no token taken.
- Rams on 2509 against the numbers before (bots folded people 365, people folded bots 523, in 2,747 minutes): still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `e700ba292` to `87f3bce9e` on main: the rulings, the pictures, the plan. Queued: black plane at the start, phone lag, `SkinShadow` error, the open list's rest.

## KNOWLEDGE UPDATED
- New: the plan page, the decision page; HOME and STATE. Checker OK.

## POINTERS
- `.planning/upgrade-screens/`, `.planning/part-upgrades/*.py` (simulator with upgrades: `py -3.11 .planning/part-upgrades/chosen_numbers_sim.py`), `Catalog:deriveStats`, `ProfileSchema`, `Aircraft.build`.
