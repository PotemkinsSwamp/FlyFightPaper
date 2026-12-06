# HANDOFF — 2026-12-06 — 14 emote pictures OK'd and their products made (off sale); live price labels in; next the streak-save picture

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=assets/ui/emotes/pictures, assets/ui/products, tools/art/product_icons.py, config/commerce.json, config/emotes.json, src/client/ShopScreen.luau, src/client/HangarChests.luau, tests/unit/Commerce.spec.luau
**Time:** 2026-12-06 03:00 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; bar now **shop live** ([plan](../../docs/plan/SHOP-LIVE-PLAN.md)). Next: the **streak-save picture** (Alan's pick: a kid-made paper chain of coloured links, one broken link mended with tape, on the mint circle with a "1 day"..."7 days" plate); done when Alan has OK'd a preview (after one independent review). Then make the 7 streak-save products and wire the server's paid save.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [shop live plan](../../docs/plan/SHOP-LIVE-PLAN.md) and [today's decision](../../docs/decisions/2026-12-06-emote-products-trick-shot-and-streak-chain.md). Memories: assembled-preview-before-upload, visual-qa-before-showing, look-at-textures-before-upload, codex-code-jobs-broken-new-pc, play-runs-to-check-are-authorized, mute-studio-tests. Lessons: "Product pictures for the buy box", "Making the shop's products on Roblox".

## STATE (verify before acting)
- HEAD `ad23d6306` + this handoff's commit (main), pushed by the commit hook. `git rev-parse --short HEAD`.
- Tests **871/871** in Play (muted). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `9b4b0b34-3a39-4556-a7cb-f2fedc562169` in Edit, DevMute cleared; every changed script pushed (`tools/studio_push.py`; a dotted name needs `unit["Commerce.spec"]`). Place NOT saved since v1488 (Alan's go). "Chum-a-Chum" Studio is Alan's other project: never touch.
- On Roblox (universe 10771424231): 348 products + 2 passes, all off sale (334 + the 14 emotes). The skins lane is making look products in parallel (its own handoff).
- **Working tree carries the skins lane's uncommitted edits** in `config/commerce.json`, `config/looks.json`, `src/generated/{Commerce,Looks,SkinMotion,SkinPictures}.luau`, `.planning/products/roblox-ids.json`, `.planning/first-minutes/fold-cards/cards.py`: not this lane's; never commit or restore them.
- Cost this session: ~45 min; Codex ~600,000 tokens (26 picture jobs: 14 first, 11 fixes, Nap's Z's; Alan's ChatGPT plan); 2 Opus review agents (145k + 149k); ~9 muted Play runs; primary context ~48% at handoff.

## NEXT ACTION + PLAN
1. **Streak-save picture**: Codex draws the paper chain (style refs as for the emotes: `.planning/products/parts/style-weapons.png`, `sheet-chest.png`), framed by `tools/art/product_icons.py` with `two_x(..., "N day(s)")`; one independent review; Alan's OK. Done = his OK on a preview at buy-box size.
2. **7 streak-save products** (25 R$ a missed day, 1-7 days; not yet in `config/commerce.json` or `make_products.py`'s list): add their rows, make them off sale (`make_products.py`, needs `REQUESTS_CA_BUNDLE`), wire ids; then the server's paid save (`ProfileService` `giftOutcome` returns `robux_needed` today) prompts and grants through receipts; tests + Play check.
3. **Boosters (all three) redone before the beta**: new concepts with Alan first.
- Then fair progression, then going public. HOLDS (Alan's go each): new mechanics or numbers; uploads beyond OK'd pictures (the streak picture, booster redo); place saves; publish (Alan does it); going public; switching sales live; taking the screen while he's at the PC.
- Review stop rule: one independent review per new picture; fix real faults, then show Alan with the leftover trade-offs listed first (no third round).

## DECISIONS & WHY (this session)
- Alan: emote pictures OK'd; one Roblox product per item stays (he asked why 334 when Voxel War shows "no listings": developer products are never listed on the game page, only passes); Skeet Shoot → **Trick Shot** in game and on Roblox (filter hid "skeet"; id stays `SkeetShoot`); streak picture = taped paper chain ([decision](../../docs/decisions/2026-12-06-emote-products-trick-shot-and-streak-chain.md)).
- Emote pictures: a plain blocky avatar (fresh `HumanoidDescription`, tan skin, red shirt, blue trousers) captured mid-emote, drawn by Codex; faces may show the emote's mood in the picture (sad, asleep, sulking) though in-game faces can't: the reviewer found smiling sad emotes unreadable. Small crayon action lines allowed (loop, arc, swirl, impact).
- Books under the kids follow the game: teal for 1st-place emotes, red for runner-ups.
- Emote figures are sized to sit inside the mint circle (`inside()` in `product_icons.py`, reach 0.39), like the plane parts.
- Live price labels: `HangarChests.purchaseLabel` now returns the price text when live too; the starter pack's crossed-out worth always shows (Alan's OK, 2026-12-06 decision).
- Leftover trade-offs Alan saw and accepted: A+ writing and So Close's frown blur at the smallest size; Fold It Up's fold is a small corner; Magician's swirl is faint; Next One's sheet could read as an envelope; Skeet Shoot's kid is the smallest.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory skill on every picture; visual-qa-before-showing; assembled-preview-before-upload; look-at-textures-before-upload; no-video-of-alan; codex-code-jobs-broken-new-pc (Codex pictures work; code jobs and reviews don't).

## CARRY NOTES / GOTCHAS
- `product_icons.py` needs `python -X utf8` (a config read fails in the Windows code page otherwise).
- Rejected streak-picture tries (three calendar day cards, one taped day + crayon) read too abstract at buy-box size; scratch only.
- The skins lane's look products land in the same files: stage only your own rows (lessons.md, "Two lanes writing `config/commerce.json`").
- Off-sale products give the game no price; per-player prices show only once live.

## WHAT SHIPPED / OTHER QUEUED
- 871122826 Live shop shows Roblox's price on the starter pack and chest buttons
- 989ede77a Emote product pictures drawn: a plain avatar at each emote's moment (not uploaded)
- d0f5f3535 Emote pictures redrawn after review: moods, bigger props, kept inside the circle (not uploaded)
- 652f6ae9c Nap's picture gets its sleep Z's back
- 0764d873b Skeet Shoot's picture: faint haze around the band removed
- ad23d6306 The 14 emote products are on Roblox (off sale) and the game knows them; Skeet Shoot is now Trick Shot
- (Skins lane's commits in between are theirs.) Queued after the beta: weapon mastery, level rewards, emote earning.

## KNOWLEDGE UPDATED
- Decision note 2026-12-06 emote products / Trick Shot / streak chain + README line; 2026-12-06 streak-save decision status updated; SHOP-LIVE-PLAN steps 1-2 (emotes made, streak picture pick); economy-and-shop.md (live labels; emotes on Roblox); emotes/skeet-shoot.md (renamed); tools.md (`product_icons.py` emotes); lessons.md (plain-avatar emote captures, filtered product names + PATCH, two lanes on commerce.json, Codex edits dropping pieces, dotted push paths); STATE.md top rewritten. Checker: OK (343 pages).

## POINTERS
- `.planning/products/emotes-sheet.jpg`, `.planning/products/emotes/` (captures sheet, `make_briefs.py`, `make_fixes.py`); `assets/ui/emotes/pictures/`; `tools/art/product_icons.py`; `tools/make_products.py`; `.planning/products/roblox-ids.json`; `.planning/daily-gift/build/pieces/` (calendar pieces); `src/client/DailyGiftScreen.luau` (`saveNote`).
