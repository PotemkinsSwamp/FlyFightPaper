# HANDOFF — 2026-12-06 — Balloon Booster planned, built, OK'd and uploaded; next it goes into the game

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=tools/art/booster_kit.py, tools/art/balloon_booster.py, tools/art/booster_preview.py, tools/art/upload_paper.py, assets/models/planes/booster-balloon, assets/models/planes/skin-sheet, .planning/boosters/balloon, docs
**Time:** 2026-12-06 23:20 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo. The Balloon Booster (the
Elastic Booster's new look) has its plan and its painted preview OK'd by Alan and its picture and eight pieces uploaded
(all approved). It is not in the game. Next: **ask Alan's go for the upload of its five skin copies** (meshes only: the
balloon, the limp balloon, the neck, the strap's two halves), then **put it in the game with its motion**; done when
tests are green and Alan has seen it in Play on all six bodies, as for the propeller.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (the balloon's plan, numbers and rulings: its last three bullets) and the [22:24 handoff](handoff-2026-12-06-2224-beta-lane-propeller-in-game-spinning-next-sounds.md)
> (how the propeller went into the game: the same road). lessons.md: "Studio and the place file" (first three entries),
> "Making 3D models" (first entry). Memories: alan-does-play-checks, play-runs-to-check-are-authorized, mute-studio-tests, look-at-textures-before-upload.

## STATE (verify before acting)
- My last commit `4c2bad999` + this handoff's commit, on main, pushed by the commit hook. The skins lane commits to main too. Confirm: `git log --oneline -8`.
- Tests: 897/897 in a muted Play at the start of this session; no game code changed since by this lane. Re-run before building on it (DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Studio: FlyFightPaper open in Edit (ids change: `list_roblox_studios`), DevMute off, Rojo NOT running. Every script matched the repo at the start (I copied in `SkinPictures`); the skins lane has committed since, so compare again before a Play check. Still unsaved in Studio from earlier: the Propeller Booster. Place not saved since v1488 (Alan's go). "Chum-a-Chum" is Alan's other project: never touch.
- Uploads: 9 files, all approved; ids in `assets/models/planes/booster-balloon/uploads.json` (models only: their inner mesh ids are not read yet).
- Cost this session: one reviewer agent (Opus, 143,211 tokens, 72 s); no Codex; 9 uploads; one muted Play run; no place save. Primary context past 50% at the handoff. About 25 picture looks were the biggest single cost; one fit-test printout of 150 lines was waste.

## NEXT ACTION + PLAN
1. **The five skin copies' upload (Alan's go):** `assets/models/planes/skin-sheet/boost_band-{balloon,balloon-limp,neck,strap-L,strap-R}.fbx`. Check: all approved, ids recorded.
2. **The balloon in the game** (the propeller's road): the game's files hang it at its measured spot on each body (`pieces.json` "spots"), strap halves in the plane's colours, a skin's pattern on balloon, neck and strap. Its motion on every screen, from the plane's `Boost`, `BoostMax` and `Boosting`: the balloon thins and shortens about its top-back point, the knot and clip ride up, the limp balloon takes over at 15% and below, a speed bolt puffs it (numbers in the decision note; `pieces.json` carries `anchor`, `neck_drop` and each piece's `Role`: tank, limp, rider). Shots and crashes: everything counts except the balloon and the limp balloon. Check: tests green, Play on all six bodies with teams, free-for-all, printed and whole-shape skins; Alan judges it in Play or on film.
3. The air jet while boosting belongs with step 5 (shown to Alan as a 3D preview first).
4. **Twin Bottle Rockets** (`sheet-bottles-2.png`): measured plan to Alan, build on `booster_kit.py`, preview, upload, in the game.
5. For all three: sounds (three licensed choices each), wind streaks, jets and sprays, the new names, frame rate with 12 planes, clearing the old boosters' pieces and skin copies.
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Review stop rule: in-game work is judged by Alan, no reviewer agents. The bottles get ONE reviewer pass on the assembled preview plus close-ups; whatever it lists is fixed and shown to Alan with the list, not reviewed again.

## DECISIONS & WHY (this session)
- All of Alan's rulings and my calls on the balloon are in the decision note. The ones that look wrong without context:
- **The strap is a bridge across the straw** (the propeller's runs along its sticks): this sheet draws it that way in four views, and Alan OK'd the straw running through it with the walls down to the balloon.
- **One clip handle, lying flat.** The side view shows two wires; they are one loop's two arms drawn turned to face us.
- **The balloon shrinks unevenly** (length to the power 1/6, fatness 5/12 of the tank's share): a plain even shrink left the straw's front bare and jumped at the swap to the long limp sack.
- **The limp balloon's neck end is built risen**, where the shrunken balloon's neck is at 15%, so the knot and clip do not jump at the swap; they stay up while it is limp.
- **The balloon is not a hit shape** (Alan): it changes size on every screen; the server would hit empty air.
- **The skin copies were not uploaded with the rest:** Alan's go named "8 piece files and 1 picture".
- **`booster_kit.py` is new and the propeller script was left alone:** the propeller is uploaded and approved; the bottles build on the kit.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; alan-does-play-checks; no-quality-cuts-for-fps; hand-made-not-generic-roblox; soft-edges-not-outlines; one-skin-across-parts; mute-studio-tests.

## CARRY NOTES / GOTCHAS
- **The new pieces share the old booster's id** (`boost_band-...`). The old Elastic Booster's pieces (`boost_band-accent`, `-cardboard-L/R`, `-paper-L/R`) are still in `pieces.rbxmx`, `paper-set/` and `skin-sheet/`. When `plane_pieces.py` `BOOSTERS` gets `"boost_band": "booster-balloon"`, the old ones leave `pieces.rbxmx`: `skin_sheet.py`'s piece count and the old copies in `config/skin-pieces.json` need the same care as the Spool's (22:24 handoff, carry notes).
- `plane_assembly.py` `FBX_DIRS` needs `booster-balloon`; `BoosterMotion.luau` only knows the propeller's spin and bands.
- Uploads from this PC need Norton's certificate joined to Python's list and `REQUESTS_CA_BUNDLE` pointing at it (lessons.md, "Uploads and Roblox moderation"); `python tools/art/upload_paper.py balloon lua` then `meshes` reads the inner mesh ids (a Server run in Play).
- `upload_paper.py sheet meshes` rewrites `config/skin-pieces.json` at once; the skins lane runs `generate_config.py` in this checkout: commit the config, its generated file and `skin-looks.rbxmx` together, straight away.
- `booster_preview.py ... tank=0.25` shows the balloon at a tank level offline (0.15 or less: limp): use it to check the game's motion against.
- Left as it is: from straight above the strap shows two notches where the straw passes (hidden against the belly). The reviewer's other points were fixed and not reviewed again.
- The 22:24 handoff's carry notes still stand (Shark Jet hides every booster; `studio_push.py`; scripted flight; the skins lane works in this checkout: stage only your own paths).
- STATE.md is at 60 lines (the limit is under 60).
- The fit-test and picture scripts of this session were throwaway (scratchpad, gone); `booster_preview.py spots` now does the fit for a booster without a propeller (`place_z`).

## WHAT SHIPPED / OTHER QUEUED
- 0ff7943c4 Balloon Booster's measured plan: seven pieces, fits today's spot on all six bodies; five questions wait for Alan
- 7c56dd9df Balloon Booster built and painted in Blender from its approved plan: eight Roblox pieces cut, a spot on all six bodies, preview pictures (nothing uploaded)
- 0bb46446a Balloon Booster after its review: clip with rolled edges and its wire lying on it, rounder neck, smooth tape, shine on the balloon, creased limp balloon
- 5b9500433 Balloon Booster's picture and eight pieces uploaded on Alan's go (all approved); not in the game yet
- 4c2bad999 Lesson: what cost a round each on the Balloon Booster's build
- (this handoff's commit: the handoff, LATEST, planes-and-hangar's booster line.)
- Still waiting on Alan's go from before: the place save.
- Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): the balloon's measured plan with Alan's OK and every number; the painted preview's OK, the upload, what was left as it is; status line.
- planes-and-hangar.md "Where it stands": the balloon is built and uploaded, not in the game.
- tools.md: new rows `booster_kit.py`, `balloon_booster.py`; `booster_preview.py` (a booster with no propeller, `tank=`); `upload_paper.py` (`balloon`).
- lessons.md, "Making 3D models": what cost a round each on this build (loops drawn turned, bent pieces' cards, the "attached" test, hidden shapes, look at the smallest module before the reviewer).
- STATE.md booster line. Checker: OK (346 pages).

## POINTERS
- `.planning/boosters/balloon/`: `map.json` (cards, exceptions, decided questions), `piece-map.png`, `on-planes.jpg`, `tank-sizes.jpg`, `round-05/` (check and close-ups), `preview/for-alan-1.jpg`, `for-alan-2.jpg`.
- `assets/models/planes/booster-balloon/pieces.json` (pieces, roles, anchor, spots), `uploads.json`.
- `tools/art/balloon_booster.py`, `booster_kit.py`, `booster_preview.py`; for the game: `tools/art/plane_pieces.py` (`BOOSTERS`, `booster()`), `src/shared/Aircraft.luau` (the spot), `src/shared/SkinFit.luau` (strap lift), `src/client/BoosterMotion.luau`, `src/shared/BoosterSpin.luau`, `src/server/HitShapes.luau`, `tests/unit/HitShapes.spec.luau`.
