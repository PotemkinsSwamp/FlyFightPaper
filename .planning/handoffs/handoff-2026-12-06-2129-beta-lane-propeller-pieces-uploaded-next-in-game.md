# HANDOFF — 2026-12-06 — Propeller booster's Roblox pieces uploaded and approved; next the game learns them

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=tools/art/propeller_booster.py, tools/art/booster_preview.py, tools/art/upload_paper.py, tools/art/skin_looks.py, assets/models/planes/booster-propeller, assets/models/planes/skin-sheet, config/skin-pieces.json, docs/decisions, docs/workshop
**Time:** 2026-12-06 21:29 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo, the propeller first. Its nine
pieces, one picture and four skin copies are on Roblox (Alan's go, all approved), but the game still shows the old
boosters. Next: **the game learns the new pieces** (the Spool Booster's model becomes the propeller, at its measured spot
on every body); done when the tests pass and Play shows it on all six bodies as the previews do, in team and
free-for-all colours, with a skin on and under the whole-shape skins.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (pieces, spots, motion numbers, the hits ruling) and lessons.md "Making 3D models" (first five entries) + "Uploads" (first entry, Norton).
> Memories: studio-play-is-shared, mute-studio-tests, play-runs-to-check-are-authorized, edit-tests-have-plugin-rights, dev-button-not-workspace-switch, soft-edges-not-outlines.

## STATE (verify before acting)
- HEAD `139e3319d` + this handoff's commit (main), pushed by the commit hook (plain `git push` says "no upstream": normal here). Confirm: `git log --oneline -7`.
- Tests: not run this session; last 880/880 in Play. Since then only `src/generated/SkinPieces.luau` (+4 entries no part is named after yet) and `skin-looks.rbxmx` (+104 looks) changed in the game's files: run the tests before building on them (DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Studio: FlyFightPaper open in Edit (ids change: `list_roblox_studios`); only a read-only `LoadAsset` lookup ran there. Place NOT saved since v1488 (Alan's go). "Chum-a-Chum" is Alan's other project: never touch.
- Uploaded (ids in `assets/models/planes/booster-propeller/uploads.json` and `planes/skin-sheet/uploads.json`): `color.png`, nine piece meshes, four skin-copy meshes; every one "Approved" (the picture read back with the Assets API).
- Rebuild the pieces: `D:/Blender/blender.exe -b --factory-startup --python tools/art/propeller_booster.py -- OUT --roblox=assets/models/planes/booster-propeller` (re-exporting changes the files: uploaded ones would no longer match). Spots: `... booster_preview.py -- OUT assets/models/planes/booster-propeller spots`. Previews: `... builds=starter,swept,heavy,heavy2,slim [band=medium] [skin=assets/models/planes/skins/<id>.png]`.
- Cost this session: 1 Opus reviewer subagent (138,535 tokens), about 14 Blender runs, 14 uploads, no Codex, no Play; about 30 min; primary context ~42% at handoff.

## NEXT ACTION + PLAN
1. **The game learns the propeller.** `pieces.rbxmx` gets the new `boost_spool` model (pieces, their boxes and the per-body
   spots are in `booster-propeller/pieces.json`; today's `Aircraft.build` only knows one height per body, `BoosterDrop`),
   the propeller rests turned 45°, `plane_assembly.py` stays in step, `SkinFit` lifts the booster by its strap (today it
   lifts by the highest part, which would now be a blade tip), hits and crashes per Alan's ruling below. Check: tests
   green; Play screenshots on all six bodies against `.planning/boosters/propeller/pieces/for-alan-2-on-planes.jpg`;
   team and free-for-all strap colours; one printed skin; each whole-shape skin (they were NOT checked offline).
2. Motion in Play (decision note: 5 turns a second, 1.2 s wind-down, backward twirl on a speed bolt, band tight / medium /
   slack by tank, rest at 45°), wind-streak particles, 60 FPS with 12 planes, 3 licensed sound choices, the product renamed.
3. Then the balloon, then the bottles (same steps).
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Review stop rule: the look is approved and uploaded; in-game work is judged in Play by Alan, not by another reviewer round. The balloon and the bottles each get ONE reviewer pass on the assembled preview plus close-ups (this session's pass found no model fault, only sheet wording).

## DECISIONS & WHY (this session)
- **Hits and crashes (Alan):** the propeller booster counts like today's boosters: sticks, strap, tape, wire, the tight band and the propeller at rest can be hit and can crash; the two bands not showing do not count.
- **Upload go (Alan):** "yes, go ahead with the upload", after the two sheets in `.planning/boosters/propeller/pieces/`.
- **Courier Fold: 0.77 studs ahead of the body's back end, not the planned 0.33.** At 0.33 the strap stood half under a step in the belly. Rule now: the belly may rise at most 0.16 studs (before scale) along the strap's top. Alan saw it on the sheet.
- **Strap sunk into the belly** until its back edge touches, but the blades' disc keeps 0.08 studs from the belly and every tail: 0.18 / 0.23 / 0.07 on Courier / Cardboard / Toilet Roll; only 0.04 on Classic, Swift and Racing (a 0.10-0.12 gap stays at the strap's back, as in the preview he OK'd).
- **Nine pieces:** stick, tape, strap-L, strap-R, wire, propeller, band-tight / -medium / -slack. Only the strap halves carry `Region=paper` (team tint). The tape has NO region on purpose: `Aircraft.paint` turns `Region=tape` yellow.
- **Skin copies have no crease picture** (mesh only): `skin_looks.py` and `upload_paper.py sheet meshes` now accept a copy without `normal`.
- **Colour picture only**, no roughness or bump picture: Roblox applies none when a SurfaceAppearance has none (docs checked).
- Reviewer notes taken: strap shown in team colours on the pieces sheet, plain-word headings. Left as taste: on the Courier Fold close-up the sunk strap reads as two posts; a skin hides the wood (Alan's rule).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; alan-does-play-checks; no-quality-cuts-for-fps; hand-made-not-generic-roblox; look-at-textures-before-upload; mute-studio-tests.

## CARRY NOTES / GOTCHAS
- `pieces.json` `spots` = where the booster's own origin (the sticks' front tip) sits in the plane's frame, studs before the body's scale; a piece's place = spot + its `centre`. `hub`, `disc_radius`, `strap_top` are in the booster's frame.
- `HitShapes.place` turns EVERY MeshPart of a plane's Appearance into a crash shape, and into a hit shape unless its Transparency is 1: three band parts on the server model would all crash. How the bands swap is open (method is yours); the ruling is only that hidden bands don't count.
- `src/client/WeaponMotion.luau` already moves welded parts (a local copy drawn moved, the original hidden): look there before inventing a way to spin the propeller.
- Uploads from this PC fail with CERTIFICATE_VERIFY_FAILED until `REQUESTS_CA_BUNDLE` points at certifi's list joined with Norton's `wscert.pem` (lessons.md, "Uploads").
- `upload_paper.py sheet meshes FILE` rewrites `config/skin-pieces.json` at once; the skins lane's `generate_config.py` baked it into `src/generated` mid-task. Commit config, generated and `skin-looks.rbxmx` together.
- The five OLD Spool Booster skin copies (`boost_spool-paper-L` ...) are still listed in `config/skin-pieces.json`; `skin_sheet.py` insists on 98 pieces. Clear them out once all three boosters are replaced, not one at a time.
- `booster_preview.py` reads propeller-shaped keys (`strap_top`, `hub`, `disc_radius`): the balloon and bottles will need their own touching part and swept shape. `upload_paper.py`: add their folders to `FOLDERS`.
- A piece FBX read back into Blender is 1/100 size unless imported with `global_scale=100`.
- The skins lane works in parallel with uncommitted files here, `docs/workshop/lessons.md` included: stage only your own paths (for a shared file, commit your lines alone through the index).
- `sheet_tools.py map` rewrites `.planning/boosters/propeller/piece-map.png`: `git checkout --` it after the check. `model.blend` is left off the GitHub copy.

## WHAT SHIPPED / OTHER QUEUED
- 119072c0e Propeller booster cut into its nine Roblox pieces, with a spot on every body and skin copies (files only, not uploaded)
- ea5b5f2cd Propeller booster uploaded: its picture, nine pieces and four skin copies
- 801aa66ad Propeller booster: mesh numbers recorded; its skin copies listed for the skins (not in game yet)
- 5d310f166 Docs: propeller booster's pieces uploaded and approved; next the game learns them
- 139e3319d Decision: the propeller booster can be hit and can crash like today's boosters
- (this handoff's commit: the handoff and LATEST.)
- Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): status; the nine pieces, every body's spot and strap depth, the upload go, the hits ruling.
- planes-and-hangar.md "Where it stands": pieces uploaded, where the ids and spots are, what the game does not know yet.
- tools.md: `propeller_booster.py --roblox`, `booster_preview.py` (pieces folder, `spots`, `builds=`, `skin=`), `upload_paper.py propeller`.
- lessons.md: look at each body's side view before trusting a placement sweep (the belly step); FBX 1/100 size on import; a config rewritten mid-task gets baked in by the other session.
- STATE.md booster line. No playtest note (Alan: no notes; nothing new in the game). Checker: OK (345 pages).

## POINTERS
- `assets/models/planes/booster-propeller/` (pieces.json, uploads.json, color.png, nine FBX); `assets/models/planes/skin-sheet/boost_spool-{stick,strap-L,strap-R,propeller}.fbx`; `.planning/boosters/propeller/pieces/for-alan-1-pieces.jpg`, `for-alan-2-on-planes.jpg`.
- `tools/art/plane_pieces.py` (`weapon()` is the nearest pattern for a model built from a pieces.json), `tools/art/plane_assembly.py:143`; `src/shared/Aircraft.luau:235` (booster placement), `:99` (colours), `:104` (paint); `src/shared/SkinFit.luau:416-427` (booster lift); `src/server/HitShapes.luau:62` (`place`), `src/server/FlightService.luau:264` (colliders); `src/client/PlaneLooks.luau:159` (`dressPart`); `src/client/CombatEffects.luau:330` (today's boost trail).
