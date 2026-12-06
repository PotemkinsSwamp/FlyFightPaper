# HANDOFF — 2026-12-06 — Second map: every piece's route decided, all Tripo references made; Tripo done

**Labels:** kind=product+docs · lane=second-map-lane · branch=main · issues= · areas=docs/plan/SECOND-MAP-PLAN.md, docs/decisions/2026-12-05-second-map-science-lab.md, docs/workshop/lessons.md, .planning/second-map/
**Time:** 2026-12-06 02:12 -05:00

★ START HERE: Goal (Alan): the science-lab map with every piece known and how it gets made. That is now settled: every piece has its route (plain parts / Creator Store / Tripo reference / town reuse) and all Tripo references exist; Alan said Tripo is done. Opening action: ask Alan what comes next for this map (likely the how-it-works notes for the moving pieces: fog, hamster and tubes, Newton's cradle, extinguisher cloud, upward fans; or building start). Do not build or upload anything without his go.

> Read on demand: AGENTS.md → this file → `docs/plan/SECOND-MAP-PLAN.md` (sections "Every piece and how it gets made" and "Reference models") and `docs/decisions/2026-12-05-second-map-science-lab.md`. Memories: creator-store-first, plan-before-building-features, match-the-approved-concept, hand-made-not-generic-roblox.

## STATE (verify before acting)
- HEAD `94f8a1bc8` (main) plus this handoff's commit; pushed (hook prints "github: pushed"). Confirm: `git log --oneline -3`.
- No game code, place file, Studio or Roblox upload touched by this lane. Docs checker OK: `python tools/check_docs.py`.
- Tripo (website, Alan's Pro plan, his Chrome; Alan is cancelling it): **3,720 credits left**. Models (~150 MB each, untracked, out of git): `.planning/second-map/tripo/<piece>-v1.glb` (14 buildings, molecule, tube) and `hamster-cage-v2.glb`.
- Cost this session: Opus main only, no helper agents (~55% context at handoff). Codex pictures ~1.1M tokens on Alan's ChatGPT plan (684k on a rejected first set, ~306k for the kept 14 buildings, the rest tests and the cage). Tripo 1,260 credits (18 models × 70).

## NEXT ACTION + PLAN
1. Ask Alan the next step for this map. Candidates in the plan page's order: how-it-works notes (each needs his OK before any code: fog numbers and look, hamster and tubes, cradle, extinguisher cloud, upward fans), then building pieces in Studio, each against its picture.
2. At build time each piece is paired with its picture: buildings `views/<piece>-front/back.png` + `tripo/renders/<piece>-v1/`; beaker and flask towers with their concept pictures (Alan: "good enough as long as they are paired with their concept images"); cage with `views/hamster-cage-top.png` (cut the hole open, fit the tube below).
- HOLDS (Alan's explicit go, each): Roblox uploads (incl. a re-rigged hamster mesh), place saves, Studio Play, inserting Creator Store models into the place, any new mechanic or number, more Codex or Tripo spend.

## DECISIONS & WHY (Alan, 2026-12-05/06; full text on the plan page and decision note)
- Lab buildings = a future/space-age city **kid-built from science-lab objects**: one object each + foil, bottle caps, straws, pipe cleaners, paper fins, paper windows, toy-brick doors; the town's bright game render. Rejected on the way: same-window cardboard set, detailed sci-fi machines ("too complex"), plain photo-like kid projects.
- **No Blender shapes** (Alan: Blender assets load slowly): tubes as rings of thin see-through strips, rings and cones the town's way.
- **Dry-ice fog** done like the eraser's chalk cloud (`src/client/ChalkCloud.luau`): real puffs + faint stacked sheets seen from outside and from the tubes; camera fog only with the camera in the fog and out of a tube, faded over ~10 studs.
- Periodic table: a Codex picture in the game's look (the store one would stand out). Planets: Creator Store. Skeleton: Creator Store + a parts stand. **Hamster: the Creator Store one stays** ("it's a hamster"); it is one bone-less mesh, rig later in Blender or move it whole.
- Ring stand and tube piece need no Tripo (simple shapes; the tube model was 70 credits wasted).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs rules, commit by exact path, push after each commit). Another session owns `state/STATE.md`, `docs/plan/BETA-ROADMAP.md` and the shop work: this lane did not touch them.

## CARRY NOTES / GOTCHAS
- `C:\renders\goggles-box-v1\` holds 4 stray test renders from a relative-path mistake; a safety check blocked deleting it. Alan can delete it.
- Before re-uploading a changed Creator Store mesh (re-rigged hamster), check Roblox's rules for that.
- Claude in Chrome tab on Tripo may still be open (tab group of this session).
- Codex still can't save files on this PC; `views/run_views.py` copies each picture from `~/.codex/generated_images/<session>/`.

## WHAT SHIPPED / OTHER QUEUED
- `40df61429` Lab map: every piece and how it gets made (proposal for Alan)
- `965b0f2bc` Lab map pieces: Alan's calls (no Blender shapes, Codex periodic table, store planets) and the fog done like the chalk cloud
- `aab87d98f` Lab map: the pieces still to make in Tripo (proposal)
- `400c4a27a` Lab map: front and back pictures for the 18 Tripo pieces
- `35563e1ba` Lab map: 14 buildings redrawn as kid-built sci-fi lab objects, front and back
- `70e9f6c46` Lab map: first 3 Tripo models (goggles box, battery tower, test-tube rack) with renders
- `1ba790772` Lab map: the other 14 Tripo models made, with renders
- `a9c114eb7` Lab map: hamster cage redrawn (front, back, top): open floor, hollow tube hole in the middle
- `85b227dfb` Lab map: hamster cage v2 in Tripo (open floor, tube hole in the middle)
- `94f8a1bc8` Lab map: Tripo done; the Creator Store hamster stays and can be rigged later
- Queued (Alan's go): how-it-works notes; building; the Codex periodic-table picture; volcano clean-up in Blender then upload.

## KNOWLEDGE UPDATED
- `docs/plan/SECOND-MAP-PLAN.md`: every piece's route, Creator Store picks with ids, fog method, Tripo list, pictures, models, Alan's notes, hamster plan.
- `docs/decisions/2026-12-05-second-map-science-lab.md`: the kid-built sci-fi look.
- `docs/workshop/lessons.md`: new section "Codex pictures and Tripo models for the lab" (style picture copies details, front-then-back, toolbox search API, Tripo 10-at-once and export, Blender relative paths).
- Checker: OK (341 pages).

## POINTERS
- `.planning/second-map/views/` (pieces.json briefs + style note, run_views.py, all front/back/top pictures), `tripo/` (models, `renders/`, `test3-models.jpg`, `models-1..5.jpg`, `hamster-cage-v2.jpg`), `store-picks.jpg`, `layout/index.html` (3D sketch).
- AAR: supposed to list pieces then make Tripo references; actually the buildings' look took four rounds (my single style picture made every piece alike; then too complex; then too plain), and the cage three. Cost: the rejected first picture set (684k Codex tokens) was the waste; testing 3 fronts first (now a lesson) caught the next two cheaply. Tripo spend matched output except the unneeded tube (70).
