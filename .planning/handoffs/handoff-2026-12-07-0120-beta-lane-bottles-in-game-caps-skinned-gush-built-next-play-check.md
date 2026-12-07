# HANDOFF — 2026-12-07 — Bottles in the game with their soda level; caps wear the skin (uploaded); the gush OK'd and built; caps and gush not yet seen in Play

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/BoosterSpin.luau, src/client/BoosterMotion.luau, tests/unit/BoosterSpin.spec.luau, tools/art/plane_pieces.py, tools/art/plane_assembly.py, tools/art/booster_kit.py, tools/art/bottle_booster.py, assets/models/planes/booster-bottles, assets/models/planes/skin-sheet, config/skin-pieces.json, .planning/boosters/bottles, docs
**Time:** 2026-12-07 01:20 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo. The Twin Bottle Rockets are in
the game's files: see-through bottles, soda falling with the tank, a slosh on a top-up (checked in Play, 904 tests). Since
then, on Alan's word: the caps wear the skin (skin copy uploaded, approved) and the gush is built to his OK'd numbers.
Neither of those two is in the open Studio or seen in Play: the skins lane's Play held Studio. Next: **put them into
Studio's Edit, run the tests (907 expected), check the caps under skins and the gush in a muted Play, and show Alan
pictures and a film**; done when tests are green and Alan has seen both.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (the bottles in the game, the caps, the gush's beats and numbers) and lessons.md "Studio and the place file" (first three
> entries). Memories: mute-studio-tests, alan-does-play-checks, play-runs-to-check-are-authorized, effects-are-3d-shown-in-3d.

## STATE (verify before acting)
- HEAD `bad45573d` + this handoff's commit, on main, pushed by the commit hook. The skins lane commits to main too and has uncommitted work in this checkout (`PlaneLooks.luau`, `SkinFit.spec.luau`, `tools/looks_check/*`, one line each in `planes-and-hangar.md` and `tools.md`, two skins docs): never stage those. Confirm: `git log --oneline -8`, `git status --short`.
- Tests: 904/904 in a muted Play with the bottles' soda (before the gush). The gush's file alone: 11/11, run against the repo's source on a Play server. Full run with the gush: not done. Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper; ids change: `list_roblox_studios`; "Chum-a-Chum" is Alan's other project, never touch): **in the skins lane's Play since about 00:55** (autopilot match, Treasure Map skin). I asked that lane ([Skin models and commons/rares backlog]) to say when Studio is free; no answer by 01:20. Rojo NOT running.
- **In Studio's Edit by hand:** the 12-piece `boost_twin` model, 150 older missing `boost_*` looks, and BoosterSpin / BoosterMotion / the spec / SkinPieces **as of `47f35455a`** (soda level, no gush, no caps copy). **Not in Studio:** today's BoosterSpin, BoosterMotion and spec (gush), SkinPieces (caps), 30 looks named `boost_twin-caps`. Compare every script's byte count and the looks before a Play check.
- **DevMute is ON in Edit (my miss):** the other lane's Play began before I cleared it. Clear it at the first chance if that lane has not.
- Nothing saved to the place file or to Roblox by me. One upload: the caps' skin copy (`skin-sheet/uploads.json`, `boost_twin-caps`, approved).
- Cost this session: no agents, no Codex. 1 upload; 5 muted Play runs (2 of them test baselines); about 50 pictures and 1 film in Play; 8 Blender runs for the caps (2 bottle rebuilds, 6 skin previews, each under 2 minutes) and 3 gush renders of about 2 minutes. Primary context at handoff: about half (the 40% check fired before the gush redo).

## NEXT ACTION + PLAN
1. **Caps and gush into Studio and seen in Play** (above). The check: 907 tests; the caps wearing a printed skin on a flown or rig plane (pattern running on from the label); the gush when `Boosting` turns true with soda in the tank: a cone from both caps, gone in half a second, none at an empty tank, none while held; a film at real speed for Alan. Alan judges both.
2. For all three boosters: the balloon's air jet and the propeller's wind streaks (beats to Alan, then a 3D preview with numbers, before any build), sounds (three licensed choices each), the new names, frame rate with 12 planes (the gush adds up to 88 small parts a boosting plane for half a second), clearing the old boosters' skin copies.
- HOLDS (Alan's go each): new mechanics or numbers; uploads (preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted; never stop a Play that is not mine).
- Stop rule: no reviewer agents on in-game work; Alan judges in Play or on film. If the gush needs tuning after he sees it, change numbers in `BoosterSpin.GUSH` only on his word.

## DECISIONS & WHY (this session)
- **The caps wear the skin (Alan: "the caps should skin aswell"),** reversing the earlier "caps keep their colour". Their copy is cut after the label so the label's wrap sets the pattern's size, with the end faces wrapped too (`"wrap-ends"`): laid flat, each cap's end showed as a dot of another colour.
- **The slosh jumps, then swells:** the soda goes to its new level at once and stands a tenth over it mid-way through the quarter second. Easing up from the old level (the balloon's way) showed only 2% over.
- **No soda at 2% and under** (`Spin.DRY`): a sliver on the bottle's floor read as a blue stripe.
- **The gush is pressure (Alan: "more like a gush in a cone like theres pressure, yours is a drbble"; then "yes build the gush"):** 44 balls a cap, 36 studs a second, 18 degree cone, 0.28 s at a steady rate then cut off, gone in 0.5 s. Beat 2 became "cuts off, last drops gone by half a second". Balls are plain parts with Roblox's own ball mesh (nothing uploaded), from one pool, moved in the caps' frame so speed cannot string them into a trail.
- **A plane first seen mid-boost does not gush; letting go mid-gush lets it play out; pressing again restarts it.**
- **The old white `BoostTrail` streak (`CombatEffects`) is left as it is;** Alan was told it sits under the gush.
- **`plane_assembly.py` keeps the old boosters' box as constants** (`BOOSTER_BOX`): skins still draw their booster there; `BoosterDrop` stays on the bodies for it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; effect-beats-before-building; alan-does-play-checks; mute-studio-tests; no-quality-cuts-for-fps; hand-made-not-generic-roblox; one-skin-across-parts; effects-are-3d-shown-in-3d.

## CARRY NOTES / GOTCHAS
- The gush's drawing code (`BoosterMotion`, the block after the soda loop) has never run. Likely first faults: the caps part's name under a skin, `part.Mesh` on a pooled ball, the cone's direction (a piece's look vector is the plane's back).
- Throwaway helpers, still in `C:\Users\gutie\AppData\Local\Temp\claude\s\640784712495\scratchpad` unless the temp folder was cleared (this is their third rebuild; if needed again, make them tools with a `tools.md` row): `sync.py` (writes Luau that puts named scripts, the `boost_twin` model and missing `boost_*` looks into Edit), `drive.py` (one Studio link for many calls and pictures), `rig.luau` (six preview planes in `workspace.Planes`; attributes `RigShot`, `RigLevel`, `RigBoost`; views include `gushside`, `gushclose`), `tile.py`, `fly.luau` (a real flight holding boost), `gush.py` + `compose.py` (the Blender preview), `spec_inline.py` (a spec against repo source on a Play server).
- A rig plane moved with `PivotTo(CFrame.new(p))` faces backward; `Team` is `"team:1"` / `"team:2"` (lessons.md).
- From the chase camera only the caps show in level flight; the gush will be about a quarter of the film's size. Alan was told both.
- Hot Rod on the rig: the booster and soda drew where the skin puts them, the plane's body did not. Not found out whether that is the rig or the skin. Shark Jet still hides every booster.
- `skin_sheet.py`'s 98-piece check and the old boosters' copies in `config/skin-pieces.json` still want clearing; do it with the skins lane's files committed together (`config/skin-pieces.json`, `SkinPieces.luau`, `skin-looks.rbxmx`).
- To add one skin copy without touching uploaded pieces: `bottle_booster.py --roblox=` a scratch folder holding a copy of `pieces.json`, then `git checkout` the already-uploaded copies in `skin-sheet/` (tools.md).
- Uploads from this PC: `REQUESTS_CA_BUNDLE` = certifi's list plus Norton's certificate (lessons.md). The mesh id is read with `upload_paper.py sheet lua` on a Play's Server when Edit is taken.
- STATE.md is at 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- 47f35455a Twin Bottle Rockets are in the game: see-through bottles, soda level, slosh; the caps get a skin copy (built)
- d325f52b5 Bottles' caps wear the skin: skin copy uploaded on Alan's go (approved), in the skin-piece list and 30 looks
- aaeb8c620 Bottles' gush: Alan's four beats recorded, 3D preview with numbers made
- 04475257c Bottles' gush redone as a pressured cone after Alan's note
- 6119a761f Bottles' gush built to Alan's OK'd numbers (numbers tested; not yet seen in Play)
- bad45573d Playtest note: Alan on the bottles' pictures, the caps and the two gush previews
- (this handoff's commit: the handoff, LATEST.)
- Still waiting on Alan's go: the boosters' new names; a place save. Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): the bottles in the game; the caps ruling, their copy and upload; the gush's beats, both previews with his words, the built numbers; status line.
- Playtest note: 2026-12-07 bottle rockets, pictures and gush previews (his four notes); listed in the README.
- planes-and-hangar.md "Where it stands" and Code table rows (BoosterSpin, BoosterMotion, the spec); tools.md (`booster_kit.py` wraps, `bottle_booster.py`).
- lessons.md: a photo rig's preview plane (three traps); a "gush" means pressure.
- STATE.md booster line. Memory: mute-studio-tests (clear DevMute in the very next call after my Play stops). Checker: OK (349 pages).

## POINTERS
- `.planning/boosters/bottles/in-game/` (soda levels, six bodies, teams, `drain-and-top-ups.mp4`); `preview/for-alan-2-caps-wear-the-skin.jpg`; `gush/` (film, stills, `numbers.json`).
- `src/shared/BoosterSpin.luau` (`soda`, `GUSH`, `gushBalls`, `gushBall`, `gush`), `src/client/BoosterMotion.luau`, `tests/unit/BoosterSpin.spec.luau`.
- `tools/art/plane_pieces.py` (`BOOSTERS`, `BOTTLE`, `booster()`), `booster_kit.py` (`roblox`), `bottle_booster.py`, `upload_paper.py`, `skin_looks.py`.
