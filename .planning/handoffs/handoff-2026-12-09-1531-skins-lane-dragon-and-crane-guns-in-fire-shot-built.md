# HANDOFF — 2026-12-09 — Skins: Rocket Smoke approved; the Dragon's and Crane's own guns are in the game; the Dragon's fire shot is built, not yet seen by Alan

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/RocketSmoke.luau, src/shared/SkinFit.luau, src/client/SkinShapes.luau, src/client/CombatEffects.luau, config/skin-shapes.json, assets/models/skins/guns, tools/upload_mythical_guns.py
**Time:** 2026-12-09 15:31 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. Next: get Alan's
look at the Dragon in the test copy (hatchlings under the wings, fire from their mouths) and at the Crane's blossoms, and
fix what he names. Done = he has flown the Dragon firing and said yes or named fixes. Nothing here has had his eyes since
his one correction ("under the wings ... flame from inside their mouths").

> Read on demand: AGENTS.md → this file → `docs/systems/planes-and-hangar.md` ("Mythicals draw their own gun") →
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (search "Hatchlings fly under the wings" and "The Mythical
> weapons plan"). Memories: studio-play-is-shared, effect-beats-before-building, effects-are-3d-shown-in-3d,
> prove-with-the-real-thing, look-at-textures-before-upload, weapons-need-no-explaining.

## STATE (verify before acting)
- HEAD `bd52961e9` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Codex and the
  beta lane commit to main in parallel (Tie-Dye, Volcano, room life): commit by exact path.
- Tests (in the test copy's Play, before the fire-shot hooks): 917 pass, 4 fail, all four in `Looks.spec` (chest odds,
  prices, `pollen_bloom`, products). Same count as the 4 recorded at the 05:00 handoff; not compared by name; this lane
  did not touch Looks. **Not re-run after the fire shot** (`CombatEffects` + `FireShot`). Re-run:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (returns `passed`, `failed`, `failures`).
- Test copy `FlightTest.rbxlx` (unsaved; **not a fresh build of HEAD**): patched by hand with this session's code
  (SkinFit, SkinShapes, WeaponMotion, CombatEffects, FireShot, SkinFit.spec; the gun config written compactly into
  `Generated.SkinShapes`; `Gun` looks under `Assets.SkinLooks`). Also holds `StarterPlayerScripts.RocketSmokeTest` (joins a
  no-bot match by itself; Rocket Smoke on your plane; a dummy looping the town) and `ReplicatedStorage.RocketSmokeModule`.
  **Play was left running** with a menu open on screen: Alan may be in it; do not stop it without checking.
- Cost: no agents, no Codex jobs. 11 free uploads (Alan's go). Primary at about 62% of its context at handoff.

## NEXT ACTION + PLAN
1. **Alan looks at the Dragon and the Crane** in the test copy (Play, Dev button's skin switch). Fix what he names.
   What I saw: hatchlings under the wings facing ahead; a bud on its stem under the Crane's wing; in real flight 42 to 66
   fire parts alive with the nearest one 0.6 studs from a hatchling's mouth; one staged still at the desk with a menu
   over its middle showing a glow at the mouth, two glowing fireballs and sparks. **Not seen:** the flame tail, the fire
   in motion, an enemy Dragon's fire, medium and heavy guns, the outer pair, half-open and full blooms.
2. Re-run the suite; then the Crane's themed shot (beats to Alan first), the hover (hatchlings "slightly hovering").
3. The four new Mythicals (Pixel Invader, UFO, Crystal Jet, Phantom): skins and guns are built in Blender and taken, none
   uploaded, none in `config/skin-shapes.json`; each needs screen sizes, hit copy, gun spots, its shot.
4. Still open from the morning: Rocket Smoke is not switched on (`PlaneTrails` must call `RocketSmoke.new/step/destroy`
   for `rocket_smoke`; Codex was editing that file); Alan has not said which trails Codex owns; the other ten trails;
   Mythical trails note.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note and the system page)
- **Hatchlings go under the wings where guns hang, not by the tail** (Alan). I had used the approved page's formation;
  that page's placement was a builder's preview, not his ruling.
- **Shots leave from the themed gun** (his earlier ruling): done by moving the *drawn* shot's start; the server's shot,
  damage and hits are untouched. The real muzzle is approximated as the front middle of the real gun's box.
- **Gun hit and crash shapes move to the themed gun** (my call; they were moved with the hung gun before).
- **Claude's numbers, his to change:** hatchling sizes 0.75 / 0.9 / 1.05 of a fifth-size Dragon; spots at 1.15 and 2.55
  out (mesh units), halfway along the chord, 0.31 below the wing; fire: shell 1.25 x the shot's width, tail 2.5 to 6
  studs, flash 0.1 s, six sparks 0.25 s.
- **The Rocket Smoke plume is thick and white** (Alan, after flying thin wisps); approved: "Looks good".
- **The old "guns hang under the skin" test now runs on the Shark Jet**: the Dragon no longer hangs the plane's guns.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play for trails and effects: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- I stopped the test copy's Play several times while Alan's plane sat at the desk (studio-play-is-shared says check
  first; I checked it was idle, but he was using the copy). Ask before stopping Play there.
- Leftovers to remove from the test copy in Edit: `ServerStorage.GunImports` (my imports), the `_G.Fire*` counters in its
  FireShot copy. This Play run has Rocket Smoke hidden (I hid it to see the fire); it returns on the next Play.
- `execute_luau`'s VM is separate from the game's: `_G` set by game scripts is invisible to it; count parts instead.
- `SkinFit.fit`'s `under` and the hanging rule are now unused by the Crane (still used by the five Legendaries).
- Neon fire reads yellow-white with bloom, less orange than its colours; judge on screen before retuning.
- `state/STATE.md` is far over its 60-line rule (35 KB); it needs a rewrite, not another line.

## WHAT SHIPPED / OTHER QUEUED
- 0e90ad36c Rocket Smoke v2 prototype · a8e7eaf40 Rocket Smoke test (plume, town loop) · a7c6dd28e Rocket Smoke module ·
  a41ea9fe4 Alan's approval recorded · 339a7c355 gun upload tool · acbf02ffa upload records · 74a0a29a0 Dragon and Crane
  draw their own guns · bd52961e9 Dragon hatchlings shoot fire · (+ this handoff's commit).
- Codex and beta lane in the same window: the Volcano, Treasure Path, Tie-Dye and room-life commits.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: "Mythicals draw their own gun" (where it stands), Code rows for `RocketSmoke.luau`
  and `FireShot.luau`. `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: Rocket Smoke approved; hatchlings under
  the wings and fire from the mouths; the gun uploads. `docs/workshop/lessons.md`: uploads from Claude's shell (antivirus
  certificate); a spot comes from Alan's words, not a builder's preview; stage an effect at the desk for stills.
  `docs/workshop/tools.md`: `upload_mythical_guns.py`. Checker: docs OK.

## POINTERS
- Gun models and records: `assets/models/skins/guns/`; sources under `.planning/skins/<skin>/gun/`.
- Rocket Smoke test harness (dummy loop): `.planning/skins/trails/rocket-smoke-prototype.luau`.
- Previous handoff: `handoff-2026-12-09-0500-skins-lane-rocket-smoke-v2-approved.md`.
