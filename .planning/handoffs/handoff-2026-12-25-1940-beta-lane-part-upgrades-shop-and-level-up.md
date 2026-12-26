# HANDOFF: 2026-12-25: part upgrades step 4 built and pressed through (shop, level-up, starter pack); next step 5, the looks

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=src/client,src/shared,tools,tests,docs
**Time:** 2026-12-25 19:40 -05:00

★ START HERE: build step 5 of [the plan](../../docs/plan/PART-UPGRADES-PLAN.md) in `D:/FlyFightPaper-upgrades` (branch `part-upgrades`): the condition looks for ONE plane's four parts, as bent copies of today's models made in Blender. Done = Alan has seen Crumpled, Creased, Crisp and Mint side by side on the whole plane and said yes, before any upload and before the other 20 parts.

> Read on demand: AGENTS.md; the plan; [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md); look target `.planning/part-materials/crumpled-softer.png`.

## STATE
- Branch `part-upgrades` at `4e1c8330e`, backed up on GitHub (`git log -1 --format=%s origin/part-upgrades`). main has only words since 2509.
- Tests on the branch: 1,252 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades WIDE=300 python tools/run_tests.py`.
- FFP Test is open in Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea` while that window lives, process 41548) with the branch's code in it, **not saved, not published**. No Play running, DevMute cleared.
- Public game live on **2509**, untouched.
- Cost since the last checkpoint: no agents, no Codex, no uploads; a few short muted Plays.

## NEXT ACTION + PLAN
1. Step 5 as above. Same piece count, same picture maps, outline straight; frame rate decides every choice.
2. Then a real slow phone, step 6 (whole play-through, new and old player, PC and phone), step 7 (he plays FFP Test).
- Alan's go, each: uploading models or the three product pictures, the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words on Roblox, bot matches, saving or publishing FFP Test, the public game, a Play while he is at the PC.

## DECISIONS & WHY
- The screens' waiting step now hides only the background's picture, never the background's own switch: "Use it" on the level-up card opened the Hangar as bare cork, because the wait switched the cork back on over the room. The public game (2509) has the same code; there it needs a Hangar opened before its pictures are in.
- The token card is the first in the backpack and "Use it" opens Customize on the first part of your plane that can still take one.
- Any bought token ends the new-player starter offer, as every first purchase already does. Kept, not a new rule.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, no-meshy-blender-only, match-the-approved-concept, look-at-textures-before-upload, touch-up-before-showing.

## CARRY NOTES / GOTCHAS
- Built but not yet seen: the Classic Tail's new angle on its shop card, the "Done" card at Mint, a gun card with both a Paper and a Robux button, "Next:" near the top level, the level-up card on a phone, the token plate moving (needs a finished match), Unfold for Paper, a part bought in the old shop, the Range.
- The shop's part pictures are smaller in their cards than in the approved picture, and the level-up card has no Crumpled to Creased wings yet: both belong with step 5's models.
- On the notched phone size the click tool lands 59 points left: add 59 to x, for `instance_path` clicks too (a Shop press there opened Chests).
- Never press a Robux button in a test: fire `buyUpgrade` instead (practice only while the product ids are empty).
- The full product-picture run fails in the branch folder (one never-committed skin picture is missing there); draw single ones.
- Copies of never-committed pictures sit in the branch folder so the docs check passes: do not commit them.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `4e1c8330e` on `part-upgrades`. Queued: the cork fix for the public game with its next update, black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: economy and shop page, menus and HUD page, plan step 4. Checker OK.

## POINTERS
- On the branch: `.planning/part-upgrades/shop-picture-vs-game.jpg`, `level-up-picture-vs-game.jpg`, `product-pictures.jpg`; `ShopScreen`, `UnlockMoment`, `MatchNotices.unlock`, `PartBuyNote.upgrade`, `PartUpgrades.gain/first`, `PaperUI.screen`.
