# HANDOFF — 2026-12-19 — Beta lane: the new shop, its weekly deals and the gift note are built; next, boosts that wait until you use them

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/ShopScreen.luau, src/client/PaperPieces.luau, src/client/Deals.luau, src/shared/DealRules.luau, src/server/WeeklyDeals.luau, src/server/CommerceService.luau, config/commerce.json, assets/ui/shopdeals, tools, docs
**Time:** 2026-12-19 17:50 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Before that, Alan's word: a boost you get is **kept, and you choose when it
starts**, in a place where you can find your boosts. Opening action: write him the short how-it-works note **in plain words** (where
the boosts are kept, how one is used, what happens to time already running, whether bought boosts wait too). Done when he has said yes
to it; no code before that. Then build it, play it, show him.

> Read on demand: AGENTS.md → this file → [his words on boosts](../../docs/decisions/2026-12-19-boosts-wait-until-you-use-them.md) →
> [economy and shop](../../docs/systems/economy-and-shop.md). Skills: player-psychology, then design-theory for the screen. Memories:
> plan-before-building-features, idea-in-words-before-concepts, load-first-reuse-art, weapons-need-no-explaining, count-everything-in-beta.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `f186804a5` (another session's); pushed by the hook. `git log --oneline -3`.
- Tests: **1,057 passed, 1 failed, 69 suites**, in a Studio Play at about 17:40. The failure was `FittedMotion.spec` (the UFO's hull), another
  session's work, half done then and committed since as `f186804a5`; not re-run after it. [How to run](../../docs/workshop/testing.md).
- **First Fold** is open in Edit, Rojo connected, `DevMute`, `DevGiftSelf` and the device simulator off.
- **Saved is not published.** `python tools/place_versions.py`: Studio saves First Fold by itself about every 4 minutes (last 17:42); **live is
  version 2225, published 2026-12-19 at 04:28**. So the 16:02 change was a save, not a publish, and testers still have the Customize that
  breaks when opened a second time. `ServerStorage.ClaudePreview` and `ClaudeShowroomPreview` are still in the window and in those saves.
- Cost: one Sonnet reviewer (147,000 tokens), two Codex pictures (40,000, not used), about ten muted Plays, about an hour. Context near 65%.

## NEXT ACTION + PLAN
1. **Boosts** (START HERE; [roadmap 31](../../docs/plan/BETA-ROADMAP.md)).
2. **His two answers on the shop, asked twice, not given** ("Looks good" was his opinion, not a go). Ask once more before any publish:
   - upload the shop's nine pictures (`assets/ui/shopdeals/ready/*.png`), then put their numbers in `UIAssets.shopdeals`;
   - make the seven "Weekly deal" products (749 / 449 / 149 / 39 skins, 339 / 109 / 39 trails), hidden from the game page, then their numbers and `enabled` in
     `config/commerce.json`. They need a picture each: `tools/make_products.py` expects `assets/ui/products/deal_<kind>_<rarity>.png`, not made yet.
3. **Item 27:** the new-player run and his four looks. **Item 28:** preview folders out, his publish, servers restarted, the live test.
4. Frame rate with 12 planes: first thing on another day.
- **Hard stop: no publish before the nine pictures are uploaded.** Only Alan's PC has them; everybody else would see an empty shop.
- **Stop rule:** the shop and the gift note are closed unless he raises something.

**Holds, his explicit go each:** uploads, place saves by hand, publish, the live testers' list, the shop's prices and any new Robux product, taking the
screen beyond check Plays, new mechanics or numbers he hasn't asked for. **Never press a Robux button, a Studio practice buy included.** Codex only for
pictures and big visual work unless he asks.

## DECISIONS & WHY
- **Seven deal products, made once**, not 70 and not weekly: a Roblox product has one price, so one for each kind and rarity; the look pressed is saved
  (`pick:<user>` in the owners' data store) before Roblox's box opens, because the receipt names only the product.
- **The numbers pick the week:** fewest owners first, the best seller takes its own place, three weeks' rest. The first server of a week saves the eight.
- **A deal receipt whose look isn't known waits**; it is never granted as something else or swallowed.
- **Deals stay hidden from players until their products exist;** Featured then shows the week's looks at the usual price.
- **Papers are laid from pieces by hand** (`PaperPieces` `torn`): Roblox's nine-slice loses the far edges of a piece cut from a bigger picture.
- A discount that follows sales is not built: each other price needs seven more products.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; words and papers fit, checked on screenshots; commits by exact path (other sessions commit here too; `docs/plan/STEAM-SHOP-PLAN.md` has
  the Steam lane's uncommitted edits).

## CARRY NOTES / GOTCHAS
- **How boosts work today:** every source ends in `boostIntent` (`ProfileService` `_effect`), which adds seconds to `xpSeconds` / `paperSeconds`;
  `src/shared/BoostClock.luau` counts them down while the player is in the game. Sources: daily gift, Treasure Map and its wheel, starter pack, friend gifts, the shop.
  With a "2x forever" pass a boost prize pays Paper instead ([why](../../docs/decisions/2026-11-25-pass-owners-get-paper-for-boost-prizes.md)).
- Kept boosts are a new field in the save: the save's number goes from 24 to 25, with a step for old saves (`ProfileSchema`), and servers restarted at the publish.
- **Not tested:** a real or practice buy of a deal, a gift sent through the new note, a real phone. Alan's account sees lower Robux prices (80 for the 99 pack).
- The Steam version's pack swaps our `ShopScreen` by a pattern (`-- api = { buy(key), back() }` to the end) and edits the line that starts `CommerceService`; keep both.
- The nine pictures sit in Studio's own folder (`content/textures/ffpshop1`); a Studio update wipes them.
- Look at other weeks: Dev > Rewards > Next week (shop deals). Gift to yourself: workspace `DevGiftSelf`.

## WHAT SHIPPED / OTHER QUEUED
- `05936a7e1` The new shop: one sheet of paper in a wooden frame, six tabs, live planes, and eight weekly deals
- `5a520bdd7` Gift a friend and the Paper jar's question on the shop's own papers; boosts on the pre-beta list
- this handoff's commit: the place-versions tool, the saved/published correction, STATE, LATEST
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Decisions: the shop list and its yes; boosts wait until you use them (new). Systems: economy and shop (the shop screen, its code). Roadmap 30, 31. Lessons: five
  (nine-slice, the Steam folder first, Studio-only pictures, never click Robux, Studio saves by itself). Tools page. STATE. Checker: docs OK.

## POINTERS
- Pictures: `.planning/roblox-shop/`. Code: `ShopScreen.luau` (pages, gift note), `WeeklyDeals.luau`, `DealRules.luau`, `BoostClock.luau`, `ProfileService.luau` (`boostIntent`).

## AAR
- Planned: the idea in words, the build, his look. Actual: those, plus the deals, the gift note and the jar's question.
- Went wrong: I clicked a deal's green Robux button to test it, against his standing rule; it was blocked and nothing was bought. I told him "nothing saved" when
  Studio had been saving by itself. I ordered two pictures from Codex before looking in the Steam folder, which already had them.
- Differently: run `place_versions.py` before saying what is saved or live; look in `D:\FlyFightSteam\looks` before ordering shop or menu art.
- Cost check: fair for a whole screen with its buying; the reviewer's 147,000 tokens bought two small fixes, so smaller pictures next time.
