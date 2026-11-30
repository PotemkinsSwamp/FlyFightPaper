# HANDOFF — 2026-11-30 — Bell tower rebuilt from parts is "a success"; next: two more pilots (stacking cups, abacus hall)

**Labels:** kind=product+infra · lane=beta · branch=main · issues=none · areas=assets/materials, tools/art/make_materials.py, tools/art/bell_tower_parts.luau, docs/systems/performance.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-30 00:06 -05:00

★ START HERE: Alan wants near-instant phone joins without losing the town's look. The bell tower pilot (plain parts + shared materials) worked; he asked for **two more pilots: the stacking-cup tower and the abacus hall**. Open with each building's piece list and picks for Alan's OK (same shape as the bell tower proposal: sections, what's built from parts, which of today's shapes are kept, file count today vs expected). Done when Alan sees old and new side by side (in town + close-ups) with file and part counts and says go / no-go for each.

> Read on demand: AGENTS.md → this file; [decision](../../docs/decisions/2026-11-30-parts-rebuild-pilot-success.md); [lessons "Rebuilding a building from parts"](../../docs/workshop/lessons.md); `tools/art/bell_tower_parts.luau` (the worked example). Memories: hand-made-not-generic-roblox, look-at-textures-before-upload, visual-qa-before-showing, touch-up-before-showing, studio-play-is-shared, big-workflows-cost. Skill: concept-to-blender (its gate: piece list to Alan before geometry).

## STATE (verify before acting)
- HEAD `75c68ee71` (main), pushed (push hook copies to GitHub). Confirm: `git rev-parse --short HEAD`. `docs/research/PRICING-RESEARCH-2026-10-18.md` and `docs/systems/economy-and-shop.md` were modified before this session (not ours; leave them).
- Tests: not re-run (no game code changed this session); last known 810/810. Docs: `python tools/check_docs.py` OK (284 pages).
- Studio: Edit, Rojo serving. **Unsaved in the open place:** `Workspace.PilotCompare` (OldBellTower copy at x=3000, NewBellTower at x=3260, a green ground plate, both outside the classroom wall) and 4 MaterialVariants in MaterialService ("FFP Cardboard", "FFP Paper", "FFP Edge", "FFP Metal"). Remove PilotCompare before any place save unless Alan wants it kept; the materials stay if the rebuild proceeds. The town itself is untouched (checked: 0 pieces left hidden).
- Published: the last two loading commits from 2026-11-29 are still not published (Alan publishes, then Restart servers).
- Cost this session: 2 reviewer subagent runs (Opus, ~124k + ~136k tokens); 6 uploads (free); no Codex. Primary context at handoff ~45%.

## NEXT ACTION + PLAN
1. **Stacking-cup tower, then abacus hall** (or both proposals in one message): measure today's in-game building in Studio (piece bounds + horizontal ray profile on a copy), list sections, propose parts vs kept shapes, Alan's OK, then build beside a copy, section by section, close-up checked against the same camera on the old. Reuse the 4 shared materials; a new shared material only if a surface needs it (contact sheet + Alan's go before upload). Round cups: Roblox has cylinders but no cones or tapered cups — say up front how the taper is handled (kept shape, stacked cylinders, or wedges) and let Alan pick.
2. Show: side-by-side sheet (in town + close-ups) with file and part counts; one independent reviewer pass before Alan sees it; fix what's cheap.
3. Then: Alan's call on the whole town (plan building by building, game working throughout, every building reports its file cost); a frame-rate check with ~15-20k parts town-wide before committing; Alan's phone join on the newest code (publish + Restart servers + cleared storage); the [release backlog](../../docs/plan/RELEASE-BACKLOG.md) walk-through.
- HOLDS (Alan's explicit go, each): any upload (contact sheet first), place saves (incl. a fresh local copy), publish (he does it), any new mechanic or number, any change to an approved look (each pilot's look is his call), Studio Play while he's working, any big multi-agent workflow (cost first), no desktop control while he's at the PC.

## DECISIONS & WHY (this session)
- Alan picked the **bell tower** for the pilot (over my Clock Tower pick). My picks he approved: keep today's smooth arch (one shape turned 4x = 1 file) and today's roof tip.
- Materials are cut from today's approved bell-tower pictures (grain divided to 0.8 mean so the part colour tints it); the crumpled-paper roof wears the cardboard crinkle at a bigger tile (no extra file). Toy bricks use Roblox SmoothPlastic in sampled colours (zero files; reads the same as today's).
- Roof colour judged **in town**, not outdoors (outdoor close-ups light the old roof darker). Posts: 4 bricks with a soft joint (thin dark joints read as dotted far off).
- Accepted loss: the ribbed cardboard inside the arches (a shape wears one material). Reviewer's final verdict: "mostly"; Alan: "honestly thats a success".

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and model router; memories hand-made-not-generic-roblox, match-the-approved-concept, look-at-textures-before-upload, visual-qa-before-showing, plan-before-building-features.

## CARRY NOTES / GOTCHAS
- **MaterialVariants show only uploaded pictures** (local `rbxasset://` and EditableImage both fail); decals do show local files.
- **Norton breaks Python HTTPS to Roblox**: for uploads/verdict reads set `REQUESTS_CA_BUNDLE` to certifi's bundle + `C:\ProgramData\Norton\Antivirus\wscert.pem` (one command; no setting change). See lessons.
- `tools/art/bell_tower_parts.luau` runs pasted into Studio's command bar / execute_luau (it can't read files); it rebuilt the tower exactly (409 parts). New pilots can copy its helpers (`part`, `tape`, `band`, `reuse`).
- In-town preview trick: set today's pieces' `LocalTransparencyModifier = 1`, put a moved clone at the town spot, capture, then restore and confirm 0 pieces left hidden.
- Earlier carries still open: "Asset type does not match" warnings at load (ids 9113xxxxxx, 1169806635); the rug's plain patches until its pictures land.

## WHAT SHIPPED / OTHER QUEUED
- `c5e8140cd` Bell tower pilot: rebuilt from plain parts with shared materials (166 files -> 4 own + 5 shared)
- `9b0621cc3` Bell tower pilot: four post bricks with soft joints, as today's
- `75c68ee71` Alan: bell tower pilot a success; two more pilots (stacking cups, abacus hall); lessons
- Queued: the town rebuild (after the two pilots and Alan's go), phone join test, release backlog walk-through, season pass after beta, store page last.

## KNOWLEDGE UPDATED
- New: `docs/decisions/2026-11-30-parts-rebuild-pilot-success.md` (+ README line); lessons section "Rebuilding a building from parts" (6 lessons).
- Updated: `docs/systems/performance.md` "Where it stands" (pilot result) + Code table (2 tools); `state/STATE.md` top bullet. Checker: OK (284 pages).

## POINTERS
- `.planning/bell-tower-pilot/old-vs-new.jpg` (final side by side), `materials-contact-sheet.jpg`.
- `assets/materials/*.png` + `*.upload.json` (ids, all Approved); `tools/art/make_materials.py`.
- Today's pieces: `Workspace.Arena.CityToys` children named `<building>/<n>-<piece>`; sources `assets/models/<building>/` (`parts/`, `compare.png`).
