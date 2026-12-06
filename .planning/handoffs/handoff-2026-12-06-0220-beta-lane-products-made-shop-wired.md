# HANDOFF — 2026-12-06 — 334 products + 2 passes on Roblox (off sale), shop wired to them, purchase record and safety check done

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=tools/make_products.py, config/commerce.json, src/shared/CommerceRules.luau, src/shared/RobuxPrices.luau, src/server/CommerceService.luau, src/server/ProfileService.luau, src/shared/ProfileSchema.luau, src/client (shop screens), tests/unit
**Time:** 2026-12-06 02:20 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; bar now **shop live** ([plan](../../docs/plan/SHOP-LIVE-PLAN.md)). Next: the **14 emote pictures** (a close-up of a plain avatar, never Alan's, at each emote's moment with its props, drawn by Codex like the parts); done when Alan has OK'd a preview sheet. Then make their 14 products with `tools/make_products.py`.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [shop live plan](../../docs/plan/SHOP-LIVE-PLAN.md) and [today's decision](../../docs/decisions/2026-12-06-streak-save-products-and-live-prices.md). Memories: assembled-preview-before-upload, look-at-textures-before-upload, visual-qa-before-showing, emote-pipeline-side-sessions, no-video-of-alan, codex-code-jobs-broken-new-pc, play-runs-to-check-are-authorized, mute-studio-tests. Lessons: "Making the shop's products on Roblox (2026-12-06)", "Product pictures for the buy box".

## STATE (verify before acting)
- HEAD `805b71c25` + this handoff's commit (main), pushed by the commit hook (`github: pushed`). `git rev-parse --short HEAD`.
- Tests **871/871** in Play (muted). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-3a39-4556-a7cb-f2fedc562169` in Edit, every changed script pushed (`tools/studio_push.py`; new scripts need the ModuleScript made first in Edit). DevMute cleared. Place NOT saved since v1488 (scripts only; save is Alan's go). "Chum-a-Chum" Studio is Alan's other project: never touch.
- On Roblox (universe 10771424231): 334 developer products + 2 passes, all off sale; pictures were "Pending/InReview", none rejected at 02:00. Check: `REQUESTS_CA_BUNDLE=<certifi+Norton bundle> python tools/make_products.py --list` (bundle recipe in lessons).
- Cost this session: Opus main only, ~50 min; 1 Codex review agent (33k tokens; Codex could not read files: no result); ~9 muted Play runs; primary context ~40% at handoff.

## NEXT ACTION + PLAN
1. **14 emote pictures** → preview sheet + independent visual review → Alan's OK → upload by making the 14 emote products (`make_products.py` skips rows without a picture; add the pictures to `assets/ui/products/emote_<Id>.png`, then run it) → write their ids into `config/commerce.json` (as done for the rest) and rerun tests.
2. **7 streak-save products** (Alan's OK today): 25 R$ a day, 1-7 days; one new picture (preview first); then the server's paid save (`ProfileService` `giftOutcome` returns `robux_needed` today) prompts and grants through receipts.
3. **Live screens show the number** (Alan's OK today): starter pack's crossed-out price (`worth.Visible` in `ShopScreen`) and chest buttons' "View" / "Robux" labels (`HangarChests.purchaseLabel`, `ShopScreen` `buy(... "View")`) show `RobuxPrices` numbers when live.
4. **Boosters (all three) redone before the beta**: new concepts with Alan first.
- Then fair progression, then going public. HOLDS (Alan's go each): new mechanics or numbers; uploads beyond the OK'd pictures (emotes, streak-save picture, booster redo); place saves; publish (Alan does it); going public; switching sales live; taking the screen while he's at the PC.

## DECISIONS & WHY (this session)
- Alan: streak saves get their 7 products; live screens show the real number ([decision](../../docs/decisions/2026-12-06-streak-save-products-and-live-prices.md)).
- Products made with the `ROBLOX_API` key (Alan added developer-product read/write; game-pass was on), not Studio's Open Cloud link (it refuses project-folder pictures; 350 calls through it cost far more).
- My calls (renamable on Roblox any time): looks "X Skin" / "X Trail"; chests "... (Skin)" / "(Trail)"; gifts "Gift: ..."; "Double This Match (1)"-(11) (Roblox needs unique names); skips "Part + skip N levels", the 10th "10+" when a part is more than 10 levels away; `isManagedPricingEnabled` off (prices are Alan's).
- Skips live in `config/commerce.json` as each part's `skip_product_ids` (index = levels away), not 215 new offers; every skip id maps to its part's offer, so its receipt grants the part.
- Exact looks prompt for Robux again: `CommerceService:prompt` still said "retired" from before the 2026-12-05 decision.
- Purchase record = the receipt's saved value, one string `"key,robux,unix"` (the save's entry cap counts table fields); passes need none (`boosts.permanentXP/Paper`). `Schema.copy` now counts plain strings at real JSON size (the ×6 worst case made even 770 real receipts overflow).
- Buy box shuts at 990 receipts (`receipt_cap`) so paid buys in flight still save.
- An older server can't read a record string; fine because nothing sells before this code is published.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every picture; visual-qa-before-showing; assembled-preview-before-upload; look-at-textures-before-upload; no-video-of-alan; codex-code-jobs-broken-new-pc (now also reviews).

## CARRY NOTES / GOTCHAS
- `make_products.py` needs `REQUESTS_CA_BUNDLE` (Norton re-signs HTTPS; lessons). It reuses a name already on Roblox, so reruns are safe; a renamed product would be made again: rename on Roblox and in the script together.
- Off-sale products give the game no price (`GetProductInfoAsync`/`GetDeveloperProductsAsync`), so per-player prices can only be seen once live.
- Edit-mode `execute_luau` caches `require`: clone a module beside itself to test fresh code (cost me one false alarm).
- `ShopScreen`'s `PRICE` table and `CommerceRules.partRobux` are still the approved-price sources; `make_products.py` copies the part rule (Studio check before a rerun).
- The 2026-12-05 hangar decision still says Cardboard Gunship 999/level 20 (old numbers; facts now in the plan).
- The uncommitted `tools/art/skin_sheets.py` change and `.planning/second-map/...` belong to the skins/second-map side sessions: not this lane's.

## WHAT SHIPPED / OTHER QUEUED
- 41ea24f92 First Roblox product made: 1,500 Paper, off sale, with its picture
- b07bd8fad All 334 shop products and both passes made on Roblox, off sale
- 346f1799f The game knows every product's Roblox number; skips pick the right product; exact looks buyable
- f92ff5e57 Every Robux price on screen is the one Roblox gives that player
- 784509946 Every Robux buy saves what was bought, the Robux paid and when
- 67faac4f1 Buying safety check passes; the buy box shuts before a save's receipt limit
- 805b71c25 Alan: streak saves get their 7 products; live screens show the real price
- (Other lanes' commits in between: second map, skins.) Queued after the beta: weapon mastery, level rewards, emote earning.

## KNOWLEDGE UPDATED
- SHOP-LIVE-PLAN steps 2-5 marked done with facts; economy-and-shop.md "Where it stands" (products, skips, looks, `RobuxPrices`) + Code row; saving.md purchase record + size check + cap; tools.md `make_products.py`; lessons.md new section "Making the shop's products on Roblox" + Codex still broken for reviews; decision 2026-12-06 streak saves + README line; STATE.md top rewritten; memory codex-code-jobs-broken-new-pc widened. Checker: OK (342 pages).

## POINTERS
- `tools/make_products.py`; `.planning/products/roblox-ids.json`; `src/shared/RobuxPrices.luau`; `src/server/CommerceService.luau` (`prompt`, `_processReceipt`); `src/shared/ProfileSchema.luau` (`Schema.purchase`, `jsonBytes`); `tests/unit/RobuxPrices.spec.luau`; `.planning/products/` (sheets, emote recordings).
