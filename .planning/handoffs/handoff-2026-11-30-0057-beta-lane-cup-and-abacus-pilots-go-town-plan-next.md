# HANDOFF — 2026-11-30 — Cup tower and abacus hall pilots: both "go"; next: the town plan

**Labels:** kind=product+infra · lane=beta · branch=main · issues=none · areas=tools/art/abacus_hall_parts.luau, tools/art/cup_tower_parts.luau, tools/art/cup_shape.py, tools/art/make_materials.py, assets/materials, assets/models/stacking-cup-tower, docs/systems/performance.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-30 00:57 -05:00

★ START HERE: Goal: near-instant phone joins with the town's look kept. All three parts-rebuild pilots are approved: bell tower, abacus hall (24 files -> 0 own) and stacking-cup tower (16 -> 1). Next: **the town plan**, for Alan's OK before any building changes. List the town's buildings by file count; today's per-building count is in DECISIONS below. Say for each how it gets rebuilt (parts, a kept or reused shape, shared materials) and what it is expected to cost after. Keep the game working throughout. Done when Alan approves the plan's order and first batch.

> Read on demand: AGENTS.md → this file; [decision](../../docs/decisions/2026-11-30-cup-and-abacus-pilots-go.md); [lessons, "Rebuilding a building from parts"](../../docs/workshop/lessons.md); the three worked examples in `tools/art/` (`bell_tower_parts.luau`, `abacus_hall_parts.luau`, `cup_tower_parts.luau`). Memories: hand-made-not-generic-roblox, look-at-textures-before-upload, visual-qa-before-showing, plan-before-building-features, big-workflows-cost, studio-play-is-shared.

## STATE (verify before acting)
- HEAD `fc2124772` (main), pushed (the push hook copies to GitHub; main has no upstream, and the "push.autoSetupRemote" note is expected). Confirm: `git rev-parse --short HEAD`. `docs/research/PRICING-RESEARCH-2026-10-18.md` and `docs/systems/economy-and-shop.md` were modified before this session started. They are not ours: leave them.
- Tests: not re-run (no game code changed); last known 810/810. Docs: `python tools/check_docs.py` OK (285 pages).
- Studio is in Edit mode. The open place is "FlyFightPaper(First Fold)", the cloud copy, not the local `.rbxlx`. The last session's PilotCompare was gone at start; the 4 FFP materials were still there.
  - Unsaved, and none of it needs saving: `Workspace.PilotCompare` holds Ground, Ground2, OldAbacusHall (x=3000) and NewAbacusHall (x=3260), OldCupTower (x=3600) and NewCupTower (x=3800). The scripts rebuild all of it.
  - New in MaterialService: "FFP Wood", "FFP Edge Thin", "FFP Cardboard Smooth".
  - The town itself is untouched: checked, 0 pieces left hidden.
- Uploads (all Approved): wood picture `94160362562233`; cup shape model `129830107689940`, mesh `rbxassetid://89358057168661`. The first cup upload `107408398202079` was inside-out and is not used.
- Cost this session: 1 reviewer subagent (Opus, ~162k tokens); 3 free uploads; no Codex. Primary context at handoff ~45%.

## NEXT ACTION + PLAN
1. **Town plan** for Alan's OK, written in plain words. Order buildings by savings. The ~24 towers at 57-79 files each hold most of the town's 2,637 files; bell tower 160, monorail-station-south 109. For each building give: sections, parts vs kept or reused shapes, the shared materials it uses (and any new shared one, which needs a contact sheet and his go), and expected files after. Also say how a rebuilt building replaces today's pieces in `Workspace.Arena.CityToys`, keeping collision, the "town shapes" loading wait and `config/town-colours.json` working.
2. Before committing the whole town: a frame-rate check with ~15-20k parts town-wide. Today the bell tower is 409 parts, the abacus 126, the cups 316.
3. Then Alan's phone join on the newest code (publish + Restart servers + cleared storage), then the [release backlog](../../docs/plan/RELEASE-BACKLOG.md) walk-through.
- **Stop rule for looks:** show Alan after one independent review pass plus the cheap fixes it finds. No second review round unless a fix changed the look.
- **HOLDS (Alan's explicit go, each):** any upload (contact sheet or render first); place saves (including a fresh local copy); publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; any big multi-agent workflow (cost first). No desktop control while he's at the PC.

## DECISIONS & WHY (this session)
- **Both pilots kept even though they are cheap** (16 and 24 files; Alan: "Keep both"). They test round shapes and beads; the savings come from the big towers.
- **Cups:** Alan said the cups "have to be sloped". One cup shape (today's cup 3 profile) is stretched to each cup's width and height: 1 file instead of 5. Each cup top lands within 1.5 studs of today's. Windows, door and steps are plain parts placed on the slope, in strips that follow the curve.
- **Abacus:** the cardboard is the same shared picture without its crinkle bumps, at a 12-stud tile ("FFP Cardboard Smooth"); today's abacus kraft is smooth, and the crinkle read as stone. The roof edge reuses the edge picture at a smaller tile ("FFP Edge Thin"). Neither costs a file. Beads are Part + SpecialMesh Sphere, squashed (no file). The new shared "FFP Wood" was cut from today's abacus picture, and Alan approved the upload.
- **Colours are matched on screen in town**, in Edit mode under the classroom light, kind by kind in two measured steps. Today's painted pieces read 30-60% darker there than the plain paint colours; outdoors they matched. The values live in the scripts.
- Accepted losses, which Alan saw: up close the abacus cardboard is smoother than today's speckled fibres, and the left house's roof reads slightly lighter.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and model router. Memories: hand-made-not-generic-roblox, match-the-approved-concept, look-at-textures-before-upload, visual-qa-before-showing, plan-before-building-features, big-workflows-cost.

## CARRY NOTES / GOTCHAS
- Screen captures time out when sent in parallel: take them one at a time.
- The in-town preview trick:
  - Set today's pieces' `LocalTransparencyModifier = 1`.
  - Clone the new build to the town spot with `B * PLACE:Inverse()`, where B is today's building frame from its piece positions (see this session's commits).
  - Capture, then restore, and check that 0 pieces are left hidden.
- Uploads: `REQUESTS_CA_BUNDLE` = certifi + Norton's `wscert.pem` (see lessons). FBX shapes go up with `tools/upload_texture.py --model`. Then `InsertService:LoadAsset(model)` gives the MeshId.
- Earlier carries still open: "Asset type does not match" warnings at load; the rug's plain patches until its pictures land; the last loading commits from 2026-11-29 are not yet published (Alan).

## WHAT SHIPPED / OTHER QUEUED
- `d75354fb0` Abacus hall pilot: rebuilt from plain parts with shared materials (24 files -> 0 own + 1 shared wood)
- `6c49efe6c` Stacking-cup pilot: one sloped cup shape x5 + plain-part windows (16 files -> 1, preview before upload)
- `1a8bb4dc8` Stacking-cup pilot: the one cup shape as an FBX, ready for upload
- `567ae22c7` Pilots: reviewer fixes (cup ends face out, clean window corners, glass catches sky; finer abacus grain, no step flicker)
- `ee6b19c05` Cup shape FBX: hard edge where the lip meets the wall
- `fc2124772` Alan: cup and abacus pilots go; cup shape uploaded; lessons
- Queued: the town plan (next), the frame-rate check, Alan's phone join, the backlog walk-through, the season pass after the beta, the store page last.

## KNOWLEDGE UPDATED
- New: `docs/decisions/2026-11-30-cup-and-abacus-pilots-go.md`, plus its README line.
- `docs/systems/performance.md`: "Where it stands" pilot line, and Code table rows for the 3 new tools plus the wood in `make_materials.py`.
- `docs/workshop/lessons.md`, 4 new lessons:
  - match colours on screen in town;
  - EditableMesh preview before an upload;
  - never use Blender's recalculate normals on a split-piece shape;
  - level tops flicker.
- `state/STATE.md`: top bullet rewritten.
- Checker: OK (285 pages).
- AAR: one avoidable miss. The first cup upload was inside-out (Blender's recalculate flipped the walls); I caught it on the in-Studio check and re-uploaded. The lesson is recorded. The reviewer pass was worth its cost: it found the see-through rim gap and the step flicker.

## POINTERS
- `.planning/abacus-pilot/old-vs-new.jpg`, `.planning/abacus-pilot/wood-contact-sheet.jpg`, `.planning/cup-pilot/old-vs-new.jpg`.
- Per-building file counts: run the Luau counter over `Workspace.Arena.CityToys` (MeshId + SurfaceAppearance maps + decals per `<building>/` prefix).
- `tools/art/blocks.py` holds the Blender builders (exact sizes) for most towers. Measure in Studio when a building was hand-arranged (the bell tower was).
