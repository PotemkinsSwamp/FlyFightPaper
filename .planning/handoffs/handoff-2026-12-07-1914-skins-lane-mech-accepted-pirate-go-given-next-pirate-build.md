# HANDOFF — 2026-12-07 — Skins: the Mech is rebuilt and Alan accepted it (round 20); he gave the go to build the Pirate; next the Pirate's Blender build

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/mech, .planning/skins/pirate, tools/art/sheet_model.py, docs/decisions, docs/workshop
**Time:** 2026-12-07 19:14 -05:00

★ START HERE: build the Pirate in Blender from its sheet (Alan's go: "Yes, build it"; smaller sails, and my two calls,
his to reverse: the sheet's gold cross-bars, a flag about 70 long). Done = Alan has looked at the model beside his
picture of it, what is still short stated first. Nothing is uploaded or saved to the place.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the Pirate's
> rulings, and the Mech's last five entries for how a stack is built) → `docs/workshop/lessons.md`, sheet-views lesson
> points 13 and 14 → `.planning/skins/pirate/measure/make_map.py`. The Mech's `build/make_spec.py` and `build/paint.py`
> are the pattern to copy from. Memories: layered-parts-are-real-layers, skin-preview-shadows-and-tone,
> latest-approved-reference-first, every-side-needs-a-design, visual-qa-before-showing, fix-the-annoyance-only.

## STATE (verify before acting)
- HEAD `a36f386f8` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch: commit by exact path.
- Tests: not run (no game code, config or asset touched; `tools/art/sheet_model.py` got three additive options).
  Studio: not used. No upload, no place save, no Robux product, no Codex.
- The accepted Mech: `.planning/skins/mech/build/whole-20/` (240 closed pieces, 3,724 triangles of 4,000, count and
  numbers pass, outline 0.90 top and 0.86 side). Rebuild a whole round: `sh .planning/skins/mech/build/whole.sh ROUND`
  (about 90 seconds). Rounds `whole-01` to `whole-08` are the rejected first build, on disk only.
- Built and accepted in Blender so far: Rocket, Bumblebee, Mech. Pirate: measured (piece map and questions page), not built.
- Cost this session: one Opus reviewer (135,000 tokens), about 20 Blender builds, no Codex. The primary ended at about
  57% of its context, a third of it from some 30 pictures read.

## NEXT ACTION + PLAN
1. **Build the Pirate.** Check: count and numbers pass; under 4,000 triangles; its raised parts (gold nose cap,
   wing-edge strips, tip brackets, fin strips) LIE ON solid skins as on the Mech, the planks painted; every side has
   a design; tones measured against his picture (darkest tenth, middle, lightest tenth); gold and metal with shine and
   grit; one independent look on the whole; then Alan, beside his picture.
2. **Ask Alan about the Rocket's plates** with a picture: raise them as on the Mech, or leave them? (He said he would
   "consider raising the plates once we see how it goes with the mech"; the Mech is now accepted.)
3. Then, for the four built models, each told to him first: screen sizes and hit copy, how it moves, its trail.
4. Older queue: the 12-plane cost of the moving undersides, the doubled Graffiti letter, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload (the Mech's real reflections need its metal and shine pictures, made at
  upload); any new Robux product; a place save; publishing.
- **Stop rule:** one independent look per whole model; after its fixes, show Alan rather than review again.

## DECISIONS & WHY (this session)
- **Mech accepted on round 20** ("Yes, accept it"). On round 16 he said "pretty decent" and asked two things, both in:
  metal with shine, grit, shadows and depth ("very flat looking"); the orange nose is ONE windshield wrapping over the
  top and both sides, none of it underneath (the sheet's bottom view is overruled for the cone).
- **Why round 16 fell short (my mistakes):** I matched only the MIDDLE tone to his picture (its darkest tenth is 21, mine
  was 54); and I split the glass with a dark bar because the reviewer asked for a "framed window". A reviewer's fix
  that changes a part Alan has not complained about gets checked against his picture first.
- **How the stack is built** (decisions page, lesson 14): low and high plates sunk into a solid skin, the high ones
  grown 3 pixels over their low neighbours, two neighbouring high plates stepped; the vent's pocket is a wall skin laid
  round the opening; the baked crevice shadow spares what glows.
- **The nose's shape:** a nearly flat hood over steep side walls, the glass on the walls. The top view draws the glass
  narrow and the three-quarter view tall: a steep wall is both.
- **My calls on the Mech, his to reverse** (all on the decisions page): one root band along the leading edge; thinner
  underside plates that stop at the wing's edge; tones from the picture with the balls; bolt heads 1.8 tall.
- **Pirate's go** covers the Blender build only.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above; the global rule on a ruled picture.

## CARRY NOTES / GOTCHAS
- Told to Alan as still short on the Mech, accepted as is: painted shine only, deepest shadows lighter than the
  picture's (45 against 21), duller bolts, plain boxes under the shoulder plates and at the back (bulky from behind),
  slats over one vent pocket, a faceted ball.
- `match_views.py`'s module close-ups hide the bolts (map piece 16 is in no module): dark dots there are their baked
  shadows, not a fault. Its three-quarter camera is a rough fit; Alan's page uses `for_alan.py`'s own camera.
- The numbers check measures a plate bent over two faces about 1 pixel thicker than it is: card it so.
- New in the builder: a slab's `thick` may be one number per point; `ao.spare_glow` (default on); `paint_script_all`
  (the skin's painter also gets plain-colour pieces). Other skins rebuilt later will keep their glow out of the shadow bake.
- Patch scripts: write them to a file or a quoted heredoc; a Python comment pasted before a continued dict line broke one.
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- af4b6d3ad Mech rebuilt as a stack (solid wing and fin, plates in two heights, vent pocket, bottom, ball behind the vent)
- f4b01b836 Mech round 16: the reviewer's fixes; waiting on Alan's look
- b2666f57a Mech round 20: one wrap-around windshield; metal with painted shine, grit, scratches and deeper shadows
- 685888771 Mech: Alan accepted the Blender model (round 20)
- a36f386f8 Pirate: Alan's go to build it
- (+ this handoff's commit. The other commits in the range are the beta lane's.)
- Queued: steps 1 to 4 above; Mythicals only when Alan says.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the Mech's rebuild and how it is built, his round-16 notes
  (metal, one windshield, the bottom view overruled for the cone), round 20, his acceptance, the Pirate's go.
- `docs/workshop/lessons.md`, sheet-views lesson: point 14 (building a stack, a recess without cutting, the narrow
  band that is a steep wall, match the tone spread, metal's grit and shine, glass in one piece).
- `state/STATE.md`: the Mech accepted, the Pirate's go, the Rocket's plates question next for him.
- Memory `skin-preview-shadows-and-tone` extended (match the spread, paint shine and grit on metal). Checker: docs OK.

## POINTERS
- `.planning/skins/mech/measure/`: `traced.py` (every number), `make_map.py`, `piece-map.json`.
- `.planning/skins/mech/build/`: `make_spec.py`, `paint.py` (`metal()`, the glass), `for_alan.py`, `round.sh`, `whole.sh`.
- `.planning/skins/pirate/measure/`: `make_map.py`, `piece-map.json`, `pirate-questions.jpg`, the grid pictures.
- Sheets and his pictures: `.planning/skins/model-sheets/legendary/` (`mech/`, `pirate/`).
