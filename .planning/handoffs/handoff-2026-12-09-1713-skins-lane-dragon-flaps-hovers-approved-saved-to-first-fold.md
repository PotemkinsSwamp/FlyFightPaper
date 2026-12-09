# HANDOFF — 2026-12-09 — Skins: the Dragon's fire, hover and wing flap approved by Alan and saved to the First Fold place (v1629, not published)

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/MythicalMotion.luau, src/client/FireShot.luau, src/client/CombatEffects.luau, src/client/SkinShapes.luau, config/skin-shapes.json, tools/art/wing_bones.py, assets/models/skins
**Time:** 2026-12-09 17:13 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. The Dragon is
done and approved. Next: the Crane's themed shot: write its beats to Alan (numbered: what stays, moves, fades) and get
his yes before building. Done = he has flown the Crane firing and said yes or named fixes.

> Read on demand: AGENTS.md → this file → `docs/systems/planes-and-hangar.md` ("Mythicals draw their own gun") →
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (from "The Dragon after Alan flew it"). Memories:
> effect-beats-before-building, ask-alan-for-his-one-click, skin-animations-show-in-the-hangar,
> studio-play-is-shared, prove-with-the-real-thing.

## STATE (verify before acting)
- HEAD `091a51bac` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other lanes
  commit to main in parallel (room life, store page, trails): commit by exact path. `src/client/LegendarySkinMotion.luau`
  is another lane's open edit.
- **First Fold place (the main one):** in Edit, **saved to Roblox as version 1629** (Alan's go: "upload them into the
  main published version"). It holds this lane's nine scripts and the two `SkinLooks/<id>/Gun` looks. **Not published
  to players:** that is Alan's File > Publish. The trails lane saved 1623 just before.
- Tests in the First Fold place's Play: **938 pass, 6 fail** (five `SkinFit.spec`: the four Legendaries' "first flight
  crashes with its trimmed hit copy" and the Ninja's precise hull; one `CombatRules.spec`: the wing-corner shot). None
  is a file this lane touched; not looked into. In the test copy: **919 pass, 4 fail** (the old `Looks.spec` four).
  Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server, 20 s after Play starts.
- Test copy `FlightTest.rbxlx` (unsaved, hand-patched): Play left running, Dragon on at the desk, no bots, DevMute on,
  the Rocket Smoke test folder parked in ReplicatedStorage for this Play. Alan uses it: ask before stopping it.
- Cost: one reviewer agent (Sonnet, about 110,000 tokens) on the first flutter film; no Codex; two free uploads
  (Alan's go). Primary past 60% of its context at handoff.

## NEXT ACTION + PLAN
1. **The Crane's themed shot.** Beats to Alan first; build; he flies it. The Crane's blossoms do not hover or move
   (he was shown them and named nothing).
2. The four new Mythicals (Pixel Invader, UFO, Crystal Jet, Phantom): built in Blender, none uploaded, none in
   `config/skin-shapes.json`; each needs screen sizes, hit copy, gun spots, its shot.
3. Switch Rocket Smoke on (`PlaneTrails` must call `RocketSmoke.new/step/destroy` for `rocket_smoke`; check who owns
   that file first); the other trails; the Mythical trails note.
4. Find out why six tests fail in the First Fold place and not in the test copy (precise hit hulls).
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- **Flap "B"** (4 degrees at the shoulder, 3 more past mid-span, 1.3 beats a second, outer half 0.8 rad behind,
  down a little quicker than up). Hatchlings 2.1 a second, each on its own count (Claude's number). Numbers at the top
  of `MythicalMotion.luau`.
- **The boned models are drawn; the old unboned meshes stay the hit and crash shapes** (`pieces.whole.mesh` is
  untouched, so no baked collision changes). Bones come from the config's `flap` entry, read back from the uploads.
- **Embers are thrown forward at the firing plane's speed**, replacing the agreed "each speck stays where it was shed":
  standing specks ended up behind the plane and read as shots starting from behind.
- **Every weapon's streak now grows out of the gun** and pooled shot pictures get their place before they are shown:
  both were old faults Alan saw while looking at the Dragon ("it's all weapons").
- **Hover is boxed in** (`LOW`/`HIGH` in lengths) so a hatchling cannot reach the wing or its neighbour; the drawn shot
  leaves from where it is. No hover in the hangar's pictures (anchored previews); the flap does show there.
- Smoke only on a hit (plane or wall), sparks kept; none at the end of range.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- The First Fold place did not have this lane's files until they were copied in by hand: before saying work is "in the
  game", compare script sizes there with the repo. Ask Alan to click Connect in the Rojo plugin first.
- The First Fold Studio refuses fetches from `127.0.0.1` ("not in the Assistant HTTP allowlist"): use
  `tools/studio_push.py` (new modules must exist first; push an LF copy). The test copy accepts a local file server.
- Roblox drops all of an emitter's particles for a frame at one spot: a fast shot's trail needs the emitter pool in
  `FireShot.luau`.
- A bone's "turn about z" is not the world's: `wing_bones.py` and `MythicalMotion.bones` turn about the chord. Check
  any new flap from straight behind, level, before showing it.
- Leftovers in the test copy (Edit): `ServerStorage.GunImports`, `StarterPlayerScripts.RocketSmokeTest`,
  `ReplicatedStorage.RocketSmokeModule`.
- `state/STATE.md` is far over its 60-line rule; it needs a rewrite. This lane added no line to it.

## WHAT SHIPPED / OTHER QUEUED
- 5c810199d hatchlings hover; embers and smoke · 05e735a5e wing bones tool and first film · c73f5e8a5 flutter cut down
  · 3bf4922ae flap about the chord · 09781481b wings flap in the game, boned models uploaded · 8adf91708 no shot drawn
  behind the plane · 676b0e43c flap in the hangar pictures · 091a51bac approval and save recorded · (+ this handoff).
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: "Mythicals draw their own gun" (flap, hover, embers, smoke, approval, v1629),
  Code rows for `MythicalMotion.luau` and `FireShot.luau`. `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`:
  the four fixes and their beats, the three films, flap B, the uploads, shots behind the plane, the approval.
  `docs/workshop/lessons.md`: check a bone's turn from a level view; shots must start at the gun and move with the
  plane (the probe that counts frames); getting a lane's work into the First Fold place. `docs/workshop/tools.md`:
  `wing_bones.py`. Checker: docs OK.

## POINTERS
- Boned models and films: `.planning/skins/dragon/wings/`; records `assets/models/skins/dragon-bones.json`,
  `assets/models/skins/guns/dragon-hatchling-bones.json`.
- Alan's recording of the shots-behind fault: `C:\Users\gutie\Videos\Roblox\Roblox-2026-12-09T21_31_42.190Z.mp4`.
- Previous handoff: `handoff-2026-12-09-1531-skins-lane-dragon-and-crane-guns-in-fire-shot-built.md`.
