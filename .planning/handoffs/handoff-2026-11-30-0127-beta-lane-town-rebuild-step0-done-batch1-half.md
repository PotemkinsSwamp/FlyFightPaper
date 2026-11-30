# HANDOFF — 2026-11-30 — Town rebuild: plan approved, step 0 in town, batch 1 half built

**Labels:** kind=product+infra · lane=beta · branch=main · issues=none · areas=tools/art/town_*.luau, tools/art/town_*.py, tools/art/clock_tower_parts.luau, tools/art/notebook_tower_parts.luau, tools/save_place.py, default.project.json, config/town-colours.json, docs/plan/TOWN-REBUILD-PLAN.md, docs/systems/performance.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-30 01:27 -05:00

★ START HERE: Goal: near-instant phone joins with the town's look kept. Alan approved the [town rebuild plan](../../docs/plan/TOWN-REBUILD-PLAN.md) (order, step 0, batch 1, place save). Step 0 is in town and saved. Batch 1: clock tower and notebook tower are built and colour-matched (Studio only). Next: build **milk carton tower, brick water tower, monorail station south** the same way. Then one independent review of all five old-beside-new pictures, cheap fixes, and Alan's look. Done when Alan says go and the five stand in town, saved.

> Read on demand: AGENTS.md → this file; the plan's "Status"; [lessons, "Rebuilding a building from parts"](../../docs/workshop/lessons.md) (its last item is new); `tools/art/town_kit.luau` header (how to run a building). Memories: hand-made-not-generic-roblox, visual-qa-before-showing, look-at-textures-before-upload, studio-play-is-shared, big-workflows-cost.

## STATE (verify before acting)
- HEAD `9dcb24291` (main), pushed (the push hook copies to GitHub). Confirm: `git rev-parse --short HEAD`. `docs/research/PRICING-RESEARCH-2026-10-18.md` and `docs/systems/economy-and-shop.md` were already modified before this session: not ours, leave them.
- Tests not re-run (no game code changed); last known 810/810. Docs checker OK (287 pages): `python tools/check_docs.py`.
- Studio: Edit, cloud place "FlyFightPaper(First Fold)", **saved to Roblox v1194**. In town: bell tower (409 parts), abacus hall (126), stacking-cup tower (316), each rebuilt part marked with the attribute `Rebuilt = "<building>"`. Today's 68 old pieces are in `ServerStorage.TownOld.<building>` (never sent to players; `town_swap.luau` with BACK = true restores one).
- Unsaved, needing no save: `Workspace.PilotCompare` holds `Old-clock-tower` (x 3000, z 0), `NewClockTower` (x 3300, z 0), `Old-notebook-tower` (3000, 400), `NewNotebookTower` (3300, 400). The scripts rebuild all of them. Nothing in town is hidden (preview restored).
- Local copy: `FlyFightPaper-WORKING.rbxlx` is from 2026-11-18. Alan's job, when convenient: File > Save to File in Studio (I can't do it without desktop control).
- Cost this session: no subagents, no Codex, no uploads. Primary context at handoff ~42%.

## NEXT ACTION + PLAN
1. For each of milk carton (plan centre 90.8, -531.0, yaw 0), brick water (-90.5, -407.0, yaw 90) and monorail south (0, 450, yaw 0):
   - scan its four walls with `town_measure.luau`; use compare spots z = 800, 1200 and 1600;
   - read the scans with `town_depth.py` / `town_features.py` and look at today's in town;
   - write `tools/art/<name>_parts.luau` on the kit;
   - match colours in town with `town_preview.luau`: same camera old vs new, sample spots, scale per channel, two steps.
2. One independent review pass of the five old-beside-new pictures (in town + close-up). Apply the cheap fixes, then show Alan. **Stop rule:** no second review round unless a fix changed the look.
3. On Alan's go: `town_swap.luau` for each building (TO_TOWN = `CFrame.new(cx, 0.6, cz) * CFrame.Angles(0, -rad(yaw) + pi, 0) * PLACE:Inverse()`). Then:
   - check each building's bounds output (old vs new within ~3 studs);
   - drop its old keys from `config/town-colours.json`, then `python tools/generate_config.py`;
   - save to Roblox, commit.
4. Then, as Alan ordered: the frame-rate check at the projected part count, his phone join, the release backlog walk-through.
- **HOLDS (Alan's go, each):** each batch's look (old-beside-new) before it goes into town; any upload (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; any big multi-agent workflow (cost first). No desktop control while he's at the PC.

## DECISIONS & WHY (this session)
- **The place is now the town's copy** (`save_place.py` keeps the working file's `CityToys`). Studio's town has hand edits the repo file (`city-toys-v4.rbxmx`, last changed 2026-10-25) lacks (35 more pieces). So the planned "parts-list files" plumbing was dropped: smaller and safer.
- **Rebuilt parts go in loose, named `<building>/<module>-<part>`.** That is how the bots' hole finder (`AirRoutes:findHoles`, top-level parts only), the winners' scene and the crash checks find a building. The exception is names code looks up: `KEEP` (`clock-hour`, `clock-minute`, turned by TowerClock).
- **The notebook's spiral is metal rods with ball bends** (14-segment loops, only the outside bits built), not the planned shared ring shape. Parts need no upload or go; offer the ring shape only if Alan or the reviewer finds the rods poor.
- **Clock tower hands stay fixed at ten past ten**, as painted today. Making them turn would change an approved look, so that needs Alan.
- **Part counts run higher than planned:** clock tower 399, notebook 498 (windows on every side), so the town may reach ~20,000 parts, not ~17,000. The frame-rate check decides.
- Removed the stale `GoodGameClip` entry from `default.project.json` (file deleted 2026-11-20, nothing reads it). It had broken every `save_place.py` run since.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and model router. Memories: hand-made-not-generic-roblox, match-the-approved-concept, look-at-textures-before-upload, visual-qa-before-showing, plan-before-building-features, big-workflows-cost, no-surprise-desktop-control.

## CARRY NOTES / GOTCHAS
- **A building can own pieces with other names.** Before a swap, look for them inside its footprint: the bell tower's `clock-face`/`clock-hour`/`clock-minute` went unstashed at first, and two sets of hands overlapped (fixed, v1194). Pass such kinds in `ALSO`.
- **Monorail south:** its `monorail-station-south/wall` invisible boxes carry the tunnel's collision (`WALLS` in `tools/town_toys.py`). A parts rebuild must keep the track tunnel open and solid everywhere else: check with a grid of rays.
- Run Luau files through `python tools/studio_cli.py execute_luau '{"code":"<file>",...}'`, so long scripts never pass through the chat. Use FULL=1 plus a redirect for scan output: one wall per run, because results cap near 100 KB.
- Sample colours on flat spots that line up in both shots: today's painted shading makes single spots noisy (notebook).
- Screen captures one at a time. In-town colours only (outdoor light misleads).
- Still open from before: "Asset type does not match" warnings at load; rug patches until its pictures land; Alan republishes for his phone join.

## WHAT SHIPPED / OTHER QUEUED
- `18c1232d2` Town rebuild plan: buildings by file savings, for Alan's OK
- `606afaabf` Town rebuild step 0: bell tower, abacus hall and cup tower in town as plain parts; place keeps the town
- `a76f910aa` Bell tower in town: old clock faces and hands moved out, new hands turn again
- `9dcb24291` Town rebuild batch 1: clock tower and notebook tower from parts (Studio only), shared kit and measuring tools
- Queued: batch 1's last three, the review and Alan's look, batches 2-6, the frame-rate check, phone join, backlog walk-through, then the season pass after the beta.

## KNOWLEDGE UPDATED
- New: `docs/plan/TOWN-REBUILD-PLAN.md` (approved; Status kept current) and `docs/decisions/2026-11-30-town-rebuild-order.md` (+ README line); `docs/HOME.md` links the plan.
- `docs/systems/performance.md`: "Where it stands" step 0 + batch 1 line; Code table rows for `town_swap`, `town_kit`, `clock_tower_parts`, `notebook_tower_parts`, `town_measure`, `town_depth`, `town_features`, `town_preview`.
- `docs/workshop/tools.md`: `save_place.py` keeps the town. `docs/workshop/lessons.md`: a building can own pieces with other names (ALSO/KEEP).
- `state/STATE.md` top bullet rewritten. Checker: OK (287 pages).
- AAR: the plan was step 0 plus all five of batch 1. Step 0 shipped, but its first save (v1192) carried the duplicate clock bug, which I caught on the next close look and fixed (v1194). Only 2 of 5 batch-1 buildings got built before the context limit: measuring sculpted towers (4 wall scans, in-town colour steps) costs ~8 captures a building. The lesson is recorded (lessons.md). No other routing needed.

## POINTERS
- Building positions: `assets/rug/replan-v4.json` (centre, yaw, scale = 1 for all).
- Worked examples: `tools/art/clock_tower_parts.luau`, `tools/art/notebook_tower_parts.luau`; pilots `bell_tower_parts.luau`, `abacus_hall_parts.luau`, `cup_tower_parts.luau`.
- Concept renders: `assets/models/<building>/render-front.png` (the in-town look is the target, not the render).
