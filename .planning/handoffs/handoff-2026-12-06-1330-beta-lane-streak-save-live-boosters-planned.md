# HANDOFF — 2026-12-06 — Paid streak save built (7 products off sale); boosters redesigned and planned; next the propeller's measured plan

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/server/ProfileService.luau, src/server/HangarService.luau, src/server/CommerceService.luau, src/shared/CommerceRules.luau, config/commerce.json, tools/make_products.py, tools/art/product_icons.py, assets/ui/products, .planning/products/streak, .planning/boosters
**Time:** 2026-12-06 13:30 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the **booster redo** (Alan's picks: Balloon Booster, Propeller Booster, Twin Bottle Rockets). Next: the **propeller's measured plan** (concept-to-blender steps 1-6 on `.planning/boosters/sheet-propeller.png`: piece map, cards in studs on the starter plane, exceptions already ruled); done when Alan OKs it. Then build it in Blender and make it move in Play.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md) (how each moves, where skins go, the sheets' ruled wrong views) and the concept-to-blender skill. Memories: plan-before-building-features, visual-qa-before-showing, effects-are-3d-shown-in-3d, rebuild-fixes-model-faults, roblox-mesh-import-gotchas, audio-picks-links-and-studio, codex-code-jobs-broken-new-pc.

## STATE (verify before acting)
- HEAD `517b4c07f` + this handoff's commit (main), pushed by the hook. `git rev-parse --short HEAD`.
- Tests **880/880** in Play (muted). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio restarted mid-session: now `fd7850d9-4cb8-4834-a11f-41ce2cb57877` (ids change; `list_roblox_studios`); it has today's streak-save code. Place NOT saved since v1488 (Alan's go). "Chum-a-Chum" is Alan's other project: never touch.
- On Roblox (universe 10771424231): 355 products + 2 passes, all off sale (the 7 `streak_save_1..7`, 3740591381-3740591461, added today). The skins lane works in parallel (its own handoff; it commits its own files).
- Cost this session: Codex ~200,000 tokens (2 streak pictures, 2 concept sheets, 4 model sheets; Alan's ChatGPT plan); 2 Opus review agents (121k, 115k); 2 muted Play runs; ~2.5 h active; primary context ~43% at handoff.

## NEXT ACTION + PLAN
1. **Propeller measured plan** → Alan's OK (piece map, cards, the ruled exceptions, sizes in studs; current boosters are ~2.5 long x 1.3 wide x 1.0 tall, bodies ~8 x 2.6). No geometry before his OK.
2. Build the propeller in Blender (meshes, not Roblox parts; Blender 5.3 runs from scripts; Codex Blender jobs still broken), module by module with close-ups; then make it move in Play from the plane's `Boost`/`BoostMax`/`Boosting` attributes (spin while boosting, band tight/medium/slack, backward twirl on a speed bolt), particles replacing `BoostTrail`, 60 FPS with 12 planes. Preview to Alan before any upload.
3. Then the balloon (shrink, swap to wrinkled near empty, air jet), then the bottles (caps stay on, soda sprays anyway; see-through level, frosted if Roblox's transparency flickers).
4. Three licensed boost sounds per booster for Alan (links + Studio play). Then new names in game and on Roblox (renamed in place), product pictures redrawn from the concept art with the bottles side by side.
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Review stop rule: one independent review per new picture or module; fix real faults, then show Alan with the leftovers listed first.

## DECISIONS & WHY (this session)
- Streak-save picture OK'd (taped paper chain: four fat links, dark red mended link under big cream tape, mixed colours so it can't read as a rainbow symbol).
- Paid save: Save opens Roblox's box for `streak_save_N` (N paid days; sold only while exactly N wait); the receipt saves whatever paid days wait (a UTC day passing costs us a day, never the buyer) and opens today's gift; nothing waiting → refused, so Roblox keeps the receipt and retries on later joins (in "Decisions to review"). Studio: practice op `streakSave`.
- Boosters ([decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)): concept art = unlock pictures only (Alan); models from orthographic sheets; the booster shows its own tank; skins print on balloon, bottle labels, propeller, wooden stick and blue strap; propeller first (lowest risk).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; concept-to-blender skill (map → cards → Alan → module gate); design-theory on every picture; hand-made-not-generic-roblox; no-quality-cuts-for-fps; look-at-textures-before-upload; mute-studio-tests.

## CARRY NOTES / GOTCHAS
- `make_products.py` needs `REQUESTS_CA_BUNDLE` = certifi + Norton's `wscert.pem` (lessons); run `--only KEY`, one call per product.
- Codex pictures land in `%USERPROFILE%\.codex\generated_images\<session id>\`; copy the newest by hand.
- The skins lane writes `config/commerce.json` too: stage only your own rows.
- Codex model sheets draw end views smaller: sizes from side and top only (lessons, 2026-12-06).

## WHAT SHIPPED / OTHER QUEUED
- 3460a7d84 Streak-save picture drawn: a taped paper chain (not uploaded)
- 4ef99cce8 Streak saves are a Robux buy: 7 products on Roblox (off sale), Save opens the right one and its receipt keeps the streak
- c6a43353d Boosters picked: balloon rocket, rubber-band propeller, twin bottle rockets
- 1e9deb5f0 Booster concept sheet drawn and redrawn after review (not uploaded)
- ef1fdf404 Booster model sheets drawn: balloon, propeller, twin bottles side by side (not uploaded)
- 517b4c07f Boosters: how they move and where skins go, Alan's answers recorded
- (Skins lane commits in between are theirs.) Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decisions: boosters note (new) + README line; streak-save and emote/streak-chain notes' status. Playtest: 2026-12-06 paid streak save (Alan: "its all good"). economy-and-shop.md (paid save rules); SHOP-LIVE-PLAN step 2; tools.md (`product_icons.py` streak); lessons.md (small detail at 110 px; concept art vs model sheets); STATE.md top rewritten. Checker: OK (345 pages).

## POINTERS
- `.planning/boosters/` (concepts-2.png art; sheet-balloon.png, sheet-propeller.png, sheet-bottles-2.png; make_sheet_briefs.py); `.planning/products/streak/` (chain drawings, preview.py); `src/server/FlightService.luau` (boost tank ~lines 257, 601, 650); `src/client/CombatEffects.luau:336` (BoostTrail); `AircraftPieces.boost_*` in Studio (current booster pieces).
