# HANDOFF — 2026-12-07 — Skins: the Mech's first build was rejected (plates not layered, ball from the wrong picture, flat vent, bland bottom); the stacking plan has Alan's yes; next the rebuild

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/mech, tools/art/sheet_model.py, docs/decisions, docs/workshop
**Time:** 2026-12-07 18:13 -05:00

★ START HERE: rebuild the Mech so its plates are LAYERED the way Alan approved ("Yes, that's it"): one solid blue wing
and fin with seam lines, the silver bands, root plate, raised blue panel and dark tip lying ON it and overlapping,
bolts on top, a real glowing vent under real slats, the bottom from the sheet's bottom view, the ball in the pocket
behind the vent. Done = Alan has looked at the rebuilt model shown beside the picture WITH THE BALLS (the sheet's
three-quarter view), what is still short stated first. The rebuild has his go; nothing is uploaded.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the last four
> entries: his notes, which ball, the approved stack) → `.planning/skins/mech/measure/mech-references.jpg` (the two
> reference pictures) → `.planning/skins/mech/build/make_spec.py` and `measure/traced.py` when changing the build.
> Memories: layered-parts-are-real-layers, latest-approved-reference-first, every-side-needs-a-design,
> small-details-real-pieces-clean-paint, visual-qa-before-showing, scripts-through-the-write-tool.

## STATE (verify before acting)
- HEAD `f4e8c8d3f` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch: commit by exact path. Modified and NOT this
  lane's: `config/economy.json`, `docs/plan/PROGRESS-EVERY-DAY-PLAN.md`, `src/client/CombatController.luau`,
  `src/server/CombatService.luau`.
- Tests: not run (no game code, config or asset touched). Studio: not used. No upload, no place save, no Robux product,
  no Codex spend.
- Mech, the REJECTED build: `.planning/skins/mech/build/whole-08/` (205 closed pieces, 3,288 triangles of 4,000, count
  and numbers pass, outline 0.89 top and 0.88 side). Re-run a whole round: `sh .planning/skins/mech/build/whole.sh
  whole-09` (about 90 seconds; a build alone, `round.sh`, 15 seconds).
- Cost this session: two Opus agents (the tinted picture's checker 171,000 tokens, the model's reviewer 162,000), about
  ten Blender builds, no Codex. The primary ended at about 64% of its context (about 640,000 tokens), half of it from
  some 50 pictures read: read numbers with scripts and look at small crops.

## NEXT ACTION + PLAN
1. **Rebuild the Mech to the approved stack** (decisions page, "how layered is built: approved"). References: the NEAR
   half of the sheet's three-quarter view for the top and the ball, mirrored; the sheet's bottom view for the bottom.
   Before geometry: re-card pieces 12 to 15 in `measure/make_map.py` for the stack (they describe the first build's
   separate slabs). Check: each module's close-up beside the same crop of its reference picture shows plates touching
   and stepping up (wing skin, plate, bolt), no dark gaps; the ball sits behind the vent under the shoulder plates'
   front; light shows between the vent's slats; the belly has its plates; count and numbers pass; under 4,000
   triangles; one independent look on the whole; then Alan, beside the ball picture, what is short first.
2. **Pirate:** its go was asked twice this session and not answered (the Mech came first). Ask again after the Mech.
3. Then for each built model (Rocket, Bumblebee, Mech, Pirate), each told to him first: screen sizes and hit copy, how
   it moves, its trail. The Rocket's plates after he has seen a Mech he accepts.
4. Older queue: the 12-plane cost of the moving undersides, the doubled Graffiti letter, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; the Pirate's build.
- **Stop rule:** one independent look on the rebuilt whole; after its fixes, show Alan rather than review again.

## DECISIONS & WHY (this session)
- **The tinted picture was approved** ("Yes, build it"): `measure/mech-raised-parts.jpg` (`raised_parts.py`), 51 plates
  and 56 bolts marked on his picture; the glow, scratches and rail lines stay paint.
- **Why the first build failed (my mistakes, do not repeat):** to halve the triangles I made each wing and fin plate one
  slab through a thin dark slab, every plate at ONE height with a gap round it. Alan: "thrown on there ... not conjoined
  ... we could have done what you did through texture ... you kind of negated the whole point of the layering". The
  reviewer had said "cobblestone tiles" and "plain belly" and I fixed neither before showing him.
- **The approved stack** (his "Yes, that's it"): solid wing and fin with seam lines; plates lying on them, overlapping
  and touching; bolts on top; nose and shoulders stacked; a real vent; the bottom from the sheet. It REPLACES "every
  blue panel its own raised slab": flat blue panels are one skin, only what sits on the blue is raised.
- **Which ball** (Alan): the near side of the sheet's three-quarter view ("where you can see the vent and then the
  ball, in that pocket by that layer of metal plates ... mirror that"). The far side's ball is "poorly generated".
- **The sheet has a bottom view**; I had left the belly plain. He asked for a look for the bottom; that view is it
  (shown to him in `mech-references.jpg`, no objection).
- **Kept from the first build, still sound:** the hull, rails, block, pods and fins' numbers in `traced.py` (top view
  leads; the side view is drawn oblique, so nothing is painted by projecting it: `paint.py` paints body, rails, pods);
  material colours sampled off his picture; bolts 7 across so they read from the game camera; shoulder plates 11 to 13
  thick and tilted; `kind: "stud"` in `tools/art/sheet_model.py` (a closed low dome, optional twin on the far face).
- **My calls, his to reverse:** rails level, the beam starting 168 along with the brow plate ahead of it; the back
  block 76 wide; bolts built 7 across where the sheet draws 6.
- **Process shortcut I took:** built whole, not one module at a time, and did not read every module's close-up myself.
  The rebuild should pass the wing alone first: it is where the layering shows.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above; the new global rule (after a ruling picks one
  picture's version of a part, build from and compare with that picture).

## CARRY NOTES / GOTCHAS
- `build/for_alan.py` still puts his piston picture beside the model: point it at the sheet's three-quarter crop first.
- The map's three-quarter camera is a rough fit (25 to 75 px off: the sheet draws perspective): likeness only.
- `free` on map pieces 12, 13 and 17 only hid a limit of the numbers check (a slab the wing runs through has no corner
  inside another piece). Plates lying on a solid wing should pass without it: take the flags off.
- Triangles: 3,288 now. A solid wing replaces 13 through-slabs a wing; the belly plates, vent recess and slats add.
- Reviewer's notes still open: bevels on the rails, a lower shape under the fins than the plain block, the fin's lower
  blue band, longer silver cheek strips.
- Patch scripts typed inside a bash heredoc broke twice on quotes: write the script with the Write tool, use
  triple-quoted strings.
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- 2ecba2934 Mech: script that marks every raised plate and bolt on Alan's picture, with the count and triangle estimate
- d32598ddc Mech: first whole build on Alan's OK; builder gets a bolt-head shape
- 5eb042b73 Mech: built, one independent look and its fixes; waiting on his look
- a2bedcaf6 Mech: Alan's notes on the first build; rebuild waits on his yes
- dfa7c62dc Mech: the ball's place is the near side of the sheet's three-quarter view, mirrored (Alan)
- f4e8c8d3f Mech: Alan's yes to the stacking plan; the rebuild is next
- (+ this handoff's commit. The other commits in the range are the beta lane's.)
- Queued: steps 1 to 4 above; Mythicals only when Alan says.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the tinted picture approved and how the first build was
  made; his notes on it; which ball; the approved stack.
- `docs/workshop/lessons.md`, sheet-views lesson: point 13 (write the stack order before building; same-height tiles
  with gaps are not layers; every hidden side from its own picture; a vent is light under slats).
- `state/STATE.md`: the Mech's first build rejected, the stack approved, the rebuild next.
- Memories: `layered-parts-are-real-layers` and `latest-approved-reference-first` extended, `every-side-needs-a-design`
  new; a rule added to the global CLAUDE.md (second correction of the same mistake). Checker: docs OK.

## POINTERS
- `.planning/skins/mech/measure/`: `traced.py` (every number), `make_map.py` and `piece-map.json`, `raised_parts.py`,
  `mech-raised-parts.jpg`, `mech-references.jpg`, `lines-check.png`.
- `.planning/skins/mech/build/`: `make_spec.py`, `paint.py`, `round.sh`, `whole.sh`, `for_alan.py`; rounds
  `whole-01` to `whole-08` on disk only (`whole-08/mech-for-alan.jpg` is what he rejected).
- Sheet and his picture: `.planning/skins/model-sheets/legendary/mech/` (`mech-sheet.png`, `design.png`).
