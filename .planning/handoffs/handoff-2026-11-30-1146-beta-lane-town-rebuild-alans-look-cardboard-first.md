# HANDOFF — 2026-11-30 — Town rebuild: Alan looked at the 38; cardboard look first, then the model faults

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=docs/decisions, docs/plan/TOWN-REBUILD-PLAN.md, state/STATE.md, .planning/town-rebuild
**Time:** 2026-11-30 11:46 -05:00

★ START HERE: Goal: near-instant phone joins with the town's look kept. Alan looked at all 38 rebuilt buildings and gave no batch go yet. Next: plan ONE shared cardboard look (bumpy texture + soft shadows, no per-building pictures) as a how-it-works note for his OK, then try it on 2-3 rebuilt buildings and show him old-beside-new. Done when he approves the cardboard look. Then fix the old models' faults on every building, then his look per batch, then swaps.

> Read on demand: AGENTS.md → this file → the previous handoff `handoff-2026-11-30-0535-beta-lane-town-rebuild-all-built-for-alans-look.md` (full state, swap steps, gotchas). His calls: `docs/decisions/2026-11-30-town-rebuild-look-review.md`. Memories: rebuild-fixes-model-faults (new), plan-before-building-features, look-at-textures-before-upload, hand-made-not-generic-roblox, studio-not-drawing.

## STATE (verify before acting)
- HEAD `47398c539` + this handoff's commit (main), pushed. Confirm: `git rev-parse --short HEAD`. Docs checker OK (290): `python tools/check_docs.py`.
- Studio: as in the previous handoff: saved v1213 with batch 1 in town; 43 `New*` models at compare spots in `Workspace.PilotCompare` (unsaved, Archivable false). Studio's MCP link dropped and came back during this chat: check `list_roblox_studios`; if the models are gone, every one rebuilds from `tools/art/<snake>_parts.luau` on the kit.
- Tests: not re-run since batch 1's colour-list change (need Play, Alan's OK).
- Review page `.planning/town-rebuild/index.html` now embeds all 38 pictures (~9 MB; built by a scratchpad script that is gone: it read `queue.json`, each `<name>-note.md` and `<name>-old-new.jpg`, `open-issues.txt`).
- Cost this part: no agents; primary context ~65% at handoff.

## NEXT ACTION + PLAN
1. Cardboard look (Alan: "next, before swaps"): how-it-works note first (what makes cardboard look bumpy and shaded with only shared materials: e.g. a better shared cardboard picture + normal map, edge/crease shading parts, lighting), his OK, any new shared picture through the texture checks (contact sheet; look-at-textures-before-upload), then 2-3 test buildings (chalk-box depot and monorail station north read flattest) old-beside-new for his look.
2. Model faults, on every building (his list in the decision): one colour per toy-brick column on all faces, no cardboard over a brick column (banner tower), pencil-tin rim touching the tin, block-arch door at the town's usual door size, sharpener blade shaped like a real sharpener blade, binder rings in Roblox metal. Ask him what "eraser shavings look poor" points at if unclear.
3. Two uploads he approved for preview: the sweet-shop lollipop swirl as one small picture on the kept lollipop; one shared curl shape for the sharpener shavings. Preview each in Studio before upload (his go on the preview).
4. Then his look per batch, swaps (steps in the previous handoff), tests, frame-rate check, his phone join, the release backlog walk-through.
- **HOLDS (Alan's go, each):** the cardboard how-it-works note and its test look; each upload (preview first); each batch going into town; each place save; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken.

## DECISIONS & WHY (this session part)
- Cardboard look moves ahead of the swaps; fix the old AI-models' faults instead of copying them; lollipop picture and sharpener curl shape allowed as uploads after preview. All in `docs/decisions/2026-11-30-town-rebuild-look-review.md`.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds; memories named above.

## CARRY NOTES / GOTCHAS
- The previous handoff's carry notes still apply (kept-mesh scripts read from `ServerStorage.TownOld` after a swap; tape-roll `_ROLL` entry; light swings between screenshot turns; `capture_id` format).
- Helpers cost ~300k a building; a fix round ~30-60k. Weekly use was 58% after the overnight run (resets 2026-12-02).

## WHAT SHIPPED / OTHER QUEUED
- `47398c539` Town rebuild: Alan's look at the 38 (cardboard look first, fix model faults, two uploads approved for preview)
- (page fix: `.planning/town-rebuild/index.html` with embedded pictures; untracked planning file)
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New decision `2026-11-30-town-rebuild-look-review.md` (+ README line); plan Status and STATE top bullet point to it; memory `rebuild-fixes-model-faults` (+ MEMORY.md line). Checker: OK (290 pages).
- AAR: the page first linked its pictures as side files and the app's viewer showed none; embedded (data URIs) it works. Lesson kept here only (one-off).

## POINTERS
- Previous handoff (full state): `.planning/handoffs/handoff-2026-11-30-0535-beta-lane-town-rebuild-all-built-for-alans-look.md`.
- Pictures/notes `.planning/town-rebuild/`; reviews `.planning/town-rebuild/reviews/`; kit `tools/art/town_kit.luau`.
