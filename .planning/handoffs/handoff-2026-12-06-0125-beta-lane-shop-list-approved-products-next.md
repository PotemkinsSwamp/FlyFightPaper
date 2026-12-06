# HANDOFF — 2026-12-06 — Shop list approved, prices in the game, 88 buy-box pictures OK'd; next: make the products

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=docs/plan/SHOP-LIVE-PLAN.md, src/shared/CommerceRules.luau, config/looks.json, config/commerce.json, tools/art/product_icons.py, assets/ui/products, assets/ui/parts
**Time:** 2026-12-06 01:25 -05:00

★ START HERE: Goal: release a public beta that can reach Roblox's charts; bar now **shop live** ([plan](../../docs/plan/SHOP-LIVE-PLAN.md)). First step: make ONE test developer product on the game Alan publishes to now (universe 10771424231) through Open Cloud with its OK'd picture, and read it back; done when it exists with name, price and picture (or Alan knows exactly which key permission to add). Then all of them.

> Read on demand: CLAUDE.md → AGENTS.md → this file → the [shop live plan](../../docs/plan/SHOP-LIVE-PLAN.md) and its [decision](../../docs/decisions/2026-12-06-shop-live-prices-and-beta-account.md). Memories: prices-need-other-games-first, assembled-preview-before-upload, look-at-textures-before-upload, visual-qa-before-showing, play-runs-to-check-are-authorized, mute-studio-tests, rbx skill `rbx-open-cloud-usage` (Studio MCP).

## STATE (verify before acting)
- HEAD `751728088` (main) + this handoff's commit, pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests **868/868** in Play after the price changes (2026-12-06). Re-run: Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-3a39-4556-a7cb-f2fedc562169` in Edit; every changed script pushed (`tools/studio_push.py`, target as a Luau path like `game.ReplicatedStorage.FlyFightPaper.Shared.CommerceRules`); DevMute cleared. Place NOT saved since v1488 (scripts only changed; save is Alan's go). Another Studio ("Chum-a-Chum") is Alan's other project: never touch it.
- Cost this session: 2 page-reading subagents (Roblox Plus, asset privacy; ~27k + ~29k), 1 Sonnet visual reviewer (~124k), 5 Codex picture jobs (Alan's ChatGPT plan), 4 muted Play runs (tests, card stills, two TV recordings); primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. **Products on Roblox** (348 developer products + 2 passes, list and prices in the plan; pictures `assets/ui/products/<key>.png`, `PICTURE` mapping in `tools/art/product_icons.py` `picture_for`). One test product first; then a script that makes all, writes `roblox_product_id` into `config/commerce.json`. Skip products (215, "Part + skip N levels") reuse their part's picture. Nothing on sale until Alan says "live" (`mode`/`live_sales_authorized` stay off).
2. **Shop shows Roblox's price per player** (`MarketplaceService:GetProductInfoAsync`; Plus, countries, price tests). Today it shows the config number.
3. **Purchase record**: every Robux buy saves item, Robux actually paid (receipt), date; readable from outside (data store) for the full-game carry-over and a possible Paper payback after a price drop. Today the save keeps only receipt ids.
4. **Buying safety check**: rbx `process-receipt-misuse` skill + a Codex second opinion (read-only review is fine; Codex code jobs still broken).
5. **14 emote pictures**: a close-up of a plain avatar (never Alan's) at each emote's moment, with props, drawn by Codex like the parts; preview + independent review before Alan.
6. **Boosters (all three) redone before the beta**: new concepts with Alan first, then models; their pictures/products are replaced after.
- Then fair progression, then going public. HOLDS (Alan's go each): new mechanics or numbers; uploads beyond the OK'd 88 pictures (emote pictures, booster redo); place saves; publish; going public; taking the screen while he's at the PC; switching sales live.

## DECISIONS & WHY (this session)
- All in the [decision note](../../docs/decisions/2026-12-06-shop-live-prices-and-beta-account.md): part cap 799 at your level; passes kept (2x XP matters with prestige); Golden Star skin 80/20 at 539; trail chests 45/99/179/399; purchase record contents; beta = today's game on Alan's account (an "another account" detour was dropped the same day); boosters before the beta.
- Plus needs no pricing: Roblox pays the 10-20% difference, we earn full price.
- My calls: icons are the torn cream square + mint circle (shop's own look); looks are their fold-cam prints cut square (Comic Book and Thunderstorm recomposed so POW/ZAP and the bolt show); plates "2x", "Skin", "Trail" and pack amounts tell look-alikes apart; Dragon Embers/Folded Petals get no picture (no product); parts drawn in blue-team colours.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every picture; player-psychology before offers; prices-need-other-games-first; visual-qa-before-showing.

## CARRY NOTES / GOTCHAS
- `video_capture` stops at 30 s; the Emotes page's stills/TV show the player's own avatar ([lessons](../../docs/workshop/lessons.md), "Product pictures for the buy box").
- Codex picture outputs land in `%USERPROFILE%\.codex\generated_images\<session id>\` (copy by hand).
- Daily gift pops up on joining Play: close it (`DailyGiftScreen.Cover.Sheet.Close`) before driving menus.
- Swift Fold and Racing Fold pictures look alike (their models do too): left as is.
- Paper prices of trail chests have the same gap as their Robux prices had: for the fair-progression step.

## WHAT SHIPPED / OTHER QUEUED
- fb7089db3 Shop live plan: every product, price, comparison and picture, for Alan's OK
- 0e3da2760 Shop live: Alan's price calls (parts cap 799, Golden Star, trail chests) and the beta on another account
- e859b4b57 Parts cost at most 799 at your level; Golden Star only Legendaries and Mythicals; trail chests cheaper
- 841ab1ca0 Product pictures for Roblox's buy box: 88 of 102 (looks, parts, chests, packs, boosts, passes)
- 16abc0c74 Product pictures: Skin/Trail plates on chests, amounts on Paper packs
- c1fba09c4 Alan OK'd the 88 product pictures; boosters redone before the beta
- f513a3ebe Beta stays on Alan's own game; all three boosters get new concepts before the beta
- 751728088 Decision index: beta on Alan's own game
- (70e9f6c46, 1ba790772 Lab map: the second-map side session's, not this lane's.)
- Queued after the beta: weapon mastery, level rewards, emote earning (unchanged).

## KNOWLEDGE UPDATED
- New: SHOP-LIVE-PLAN.md (the list), decision 2026-12-06 + README line; BETA-ROADMAP "Prices that work" links the plan; economy-and-shop.md chest table (Robux skin/trail, new odds) and Robux-vs-Paper sentence; SHOP-PRICES-PLAN.md cap note; tools.md `product_icons.py`; lessons.md "Product pictures for the buy box"; STATE.md top rewritten. Checker: OK.

## POINTERS
- `docs/plan/SHOP-LIVE-PLAN.md`; `tools/art/product_icons.py`; `.planning/products/` (sheet, part briefs and Codex sheets, emote recordings); `src/server/CommerceService.luau`; `src/shared/CommerceRules.luau`; `config/commerce.json`.
