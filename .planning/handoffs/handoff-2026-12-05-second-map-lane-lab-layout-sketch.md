# HANDOFF — 2026-12-05 — Second map: science lab picked, Tripo reference models made, 3D layout sketch approved as a start

**Labels:** kind=product+docs · lane=second-map-lane · branch=main · issues= · areas=docs/plan/SECOND-MAP-PLAN.md, docs/decisions/2026-12-05-second-map-science-lab.md, docs/plan/IDEAS.md, docs/workshop/lessons.md, .planning/second-map/
**Time:** 2026-12-05 20:52 -05:00

★ START HERE: Goal (Alan): plan Fly Fight Paper's second map, the science lab, until every piece is known and how it gets made. The 3D sketch (artifact "Science Lab Layout", https://claude.ai/artifact/RoHxgps3cF9vJpuzrPPBRJ, source `.planning/second-map/layout/index.html`) is "pretty good", now denser per his notes. Opening action: ask Alan the one open question (the floor fan as a gust to ride: keep or drop), then turn the sketch into a measured layout: lanes between benches checked against a plane's turning circle, each building's size, and the full piece list with its route (Tripo model made / plain parts / Creator Store / reuse from town). Done when Alan OKs that piece list.

> Read on demand: AGENTS.md → this file → `docs/plan/SECOND-MAP-PLAN.md` (the one page for this map); the decision `docs/decisions/2026-12-05-second-map-science-lab.md`. Memories: plan-before-building-features, creator-store-first, codex-for-pictures-and-blender, match-the-approved-concept.

## STATE (verify before acting)
- HEAD `8fde86bd1` (main) plus this handoff's commit; pushed (the hook prints "github: pushed"). Confirm: `git log --oneline -3`.
- No game code, place file, Studio or Roblox upload touched. Docs checker OK: `python tools/check_docs.py`.
- Tripo (website, Alan's Pro plan, in his Chrome): **4,980 credits left**. The API key `TRIPO_API` has 0; never buy credits.
- Models (each ~150 MB, kept OUT of git): `.planning/second-map/tripo/{volcano-v2,microscope-v1,beaker-tower-v1,flask-tower-v1,skeleton-v1}.glb` (+ `volcano-v1.glb`, the leaning first try). Overview: `tripo/all-models.jpg`.
- Cost this session: Opus main only, no helper agents (~45% context at handoff). Codex picture jobs on Alan's ChatGPT plan: 12 finished, ~307,000 tokens (one burner side view stopped part-way). Tripo: 420 credits (6 models × 70, Black Friday half price).

## NEXT ACTION + PLAN
1. Ask Alan: floor fan by the wall as a rideable gust (like today's fans), keep as an idea or drop?
2. Measured layout: today's room is 2,800 × 2,200 × 620 studs, desks/bench tops 108, plane 8 long, speed 45-155 studs/s (`config/gameplay.json`). Check lane widths against turning circles; place hangars (12 players on 6 outside benches, 2 service benches at the ends). Update the sketch; show Alan.
3. Piece list for his OK, each with its route. Already: Tripo models made (volcano, microscope, beaker tower, flask tower); Creator Store first (skeleton: Alan says the Tripo one has too many bones to rebuild; plant); reuse from the town (notebook tower, pencil cup, book-stack spire, tape-roll tower, ruler bridge); the rest plain parts (benches, stools, carts, cabinets, the lab-made buildings).
4. Then, each with Alan's go: Codex concept pictures for the plain-parts buildings; Tripo only for new sculpted pieces (Codex front+back first); Creator Store searches.
- HOLDS (Alan's explicit go, each): every Tripo batch (say the credit cost first); any Roblox upload; place saves; Studio Play; any new mechanic or number (the fog damage numbers and steam beakers need a how-it-works note before any build); splitting this session off (he said "eventually"; the tool `detach_session` with "self" does it, can't be undone).

## DECISIONS & WHY (this session; full list in the decision note and the plan page)
- Science lab picked over observatory and recess. Recess and observatory stay ideas.
- Real lab at real size, NOT a lab-themed copy of the town (Alan rejected that concept). Concept B (`.planning/second-map/lab-room-b.png`) is the starting picture; the plan page's words win over it.
- Players sit at the OUTSIDE benches with hangars on the tops; nobody sits in the middle; a giant papier-mâché volcano on the centre table (stage for a later "failed experiment" eruption, maybe Update 2).
- Floor: dry-ice fog AND islands (carts, skeleton, tall cabinet, stools). In the fog you can't see or be seen (dive to lose a chaser), but you can't hide: after 1 s, 10 health a second (numbers mine, rule Alan's). Harder bots use the fog more; some follow you in and hunt by guessing from your last heading, never by knowing.
- Pictures from Codex; Tripo credits only for models; each model from a Codex front+back pair (one job) through Tripo multi-view. Bunsen burner dropped ("I don't think we want that").
- More density (Alan's notes on the sketch): a big island between each service bench and the volcano, small buildings on the centre table's corners clear of the tunnel, more hanging from the ceiling.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs rules, commit by path, push after each commit). Memories: plan-before-building-features, creator-store-first, prices-need-other-games-first (n/a yet), no-surprise-desktop-control (Chrome extension tools are fine; Alan OK'd Tripo in his Chrome).
- Another session works in this folder on `docs/plan/BETA-ROADMAP.md` and `state/STATE.md`: this lane did not touch them. STATE.md has no second-map line yet (the beta lane's call).

## CARRY NOTES / GOTCHAS
- Claude in Chrome can drop off ("not connected"): `list_connected_browsers` empty means the extension is signed out; Alan signs it in. Tripo Studio: multi-view is the cube icon; slots Front/Left/Right/Back are hidden file inputs (use file upload by ref); set Privacy to Private; Export = GLB 4k, lands in `~/Downloads`.
- Render previews: `C:/.../scratchpad/render_views.py` and `sheet.py` were scratch (gone after reboot); the method is in the dated renders. Blender Eevee shows Tripo glass as grey: the preview, not the model.
- The browser pane can't load CDN scripts for local files: serve a copy with local three.js on 127.0.0.1 to test (lesson added).
- Open on the plan page: day 1 or Update 1; room size; steam beakers; hangar on a bench; floor fan.
- Backlog idea (IDEAS.md): the maps are neighbouring rooms seen through each other's windows, recess joins all three, a fly-across animation between maps.

## WHAT SHIPPED / OTHER QUEUED
- `55529d0e7` Second map: science lab with a giant volcano, concept and Tripo input pictures
- `86388eb0f` Second map: the lab at real size, players on the outside benches, vision written next to the concept
- `123cea199` Second map decision: science lab, players on the outside benches, dry-ice fog and islands on the floor
- `b89c369db` Second map: fog is a quick dive to lose a chaser, soggy damage after a second; bots that use and hunt in it
- `93e5520b6` Second map: Tripo reference models from Codex front and back views (volcano, microscope, beaker and flask towers, skeleton)
- `5eeaf4656` Second map: 3D layout sketch of the science lab, every piece tagged with how it gets made
- `8fde86bd1` Second map: denser lab sketch (two big islands, buildings round the volcano, more from the ceiling); neighbouring-rooms idea
- Queued: Creator Store search for a skeleton and plants; Codex concepts for the parts-built buildings.

## KNOWLEDGE UPDATED
- `docs/plan/SECOND-MAP-PLAN.md` (new, linked from HOME): vision, pick, layout sketch, moving pieces, model list and method, still open.
- `docs/decisions/2026-12-05-second-map-science-lab.md` (new) + its README line.
- `docs/plan/IDEAS.md`: weather events (Update 2) and neighbouring rooms (backlog).
- `docs/workshop/lessons.md`: Tripo front+back from one Codex job; concept copying the town; browser pane without internet.
- Checker: `python tools/check_docs.py` OK (335 pages).

## POINTERS
- `.planning/second-map/`: `refs/` (Alan's lab photos), `lab-room-b.png` (concept), `views/` (Codex front/back), `tripo/` (models, renders, sheets), `layout/index.html` (3D sketch), `codex-*.txt` (briefs).
- AAR: supposed to pick a map then use Tripo credits; actually the pick changed twice (themed copy rejected, then real lab), and the first Tripo model failed until front+back views were used. Cost matched output; the single-picture volcano (70 credits) was the waste, now a lesson.
