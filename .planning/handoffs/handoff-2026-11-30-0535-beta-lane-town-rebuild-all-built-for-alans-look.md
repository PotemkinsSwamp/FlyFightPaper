# HANDOFF — 2026-11-30 — Town rebuild: all 38 left built overnight, waiting for Alan's look; batch 1 in town

**Labels:** kind=product+infra · lane=beta · branch=main · issues=none · areas=tools/art/*_parts.luau, tools/art/town_kit.luau, tools/art/town_preview.luau, tools/town_toys.py, config/town-colours.json, src/generated/TownColours.luau, docs/plan/TOWN-REBUILD-PLAN.md, docs/decisions, docs/workshop/lessons.md, docs/systems/performance.md, state/STATE.md
**Time:** 2026-11-30 05:35 -05:00

★ START HERE: Goal: near-instant phone joins with the town's look kept. Batch 1 is in town and saved (Roblox v1213). The other 38 buildings are rebuilt from parts at compare spots in Studio ONLY, each reviewed once and fixed. Alan's look is next: `.planning/town-rebuild/index.html` (every picture + note, his calls at the top). Open action: get his go batch by batch, then swap that batch into town and save. Done when every building he approves stands in town, saved, tests green.

> Read on demand: AGENTS.md → this file; plan "Status" in docs/plan/TOWN-REBUILD-PLAN.md; a building's note `.planning/town-rebuild/<name>-note.md` (its TO_TOWN line and swap facts) when swapping it. Memories: hand-made-not-generic-roblox, studio-not-drawing, big-workflows-cost, visual-qa-before-showing.

## STATE (verify before acting)
- HEAD = this handoff's commit (main), pushed via the hook. Confirm: `git rev-parse --short HEAD`; `git status -sb`. Docs checker OK (289 pages): `python tools/check_docs.py`.
- Tests: last 810/810 before this session; config/town-colours.json lost batch 1's 100 keys (TownColours.luau regenerated). NOT re-run: they need a Studio Play run (`require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`), with Alan's OK while he works.
- Studio (Edit, cloud place): saved to Roblox **v1213** with step 0 + batch 1 in town (2,512 rebuilt parts; old pieces in `ServerStorage.TownOld.<building>`). **`Workspace.PilotCompare` holds 43 `New*` models + their `Old-*` copies, UNSAVED** (`PilotCompare.Archivable = false`, so saves skip it). If Studio closes, rebuild a building: `cat tools/art/town_kit.luau tools/art/<snake>_parts.luau > b.luau`, then `python tools/studio_cli.py execute_luau` (code path as `C:/...`). Five scripts clone a kept mesh from today's town pieces (tissue-box, scissors, paint-palette, sweet-shop, egg-carton): after their swap they must read it from `ServerStorage.TownOld`.
- Nothing hidden in town, no `TownPreview-*` models (checked 05:30). Screen nudge and PC hold stopped. Local `FlyFightPaper-WORKING.rbxlx` is from 2026-11-18 (Alan: File > Save to File when convenient).
- Cost this session: ~45 Opus helper agents for 41 buildings + 3 picture jobs ≈ 12.5M tokens (~300k a build + ~30-60k a review-fix round); 6 batch reviews ≈ 1.45M; weekly use 43% → 58%. Batches 2-6 ran ~01:30-05:30. Primary context 63% at handoff.

## NEXT ACTION + PLAN
1. Show Alan the page (SendUserFile `.planning/town-rebuild/index.html` and the pictures); get his go per batch (2-6) and his two calls (below). Changes he asks for go to that building's script (one helper per building, as before).
2. On a batch's go, per building: `tools/art/town_swap.luau` with BUILDING, BUILT (`workspace.PilotCompare.New<Camel>`), TO_TOWN from its note (= `CFrame.new(cx,0.6,cz)*CFrame.Angles(0,-rad(yaw)+pi,0)*<NEW spot>:Inverse()`; centre/yaw in `assets/rug/replan-v4.json`, NEW spot in `.planning/town-rebuild/queue.json`). Check its bounds line (old vs new within ~3 studs). Drop its keys from `config/town-colours.json` (line-based, keep the format), `python tools/generate_config.py`, take the screenshot turn, `save_place`, commit.
   - tape-roll-tower: also delete the `_ROLL` entry from `WALLS` in `tools/town_toys.py` (its `wall-*` boxes are stashed by the swap).
   - Fly-through buildings (monorail north, gateway, bridge, porthole, ring binder, ruler-stilt, block arch) were ray-checked; after their swap a bots-only match in the background (`tools/run_bot_matches.py`) checks the holes.
3. Then: tests (Play, Alan's OK), the shading-pass how-it-works note for Alan's OK, the frame-rate check at the new part count (~+11k parts), Alan's phone join (he publishes), the release backlog walk-through.
- **HOLDS (Alan's go, each):** each batch's look before it goes into town; any upload (preview first: lollipop swirl picture, sharpener curl shape, a shared cone); each place save; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken.

## DECISIONS & WHY (this session)
- Helpers: one per building, five at a time, queued overnight (Alan; `docs/decisions/2026-11-30-town-rebuild-helpers.md`). Real cost ~300k a building, twice the guess.
- Shading (shadows, textures) waits for one town-wide pass after all buildings are in (Alan; `2026-11-30-town-shading-pass-last.md`). Reviews did not flag flatness.
- Batch 1 went in on Alan's "Batch 1 is good". The station's invisible tunnel walls (`_TIN`) left `tools/town_toys.py`: its parts are solid, tunnel ray-checked open.
- Kit: `K.C` toy-brick blue/yellow/green brightened (first set read 35-45% dark); studs half as tall as wide; `K.pencilTip` shared pencil point; one preview model per building.
- Kept today's shape (no upload, plain colour, plain name so FlightService's TownColours repaint skips it): tissue puff, scissor handles, palette, lollipop, egg cups. Eraser dome and stapler are plain parts.
- Batch-wide rules (`.planning/town-rebuild/reviews/`): faint page lines; glints only where today has them; corrugated edges as white strips at Transparency 0.45 (or plain light kraft); Plastic, not SmoothPlastic, on tops that read pale.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits, model router, holds. Memories: hand-made-not-generic-roblox, studio-not-drawing, studio-play-is-shared, look-at-textures-before-upload, big-workflows-cost, plan-before-building-features.

## CARRY NOTES / GOTCHAS
- Alan's open calls (top of the page; `.planning/town-rebuild/open-issues.txt`): the sweet-shop lollipop swirl reads as shards at an angle even at 192 parts (a small swirl picture would fix it, -190 parts: upload); the sharpener shavings read as tan fans, not curls (a shared curl shape: upload).
- Part counts run high (gateway 553, sweet shop 528, banner 488, monorail north 484): the frame-rate check decides; trims are named in the batch reviews.
- The town's light swings between screenshot turns: compare old/new only within one turn.
- `capture_id` must be letters/digits/underscores; Studio stops drawing when Windows sleeps the display (nudge only while a turn is held; lessons.md).

## WHAT SHIPPED / OTHER QUEUED
Shipped (this session, main):
- d4db56ff2 Fix dates: the overnight run is 2026-11-30, not 12-01
- c6efecf90 STATE: drop the pilots line (in the plan and decisions now)
- 95564f8f4 Town rebuild: all 38 left rebuilt overnight for Alan's look; lessons, plan status, state
- 750acde5d Town rebuild batch 6: log-cabin-tower review fixes (plain light kraft roof edges, clean ridge)
- b35693b83 Town rebuild batch 6: chalk-box-depot review fixes (light thin see-through tray band, thicker front frames)
- 9933a6899 Town rebuild batch 6: ruler-stilt-tower review fixes (light see-through lid edges; opening re-checked open)
- 8fbd648d4 Town rebuild batch 6: shoebox-hall review fixes (light see-through edges, posts tucked under the awning)
- 76b14c646 Town rebuild batch 6: pencil-tin-tower review fixes (brighter toy red and blue on door and steps)
- dd8d2c108 Town rebuild batch 5: pencil-case-hall review fixes (pillow-pinched ends, chunky zipper teeth, finer stitching, matt Plastic (337 parts))
- cdf0243a0 Town rebuild batch 5: sweet-shop review fixes (finer measured swirl, warmer walls and base, wider soft mat, blue band corners, matt lollipop)
- 53eb5fc79 Town rebuild batch 5: paint-palette-school review fixes (fitted paint blobs with gloss streaks, darker deck, matt Plastic trims)
- 57301fb94 Town rebuild batch 5: glue-tower review fixes (redder ribbed cap, six-sided nozzle, darker frames, cleaner top corners, matt Plastic)
- 7c6ebf353 Town rebuild batch 5: scissors-gate-house review fixes (fainter blade tapes, pointed shank tips, matt handles, loop glints, blade bevel)
- 97d0c877a Town rebuild batch 6: shoebox-hall from parts (Studio only)
- e49233cca Town rebuild batch 5: stapler-offices review fixes (round hinge drum, window glints, matt Plastic stapler)
- b0a2a18c6 Town rebuild batch 5: egg-carton-market review fixes (awnings lifted without scallops, shorter green awning, no flicker joint (271 parts))
- b2fa68ebc Town rebuild batch 5: tape-dispenser-depot review fixes (glints, Plastic everywhere, yellower roll end with a groove, deeper red tab)
- 747aa7428 Town rebuild batch 5: eraser-hall review fixes (walls lighter blue, softer dome grooves, lower wave lifted)
- 5b8910fae Town rebuild batch 6: log-cabin-tower from parts (Studio only)
- ba15a529d Town rebuild batch 6: block-arch from parts (Studio only)
- 045c7bf29 Town rebuild batch 6: chalk-box-depot from parts (Studio only)
- 47f3a476d Town rebuild batch 5: egg-carton-market from parts (Studio only)
- bf5236fc9 Town rebuild batch 6: sticky-note-tower from parts (Studio only)
- 6376c8f9b Town rebuild batch 5: sweet-shop from parts (Studio only)
- 1bce25ccb Town rebuild batch 6: ruler-stilt-tower from parts (Studio only)
- 31aabb6a5 Town rebuild batch 6: pencil-tin-tower from parts (Studio only)
- 3ad86fd70 Town rebuild batch 5: stapler-offices from parts (Studio only)
- 3fd86faec Town rebuild batch 5: eraser-hall from parts (Studio only)
- ba624d976 Town rebuild batch 5: tape-dispenser-depot from parts (Studio only)
- e644aca2d Town rebuild batch 5: paint-palette-school from parts (Studio only)
- b0e04c345 Town rebuild batch 5: glue-tower from parts (Studio only)
- 2a9015011 Town rebuild batch 4: monorail-station-north review fixes (light tan cut-edge bands, fewer studs on long rows (484 parts); tunnel re-checked open)
- a7618caa3 Town rebuild batch 5: pencil-case-hall from parts (Studio only)
- 05f3ea9ac Town rebuild batch 2: open-book-hall review fixes (ribbon tab over the spine in Plastic: no more salmon cast)
- 0eaa112ee Town rebuild batch 5: scissors-gate-house from parts (Studio only)
- 2e0496adf Town rebuild batch 4: banner-tower review fixes (darker ground glass, shine on upper panes, rope banner ties, fewer ticks (488 parts))
- 534990963 Town rebuild batch 4: gateway-towers review fixes (lighter see-through bands, 8-block arch, fewer joints (553 parts); arch re-checked open)
- 4add1a475 Town rebuild batch 4: tissue-box-tower review fixes (door steps in Plastic: SmoothPlastic tops mirrored the cream room)
- da2905084 Town rebuild batch 4: pencil-case-bridge review fixes (coloured panels on the legs' road sides, darker zipper; opening re-checked clear)
- 51860ca50 Town rebuild batch 4: juice-carton-tower review fixes (thicker straw with stripes along it and an open end)
- 31befe9a5 Town rebuild batch 5: ring-binder-tower from parts (Studio only)
- 7f9b5f1bf Town rebuild batch 5: jenga-tower from parts (Studio only)
- c82c510d0 Town rebuild batch 4: gateway-towers from parts (Studio only)
- 20f9b9b02 Town rebuild batch 3: sharpener-tower review fixes (denser shaving pile, silver blade, light box-top band, shared pencil tip)
- b71f8995e Town rebuild batch 4: pencil-case-bridge from parts (Studio only)
- 2bf875fde Town rebuild batch 4: juice-carton-tower from parts (Studio only)
- 9e1531bde Town rebuild batch 4: banner-tower from parts (Studio only)
- 85c6f4e10 Town rebuild batch 3: pencil-cup-tower review fixes (shared pencil tips with paint points, warm wood, light rim band)
- 304c18280 Town rebuild batch 3: pencil-pillar-tower review fixes (brighter red, paler tip wood; its pencil point moved into the kit as K.pencilTip)
- b3b9d1ee4 Town rebuild batch 4: monorail-station-north from parts (Studio only)
- a7126e97d Town rebuild batch 3: paint-jar-tower review fixes (darker glass, blob drips, window cross bars)
- 80ccc49ac Town rebuild batch 3: tube-tower review fixes (light see-through ledge bands, green column foot, taller red step, glints)
- 27afbbd69 Town rebuild batch 4: cereal-box-tower from parts (Studio only)
- 7836e31fc Town rebuild batch 3: sharpener-tower from parts (Studio only)
- a334506b4 Town rebuild batch 4: tissue-box-tower from parts (Studio only)
- 7cfe09092 Town rebuild batch 2: book-stack-spire review fixes (rounded spines, warm plain pages, darker smooth roof, gold ledge band)
- 7b6c3682c Town rebuild batch 3: pencil-pillar-tower from parts (Studio only)
- 405bd5564 Town rebuild batch 2: open-book-hall review fixes (lighter thick window and door frames, glints, page-line rule)
- d8482e1ac Town rebuild batch 2: porthole-book-tower review fixes (red porthole rim, rounded spines, page-line rule; hole re-checked open)
- 79a3232f6 Town rebuild batch 2: book-apartments review fixes (faint page lines, rounded spines, bigger roof bushes, ribbon over the roof)
- fd3bff2ed Town rebuild batch 2: book-stack-lookout review fixes (thin glints, ruler front skin, page-line rule)
- bafb30ee4 Town rebuild batch 2: book-stack garden review fixes (thin glints, lighter frames, page-line rule)
- 2dd420d13 Town rebuild batch 3: tape-roll-tower from parts (Studio only)
- ab42aa16e Town rebuild batch 3: tube tower from parts (Studio only)
- 82d0049dc Town rebuild batch 3: paint-jar tower from parts (Studio only)
- a693e1f4b Town rebuild batch 3: crayon-box tower from parts (Studio only)
- 028dd1b31 Town rebuild batch 3: pencil-cup tower from parts (Studio only)
- 1669e74c7 Town rebuild batch 2: book-stack lookout from parts (Studio only)
- 4bcda6819 Town rebuild batch 2: porthole book tower from parts (Studio only)
- 4641e7726 Town rebuild batch 2: book-stack spire from parts (Studio only)
- 1a902306b Town rebuild batch 2: book apartments from parts (Studio only)
- 2f98ab34b Town rebuild batch 2: open-book hall from parts (Studio only)
- 09d512d09 Town rebuild batch 2: book-stack garden from parts (Studio only)
- 44ce3a31b Town rebuild batch 1 in town (saved to Roblox v1213): old colour entries and the station's invisible walls removed
- 4513f10f8 Town rebuild: shading pass after all buildings are in (Alan)
- 90580be3f Town rebuild batch 1: review fixes (brighter toy bricks, taller studs, clock and notebook tops and steps, brick courses); real helper cost
- 9febc51b3 Town rebuild batch 1: milk carton, brick water tower and monorail station south from parts (Studio only)
- b86f72138 Town rebuild: one helper per building; matched colours in the kit, one preview per building
- Queued: Alan's look and per-batch swaps, his two upload calls, tests, shading pass, frame-rate check, phone join, backlog walk-through.

## KNOWLEDGE UPDATED
- `docs/plan/TOWN-REBUILD-PLAN.md`: Cost (real cost), Status (batch 1 in town v1213; 38 built for Alan's look), shading-pass step.
- `docs/decisions/`: town-rebuild-helpers (five at a time, queued) and town-shading-pass-last (+ README lines).
- `docs/workshop/lessons.md` ("Rebuilding a building from parts"): parallel helpers, display sleep, light swings, SmoothPlastic mirror, corrugated edges, kept-mesh names, ray scans see hulls.
- `docs/systems/performance.md`: Code table rows for all 43 `*_parts.luau`. `state/STATE.md`: top bullet. Memory: studio-not-drawing (nudge only while needed). Checker: OK (289 pages).
- AAR: planned all 38 + reviews overnight; done, one fix round per batch. Cost ran 2x the guess (~300k vs 150k), mostly scans and colour steps; screenshots lost ~50 minutes to display sleep before the turn-held nudge. Next time: start the turn-held nudge with the queue.

## POINTERS
- Page `.planning/town-rebuild/index.html`; pictures/notes `.planning/town-rebuild/<name>-old-new.jpg|-note.md`; queue + spots `.planning/town-rebuild/queue.json`; reviews `.planning/town-rebuild/reviews/batch*-review.md`.
- Tools: `tools/art/town_swap.luau`, `town_kit.luau`, `town_preview.luau`, `town_measure.luau`; buildings `tools/art/<snake>_parts.luau`.
