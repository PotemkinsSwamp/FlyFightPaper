# HANDOFF — 2026-12-07 — Balloon Booster in the game ("looked good"); Twin Bottle Rockets built, OK'd and uploaded; next they go into the game

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/BoosterSpin.luau, src/client/BoosterMotion.luau, src/server/HitShapes.luau, tools/art/bottle_booster.py, tools/art/booster_kit.py, tools/art/booster_preview.py, tools/art/plane_pieces.py, tools/art/upload_paper.py, assets/models/planes/booster-bottles, assets/models/planes/skin-sheet, .planning/boosters, docs
**Time:** 2026-12-07 00:27 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo. The Balloon Booster is in the
game's files and Alan said "the baloon looked good". The Twin Bottle Rockets have their plan and preview OK'd and their
picture, twelve pieces and skin copies uploaded (all approved); they are not in the game. Next: **put the bottles in
the game with their soda level** (see-through bottles, soda falling with the tank); done when tests are green and Alan
has seen it in Play on all six bodies, as for the other two.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (the bottles' plan, the six decided points, the gush ruling) and lessons.md "Making 3D models" (first entry) and
> "Studio and the place file" (first five entries). Memories: alan-does-play-checks, play-runs-to-check-are-authorized,
> mute-studio-tests, plan-before-building-features, effects-are-3d-shown-in-3d.

## STATE (verify before acting)
- My last commit `ccaff48bb` + this handoff's commit, on main, pushed by the commit hook. The skins lane commits to main too. Confirm: `git log --oneline -8`.
- Tests: 900/900 in a muted Play after the balloon went in (`0a9f5e20c`); the skins lane reports 902 since. Re-run before building on it (DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Studio: FlyFightPaper open in Edit (ids change: `list_roblox_studios`), Rojo NOT running. I put in by hand: the `boost_band` model (balloon), `BoosterSpin`, `BoosterMotion`, `HitShapes` and their two specs. NOT put in: today's `SkinPieces` (five new skin copies) and the 150 new looks in `skin-looks.rbxmx`, so the strap halves stay red and blue under a printed skin there. Compare every script and the looks count before a Play check. "Chum-a-Chum" is Alan's other project: never touch.
- **The skins lane saved the place to Roblox at 00:24 (version 1526, Alan's go to that lane; not published).** It holds whatever the open Studio held then, the propeller and the balloon included. The working file on disk is unchanged.
- Uploads this session: 18 files, all approved. Ids: `assets/models/planes/booster-bottles/uploads.json` (models and inner mesh ids), `skin-sheet/uploads.json`, `config/skin-pieces.json`.
- Cost this session: one reviewer agent (Opus, 139,457 tokens, 58 s); no Codex; 18 uploads; four muted Play runs; no place save of mine. Primary context was at 40% when the bottle build began. About 16 picture looks; roughly 25 Blender runs.

## NEXT ACTION + PLAN
1. **The bottles in the game** (the balloon's road, commit `0a9f5e20c`): `plane_pieces.py` `BOOSTERS` gets `"boost_twin": "booster-bottles"`. New for the game: a see-through piece (`Clear` on the `boost_twin-bottles` row: plain green (178, 245, 135), 65% see-through, no picture); four soda pieces with `Role` tank (two also `Neck`), which shots already pass (the `tank` rule in `HitShapes.place`); their motion from the `soda` numbers in `pieces.json`. `booster_preview.py` (its tank branch) holds the working formula: squash toward `bottom` by the tank's share, narrow about the bottle's `axis` to stay inside, and the `Neck` pieces also draw back toward `neck_z` by the same share. A top-up: the level 10% of the bottle's height too high for 0.25 s (Alan OK'd). Check: tests green, Play pictures on six bodies at several levels with teams and skins, a film; Alan judges.
2. **The gush** (Alan's ruling): a short gush of soda at the necks when a boost starts, small, not a trail. New numbers: a 3D preview with numbers to Alan before it is built. My starting proposal: a foamy spurt about one bottle-length long, strongest in the first quarter second, then a thin dribble while boost is held.
3. For all three boosters: the balloon's air jet and the propeller's wind streaks (3D previews first), sounds (three licensed choices each), the new names, frame rate with 12 planes, clearing the old boosters' pieces and skin copies.
- HOLDS (Alan's go each): new mechanics or numbers; uploads (preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Review stop rule: the bottles' one reviewer pass is spent. In-game work is judged by Alan in Play or on film; no reviewer agents.

## DECISIONS & WHY (this session)
- **The balloon never wears a skin** (Alan: "the ballon shouldnt skin"): balloon, limp balloon and neck stay red; only strap halves have skin copies. I had first rewrapped the skin round the balloon; that wrap (`booster_kit.py`, `"wrap"`) now serves the bottles' label.
- **The bottles' six points, all as I recommended** ("OK, build it"): strap as the side and top views draw it; round bottles at the top view's width; size as the sheet; soda full to the shoulder at a full tank; plain see-through bottles; fins swept back, side fins at middle height.
- **Bottles 0.61 studs across, 4 px into each other:** the pair then matches the top view's 1.24; just touching would have made them 6% slimmer than I told Alan.
- **Soda in two pieces a bottle:** squashed as one piece it came out through the plastic under the shoulder (the reviewer's find). The shoulder's piece draws back toward the cut as the level falls.
- **"Half tank" sits just under the bottle's middle:** half of an 85% fill. Shown to Alan; he raised nothing.
- **Left as measured against the reviewer:** the shoulder's line and the tape tabs' length (both within 2 px of the sheet's numbers).
- **The balloon is skipped by `HitShapes.place` through its `Role` "tank"**, so the same rule covers the bottles' soda with no new code.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; alan-does-play-checks; no-quality-cuts-for-fps; hand-made-not-generic-roblox; soft-edges-not-outlines; one-skin-across-parts; mute-studio-tests; effects-are-3d-shown-in-3d.

## CARRY NOTES / GOTCHAS
- `BoosterMotion.luau` holds ONE tank a plane (`entry.tank`, the balloon's rule keyed on the model's `Anchor`); the bottles bring four tank pieces and another rule. The model needs the `soda` numbers as attributes (`plane_pieces.booster()` writes `Anchor` and `NeckDrop` the same way).
- `plane_pieces.py` `mesh_part` already draws a see-through piece for a gun (`CLEAR`); `booster()` gives every piece the picture, so the bottles' row needs its own branch.
- When `boost_twin` is rebuilt, the last old booster leaves `pieces.rbxmx`: `plane_assembly.py` reads the old Twin's box for `info["booster"]` (top -0.1301, z 1.935 to 4.47: make them constants); `skin_sheet.py`'s 98-piece check and the old boosters' copies in `config/skin-pieces.json` want clearing; `BOOSTER_DROP` then has no user.
- Uploads from this PC: join `certifi`'s list and `C:\ProgramData\Norton\Antivirus\wscert.pem` into one file and point `REQUESTS_CA_BUNDLE` at it (lessons.md). `upload_paper.py bottles` is resumable.
- `DevMute`: read it right before each Play; the skins lane turns it off after its own runs. A new piece's picture draws white for about half a minute in its first Play.
- The photo rig, the "model from pieces.rbxmx into Edit" script and the Studio-against-repo size compare were throwaway again (scratchpad). lessons.md describes each.
- Shark Jet still hides every booster (old fault, not passed to the skins lane). Not checked for the balloon: a real flown match, frame rate with 12 planes.
- `model.blend` files stay off GitHub (the hook leaves them out). STATE.md is at 60 lines.
- The skins lane works in this checkout: stage only your own paths; commit `config/skin-pieces.json`, `SkinPieces.luau` and `skin-looks.rbxmx` together.

## WHAT SHIPPED / OTHER QUEUED
- 661eeb954 Balloon Booster's skin copies: the pattern wraps round the balloon and its neck (not uploaded)
- 2a096cf9d The balloon does not wear a skin (Alan): only the strap's halves keep skin copies
- 0a9f5e20c Balloon Booster is in the game: shrinks with the tank, limp near empty, puffs on a top-up; shots pass the balloon
- a618429b5 Twin Bottle Rockets' measured plan: nine pieces read off the sheet; six questions wait for Alan
- ef2f56b0c Twin Bottle Rockets built in Blender from their OK'd plan
- 894874644 Twin Bottle Rockets after their review: soda stays inside the bottle at every level
- 2d2a57594 Alan: the bottles' soda is a short gush at the necks, not a trail
- 3fe8d50df Bottle rockets' picture and twelve pieces uploaded on Alan's go, with five skin shapes; all approved
- ffda0a9db Notes after the bottles' uploads
- ccaff48bb Playtest note: Alan on the Balloon Booster's Play pictures and film
- (this handoff's commit: the handoff, LATEST, STATE's booster line.)
- Still waiting on Alan's go: the boosters' new names. Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): the balloon never wears a skin; the balloon in the game and Alan's verdict; the bottles' plan with his OK, the build, the review and what was fixed or left, the uploads; the gush ruling; status line.
- Playtest note: 2026-12-07 Balloon Booster, pictures and film ("the baloon looked good"); listed in the playtests README.
- planes-and-hangar.md "Where it stands" and Code table (`BoosterSpin`, `BoosterMotion`, the spec); damage-and-deaths.md (`HitShapes.spec` row).
- tools.md: `bottle_booster.py` (new), `booster_preview.py` (see-through pieces, soda level), `upload_paper.py` (`bottles`).
- lessons.md: a see-through shell with a level inside (five points); a new picture drawing white and `DevMute` between lanes.
- STATE.md booster line. Checker: OK (347 pages).

## POINTERS
- `.planning/boosters/bottles/`: `map.json` (cards, exceptions, decided questions), `piece-map.png`, `round-02/` (check and close-ups), `preview/for-alan-1.jpg`.
- `.planning/boosters/balloon/in-game/`: two Play picture sheets, `drain-limp-puff.mp4`.
- `assets/models/planes/booster-bottles/pieces.json` (pieces, roles, `soda` numbers, spots), `uploads.json`.
- `tools/art/bottle_booster.py`, `booster_kit.py`, `booster_preview.py`, `plane_pieces.py` (`BOOSTERS`, `booster()`); `src/client/BoosterMotion.luau`, `src/shared/BoosterSpin.luau`, `src/server/HitShapes.luau`, `tests/unit/HitShapes.spec.luau`, `BoosterSpin.spec.luau`.
