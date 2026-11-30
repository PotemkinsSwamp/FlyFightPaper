# HANDOFF — 2026-11-30 — Town rebuild: new cardboard approved and in the kit; old models' faults fixed (Studio only)

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=tools/art, assets/materials, docs/decisions, docs/plan/TOWN-REBUILD-PLAN.md, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-30 12:38 -05:00

★ START HERE: Goal: near-instant phone joins with the town's look kept. The new cardboard is approved and is the kit's; every fault on Alan's list is fixed on the rebuilds. All of it lives in Studio only, unsaved. Next: the sweet-shop lollipop swirl as one small picture on the kept lollipop, previewed in Studio for Alan's go before any upload. Then Alan's look batch by batch, then the swaps.

> Read on demand: AGENTS.md → this file; his calls: `docs/decisions/2026-11-30-town-rebuild-look-review.md` (incl. "Second look"); plan Status: `docs/plan/TOWN-REBUILD-PLAN.md`; swap steps and older gotchas: `handoff-2026-11-30-0535-beta-lane-town-rebuild-all-built-for-alans-look.md`. Memories: rebuild-fixes-model-faults, look-at-textures-before-upload, visual-qa-before-showing, studio-not-drawing, plan-before-building-features.

## STATE (verify before acting)
- HEAD `ad4b27cca` + this handoff's commit (main), pushed through the hook's GitHub copy. Confirm: `git rev-parse --short HEAD`. Docs: `python tools/check_docs.py` (OK, 290).
- **Studio (unsaved, place v1213 on disk/Roblox):** MaterialService "FFP Cardboard"/"FFP Cardboard Smooth" switched to the new kraft pictures (Organic tiling), 60 `Shade` Decals on the rebuilt buildings in `Workspace.Arena.CityToys`; all 38 rebuilt as `Workspace.PilotCompare.New*` (holder Archivable false), plus `Old*` copies of 10 for comparisons. Check: `list_roblox_studios`. If Studio was closed, it is all recoverable: run `tools/art/town_kit.luau` followed by `return K.shade(workspace.Arena.CityToys)` (Edit), and rebuild each building by running kit + `tools/art/<snake>_parts.luau` (names from `.planning/town-rebuild/queue.json`; ~3 s each through `tools/studio_cli.py execute_luau`).
- Uploads: `assets/materials/kraft-{color,normal,shade}.upload.json` (ids 82035279914505, 109458590367756, 97979011377989) were "Reviewing" at upload and already draw in Studio. Read the final moderation verdict before the first swap.
- Tests: not re-run (no Play this session). Frame rate not measured with the shading Decals yet.
- Cost this session: one Sonnet reviewer (115k tokens); the rest was my own work, no Codex. Primary context ~50% at handoff. Uploads free.

## NEXT ACTION + PLAN
1. **Lollipop swirl:** one small picture on the kept lollipop shape. Done when Alan has seen it in Studio (assembled, close up and in town) and says go, then it's uploaded (contact sheet first; look-at-textures-before-upload) and put on.
2. **His look batch by batch:** 38 at compare spots, now on the new cardboard. Old-beside-new pictures; the review page `.planning/town-rebuild/index.html` shows the OLD flat rebuilds and needs new pictures. Watch the cereal box's flush glass under the Shade decal (see carries).
3. Swaps per approved batch (steps in the 0535 handoff), tests, bots-only match, frame-rate check (12 planes, with the Decals), his phone join, then the release backlog walk-through.
- **HOLDS (Alan's go, each):** each upload (preview first); each batch going into town; each place save; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken.

## DECISIONS & WHY (this session; all in the decision doc's "Second look")
- **Cardboard:** shared kraft speckle cut from today's own pictures, plus bumps and soft edge shading, at middle strength. It's approved and is the kit's from now on. Its average is the old picture's (203), so the matched colours hold.
- **Faults fixed:**
  - One colour per brick column. Gateway and crayon box got the same fix as the banner tower, because they had the same fault.
  - Tin rim placed on the rounded edge. The upper windows reach past the flat front, so the rim can't sit on it.
  - Arch door 16 x 25, the town's average.
  - Rings on Roblox metal (kit kind `steel`).
  - Sharpener built like the original: a big upright plate, screw on the left, slit and cutting edge on the right. Blade area 20% narrower (Alan). Grey parts on Roblox metal.
  - Porthole book tower: pages cream everywhere.
- **Shavings are left as they are** (Alan). No curl-shape upload.
- **Sharpener sheen:** Roblox metal reads satin. Alan's last note asked only for the narrower blade ("That's it"); brighter edge lines were offered but not asked for.
- **"Eraser shavings":** taken as the sharpener's shavings, and Alan said to leave them.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds. Memories named above. A fix keeps the approved look; a different look goes to Alan first.

## CARRY NOTES / GOTCHAS
- **Shade Decals cover glass set flush in a wall.** The cereal box's panes vanished under the preview Texture. With the real material, check that the cereal box's windows still show before its batch goes in; if not, sink the glass 0.2 outward (as the test copy did).
- The script `tools/art/kraft_pictures.py` takes `<repo> <outdir>`. The strengths Alan approved are the numbers in the file now.
- Camera-by-bounding-box misses buildings whose pieces spread wide (milk carton, brick water, monorail south). Aim from the town centre and yaw (`assets/rug/replan-v4.json`) instead.
- Batch 1's milk carton has almost no cardboard. Monorail south and brick water weren't shown to Alan on the new cardboard; include them in the batch look.

## WHAT SHIPPED / OTHER QUEUED
- `c7751c638` Shared cardboard look: kraft speckle, bumps and soft shading pictures (uploaded, on 3 test buildings)
- `3f47b1f7d` Town cardboard: the new kraft picture, bumps and soft wall shading in the building kit
- `9de278953` Town rebuild: fix the old models' faults (one-colour brick columns, tin rim, arch door, steel binder rings, sharpener blade)
- `04ed8e46e` Town rebuild: sharpener blade like the original on metal, cream pages round the porthole
- `ad4b27cca` Sharpener tower: blade area 20% narrower
- Queued: the plan above (each step behind its hold).

## KNOWLEDGE UPDATED
- Decision `2026-11-30-town-rebuild-look-review.md`: new "Second look" section (cardboard approved, cream pages, sharpener like the original, shavings left).
- Plan `TOWN-REBUILD-PLAN.md` Status: the cardboard and fault fixes.
- `docs/workshop/lessons.md`: two lessons, on previewing a variant's picture with Textures and on metal that reads as metal.
- `docs/systems/performance.md` Code table: `tools/art/kraft_pictures.py`.
- STATE.md top bullet rewritten.
- Checker: OK (290 pages).
- AAR:
  - **Strength:** the strength took 3 tries (dirty, too weak, middle). An independent check after the second try caught "too weak" before Alan saw it. Worth the 115k.
  - **Cameras:** the generic camera aim wasted ~4 shot rounds. The carry note covers it.

## POINTERS
- Pictures shown to Alan: `.planning/town-rebuild/cardboard/` (test, final, faults, in-town, sharpener, porthole).
- Kit: `tools/art/town_kit.luau` (`K.ID.kraft*`, `K.shade`, kind `steel`); faults in `banner_tower`, `gateway_towers`, `crayon_box_tower`, `pencil_tin_tower`, `block_arch`, `ring_binder_tower`, `sharpener_tower`, `porthole_book_tower` `_parts.luau`.
