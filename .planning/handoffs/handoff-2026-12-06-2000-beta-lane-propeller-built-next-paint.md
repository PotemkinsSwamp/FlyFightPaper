# HANDOFF — 2026-12-06 — Propeller booster's plan OK'd and its shape built; next the paint pass

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=tools/art/propeller_booster.py, .planning/boosters/propeller, docs/decisions, docs/workshop
**Time:** 2026-12-06 20:00 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo, the propeller first. Its shape
is built and passes count, size and close-up checks (`.planning/boosters/propeller/round-07/check.jpg`). Next: the
**paint pass** (wood grain, crease lines, crevice shadows baked into one 1024 picture; strap white for the team tint),
one independent review of the painted close-ups, then a preview for Alan (on the starter, chase view) before any upload.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (the OK'd propeller plan: position, strap, band, motion numbers) and the concept-to-blender skill (steps 5, 7-9).
> Memories: visual-qa-before-showing, roblox-mesh-import-gotchas, plain-vertex-colour-pieces, look-at-textures-before-upload, hand-made-not-generic-roblox, assembled-preview-before-upload.

## STATE (verify before acting)
- HEAD `cf6af37d7` + this handoff's commit (main), pushed by the commit hook (plain `git push` says "no upstream": normal here).
- Tests: not run this session (no game code changed); last 880/880 in Play. Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio `fd7850d9-4cb8-4834-a11f-41ce2cb57877` (ids change; `list_roblox_studios`); only read from this session. Place NOT saved since v1488 (Alan's go). "Chum-a-Chum" is Alan's other project: never touch.
- Rebuild the model: `D:/Blender/blender.exe -b --factory-startup --python tools/art/propeller_booster.py -- OUT [--only=6,7,8] [--band=tight|medium|slack]`;
  checks: `python .claude/skills/concept-to-blender/sheet_tools.py map .planning/boosters/propeller/map.json .planning/boosters/propeller/build-parts.json`,
  `... sheet_tools.py numbers .planning/boosters/propeller/map.json OUT/mesh.npz`, `python .claude/skills/concept-to-blender/match_views.py .planning/boosters/propeller/map.json OUT`. All green at round-07: 3,832 triangles (band 1,752, sticks 568, blades 712).
- Cost this session: no agents, no Codex, no Play runs; ~45 short Blender runs (seconds each); ~4.5 h; primary context ~42% at handoff.

## NEXT ACTION + PLAN
1. **Paint pass** in `propeller_booster.py`: UVs, one 1024 colour picture baked in Cycles (base colours sampled from the sheet, wood grain on the sticks, dark lines only on tape, strap and blade rims (faceted tubes would stripe), crevice shadows; strap near-white so `Region=paper` tints it to the team colour). Three bands share the atlas; bake each band's shadows away from the others. Done when the painted close-ups (`match_views.py`) read like the sheet and one independent reviewer (close-ups + cards + exceptions only) finds no shape or surface fault worth fixing.
2. Preview for Alan: assembled on the starter plane, propeller behind the body, chase view and close-up; leftovers listed first. Alan's go before any upload.
3. Then Roblox: separate meshes (sticks, strap, tape, wire, propeller = hub + blades, three bands), FBX turned 180°, a per-body number for how far back it sits (Standard Mk2 0.33 and Heavy 0.77 studs short of the body end; others hub 0.15 behind it), shape skins checked (they only move boosters up/down: the propeller may poke into a skin's tail), skin-sheet copies for stick, strap and blades so skins print on them. Then motion in Play (numbers in the decision note), wind-streak particles, 60 FPS with 12 planes, 3 sound choices.
4. Then the balloon, then the bottles (same steps; test whether "just behind the body" suits them too).
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Review stop rule: one independent review per module or picture; fix real faults, then show Alan with the leftovers first. No second review round unless a fix changed the shape.

## DECISIONS & WHY (this session)
- Measured plan OK'd (Alan): 11 pieces, sizes from side + top; the hub sits on the shaft with equal blades (the sheet draws it 8 px off-centre).
- **Propeller just behind the body's back end** (Alan's idea, measured on all 36 body x tail mixes): at today's booster spot the top blade cut into 4 of 6 bellies; behind the body it clears all, and the chase camera sees the whole disc.
- **Strap 0.06 studs (model scale) taller than drawn**: tails 1-5 hang low and came within 0.03 of the blade; now 0.11+.
- **Band 9 / 5 / 2 coils** (Alan, after I found my plan-time count of 15 was wrong; the sheet draws 9): sags 0 / 0.06 / 0.15 studs; switch at 2/3 and 1/3 of the tank.
- Ignored views (Alan's ruling: front/back don't lead): top view's sideways propeller, front/back stacked sticks, front/back wide band loops, front/back hollow A-frame strap. All boxed on the map.
- Shaft ends in a 30 px nail head set into the bead (the back view's grey disc); cards for shaft, blade thickness and band width corrected to what the sheet really draws (reasons on the cards).
- The sticks are the model's "body" (part 0) so every close-up keeps them.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; concept-to-blender skill; design-theory on every picture; hand-made-not-generic-roblox; no-quality-cuts-for-fps; look-at-textures-before-upload; mute-studio-tests.

## CARRY NOTES / GOTCHAS
- Two Blenders: `D:/Blender/blender.exe` (5.1, the skill tools use it) and `C:/Program Files/Blender Foundation/Blender 5.3`.
- Check renders have shadows off (the sheet is lit evenly); turn them on for the game-look preview.
- The sheet draws 5 px outlines: true edges sit at the outline's middle (stick 55 px edge to edge, card 52: within 5%).
- The clearance scripts were scratch (gone); the method is in lessons.md ("A booster's position").
- The skins lane works in parallel and commits its own files (Rares); stage only your own paths.

## WHAT SHIPPED / OTHER QUEUED
- cc63df067 Propeller booster measured plan: piece map, sizes in studs, belly clearance on every body
- c21b94caf Propeller booster: measured Alan's idea of the propeller just behind the body on every body and tail
- cf6af37d7 Propeller booster built in Blender to its measured plan: every piece passes count and size checks against the sheet (not uploaded)
- (this handoff's commit: decision note band numbers, map Q4, planes page, lessons, STATE.)
- Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): status, the propeller's OK'd plan, band 9/5/2. planes-and-hangar.md "Where it stands" 2026-12-06: boosters being remade. tools.md: `propeller_booster.py`. lessons.md: count repeats at 4x with a mark each; ray-test a booster position on every body x tail. STATE.md booster line. Checker: OK (345 pages).

## POINTERS
- `.planning/boosters/propeller/` (map.json, piece-map.png, clearance.png, propeller-at-the-back.png, build-parts.json, round-07/); `.planning/boosters/sheet-propeller.png`; `src/shared/Aircraft.luau:235` (booster placement, `BoosterDrop`); `src/shared/SkinFit.luau:394-427` (shape skins lift boosters); `src/client/PlaneLooks.luau` (skin-sheet copies); `src/shared/Aircraft.luau:104` (`Region` paint).
