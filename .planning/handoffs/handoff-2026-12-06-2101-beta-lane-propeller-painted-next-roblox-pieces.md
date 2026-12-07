# HANDOFF — 2026-12-06 — Propeller booster painted, previewed on the starter and OK'd by Alan; next its Roblox pieces

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=tools/art/propeller_booster.py, tools/art/booster_preview.py, .planning/boosters/propeller, docs/decisions, docs/workshop
**Time:** 2026-12-06 21:01 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo, the propeller first. It is
painted, previewed on the starter plane and Alan OK'd the look ("yes, go ahead with the Roblox pieces"). Next: turn the
one Blender model into its **Roblox pieces** (separate meshes, a spot for every body) and show Alan what will be
uploaded; done when the pieces are ready as files, checked, and his upload go is asked for. Nothing is uploaded yet.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (position, motion numbers, Alan's notes on the preview) and lessons.md "Making 3D models" (first three entries).
> Memories: soft-edges-not-outlines, roblox-mesh-import-gotchas, look-at-textures-before-upload, plain-vertex-colour-pieces, assembled-preview-before-upload, visual-qa-before-showing, powershell-commands-for-alan.

## STATE (verify before acting)
- HEAD `952668afa` + this handoff's commit for the beta lane (main; the skins lane committed `6c5a10241`, `6e6ffc748` in between), pushed by the commit hook (plain `git push` says "no upstream": normal here). Confirm: `git log --oneline -6`.
- Tests: not run this session (no game code changed); last 880/880 in Play. Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: not touched this session (ids change; `list_roblox_studios`). Place NOT saved since v1488 (Alan's go). "Chum-a-Chum" is Alan's other project: never touch.
- Rebuild and check the model: `D:/Blender/blender.exe -b --factory-startup --python tools/art/propeller_booster.py -- OUT [--only=6,7,8] [--band=tight|medium|slack]`,
  then `python .claude/skills/concept-to-blender/sheet_tools.py numbers .planning/boosters/propeller/map.json OUT/mesh.npz` and `python .claude/skills/concept-to-blender/match_views.py .planning/boosters/propeller/map.json OUT`.
  Green at `round-12`: 3,824 triangles with one band; picture 70% used, 0 overlapping spots.
- Preview: `D:/Blender/blender.exe -b --factory-startup --python tools/art/booster_preview.py -- .planning/boosters/propeller/preview .planning/boosters/propeller/round-12 scale=2.64 anchor=1.0516 behind=0.15 top=strap spin=hub,blade rest=45`.
- Cost this session: 2 Opus reviewer subagents (118,772 and 124,319 tokens), about 40 Blender runs of ~12 s, no Codex, no Play, no uploads; about 1 h; primary context ~48% at handoff.

## NEXT ACTION + PLAN
1. **Roblox pieces** for the propeller (files only, then Alan's upload go): separate meshes that share the one picture
   (sticks, tape, strap, wire = hook + shaft, propeller = hub + blades turning about the shaft, the three bands), FBX
   turned 180°; the strap as left and right halves like every booster today (free-for-all planes are red on the left,
   blue on the right: `Aircraft.colours`); a per-body number for how far back it sits (Standard Mk2 0.33 and Heavy 0.77
   studs short of the body end; others hub 0.15 behind it) and how deep the strap goes into each belly; shape skins
   checked (they only move boosters up and down); skin-sheet copies for stick, strap and blades. Done when the files
   pass the look-at-textures check, an assembled preview is shown, and the upload go is asked.
2. After the upload: motion in Play (numbers in the decision note: 5 turns a second, 1.2 s wind-down, backward twirl on
   a speed bolt, band tight/medium/slack by tank, rest at 45°), wind-streak particles, 60 FPS with 12 planes, 3 licensed
   sound choices, renamed product. Play runs to check own changes need no go (muted, never stop Alan's Play).
3. Then the balloon, then the bottles (same steps; reuse `booster_preview.py`; test whether "just behind the body" suits them).
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live; publish (Alan); going public; taking the screen while he's at the PC.
- Review stop rule: the paint method is proven, so the next boosters get ONE reviewer pass, on the assembled preview plus close-ups together; fix real faults (check its size claims against the sheet's rows first), then show Alan with the leftovers first. No further round unless a fix changed the shape.

## DECISIONS & WHY (this session)
- **No hard dark outlines** (Alan): soft edge shading on tape, strap, blades (0.7 of the colour at the edge, gone 6 px in). The planes' creases are ~10% darker than their paper.
- **Wood paler than the sheet** (Alan): craft-stick tan (230,194,136); the sheet's gold blurred into the orange band.
- **Blades rest at 45°** (Alan): upright, the top blade hid against the stick from the chase camera. The model stays upright (the sheet's pose); the rest angle is applied in the preview and later in game.
- **Size kept** (Alan: "I suppose the size is fine"): 2.64 studs on the starter, about 25 px across from the chase camera. The second reviewer wanted 1.4x; not taken.
- Blade outline re-read off the sheet's back view row by row (it was 25% thin near the hub); tip an ellipse through the rows at 122/135/148 px.
- Nail head is a shallow dome under 1 px proud of the bead (a flat disc let the bead poke through; a tall one showed as a stub). The band now runs under the stick's back end into the bead's front.
- The sticks overlap by 1 px (no daylight between them); their unwrap is by hand (Blender's folded the round ends over each other).
- Reviewer notes NOT taken, with reasons: "show more shaft" (the sheet draws the shaft over the bead; rows measured), thicker hook wire and tape (cards and numbers say they match), rounder stick ends vs the other reviewer's flatter sticks (contradicting; shape passed earlier), matte blades (the sheet draws them shiny).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; concept-to-blender skill; design-theory on every picture; soft-edges-not-outlines; hand-made-not-generic-roblox; no-quality-cuts-for-fps; look-at-textures-before-upload; mute-studio-tests.

## CARRY NOTES / GOTCHAS
- **Strap vs belly:** the strap's flat top touches the sloping belly only at its front edge (0.14-stud gap at its back on the starter). Sinking it deeper eats tail clearance (0.11 on tails 1-5): settle it per body in step 1 with the ray test (lessons.md "A booster's position").
- The tape is now close in colour to the paler wood (cream on tan): it reads less; Alan saw it and did not object.
- From the side a thin grey sliver of the nail head shows behind the bead (the sheet's side view draws none).
- `sheet_tools.py map` rewrites `.planning/boosters/propeller/piece-map.png`: `git checkout --` it after the check.
- `model.blend` is left off the GitHub copy by the hook (rebuild it from the script). Two Blenders: `D:/Blender/blender.exe` (5.1, used here) and Blender 5.3 on C.
- The check renders (`round-12/check.jpg`) tint the strap the sheet's blue; the game tints it by team. All three bands are on the picture; `--band` only picks the one left on the model.
- The skins lane works in parallel with uncommitted files in this folder (skin motion, graffiti): stage only your own paths.

## WHAT SHIPPED / OTHER QUEUED
- ac50ed879 Propeller booster painted: one picture with wood grain, edge lines and baked crevice shadows; blade widths re-read off the sheet (not uploaded)
- c7fe8c054 Propeller booster previewed on the starter plane: chase camera, zoom, close-up and side (not uploaded)
- 952668afa Propeller booster after Alan's notes: soft edges instead of hard lines, paler wood, blades rest at 45 degrees (not uploaded)
- (this handoff's commit: Alan's go in the decision note, lessons, STATE, LATEST.)
- Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): status; Alan's notes on the preview (soft edges, size kept, paler wood, 45° rest) and his go for the Roblox pieces.
- planes-and-hangar.md "Where it stands": painted, previewed, where the pictures are. tools.md: `propeller_booster.py` (the picture), new `booster_preview.py`.
- lessons.md "Making 3D models": four script-painting faults that look like dirt; reviewer size claims need the sheet's rows; a sheet's outline is drawing style, rest pose and preview light for pieces under a plane.
- Memory: soft-edges-not-outlines. STATE.md booster line. Checker: OK (345 pages).

## POINTERS
- `.planning/boosters/propeller/` (map.json, round-12/ with check.jpg, close-ups, propeller-color.png, mesh.npz; preview/for-alan.jpg); `.planning/boosters/sheet-propeller.png`.
- `src/shared/Aircraft.luau:235` (booster placement, `BoosterDrop`), `:99` (`Aircraft.colours`, halves), `:104` (`Region` paint); `src/shared/SkinFit.luau:394-427` (shape skins lift boosters); `src/client/PlaneLooks.luau` (skin-sheet copies); `tools/art/plane_assembly.py`; `assets/models/planes/halves.json` (how today's pieces are split).
