# HANDOFF — 2026-12-06 — Propeller booster is in the game and spins; next its place save, sounds and wind streaks

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/Aircraft.luau, src/shared/SkinFit.luau, src/shared/BoosterSpin.luau, src/client/BoosterMotion.luau, tools/art/plane_pieces.py, tools/art/plane_assembly.py, assets/models/planes/pieces.rbxmx, tests/unit, docs
**Time:** 2026-12-06 22:24 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo, the propeller first. The game's
files hang the Propeller Booster at its measured spot on all six bodies, resting at 45 degrees; it spins while boosting,
winds down to rest and swaps its band by the tank (Alan on the Play pictures and film: "That looks good. I'm ready to
move on"). Next: **ask Alan's go for the place save** (the open Studio holds the booster unsaved), then **three licensed
sound choices** for the spin on a dev button; done when he has picked one in Play.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (motion numbers, hits ruling, what was shown to Alan) and lessons.md "Studio and the place file" (first four entries).
> Memories: audio-picks-links-and-studio, effects-are-3d-shown-in-3d, dev-button-not-workspace-switch, mute-studio-tests, play-runs-to-check-are-authorized, studio-play-is-shared.

## STATE (verify before acting)
- My last commit `9fbf9a15d` + this handoff's commit; HEAD has moved on with the skins lane's commits (main, pushed by the commit hook). Confirm: `git log --oneline -8`.
- Tests: 895/895 in Play at `9fbf9a15d` (DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`). The skins lane has committed since: re-run before building on it.
- Studio: FlyFightPaper open in Edit (ids change: `list_roblox_studios`), DevMute off. Rojo is NOT running: this session's code and the new `boost_spool` model, 104 skin looks, `SkinPieces` and `SkinPictures` were put in by hand (unsaved). The skins lane's later commits may not be in Studio: compare before a Play check (lessons.md, first entry of "Studio and the place file"). Place NOT saved since v1488 (Alan's go). "Chum-a-Chum" is Alan's other project: never touch.
- Cost this session: no helper agents, no Codex, no uploads, no place save; 7 muted Play runs; primary context about 40% (about 400k tokens) when the wrap-up began. The 14 picture sheets I looked at were the biggest single cost.

## NEXT ACTION + PLAN
1. **Place save (Alan's go, his Ctrl+S, then `python tools/save_place.py`):** brings `pieces.rbxmx` and `skin-looks.rbxmx` into the place properly. Check: reopen, tests green, the propeller on a plane in Play.
2. **Sound:** three licensed choices for the spin, heard in the moment on a dev button (memory audio-picks-links-and-studio); uploads need their own go.
3. **Wind streaks** off the blade tips while it spins (decision note), replacing the plain boost trail for this booster: shown to Alan as a 3D preview first.
4. Frame rate with all 12 planes carrying the propeller; the speed-bolt twirl seen in Play (only unit-tested so far).
5. **New name** "Propeller Booster" in the game and on the Roblox product (Alan's go for each).
6. Then the balloon, then the bottles (same steps as the propeller; the previous handoff's carry notes on `booster_preview.py` and `upload_paper.py` still apply).
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Review stop rule: unchanged. In-game work is judged by Alan in Play or on film; the balloon and the bottles each get ONE reviewer pass on the assembled preview plus close-ups.

## DECISIONS & WHY (this session)
- **Spare bands are not on the plane.** The plane carries only the tight band; medium and slack wait in the model's `boost_spool-spare` folder and each screen draws them in the tight one's place. So hidden bands can't be hit or crash, with no change to `HitShapes` (Alan's ruling of 2026-12-06).
- **A rebuilt booster carries its own spot per body** (`Spot_<body>` attributes on the booster model, pieces in the booster's own frame); the two old boosters keep the bodies' `BoosterDrop`.
- **Under a whole-shape skin the booster is lifted by its strap only** (its highest part is a blade tip behind the body). The strap's front edge touches; on sloped bellies its back edge hangs up to 0.5 studs clear.
- **Blades and bellies left as they are.** Spinning, the blades would reach 0.11 to 0.13 studs into the Dragon's belly on the two gunships and graze the Stealth's (worked out from the skins' belly lines; at rest they clear). I recommended leaving it (lower = a floating strap); Alan said "That looks good" and gave no ruling.
- **The wind-down ends on the resting pose:** it slows for about a second, then turns at one turn a second until the blades reach rest, so the drawn copy and the real propeller swap without a jump (about 1.0 to 1.5 s in all; the decision said 1.2).
- **The spinning copy keeps only its printed look:** a Rare skin's moving layers do not show on it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; alan-does-play-checks; no-quality-cuts-for-fps; hand-made-not-generic-roblox; look-at-textures-before-upload; mute-studio-tests.

## CARRY NOTES / GOTCHAS
- **Shark Jet hides every booster, old and new** (its belly line in `config/skin-shapes.json` sits above the drawn belly). Old fault, the skins lane's data; Alan was told and did not rule. Not passed to the skins lane yet.
- `tools/art/skin_sheet.py` now stops at its 98-piece check (the old Spool pieces left `pieces.rbxmx`); the five old Spool skin copies are still in `config/skin-pieces.json`. Clear both when the last old booster goes.
- `plane_assembly.py` draws the propeller upright (the resting turn in `pieces.rbxmx` is not carried), so offline skin previews show it unturned.
- The photo rig, the "model from pieces.rbxmx into Edit" script and the frame tiler were throwaway (session scratchpad, gone). lessons.md describes the method; the balloon and the bottles will need them again.
- `tools/studio_push.py` copies a file byte for byte (CRLF from this checkout); a new module has to be created in Edit first.
- Scripted flight with any build: lessons.md, "Flying any build in a scripted Play". A boosting plane on the "loop" route was shot down within 8 s; "hug" survived.
- The skins lane works in parallel in this checkout: stage only your own paths.
- STATE.md is at 60 lines (the limit is under 60; it was 60 before this session).

## WHAT SHIPPED / OTHER QUEUED
- 3ef9e6e8c Propeller booster is in the game's files: at its spot on every body, resting at 45 degrees, lifted by its strap under big skins
- 9fbf9a15d Propeller booster spins while boosting, winds down to rest and swaps its band by the tank
- (this handoff's commit: the handoff, LATEST, the playtest note, STATE and the decision note's wording.)
- Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- planes-and-hangar.md "Where it stands": the propeller in the game, how it moves, what is open; Code table: `BoosterSpin.luau`, `BoosterMotion.luau`, `BoosterSpin.spec.luau`.
- damage-and-deaths.md: the `HitShapes.spec` row (propeller on six bodies, seven hit shapes).
- Decision note (boosters): status; how the bands swap; what was shown to Alan and left as it is.
- Playtest note: 2026-12-06 Propeller Booster, pictures and film ("That looks good").
- lessons.md, "Studio and the place file": Studio misses generated files and art with Rojo off; many Play pictures to disk; flying any build in a scripted Play; `skin_sheet.py`'s count.
- STATE.md booster line. Checker: OK (346 pages).

## POINTERS
- `.planning/boosters/propeller/in-game/` (four picture sheets, `spin-and-band.mp4`); `assets/models/planes/booster-propeller/pieces.json` (pieces, spots).
- `tools/art/plane_pieces.py` (`BOOSTERS`, `booster()`); `src/shared/Aircraft.luau:235` (the spot); `src/shared/SkinFit.luau:416` (strap lift); `src/client/BoosterMotion.luau`; `src/shared/BoosterSpin.luau`; `src/client/CombatEffects.luau:330` (today's boost trail); `tests/unit/HitShapes.spec.luau`, `BoosterSpin.spec.luau`.
