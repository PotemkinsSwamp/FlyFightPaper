# HANDOFF — 2026-12-07 — Skins: the Rocket is built in Blender and Alan has looked ("Windows are right"); next is how it goes into the game

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/rocket, tools/art, docs/decisions, docs/workshop
**Time:** 2026-12-07 14:45 -05:00

★ START HERE: the Rocket (Legendary skin) is built in Blender, 3,442 triangles of 4,000, nothing uploaded. Alan on
the whole plane: "it doesnt look bad"; on the windows rebuilt as ring and glass pieces: "Windows are right". Next:
tell Alan in plain words, before anything is made, how the Rocket goes into the game: its screen sizes and hit copy,
how it moves, its trail, and what must be uploaded. Done = he has answered each one and given or refused the upload go.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (last entry) →
> `docs/systems/planes-and-hangar.md` (the screen-size tool and table) when sizing. Memories:
> small-details-real-pieces-clean-paint, effect-beats-before-building, plan-before-building-features,
> effects-are-3d-shown-in-3d, 3d-reference-is-not-a-copy, visual-qa-before-showing, show-risks-on-the-plane.

## STATE (verify before acting)
- HEAD `1de621236` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch: commit by exact path.
- Tests: not run by this lane (no game code, config or asset touched). The beta lane's last count is 915.
- Studio: not used. No upload, no place save, no Robux product, no Tripo or Codex spend.
- The build's own checks (re-run: `sh .planning/skins/rocket/build/round.sh .planning/skins/rocket/build/whole-07`):
  count "map and build agree", numbers "every piece matches its card and is attached", 26 closed pieces of 26.
- Cost this session: 3 reviewer agents (Opus; about 117,000, 136,000 and 118,000 tokens). Wall clock not tracked.
  The primary's context filled and was summarised once before this handoff.

## NEXT ACTION + PLAN
1. **The Rocket into the game, each told to Alan first** (nothing made before his word): its screen sizes and hit
   copy (AGENTS.md, "every new whole-shape skin": same share of the chase view as the plane without a skin, every
   body + wings mix); how it moves (small animation, as numbered beats); its matching trail (none exists; beats, shown
   in 3D). Check: his yes or no on each, in his words, in the decision note.
2. On his upload go: the hard-edge import test first (do the flat facets survive Roblox's import?), then the skin.
3. Bumblebee, Mech, Pirate, in that order: Alan makes one Tripo model each from
   `.planning/skins/tripo-input/<id>/for-tripo/`; piece map to him; build on his go.
4. The older queue: the 12-plane cost of the moving undersides (Studio in front, PC left alone), the doubled
   Graffiti letter on the heavy body, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; every build after the
  Rocket.
- **Stop rule:** one independent look per new picture; a trade-off goes to Alan, not into another redo.

## DECISIONS & WHY (this session)
- **Windows are two joined pieces each, a chrome ring and a glass dome, with plain painted colours** (Alan: "kind of
  a textured mess they could be deeper but also the glass and metal ring could be seperate joined pieces"). The glass
  stands 12 out where the sheet measures 7: Claude's number (14 read as bubbles). They take 2,208 of the 3,442
  triangles; trim their sides first if the budget is needed.
- **The nose's flat top is 55% of its width** (Claude's call): the three-quarter picture draws a narrow top over tall
  sides, the top view a full-width one. Alan raised nothing on it.
- **The strip under the nose is red**, as the bottom view paints it; the side view draws it pale (Claude's call).
- **The wing's thickness (8 to 3) is an estimate**: no view shows a wing edge-on.
- **Cards are written the way the checker measures** (along the piece's own axes, sunk root counted, largest first);
  the first cards failed right pieces.
- **Two options added to the shared builder** `tools/art/sheet_model.py`: `shoulder` (a flat top narrower than the
  widest line) and `paint_script_pieces` (the skin's painter also runs on parts). Other skins are untouched by them.
- **The preview's light was turned down** (ambient 1.18): the washed-out red was the light, not the paint.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above.

## CARRY NOTES / GOTCHAS
- **Still short of the sheet, all told to Alan:** rivets faint; the ring's band wider than the sheet's thin edge; very
  close up the ring's lines are stair-stepped and the hull's paper soft (one 1024 picture for the plane); fins look
  taller at the three-quarter angle and thin from the front; fin tips and the front window's rim show from below; the
  rails' front ends are soft; the deck is about 14% darker than the sheet.
- A few dark ticks beside the rearmost window: believed to be the sheet's own rivets, not checked.
- Round folders (`body-01` … `whole-06`) are on disk only; the scripts that make them are in git. The same goes for
  the Hot Rod's build folder, whose `player_view.py` and `roblox_check.py` the Rocket uses (the "behind" camera in
  `player_view.py` was moved back so the nozzle is in frame).
- The window numbers live in `measure/traced.py` (`PORT`), their shapes in `build/make_spec.py`, their paint in
  `build/paint.py`. Two ring points at the same offset crash the numbers check (keep them 0.05 apart).
- The Tripo rocket (137 MB) is on disk only: never commit it.
- `state/STATE.md` is at its 60-line limit.
- The beta lane's uncommitted game files are not this lane's: leave them.

## WHAT SHIPPED / OTHER QUEUED
- c28429f46 Rocket: body built from the sheet's traced lines (module 1 of 5); builder can make a narrow flat top
- c496e8cdd Rocket: wing, rails, portholes and tail built, whole plane assembled; cards in the build check's terms
- f3d48fbe2 Rocket: whole plane built and reviewed, waiting on Alan's look; lessons from a sheet whose views disagree
- 66ec06cbc Rocket: each window is now a metal ring and a deeper glass dome, two joined pieces with clean paint
- ca352e538 Rocket: Alan's note on the windows recorded; state points at the rebuilt plane
- 63ad6dfab Rocket: window rings painted as chrome, glass lighter on top (the review's fix)
- (+ this handoff's commit: his "Windows are right", STATE, one lesson line.)
- Queued: steps 1 to 4 above; Mythicals only when Alan says.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the Rocket's entry now carries his look and his words.
- `docs/workshop/lessons.md`: "Building from a sheet whose views disagree", point 7 (small shiny details as their own
  pieces with plain paint).
- `state/STATE.md`: the Rocket is built and looked at; its next steps come to him first.
- Memory: `small-details-real-pieces-clean-paint`. Checker: docs OK.

## POINTERS
- `.planning/skins/rocket/build/` (`make_spec.py`, `paint.py`, `round.sh`, `tone.py`, `for_alan.py`; pictures in
  `whole-06/`: `rocket-for-alan.jpg`, `windows-for-alan.jpg`, `check.jpg`, `close-*.jpg`, `player-views.jpg`,
  `mesh.npz`, `model.blend`).
- `.planning/skins/rocket/measure/` (`piece-map.json`, `traced.py`); the sheet
  `.planning/skins/model-sheets/legendary/rocket/rocket-sheet.png`.
