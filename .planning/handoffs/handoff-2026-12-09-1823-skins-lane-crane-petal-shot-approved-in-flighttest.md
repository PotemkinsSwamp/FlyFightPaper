# HANDOFF — 2026-12-09 — Skins: the Crane's flower opens to fire and shoots blue and white petals, approved by Alan, in the FlightTest copy only

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/MythicalMotion.luau, src/client/SkinShapes.luau, src/client/CombatEffects.luau, src/shared/SkinFit.luau, config/skin-shapes.json
**Time:** 2026-12-09 18:23 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. The Dragon and
the Crane are done and approved. Next: the four new Mythicals (Pixel Invader, UFO, Crystal Jet, Phantom), one at a
time: write Alan the gun-and-shot beats for the first one, in that skin's own colours, and get his yes before building.
Done = he has flown it firing and said yes or named fixes.

> Read on demand: AGENTS.md → this file → `docs/systems/planes-and-hangar.md` ("Mythicals draw their own gun") →
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the last three entries before "Why"). Memories:
> themed-shots-stay-on-theme (new), effect-beats-before-building, mythical-reads-from-behind,
> ask-alan-for-his-one-click, studio-play-is-shared, skin-animations-show-in-the-hangar.

## STATE (verify before acting)
- HEAD `26b3d728e` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other lanes
  commit to main in parallel (skin motion, Hot Rod, trails): commit by exact path.
- **FlightTest copy (`FlightTest.rbxlx`, unsaved, hand-patched): holds all of this session's work.** Left in Play for
  Alan: Crane on at the desk, no bots, sound on (the Edit attribute `DevMute` is still true). Six scripts were pushed
  with `tools/studio_push.py`; compare their sizes with the repo's LF copies before trusting it.
- **First Fold place (the main one): has none of this session's work.** Alan's ruling at the start: "use the flight
  test copy for these upcoming tasks and when they are done we can upload the work done onto the working copy". Another
  lane (skin motion) has his solo Play open there: do not stop it.
- Tests in FlightTest's Play: **919 pass, 4 fail** (the old `Looks.spec` four; unchanged all session). Re-run:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server, 25 s after Play starts.
- Cost: no agents, no Codex, no uploads, nothing bought. Three build rounds on the Crane (first try rejected). Primary
  at about 40% of its context at handoff.

## NEXT ACTION + PLAN
1. **The four new Mythicals**, one at a time (built in Blender, none uploaded, none in `config/skin-shapes.json`): each
   needs screen sizes, hit copy, gun spots, its gun and its shot. Beats to Alan first; he flies it.
2. Rocket Smoke: it looks already switched on by the trails lane (`LegendaryTrailEffects.luau` requires
   `RocketSmoke` and handles `rocket_smoke`). Check it in Play before doing anything; not checked this session.
3. Find out why six tests fail in the First Fold place and not in the test copy (precise hit hulls).
4. When the lane's tasks are done: copy the work into the First Fold place and save it (his go).
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- **The flower is open whenever it shoots**, replacing "bud, half open, full bloom by the weapon's weight": a closed
  bud at rest, it flips bud, half, full as its first shot leaves (the three approved models, one shown at a time),
  stays open while firing, folds back half a second after. The hangar's pictures show it open.
- **Weapon weight is now the flower's size: 0.5, 0.75, 1** (config `opens.scale`). The heavy bloom is the biggest that
  clears the wing and its neighbour, so the lighter ones step down. 0.7 and 0.85 could not be told apart. The light
  bud is very small; Alan was told and said the sizes are good.
- **The shot is blue and white only**: no gold, no orange, no glow ball. The first try (white petal, gold bead, gold
  flash, lit white flecks) read as "snowballs" and "a burst of energy".
- **The flecks are paper slivers a third of a stud long, not the "tiny" ones his beats said**: tiny ones left the
  shot invisible in flight. He flew it with the slivers and said "its good".
- `FireShot.luau` keeps its name and holds both looks (fire, petal): they share every beat.
- `fitted.themed[slot]` is always the open model (so hit shapes and tests are unchanged); `stages` is added beside it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- In FlightTest (Edit) the leftover `StarterPlayerScripts.RocketSmokeTest` is **disabled, not deleted**: it put a
  flame and smoke on every plane and auto-joined the match. Still there: `ServerStorage.GunImports`,
  `ReplicatedStorage.RocketSmokeModule`.
- Test room recipe that worked: Play, wait for `workspace.LoadTimes` to say "done", fire `RoundAction` "mapReady" then
  "join", then `RoundAction` "devSkin" with the skin id (repeat until the plane's `Skin` attribute shows it), then
  `FlightAction` "launch"; the player's `DevFire` attribute holds the trigger. The plane crashes after about 10 s
  with no one steering.
- Not looked at by Claude: medium and heavy flowers in flight, the hangar's pictures close up, a second player's
  view of the opening flower.
- `state/STATE.md` is still far over its 60-line rule. This lane added no line to it.

## WHAT SHIPPED / OTHER QUEUED
- fc72b9e5d the Crane shoots folded paper petals (first try) · b1ee9518b the flower opens to fire; blue and white
  petals · 9fde31157 size steps wide enough to see · 26b3d728e Alan's approval recorded · (+ this handoff).
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: "Mythicals draw their own gun" (the Crane's flower and shot, approved, where it
  is), Code rows for `FireShot.luau` and `MythicalMotion.luau`. `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`:
  the first beats, the rejection in his words, the corrected beats, the size fix, the approval.
  `docs/workshop/lessons.md`: what reads of a shot at flight speed; film frames must come from the firing window;
  size steps under a fifth cannot be seen. Checker: docs OK.

## POINTERS
- The four Mythicals' Blender work: `.planning/skins/` (one folder each). Crane blossom models and notes:
  `.planning/skins/crane/gun/stem/`.
- Previous handoff: `handoff-2026-12-09-1713-skins-lane-dragon-flaps-hovers-approved-saved-to-first-fold.md`.
