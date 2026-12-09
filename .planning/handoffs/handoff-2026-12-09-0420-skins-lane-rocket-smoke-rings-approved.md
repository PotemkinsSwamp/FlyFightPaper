# HANDOFF — 2026-12-09 — Skins: trails redone one at a time; Rocket Smoke's rings picture approved, build it next

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=config/trails.json, config/looks.json, src/generated, .planning/skins/trails, docs/decisions, docs/workshop/studio-and-rojo.md
**Time:** 2026-12-09 04:20 -05:00

★ START HERE: Goal: the new trails look like their concept pictures, all 3D. Next: build Rocket Smoke from
`.planning/skins/trails/concepts/rocket_smoke-v3.png` (bright flame → thick 3D plume → sound-barrier rings, each
bigger), watched live in a muted test Play with no bots, a plane flying a circle, from the player's seat and from far
enough to see the whole trail. Done = Alan has looked and said yes or named fixes.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (last 3 bullets
> before "## Why"). Memories: effect-beats-before-building, effects-are-3d-shown-in-3d, play-runs-to-check-are-authorized,
> mute-studio-tests, codex-for-pictures-and-blender, prove-with-the-real-thing.

## STATE (verify before acting)
- HEAD `370c206b3` + this handoff (main). The GitHub mirror push of `370c206b3` failed (race with Codex's push); the
  next commit retries. Codex commits to the same branch: commit by exact path. Confirm: `git rev-parse --short HEAD`.
- Tests: 915 pass, **4 fail, all `Looks.spec`** (test copy, 2026-12-09): two counts (pool 16, trails 18) the new trails
  changed; `pollen_bloom` (and the other three unsold Legendaries) have no way to be obtained until their skins ship;
  the seven new sold trails have no Robux product. Re-run in muted Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: Codex works in Alan's FlyFightPaper Studio (cloud place) — don't touch it. Claude's own copy
  `FlightTest.rbxlx` (session scratchpad, may be gone) was open in a second Studio; how to build and start it is now in
  `docs/workshop/studio-and-rojo.md` "Claude's test copy" (open with `explorer.exe`, pcall LoadLog's GetDataStore, build
  a starter plane with `Aircraft.build` into `workspace.Planes`, no match = no bots). Pick a clear circle with
  `GetPartBoundsInRadius`; (800,480,0) r200 was clear.
- Cost: no Claude agents; 3 `codex exec` picture jobs (ChatGPT plan, ~50k tokens each; one refused as "violence" on
  words like dogfight/chasing, reworded on Alan's OK); primary near 45% context.

## NEXT ACTION + PLAN
1. Rocket Smoke build (above). Before code: Alan's beats are already agreed (fire, plume swelling and fading ~6 lengths,
   rings one after another each stronger, rings hollow and framing the plane). Claude's notes: rings a bit thicker and
   softly glowing to read from the chase seat. **Open, ask him:** when rings show — on boost, or as the plane gains speed
   (diving); his words: "not only boosting… maybe while you speed up". Ring = a new 3D piece (Blender, upload on his go);
   fire and plume from shapes the game has (no 2D particle pictures — his rule "It all has to be 3D"; the current
   `soft` look is Roblox's flat smoke picture).
2. Then the other ten, one at a time, same live check; Doodles and Falling Leaves made 3D, leaves much denser.
   Codex's concept pictures are the target ("Codex was doing a better job generating it from the concept image").
3. Phantom lantern: Codex's build (`1e8e8d294`) hangs them on two chain links; Alan picked iron hook brackets. Needs a
   corrected Codex prompt (Alan runs Codex). Also its side view barely shows the lanterns.
4. How-it-works note for the four Mythical trails' drawing (Codex's previews were approved: `90ef1af0f`).
- **HOLDS (Alan's go, each):** any upload (the ring piece); **new Robux products for the seven sold new trails (asked,
  not answered)**; a place save; publishing; each design.

## DECISIONS & WHY (this session; all in the decision note)
- Fixed: the generated settings were never rebuilt last session (trails were not in the game); unsold trails carried a
  price, which stopped the server at start; Volcano's chips used the `fire` look, which only particles have — the
  client errored every frame. These fixes stand (`d14a566b5`).
- Turned down: Claude's piece-size pass ("all of them look the same"); its sizes in `config/trails.json` are not the
  target — rebuild each trail from its concept.
- Rocket Smoke: planets, satellites, falling fuel tubes dropped; sound-barrier rings approved ("Yes, build this").

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; design-theory before showing screens; concept picture before any effect build.

## CARRY NOTES / GOTCHAS
- Codex is also committing trail previews in Blender (`9f3068fa3` Mech steam vents, `af1f66807` Bumblebee Pollen Bloom):
  ask Alan which Legendary trails Codex owns before building them, so two writers don't redo one trail.
- Picture jobs: `codex exec --skip-git-repo-check -s read-only -C <scratch> -i <refs> -` with the brief on stdin; the
  picture lands in the newest `~/.codex/generated_images/<id>/`. Avoid fighting words in briefs.
- Studio started from Claude's shell dies (SSL); a local unpublished copy auto-uploads texture packs (429 errors, noise).

## WHAT SHIPPED / OTHER QUEUED
- Claude: d14a566b5 2a7c656be 685a938a3 56832bf0b 9a842831d 370c206b3 (+ this handoff).
- Codex in the same window: aab76cca6 a936a0cd3 91bde7c8c 90ef1af0f 9f3068fa3 af1f66807.

## KNOWLEDGE UPDATED
- Decision note: one-at-a-time live method, all-3D rule, Rocket Smoke rulings. `docs/workshop/studio-and-rojo.md`:
  starting Claude's test copy. `state/STATE.md`: trails line. Checker: docs OK.

## POINTERS
- Concepts: `.planning/skins/trails/concepts/` (`rocket_smoke-v3.png` approved; `all-eleven.jpg`); briefs
  `.planning/skins/trails/codex-rocket-smoke-v3-prompt.md`; Alan's photo `reference-rocket-launch.jpg`.
- Trail drawing: `src/client/PlaneTrails.luau` (MATERIAL/LIT tables; `soft` = particle picture); tests `tests/unit/Trails.spec.luau`.
- Previous handoff: `handoff-2026-12-09-0320-skins-lane-eleven-trails-in-the-game.md`.
