# HANDOFF — 2026-12-07 — Skins: the Bumblebee is built ("very, very close"); next its antennae, half as tall and bent back; then Mech, Pirate

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/bumblebee, docs/decisions, docs/workshop
**Time:** 2026-12-07 16:20 -05:00

★ START HERE: reshape the Bumblebee's antennae to Alan's note, rebuild the whole plane and show him. His words: "a
little too tall ... they can be half that height ... they should kind of bend backwards and come back forward"; his red
sketch is `.planning/skins/bumblebee/build/alan-antenna-sketch.png`. Everything else he called "very, very close ... the
wings look good". Done = `bumblebee-for-alan.jpg` of the new round in front of him, what is still short stated first,
and his yes or notes. Nothing is uploaded.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the last five
> entries) → `docs/workshop/lessons.md`, "Building from a sheet whose views disagree" (points 8 to 10) before touching
> the antennae or measuring the Mech. Memories: measuring-sheet-is-mine, 3d-reference-is-not-a-copy,
> small-details-real-pieces-clean-paint, visual-qa-before-showing, match-the-approved-concept.

## STATE (verify before acting)
- HEAD `bdeb07504` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch: commit by exact path.
- Tests: not run by this lane (no game code, config or asset touched). Studio: not used. No upload, no place save, no
  Robux product, no Codex or Tripo spend.
- The Bumblebee's last round, `.planning/skins/bumblebee/build/whole-07/`: 2,298 triangles of 4,000, 14 closed pieces
  of 14, count and numbers pass, outline match 0.92 from above and 0.72 from the side. Re-run a whole round with
  every check: `sh .planning/skins/bumblebee/build/whole.sh whole-08` (about 25 minutes: run it in the background).
- Cost since the 14:45 handoff: 2 reviewer agents (Opus; 167,000 and 156,000 tokens); seven whole Blender rounds.
  The primary's context is at 61% at this handoff, which is why it stops mid-note.

## NEXT ACTION + PLAN
1. **The Bumblebee's antennae** (numbers in `measure/traced.py`: `_STEM`, the spiral, `ANTENNA`). Check: the new
   round's numbers pass (restate the antenna's card after the reshape, the check will flag it), the "Passing by" and
   "Behind and above" pictures show a shorter antenna that leans back and then curls forward, and Alan has looked.
2. **Mech**, then **Pirate**: measure the sheet, put only the real questions to Alan as plain pictures with arrows
   (the numbered map stays a working file), build on his yes, one independent look on the whole, show him.
3. Then, for each built model (Rocket, Bumblebee, Mech, Pirate), each told to him first: its screen sizes and hit
   copy, how it moves, its trail. Claude's proposals for the Rocket are in the decision note, not approved.
4. The older queue: the 12-plane cost of the moving undersides, the doubled Graffiti letter, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each new model's build
  (his yes to its questions).
- **Stop rule:** one independent look per new whole model; after its fixes, show Alan rather than review again.

## DECISIONS & WHY (this session)
- **Tripo is dropped for the skins** (Alan: "Drop Tripo"): his models of the Bumblebee, Mech, Crystal Jet and Boombox
  failed, and the Rocket's added little. Each skin is built from its sheet alone.
- **Models first** (Alan): the Rocket's sizes, movement and trail wait until the other models are built.
- **Bumblebee, his rulings:** a forewing and a hind wing each side (the small lobe on the sheet is a glitch); the
  sheet's stinger colour; antennae slightly thicker; the numbered map "is for you, not for me".
- **Bumblebee, Claude's calls he can reverse** (all in the decision note): the hind wing's size and place; antennae a
  quarter thicker, not half (half read as horns); rails wear the body's bands; fins stand 26 ahead of the side view's
  drawing and toe in along the tapering tail; wings join the hull 20 under the deck; simplified veins.
- **The review said "not yet" on round five**; its nine fixes went into rounds six and seven, which only Claude
  checked. Alan has since seen round seven.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above.

## CARRY NOTES / GOTCHAS
- **Antenna tube rule:** the builder turns a tube's section from its direction and straight up. A stretch that runs
  straight up, or doubles back in one flat plane, pinches. Keep the wire drifting steadily sideways along its whole
  length (`ANTENNA`'s `d`), which also covers the new back-then-forward bend.
- Files the paint script imports run inside Blender: numpy only, no scipy.
- Bee wings are see-through only in the preview (`see_through.py` blends a round with a no-bee-wings round). In the
  game each is its own piece; how Roblox draws them is unchecked until an upload.
- From the game's camera the bee wings are faint (edge-on). Alan saw it and said the wings look good.
- The side outline score stays low: the sheet's side view draws far-side copies ahead of the near ones.
- Round folders and pictures are on disk only; the scripts and his sketch are in git.
- The 14:45 handoff still says Alan makes a Tripo model per skin: superseded here.
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- a1bdd2a6c Skins: Tripo dropped for the remaining skins (Alan), each built from its sheet alone
- 35c3f6818 Skins: models first, the Rocket's sizes, movement and trail wait (Alan); Bumblebee's piece map is next
- 74e17fc7b Bumblebee: measured piece map and questions, waiting on Alan (12 pieces, 14 built parts)
- 6a3d4006b Bumblebee: piece map with Alan; lesson on side views that stack the far side's copy
- a44a1b33d Bumblebee: Alan's rulings in the piece map (a forewing and a hind wing each side, stinger, antennae)
- 72c885615 Bumblebee: built in Blender module by module (2,018 triangles), four bee wings, thicker antennae
- bdeb07504 Bumblebee: whole plane built and reviewed (2,298 triangles), waiting on Alan's look
- (+ this handoff's commit: his look, the antenna note and sketch.)
- Queued: steps 1 to 4 above; Mythicals only when Alan says (their sheets still need his OK as designs; the
  Boombox's sheet draws it short and needs a redraw).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: Tripo dropped; models first; the Bumblebee's piece map
  and rulings; its build; his look and the antenna note.
- `docs/workshop/lessons.md`: Tripo multi-view fails on a detailed plane; sheet-views lesson points 7 to 10.
- `state/STATE.md`: the Bumblebee's state and the open antenna note.
- Memories: `measuring-sheet-is-mine` (new), `3d-reference-is-not-a-copy` (Tripo dropped). Checker: docs OK.

## POINTERS
- `.planning/skins/bumblebee/measure/` (`traced.py`, `make_map.py`, `piece-map.json`, `sizes.py`, `for_alan.py`).
- `.planning/skins/bumblebee/build/` (`make_spec.py`, `paint.py`, `round.sh`, `whole.sh`, `see_through.py`, `tone.py`,
  `for_alan.py`, `alan-antenna-sketch.png`; pictures in `whole-07/`).
- Sheets: `.planning/skins/model-sheets/legendary/<id>/` (`<id>-sheet.png`, `design.png`); the Rocket's build:
  `.planning/skins/rocket/build/whole-06/`.
