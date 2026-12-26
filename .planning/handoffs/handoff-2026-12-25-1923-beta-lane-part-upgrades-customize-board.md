# HANDOFF: 2026-12-25: part upgrades step 3 built and played (Customize, Unfold, Quick build); next step 4, shop and level-up

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=src/client,src/shared,tests,docs
**Time:** 2026-12-25 19:23 -05:00

★ START HERE: build step 4 of [the plan](../../docs/plan/PART-UPGRADES-PLAN.md) in `D:/FlyFightPaper-upgrades` (branch `part-upgrades`): shop Parts page, level-up backpack with the token, starter pack, "Next" lines, every sentence that says you buy a plane part. Done = no screen offers a plane part for Paper, Robux or a level, and each new screen is pressed through on PC and phone size in FFP Test's Studio, like [shop](../upgrade-screens/2-shop.jpg) and [level-up](../upgrade-screens/3-level-up.jpg).

> Read on demand: AGENTS.md; the plan; [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md).

## STATE
- Branch `part-upgrades` at `85170b056`, backed up on GitHub (`git log -1 --format=%s origin/part-upgrades`). main has only words since 2509.
- Tests on the branch: 1,251 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades WIDE=300 python tools/run_tests.py`.
- FFP Test is open in Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea` while that window lives, process 41548) with the branch's code in it, **not saved, not published**. No Play running, DevMute cleared.
- Public game live on **2509**, untouched.
- Cost since the last checkpoint: no agents, no Codex, no uploads; five short muted Plays.

## NEXT ACTION + PLAN
1. Step 4: `ShopScreen`, `LevelBar`, `ProfileCard`, `UnlockMoment`, `FoldCam`, `MatchNotices`, `PartBuyNote`, `tools/art/product_icons.py`, `tools/make_products.py`. The pit stop's Customize is the same board and already works at the desk.
2. Step 5: the four condition models of one plane, his yes, a real slow phone. Then 6 (slow phone, whole play-through) and 7 (he plays FFP Test).
- Alan's go, each: the two new Robux products, taking the 20 part products off sale, uploading models, bot matches, saving or publishing FFP Test, the public game, a Play while he is at the PC.

## DECISIONS & WHY
- The button shows what the upgrade adds to *this* plane as the clipboard counts, so the same upgrade can read +5 or +6; a fixed number would sometimes be wrong.
- A second fast press does nothing for one second: the first version opened the Robux note the moment the last token was used.
- Quick build never picks a plane weak in health, speed or turning, so "Speed" gives 102 health and 140 speed, not the 45-health glass plane.
- Tokens count from the player's real level, not the Dev menu's "every part".

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories fewest-steps-to-any-goal, click-check-like-a-player, text-fits-its-box, new-amounts-go-on-the-card-as-it-is, first-sixty-seconds.

## CARRY NOTES / GOTCHAS
- Not yet seen: the token plate moving (needs a finished match), the practice buy of a token on screen (tests cover it), Unfold for Paper, a part bought in the old shop, the Range.
- The Quick build row laps over the turntable's front edge; the picture has it clear below.
- On the notched phone size the click tool lands 59 points left of what it is told: add 59 to x. `instance_path` clicks and PC size are right.
- Pushing: list what differs first (`git diff --name-only main` plus new files); new ModuleScripts must exist before `studio_push.py`.
- The hidden PC version can't pack today's game (its settings-page rule is out of date); the Steam lane's to mend.
- Copies of never-committed pictures sit in the branch folder so the docs check passes: do not commit them.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `85170b056` on `part-upgrades`. Queued: black plane at the start, phone lag, `SkinShadow` error, the open list's rest.

## KNOWLEDGE UPDATED
- On the branch: planes and hangar page, plan step 3. Checker OK.

## POINTERS
- `HangarParts.upgradeFoot`, `HangarPartsBoard.footer`, `Hangar.drawBoard`, `PartBuyNote.token/unfold`, `src/shared/QuickBuild.luau`, `src/client/TokenBadge.luau`.
