# HANDOFF — 2026-12-09 — Skins: the Pixel Invader's cube gun and pixel shot are approved; the UFO's ray gun and laser dash are agreed, not built

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/MythicalMotion.luau, src/client/SkinShapes.luau, src/server/LoadLog.luau, config/skin-shapes.json, tools/upload_mythical_guns.py, .planning/skins/pixel-invader, .planning/skins/ufo/gun
**Time:** 2026-12-09 19:57 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. Dragon, Crane
and Pixel Invader are done and approved. Next: build the UFO's little ray gun in Blender from his agreed description
and his picture, and show it to him on the UFO beside that picture before any upload. Done (for the UFO) = he has
flown it firing and said yes or named fixes.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (its last two
> entries before "Why": the Pixel Invader's ten beats, the UFO's ray gun and shot) → `docs/systems/planes-and-hangar.md`
> ("Mythicals draw their own gun"). Memories: check-other-lanes-before-uploading (new), themed-shots-stay-on-theme,
> effect-beats-before-building, assembled-preview-before-upload, latest-approved-reference-first,
> inset-means-cut-into-the-surface, studio-play-is-shared, ask-alan-for-his-one-click.

## STATE (verify before acting)
- HEAD `955e49a5d` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other lanes
  commit to main in the same folder (two of their files were modified and uncommitted at handoff: leave them; commit
  by exact path).
- **FlightTest copy (`FlightTest.rbxlx`, unsaved): Rojo-connected since this session**, so it now holds the whole
  repo, the other lanes' skins included. Left in Play with Alan at the controls, Pixel Invader on. Tests there:
  **947 pass, 0 fail**. Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server.
- First Fold place: gets the same code and config by its Rojo link; the Pixel Invader's gun and shot are **not flown
  there**. Another lane saved it this evening (their handoff 1938, version 1651); nothing of mine was saved by me.
- Rojo: `rojo.exe` serving on port 34872.
- Cost: no agents, no Codex. Six free uploads, three of them wasted (below). Primary at about 45% of its context.

## NEXT ACTION + PLAN
1. **UFO ray gun**: Blender model from the agreed description → picture on the UFO beside
   `.planning/skins/ufo/gun/ray-gun-reference.jpg` → his yes → upload (his go) → config `gun` entry on `ufo` → the
   laser look in `FireShot.luau` → he flies it.
2. Crystal Jet, then Phantom: beats to Alan first, each.
3. Fly the Crane once in the First Fold place and ask him for the save; check Rocket Smoke in Play; find why six
   tests fail in the First Fold place.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- **Pixel Invader approved ("Yes, it's good")**: a dark cube under each wing whose screen is off at rest and lit
  while firing; magenta and white square pixel shots. Told to him and left as is: the light cube is small (0.5 of
  the approved one), and from his own chase camera the wing hides the cubes, back square included.
- **The skin itself was another lane's upload**, landed mid-session; this lane only added its `gun` entry (spots on
  piece `body`). My own skin export (`.planning/skins/pixel-invader/roblox/pixel-invader.fbx`) is unused.
- **UFO: a ray gun, not the dome** (his idea, with a picture): beveled collar filling the socket, three thick rounded
  discs stepping down, thin neck, ball on the tip; sleek steel, green light in the grooves, green ball; always out
  (no sliding); the base always fills the socket and the rest grows with weapon weight. Shot: green laser dashes, no
  rings (the trail's). The dome model is dropped.
- `FireShot.luau` holds three looks now (fire, petal, pixel); `DevShot` on the game's root folder (Studio only) gives
  every plane a named look, so a shot can be flown before its gun exists.
- A gun's `screen` entry (config) is one model whose look is tinted dim with no glow at rest: no second model, no
  second upload.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- **Two checks owed on the UFO build:** if a lighter (smaller) barrel leaves a gap at the socket, keep the collar
  socket-sized; the skin's body may have all four green lenses built in, so an empty slot shows a lens (told to him,
  accepted).
- My Stop/Play of FlightTest was refused by the app's permission check all session: each restart was Alan's click.
- Unused on his Roblox account (my duplicate skin upload): model 121751801334107, pictures 120854800538921 and
  117925994117219. The cube's two pictures were still "Reviewing" at upload; they drew in Play.
- Not looked at by Claude: medium and heavy cubes, the outer gun pair, the hangar's pictures of the cube, a second
  player's view.
- Lessons from this session: `docs/workshop/lessons.md`, the four entries dated 2026-12-09 after "Size steps".
- `state/STATE.md` is still far over its 60-line rule. This lane added no line to it.

## WHAT SHIPPED / OTHER QUEUED
- 16848a4c3 pixel shot, light-up screen, models exported · 7152c44d4 his yes to the ten beats · f4063f35d the cube
  uploaded and in config · b9c7135a2 the upload and my duplicate recorded · cf4d3027c the load recorder no longer
  stops the server in an unpublished copy · 52b965c46 seen in Play · 692365238 his approval · 955e49a5d the UFO's
  ray gun and shot agreed · (+ this handoff).
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: the Pixel Invader's gun and shot (approved, where it is), the UFO's agreed gun.
  `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the ten beats, the upload and my duplicate, his approval,
  the ray gun and laser dash. `docs/workshop/lessons.md`: four lessons. Checker: docs OK.

## POINTERS
- Pixel Invader: `.planning/skins/pixel-invader/gun/` (cube, `make.py`), `roblox/export.py` (FBX export and fit
  numbers: a pattern for the ray gun). UFO: `.planning/skins/ufo/build/r08/` (model, `ufo-for-alan.jpg`), `gun/`.
- Previous handoff: `handoff-2026-12-09-1828-skins-lane-crane-work-found-in-first-fold.md`.
