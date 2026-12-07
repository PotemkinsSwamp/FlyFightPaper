# HANDOFF — 2026-12-07 — Skins: the Bumblebee is done ("the new antenna is right"); Mech and Pirate measured and ruled on; next the Mech's raised-parts picture

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins, tools/art/sheet_model.py, docs/decisions, docs/workshop
**Time:** 2026-12-07 17:03 -05:00

★ START HERE: show Alan his own Mech picture (`.planning/skins/model-sheets/legendary/mech/design.png`) with every part
that will be a raised piece tinted, so he can see at a glance what is missed. His ruling: every plate and every bolt
drawn in that picture is a raised piece ("Yes, every one"); my first list of about 40 plates he called "missing a
lot". Done = the tinted picture in front of him with the count and the triangle estimate, what is still painted
stated first, and his OK or notes. That OK is the go for the Mech's build. Nothing is built for the Mech or the
Pirate; nothing is uploaded.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the last six
> entries) → `.planning/skins/mech/measure/make_map.py` (the cards and its `questions` list) before marking the
> picture. Memories: layered-parts-are-real-layers, simpler-build-when-looks-equal, measuring-sheet-is-mine,
> small-details-real-pieces-clean-paint, visual-qa-before-showing, plan-before-building-features.

## STATE (verify before acting)
- HEAD `8ff91b36a` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch: commit by exact path.
  `src/client/CombatController.luau` and `src/server/CombatService.luau` are modified and NOT this lane's: leave them.
- Tests: not run by this lane (no game code, config or asset touched). Studio: not used. No upload, no place save,
  no Robux product, no Codex or Tripo spend.
- Bumblebee, final round `.planning/skins/bumblebee/build/whole-08/`: 2,298 triangles of 4,000, 14 closed pieces of
  14, count and numbers pass, outline 0.93 from above and 0.75 from the side. Re-run: `sh
  .planning/skins/bumblebee/build/whole.sh whole-09` (about 4 minutes, not the 25 the last handoff said).
- Mech and Pirate: piece maps written, counts pass (`python .claude/skills/concept-to-blender/sheet_tools.py map
  .planning/skins/<skin>/measure/piece-map.json`). No traced.py, no spec, no geometry yet.
- Cost this session: no agents; three Blender builds (two antenna-only at 13 seconds, one whole round). The
  primary's context is at about 41% (410,000 tokens), mostly from some 35 full-size pictures read: that is why it
  stops before the builds.

## NEXT ACTION + PLAN
1. **Mech's raised-parts picture** (above). Check: every plate and bolt of his picture is either tinted or named as
   painted with a reason; the count and triangle estimate are on it (my estimate so far: 80 to 100 plates, about 80
   bolt heads as small domes, about 3,300 of 4,000); Alan has looked.
2. **Build the Mech** on his OK: trace the numbers (heights marked TO READ in the map first), one module at a time
   through the skill's gate, then the whole; one independent look on the whole; show him what is short first.
3. **Pirate**: ask its go (rulings below), same order. Its raised parts: gold nose cap, wing-edge strips, tip
   brackets, fin strips; planks painted.
4. Then for each built model (Rocket, Bumblebee, Mech, Pirate), each told to him first: screen sizes and hit copy,
   how it moves, its trail. Then the Rocket's plates, if he wants them after seeing the Mech.
5. Older queue: the 12-plane cost of the moving undersides, the doubled Graffiti letter, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each new model's build
  (Mech: his OK on the tinted picture; Pirate: his yes).
- **Stop rule:** one independent look per new whole model; after its fixes, show Alan rather than review again.

## DECISIONS & WHY (this session)
- **Bumblebee antennae** (Alan: "the new antenna is right"): 42 tall where the sheet draws 85, stalk leaning 29
  degrees back, one open curl forward and in. The sheet's tall antennae are map exceptions X10 and X11.
- **Curling tubes keep their section:** `tools/art/sheet_model.py` got an opt-in `"frame": "carried"` for tube parts
  (the antenna uses it). The old rule twisted the tube up to 87 degrees between rings wherever a wire ran straight
  up; drifting it sideways only spread the twist. Other skins' specs are untouched.
- **Mech keeps the sheet's balls, not his picture's pistons** (Alan): "the ball is easier to build ... no difference
  in look ... the pistons just add so much more complexity". I had picked the piston because his picture is the
  approved one: he weighs whether I can build it well.
- **Layered parts are real layers** (Alan): the Rocket "was mostly texture" and "we didn't get away with it because
  the rocket ship had plates"; "the mech is really going to suffer from this". On the Mech: every plate and bolt.
- **Pirate, the smaller sails** (Alan). My calls, told to him, he raised nothing, his to reverse: the sheet's
  three-quarter size (cloth about 0.63 of the fins; the side view draws 0.5); the sheet's gold cross-bars; a flag
  between the two pictures' sizes (about 70 long).
- **Rocket** (Alan): "will consider raising the plates once we see how it goes with the mech. Because the Rocket
  still looks okay."
- **My mistake:** the first Pirate page gave sail sizes judged by eye and picked the wrong option; measured against
  the fins the gap was smaller. Corrected page sent the same session.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above.

## CARRY NOTES / GOTCHAS
- Both sheets' side views are drawn from ahead and above: a piece off the middle line is drawn behind its place
  (near side) or ahead of it (far side), and lower or higher. Lengths come from the top and bottom views; a height
  off the middle line is the middle of the near and far copies. Each map's docstring has the numbers.
- The Mech's rails: the side view draws their top rising about 15 towards the back; level or rising is TO READ.
  The Pirate's wing level and rail height are TO READ.
- No three-quarter camera is fitted for either sheet yet (`match_views.py` needs one): the Mech's axes do not fit
  one scale (the sheet draws perspective), so fit it roughly, as on the Bumblebee, for likeness only.
- Plates this thin (4 to 6 sheet pixels, about a sixth of a stud) may still read flat from the chase camera: check
  on the first built module and thicken before building the rest.
- Read sheet numbers with scripts and look at small crops: full-size grid pictures filled this session's context.
- Bee wings: see-through only in the preview; how Roblox draws them is unchecked until an upload.
- Round folders and pictures are on disk only; scripts, maps and his sketch are in git.
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- 56b87b128 Bumblebee: antennae rebuilt to Alan's note, waiting on his look; curling tubes keep their section
- 82d129e25 Mech and Pirate: sheets checked, questions with Alan as plain pictures
- 15a62479a Mech and Pirate: working piece maps written (counts pass); Pirate sail question corrected
- 311b56949 Lesson: compare a model sheet with the approved picture piece by piece before measuring
- d1a544c70 Skins: layered parts are real raised layers, not paint (Alan); the lists in the piece maps
- 193011a50 Alan's answers: Bumblebee antennae right; Mech keeps the balls; Pirate smaller sails; Rocket after the Mech
- 8ff91b36a Mech: every plate and bolt in Alan's picture is a raised piece (his yes); Pirate's flag and yards
- (+ this handoff's commit. 66b5678a7 in the same range is the beta lane's.)
- Queued: steps 1 to 5 above; Mythicals only when Alan says (their sheets still need his OK as designs).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the antennae rebuilt; the Mech's and Pirate's
  questions; layered parts are real layers; his answers; every plate and bolt on the Mech.
- `docs/workshop/lessons.md`, sheet-views lesson: point 10 (curling tubes: `"frame": "carried"`), 11 (sheet against
  the approved picture before measuring), 12 (stacked parts are raised pieces).
- `state/STATE.md`: the Bumblebee done; the Mech's and Pirate's rulings and what is next for him.
- Memories: `layered-parts-are-real-layers` (new), `simpler-build-when-looks-equal` (new). Checker: docs OK.

## POINTERS
- `.planning/skins/questions_page.py` (the pages sent to him), `.planning/skins/sheet_sizes.py` (sizes off a sheet).
- `.planning/skins/mech/measure/`, `.planning/skins/pirate/measure/` (`make_map.py`, `piece-map.json`, grids, pages).
- `.planning/skins/bumblebee/build/` (`whole.sh`, `antenna_note.py`; pictures in `whole-08/`); the Bumblebee's and
  the Rocket's `measure/traced.py` and `build/make_spec.py` are the pattern for the Mech's.
- Sheets and his pictures: `.planning/skins/model-sheets/legendary/<id>/` (`<id>-sheet.png`, `design.png`).
