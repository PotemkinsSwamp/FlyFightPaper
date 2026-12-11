# HANDOFF — 2026-12-11 — Noob Blade is in the game as the first Secret skin, its noob rider OK'd; the ten guns are next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/NoobRider.luau, src/client/SkinShapes.luau, src/client/HangarCustomize.luau, src/client/Hangar.luau, src/shared/LooksRules.luau, config/looks.json, config/skin-shapes.json, .planning/secret-skins
**Time:** 2026-12-11 15:12 -05:00

★ START HERE: the beta-tester reward skin, the "Noob Blade". Alan, on the noob's second film: "It looks good to me lets do the weapons now". Open by showing him the LOOKS of the ten 2008-style guns (one per weapon; they have no concept picture) as pictures, before building any. Done when he OKs the ten looks. He was away from the PC at handoff: everything goes to him as pictures or MP4s (SendUserFile).

> Read on demand: AGENTS.md → THIS; then `docs/plan/BETA-TESTER-REWARD-PLAN.md` (every ruling, id and number) and the "Secret skins" paragraph of `docs/systems/planes-and-hangar.md`. Memories: weapons-need-no-explaining, themed-shots-stay-on-theme, simpler-build-when-looks-equal, plan-before-building-features, studio-not-drawing, check-other-lanes-before-uploading, look-at-textures-before-upload, send-videos-not-gifs.

## STATE (verify before acting)
- HEAD `9c205bcfb` (main); the commit hook pushes each commit to GitHub. Confirm: `git rev-parse --short HEAD`. Other lanes commit to main too.
- Tests: 934 passed, 0 failed (64 suites) at `722367176`, in a muted Play. After that only `NoobRider.luau`'s motion changed (no test covers it; not re-run). Re-run before any code change: Play, then on the server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: First Fold open in Edit; its id changed this session (ask `list_roblox_studios`). **No place save, no publish**: the published game has none of this. `rojo serve` was not running; I started it (port 34872) and the plugin connected by itself. It may be gone after a restart.
- My test objects are out of Studio; `DevMute` is off.
- Cost last session: 2 reviewer agents (Opus ~130k, Sonnet ~117k tokens), 6 free Roblox uploads, about 6 short muted Play runs, ~35 Blender renders. No Codex. Primary's context at handoff: about half.

## NEXT ACTION + PLAN
1. **Ten guns' looks to Alan** (pictures), then build. Plan he OK'd (2026-12-10): the skin draws its own gun picked by the WEAPON (the game today swaps a skin's gun by weight, three models), each fires its shot from the list on the plan page, the classic click on every shot, the oof on a fold; damage, speed, where the shot starts and hit shapes never change. Check: his OK on the looks, then each gun seen on the sword and firing.
2. Its trail (pink Sparkles in the concept).
3. The hidden Secret's crayon drawing redrawn WITH the noob on it, then uploaded (`mystery` id on its `config/looks.json` row; the game shows a "?" on the sheet until then).
4. Alan's own look in flight: size against other planes, the pommel light's strength (`glow.strength` 0.6), the noob at chase distance, the shot-at trigger in a real match (never run: only read).
5. From the plan's Open list: the goals, the capsule's arrival, the line's wording, the badge.
- **HOLDS (his explicit go, each):** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.
- Stop rule: the sword's shape, colours and the noob's motion are settled; do not review them again. One reviewer pass at most on a new picture before he sees it.

## DECISIONS & WHY (this session)
- **Secret = a fifth rarity only the game grants** (no price, no chest, no bot, shop product refused). The existing Dev account switch covers testing both states; no new Dev button.
- **An unowned Secret shows a crayon drawing on a taped sheet, never a 3D model**: Alan turned the black 3D shape down ("it's obvious what it is because of the light reflection"). The sheet is the Trails tab's own ruled sheet (loaded art); only the drawing is new.
- **He then noticed the drawing and the model had no noob**: so the drawing was NOT uploaded; it is redone with him.
- **The pommel light is part of the one mesh with a glow picture** (the Dragon's way) so no new code; that meant re-uploading. The three first assets are unused.
- **The noob is six plain Roblox parts in code** (`NoobRider.luau`), no upload; never a hit shape.
- **Noob motion, Alan's ruling:** kicking legs "looks like he's swimming"; the whole body must flap from fixed hands, slower, with smooth moves between poses. Second build OK'd from the film.
- Numbers that are mine, his to change: noob size 0.45 studs a stud; shot-at = a shot passing within 12 studs; waving 3 s; glow 0.6; the stand-in line "You slept in that day and missed school."

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and the memory index. Skins lane owns `FireShot.luau`, `MythicalMotion.luau` and most of `config/skin-shapes.json`: `git log` and re-read before touching, and before any upload.
- Every texture looked at before upload; uploads one at a time through `tools/upload_texture.py` (it refuses to overwrite a record: remove the old record first). Python uploads need `REQUESTS_CA_BUNDLE=C:/ProgramData/Norton/Antivirus/wscert.pem`.

## CARRY NOTES / GOTCHAS
- The screen sleeps when he is away and Studio then draws nothing: `tools/keep_screen_awake.ps1` in the background for the minutes pictures are taken (it stops itself).
- `screen_capture` works in Play for menus. `DevScreen` = `hangar:customize:skin:noob_blade` opens the binder on a skin.
- Filming a moving piece without Play, measuring a new skin's rows: `.planning/secret-skins/build/noob_look.lua`, `noob_shoot.py`, `measure_skin.py` (see lessons.md, 2026-12-11).
- `.planning/secret-skins/build/r12/` (old gold round) is still on disk: its delete was blocked by the permission check; leave it or ask Alan.
- The Blender MCP did not start this session; headless Blender 5.3 did everything.

## WHAT SHIPPED / OTHER QUEUED
- `ed5d44fa7` recolour to the real 2008 sword · `627bfa2fb` colours OK'd, glow subtle · `f8a14a3fb` one mesh with one picture · `8d3237e03` edge stripe becomes a thin steel line · `b4edc1d4a` first upload records · `f37ef9e31` plan page: ids, gun plan OK
- `d38a9d242` pommel light joined to the one mesh, glow picture · `a1bf27ea3` the one-mesh version uploaded
- `e4e87daa6` Secret rarity; the Noob Blade registered (sizes, underside); hangar group; taped sheet
- `722367176` the noob rider, first build · `375702208` whole-body flap, eased moves · `9c205bcfb` Alan's OK recorded
- Queued, not started: the ten guns, the trail, the drawing with the noob, the goals, capsule, badge.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: new "Secret skins" paragraph; `NoobRider.luau` in the Code table.
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: recolour to noob, every id, what is owed. `docs/decisions/2026-12-10-beta-tester-reward-noob-blade.md`: the Secret level, the crayon sheet, the noob's motion, in Alan's words.
- `docs/workshop/lessons.md`: filming without Play; the `grep ... &&` trap. Memory `studio-not-drawing`: the nudge worked while he was away.
- Checker: `docs OK: 383 pages reachable` on every commit.

## POINTERS
- Assets: mesh `94009962897084` (model `102187841395823`), colour `107780197784736`, glow `113230406101422`; records `assets/models/skins/noob-blade*.json`.
- Pictures Alan saw: `.planning/secret-skins/noob-rider-flip.mp4`, `noob-rider-frames.jpg`, `noob-rider-poses.jpg`, `noob-rider-hangar.jpg`, `mystery/hangar-mock-close.jpg`, `noob-blade-in-studio.jpg`.
- Blender: `.planning/secret-skins/build/` (`build.py`, `export.py`, `shape.py`, `crayon.py`; model `r13/model.blend`, untracked). Pose sheet: `.planning/secret-skins/noob-blade-poses.png`.
- How a Mythical's own gun works today: `config/skin-shapes.json` `gun` entries, `src/shared/SkinFit.luau` (themed), `src/client/SkinShapes.luau`, `src/client/FireShot.luau`, `tools/upload_mythical_guns.py`.
