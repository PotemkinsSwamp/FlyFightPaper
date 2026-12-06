# HANDOFF — 2026-12-05 — Second map: lab layout sketch approved ("that works"); next the piece-by-piece model list

**Labels:** kind=product+docs · lane=second-map-lane · branch=main · issues= · areas=docs/plan/SECOND-MAP-PLAN.md, docs/decisions/2026-12-05-second-map-science-lab.md, docs/plan/IDEAS.md, docs/workshop/lessons.md, .planning/second-map/
**Time:** 2026-12-05 21:40 -05:00

★ START HERE: Goal (Alan): know every piece of the science-lab map and how each one gets made, before anything is built. Opening action: go through every piece in the approved 3D sketch (artifact "Science Lab Layout", https://claude.ai/artifact/RoHxgps3cF9vJpuzrPPBRJ, source `.planning/second-map/layout/index.html`) and, for each, describe it, search Roblox's free Creator Store for an existing asset, and decide: plain Roblox parts, a Creator Store asset, a Tripo reference model, or "too advanced: replace it or get creative". Lab tables first (Alan expects plain parts: "just a box with the top on it", but look for an asset). Then Codex reference pictures for the pieces that need one. Done when Alan OKs that list.

> Read on demand: AGENTS.md → this file → `docs/plan/SECOND-MAP-PLAN.md` (the one page for this map: vision, layout versions, play spots, models, still open) and the decision `docs/decisions/2026-12-05-second-map-science-lab.md`. Previous lane handoff: `handoff-2026-12-05-second-map-lane-lab-layout-sketch.md`. Memories: creator-store-first, codex-for-pictures-and-blender, plan-before-building-features, rebuild-fixes-model-faults.

## STATE (verify before acting)
- HEAD `99c7d8820` (main) plus this handoff's commit; pushed (hook prints "github: pushed"). Confirm: `git log --oneline -3`.
- No game code, place file, Studio or Roblox upload touched. Docs checker OK: `python tools/check_docs.py`.
- Sketch: 6 published versions; the page lists every piece with its route and a "Play spots" list. Tested locally (no errors) by serving a copy with three.js beside it (the app's browser pane has no internet).
- Tripo (website, Alan's Pro plan, his Chrome): 4,980 credits left; API key has 0. Models (~150 MB each, out of git): `.planning/second-map/tripo/{volcano-v2,microscope-v1,beaker-tower-v1,flask-tower-v1,skeleton-v1}.glb`.
- Cost this session: Opus main only, no helper agents (~58% context at handoff). Codex pictures ~307,000 tokens (12 jobs, Alan's ChatGPT plan). Tripo 420 credits.

## NEXT ACTION + PLAN
1. Piece list (goal above). Each row: what it is, size from the sketch, route, Creator Store find (link + what its scripts do, read before use), and for Tripo/odd pieces why. The skeleton is already "Creator Store first" (Alan: the Tripo one has too many bones to rebuild). Show Alan the list; his OK closes this step.
2. Codex reference pictures (front + back in one job for anything that may go to Tripo; one picture for parts-built buildings), each against concept B's look.
3. Later, each with Alan's go: how-it-works notes for the moving pieces (fog damage numbers, hamster tubes and hamster, Newton's cradle, fire-extinguisher cloud, upward fans), then building.
- HOLDS (Alan's explicit go, each): every Tripo batch (credit cost first); Roblox uploads; place saves; Studio Play; any new mechanic or number; splitting this session off (`detach_session` "self", can't be undone; he said "eventually").

## DECISIONS & WHY (all Alan's, 2026-12-05; full text on the plan page and the decision note)
- Science lab, at real size, not a lab-themed copy of the town. Concept B is the start; the plan page's words win.
- Players at the 6 outside benches (2 each, hangars on top), 2 service benches at the ends, nobody in the middle; giant papier-mâché volcano on the centre table (tunnel through it; later the eruption event).
- Middle benches and two big islands carry kid-built lab buildings; town buildings reused where they fit. Middle benches sit between the hangars' launch lanes (330 studs straight out of every hangar stay clear).
- Floor: dry-ice fog 0-60 studs (raised from 50 so tubes fit under it); you can't hide in it (soaks after 1 s); islands stick out (carts, stools, skeleton, cabinet, ladder). Bots: harder ones dive in to escape, some hunt in by guessing.
- The lab's special area = the class hamster's habitat: open-top cage in a bench gap (blocks no hangar); one tube loop round the lanes under the fog (never through a bench), clear inside (no fog, no damage), 56 wide; branches to 5 openings facing up, rims just out of the fog (by the volcano both sides, both long-wall bench gaps, south-east corner); the hamster walks the tubes, pops up whack-a-mole, goes home, folds any plane but the smallest. Volcano cave rejected ("too much"); no new vents.
- Upward fans like the town's in the middle of both big islands; no beaker updrafts (players would have to learn it); floor fans out (unsure). Fire extinguisher on the wall: shoot it for a cloud. Hanging planets swing as a giant Newton's cradle. Six speed bolts, ring stand, magnifier ring, magnet arch, textbook bridges, cart shelves, tunnel: the play spots.
- Pictures from Codex; Tripo credits only for models, each from a level front+back pair (one Codex job) in multi-view.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs rules, commit by exact path, push after each commit, Creator Store first, read free models' scripts). Another session owns `docs/plan/BETA-ROADMAP.md` and `state/STATE.md`: this lane did not touch them.

## CARRY NOTES / GOTCHAS
- Studio MCP has Creator Store search (`search_asset`); Studio wasn't opened this session. Searching is read-only; inserting into the place is not (hold).
- Claude in Chrome can drop off: `list_connected_browsers` empty = extension signed out; Alan signs in.
- Sketch edits: cutting a range of the page between two markers deleted two pieces once (plant, molecule model); check the panel's piece counts after every edit.
- Open on the plan page: day 1 or Update 1; room size beside the town; how-it-works numbers; floor fans.
- Backlog idea (IDEAS.md): the maps as neighbouring rooms seen through each other's windows, recess joining all three, a fly-across between maps.

## WHAT SHIPPED / OTHER QUEUED
- Since the last lane handoff (`e5462c502`): `921ef2455` play spots; `080029caa` hamster tubes as the special area, upward fans, benches clear of launch lanes; `52a13fe13` tube loop, whack-a-mole hamster, Newton's cradle; `2db5e9888` openings face up, branches, open-top cage, east bridge moved.
- Earlier this session: `55529d0e7` `86388eb0f` `123cea199` `b89c369db` `93e5520b6` `5eeaf4656` `8fde86bd1` `e5462c502` (see the previous lane handoff).

## KNOWLEDGE UPDATED
- `docs/plan/SECOND-MAP-PLAN.md`: layout versions 1-6, play spots, fog 60, hamster habitat, Newton's cradle, open questions.
- `docs/decisions/2026-12-05-second-map-science-lab.md`: hamster habitat, upward fans, cradle added.
- `docs/workshop/lessons.md`: Tripo front+back; concept copying the town; browser pane without internet (earlier this session).
- Checker: OK (335 pages).

## POINTERS
- `.planning/second-map/`: `layout/index.html` (sketch), `lab-room-b.png` (concept), `refs/` (Alan's lab photos), `views/` + `tripo/` (model inputs, renders, `tripo/all-models.jpg`), `codex-*.txt` (briefs).
- AAR: the layout took six rounds of Alan's notes in one sitting, each cheap (one page edit, no agents); his drawn-on screenshot settled the tubes faster than words. Waste: an edit that cut a page range and lost two pieces (caught by the piece counts).
