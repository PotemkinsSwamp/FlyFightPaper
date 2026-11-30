# HANDOFF — 2026-11-30 — Town rebuild saved (v1232) with the look pass; far room not drawn from the desk hangar

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=tools/art, src/client, assets/materials, assets/models/sweet-shop, config, docs/decisions, docs/systems/performance.md, docs/workshop/lessons.md, docs/plan/TOWN-REBUILD-PLAN.md, state/STATE.md
**Time:** 2026-11-30 14:25 -05:00

★ START HERE: Goal: near-instant phone joins with the town looking hand-made. All 46 rebuilt buildings are in town and saved (Roblox v1232) with the look pass (materials, soft shading, soft pencil edges). Open problem Alan saw in Play: from the desk hangar the far classroom and buildings aren't drawn (blue void), and he wants far things shown at low quality, never missing. Next: find the cause with a measured Play run with Studio IN FRONT (ask Alan first); done when the cause is named with numbers and a fix is proposed to him.

> Read on demand: AGENTS.md → this file; his calls: `docs/decisions/2026-11-30-town-look-pass.md`; plan Status: `docs/plan/TOWN-REBUILD-PLAN.md`; streaming/loading rules: `docs/systems/performance.md` (lines 37-70). Memories: studio-play-is-shared, alan-does-play-checks, mute-studio-tests, studio-not-drawing, no-quality-cuts-for-fps, no-surprise-desktop-control.

## STATE (verify before acting)
- HEAD `24554284c` (main) + this handoff's commit; pushed via the hook's GitHub copy (`git status -sb`; main has no upstream, the hook prints "github: pushed"). Docs: `python tools/check_docs.py` (OK, 291).
- Place: saved to Roblox **v1232** (Team Create). Studio ids change on every reopen: `list_roblox_studios`. Nothing preview-only left in the place (checked: no `LookPreview` items, camera preview gone, Lighting as before).
- Tests: NOT run this session (last 810/810 on 2026-11-28). Run in Play: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` — Play needs Alan's go while he works.
- Rojo: `rojo serve serve.project.json` answers on 34872, but Alan's plugin Connect failed. Code went in with `ScriptEditorService:UpdateSourceAsync` (TownColours, Bootstrap, TownLines; lengths match the repo). A length check of all 217 scripts found 3 off by 1-4 characters (ServerScriptService RangeStage, RoundRuntime, Packages.ProfileStore; none changed in git lately, probably line endings): confirm before trusting Studio's copy.
- Cost this session: 2 Sonnet reviewers (lollipop 111k, look trial 119k); no Codex; uploads free (9). Primary context ~60% at handoff.

## NEXT ACTION + PLAN
1. **Far room / far buildings not drawn from the desk hangar.** Measure in Play with Studio as the window in front (Alan keeps it there; my background readings are capped at 15 fps: lessons.md). Read `Stats.FrameRateManager` / `PerformanceStats` in the hangar and in flight; switch shading Decals, lines and the rebuilt buildings off one at a time (client-local) to see what each costs. Studio's graphics quality is Automatic (Roblox shortens draw distance on slow frames). The room and town are `PersistentPerPlayer` (never stream out), so Roblox's streaming stand-in meshes don't apply as things are. Done when the cause is named with numbers and a fix goes to Alan as a how-it-works note (memory plan-before-building-features). His words: far things "lower quality ... not a blur effect ... you should be able to see the whole classroom the whole time".
2. Tests in Play; 12-plane frame-rate check (bots match in the background: `tools/run_bot_matches.py`), including the fly-through holes of the swapped buildings.
3. Alan publishes; his phone join timed. Then the release backlog walk-through.
- **HOLDS (Alan's go, each):** any upload (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control ("do it yourself" ≠ screen control).

## DECISIONS & WHY (this session; full list in the decision doc)
- Lollipop: today's own swirl picture shrunk to 256 px, gaps filled (512 looked the same). 192 swirl pieces removed.
- All 46 swapped on "they look good, replace all"; no batch-by-batch look.
- Look pass (Alan, after a 3-building trial): page, cloth, carton and wax pictures on SmoothPlastic MaterialVariants; toy pieces on Roblox Plastic; glass/tape/clocks/metal/lollipop untouched; assigned by part name. Shading Decal on every big upright block, any material.
- Lines: soft pencil edges, big blocks only, a darker shade of the piece's own colour; light pieces lighter and more see-through (crayon box was "still too strong"; spire and juice "look great"). Client-drawn (`src/client/TownLines.luau`), only within 450 studs of the camera (far ones were wire ghosts where Roblox had stopped drawing the parts), off on Low graphics.
- Lower fill light: tried, no visible gain, dropped.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and model router; memories named above; `look-at-textures-before-upload` (contact sheet first, done for all 9).

## CARRY NOTES / GOTCHAS
- **Team Create shuts down after big bursts** (3 times today, code 288). Real edits in steps of ≤250 with 3 s pauses; previews only local (camera clones Archivable off + `LocalTransparencyModifier`, adornments in CoreGui). Lesson in lessons.md.
- Uploads need `REQUESTS_CA_BUNDLE` = certifi + `C:\ProgramData\Norton\Antivirus\wscert.pem` (Norton intercepts TLS). Lesson in lessons.md.
- After a swap, re-running a kept-mesh building script reads its piece from `ServerStorage.TownOld` (5 scripts patched).
- `tools/art/town_materials.luau` is safe to re-run (only touches pieces with no material yet). Run after `town_kit.luau`.
- ~4,500 shading Decals and ~2,900 lines are new drawing work: suspects for step 1, not proven.
- Untracked `tools/art/hero.py.old` and `assets/models/sweet-shop/renders/closeups.png` are not mine; left alone.

## WHAT SHIPPED / OTHER QUEUED
- `776c4f1ad` Sweet shop lollipop: today's swirl picture at 256 px instead of 192 swirl pieces
- `9f6871e79` Town rebuild: all 46 rebuilt buildings in town (Studio); old pieces' colours and the tape roll's invisible walls dropped; kept meshes read from TownOld
- `d6e7b36bd` Town look pass: page, cloth, carton and wax materials by part name, soft wall shading on every material, soft pencil edges drawn on the player's device
- `3bca1af9c` Town lines: only on buildings near the camera (no wire ghosts where Roblox stops drawing far parts)
- `24554284c` State, plan and lessons: town saved v1232 with the look pass; far room not drawn from the hangar still open
- Queued: steps 1-3 above.

## KNOWLEDGE UPDATED
- Decision `2026-11-30-town-look-pass.md` (+ README line). `performance.md`: Where it stands + Code rows (town_materials, material_pictures, TownLines). Plan Status: lollipop, all 46 saved, look pass, next. `lessons.md`: Team Create bursts, Norton certificate, Studio frame rate capped when not in front. STATE top bullet rewritten. Checker OK (291).
- AAR: planned lollipop → batch looks → swaps → tests. Actual: lollipop done; Alan approved all at once; the 2-minute 10,000-part swap and two preview bursts each shut Team Create down (6 swaps lost and redone); Alan added the look pass (one reviewer caught heavy black lines and dark carton before he saw it); the frame-rate run was useless from the background. Next time: small steps from the start, and measure only with Studio in front.

## POINTERS
- Pictures: `.planning/town-rebuild/lollipop/review-sheet.jpg`, `.planning/town-rebuild/look-pass/` (trial before/after, grey, town lines).
- Tools: `tools/art/town_kit.luau` (K.ID pages/cloth/carton/wax, `K.shadePart`), `tools/art/town_materials.luau`, `tools/art/material_pictures.py`, `tools/art/town_swap.luau`; `src/client/TownLines.luau`.
