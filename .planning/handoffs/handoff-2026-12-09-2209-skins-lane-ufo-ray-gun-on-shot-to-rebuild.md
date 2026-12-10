# HANDOFF — 2026-12-09 — Skins: the UFO's ray gun is uploaded and approved; its shot is agreed in a second version and not built

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/MythicalMotion.luau, src/client/SkinShapes.luau, src/client/CombatEffects.luau, config/skin-shapes.json, tools/upload_mythical_guns.py, tools/art/skin_looks.py, .planning/skins/ufo/gun
**Time:** 2026-12-09 22:09 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. The UFO's
ray gun is on the UFO and he said it "looks okay". Next: rebuild the UFO's shot to his six beats (green ball with a
ring, a green orb on the gun's tip while it fires, a swell-and-implode on a hit) and move the muzzle flash off the
plane's hidden gun spot. Done = he has flown it in the First Fold place and said yes or named fixes.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the UFO entry,
> its last paragraphs before "Why": his flight notes and the six beats). Memories: work-from-first-fold-place (new),
> themed-shots-stay-on-theme, effect-beats-before-building, effects-last-as-long-as-the-thing-works,
> audio-picks-links-and-studio, studio-play-is-shared, check-other-lanes-before-uploading.

## STATE (verify before acting)
- HEAD `14c5c0aa3` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other lanes
  commit to main in the same folder: commit by exact path.
- Tests: **931 pass, 0 fail** in the FlightTest copy with the gun in config (the shop lane changed the count from 947).
  Re-run in Play: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server.
- **Work from the main First Fold place now** (Alan, tonight; Studio window "FlyFightPaper(First Fold)"). Checked in
  Edit: it holds the gun's look, config and all three scripts through its Rojo link. **Nothing flown there, nothing
  saved by me.** FlightTest is in Edit; its `BotService` has a one-line no-bots patch (that copy only).
- Cost: one reviewer agent (Opus, about 116,000 tokens, 23 s) on the gun's page; no Codex. Seven free uploads, none
  wasted. Primary past 40% of its context at handoff.

## NEXT ACTION + PLAN
1. **The UFO's shot, second version** (his yes, "Yes, build it"): the six beats in the decision note. Replace the
   `laser` look's dashes in `FireShot.luau`; for a themed gun, draw the player's own muzzle flash at the themed gun's
   tip (or not at all) in `CombatEffects.luau` `shoot`. Check: seen firing from his seat in the First Fold place, then
   his flight.
2. **A laser sound** for the UFO: three licensed candidates on a dev button (his pick).
3. Crystal Jet, then Phantom: beats to Alan first, each.
4. Fly the Crane once in the First Fold place and ask him for the save; check Rocket Smoke in Play; find why six
   tests failed in the First Fold place (not re-counted this session).
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- **The collar is a ball with a stepped, beveled front**: the four sockets face 25 and 38 degrees off straight ahead
  and every gun points straight ahead, so only a ball fills all four with one model.
- **Three models, one a weapon weight**: the collar stays socket-sized while the barrel grows (0.5, 0.75, 1), so each
  is its own mesh at scale 1, wearing the same four pictures (a gun's look now takes metal and roughness).
- **The resting glow reuses the cube's `screen` switch** with a new `rest` number (1.2 at rest, 5 while firing, no tint).
- **The dashes and "no rings" are dropped**: he flew them and they read as green paper pellets.
- **Beat 3 (two fading rings behind the ball) is Claude's addition**, told to him: the ball alone is too fast to see.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- **Not seen by anyone but Alan: the gun firing.** Claude saw it at rest only (light size, inner sockets). Medium,
  heavy and the outer pair are not looked at in the game.
- The orange muzzle flash at the hidden gun spot is there for **every** themed gun (Dragon, Crane, Pixel Invader too).
- An empty socket is a dark hole (the game's UFO body has no lenses). At light size the grooves' green is too thin to
  see; only the tip glows. From the chase camera the wing hides most of each gun. All told to him.
- Launching by remote call leaves the test screen out of step with the server (lesson added): use the client's own
  Launch, or his flight.
- The four pictures were "Reviewing" at upload; they drew in Play.
- `state/STATE.md` is still far over its 60-line rule. This lane added no line to it.

## WHAT SHIPPED / OTHER QUEUED
- 606831068 ray gun built in Blender, first laser look · 4a343cb60 uploaded and on the UFO · f2da1bea9 his flight
  notes · 14c5c0aa3 his yes to the second shot, two lessons · (+ this handoff).
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the build, the upload, his flight notes, the six beats.
  `docs/systems/planes-and-hangar.md`: the UFO's gun and where its shot stands. `docs/workshop/lessons.md`: two
  lessons (remote launch; a themed shot that reads as paper). Checker: docs OK.

## POINTERS
- `.planning/skins/ufo/gun/`: `make.py` (model, pictures, review renders), `sheet.py` (the page), `export.py`
  (FBX and fit numbers), `review/ray-gun-for-alan.jpg`, `roblox/fit.json`. Records: `assets/models/skins/guns/ufo-ray-gun-*.json`.
- Previous handoff: `handoff-2026-12-09-1957-skins-lane-pixel-invader-gun-approved-ufo-ray-gun-agreed.md`.
