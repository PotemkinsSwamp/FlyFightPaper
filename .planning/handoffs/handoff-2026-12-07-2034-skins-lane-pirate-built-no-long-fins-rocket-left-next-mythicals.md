# HANDOFF — 2026-12-07 — Skins: the Pirate is built and Alan moved on; no more long fins; the Rocket stays as is; next the five Mythicals

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/pirate, .planning/skins/outline_tools.py, tools/art/sheet_model.py, docs/decisions, docs/workshop
**Time:** 2026-12-07 20:34 -05:00

★ START HERE: start the Mythicals (Alan: "Start the Mythicals"; five are left: UFO, Crystal Jet, Pixel Invader, Phantom,
Boombox; the Golden Scarab is dropped). Their model sheets exist but were drawn before his fin rule and still need his
OK as designs: look at each sheet's tail fins, redraw what breaks the rule, and put the five designs in front of him
for his OK and the order to build them in. Done = he has OK'd (or changed) the designs and named the first one; then
its piece map and questions, as for the Legendaries. Nothing is uploaded or saved to the place.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the Mythical
> rules near the top: easy to build, each comes with its weapon; and this session's last six entries) → the
> concept-to-blender skill → `docs/workshop/lessons.md`, sheet-views lesson, points 13 to 15. Memories:
> no-long-tail-fins, layered-parts-are-real-layers, every-side-needs-a-design, visual-qa-before-showing,
> concept-pieces-from-codex-sheets, latest-approved-reference-first, measuring-sheet-is-mine.

## STATE (verify before acting)
- HEAD `d657149c7` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch: commit by exact path.
- Tests: not run (no game code, config or asset touched; `tools/art/sheet_model.py` got two additive options, and the
  Mech's spec was re-made and compared: identical). Studio: not used. No upload, no place save, no product, no Codex.
- The Pirate: `.planning/skins/pirate/build/r13/` (on disk only; 3,126 triangles of 4,000, 102 closed shells, count and
  numbers pass, outline about 0.92 top and 0.86 side with the fins cut). Rebuild: `sh .planning/skins/pirate/build/whole.sh ROUND`.
- Built in Blender and taken by Alan: Rocket, Bumblebee, Mech, Pirate. None is in the game.
- Cost this session: 13 Blender builds, one Opus reviewer (124,000 tokens), no Codex. The primary ended near 60% of
  its context, about a quarter of it from some 25 pictures read. Wall clock about 3 hours; the last rounds took 12
  minutes each instead of 4 (the PC was busy).

## NEXT ACTION + PLAN
1. **The five Mythical designs to Alan** (above). Check: every design has short tail fins (tops no higher than the rest
   of the plane's top), its weapon and shots are in the picture, the Boombox is redrawn (its sheet draws it short); he
   sees them as plain pictures and says yes or changes them. Pictures are drawn by Codex on Alan's ChatGPT plan: tell
   him the count first.
2. **Build them one at a time**, in his order: piece map and questions to him, then the build, a view from straight
   behind and the game's view checked BEFORE he sees it, one independent look on the whole, then him beside his picture.
3. Waiting, his call: the four built Legendaries' screen sizes, hit copy, movement, trails and uploads.
4. Older queue: the 12-plane cost of the moving undersides, the doubled Graffiti letter, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each Mythical's design.
- **Stop rule:** one independent look per whole model; after its fixes, show Alan rather than review again.

## DECISIONS & WHY (this session; all on the decisions page)
- **No more long tail fins** (Alan): the concept art copied a long-finned plane, and in the game "the fins are in the
  way" (the Ninja). Every new skin gets short fins; the Rocket's and the Mech's stay.
- **Pirate's fins at three quarters of the drawn height** (he said "cut in half" and "about 3/4"; three quarters puts
  the tops level with the sails' tops and under the flag, which is what he described). "The fin size ... look fine now."
- **Pirate taken as shown** (my reading of "we can move on to the next model"; he gave no other note on round 13).
- **Rocket's plates stay painted** ("it's fine to leave the rocket ship as is").
- **Mythicals next, not sizes and trails** (I recommended sizes and trails; he chose the Mythicals).
- **Golden Scarab dropped**: "too round, it looks too different ... hard to put into Roblox ... I don't even really
  like the idea." My reading: 7 Mythicals, not 8, unless he names a replacement.
- **My calls on the Pirate, his to reverse:** the wing 41 above the keel (the sheet's front view says 59, its side view
  18); two big box beams down the middle with sloped fronts, ending where the fins stand; a V underside (the reviewer
  asked for a flat belly; a paper plane has the fold); rivets raised; wing 5 thick at the root; the flag flies 20
  degrees to one side so the game's view sees cloth; a straight-sided nose.
- **Why 13 rounds:** I judged likeness for eight rounds from a camera that did not match his picture (a flat fit turned
  the model), so the hull went 312, 332, then 320. A perspective camera fitted to landmarks settled it (lesson 15).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above; the global rule on a ruled picture.

## CARRY NOTES / GOTCHAS
- Told to Alan as still short on the Pirate: gold a little yellower and darker than his picture's (middle 145 against
  165) with painted shine; rivets small; cloth slightly grey; the far wing his picture shows is hidden at that angle;
  fins thin from straight behind. Round 13 had no second review (the stop rule).
- The back-view page was made by scratch scripts that are gone: a straight-from-behind render is NOT in
  `for_alan.py` yet. Add it to the page of every new skin (his fin check).
- `for_alan.py`'s cameras are fitted numbers pasted from `fit_camera.py`; that script fits to the fins as DRAWN
  (`FIN_DRAWN` in `traced.py`), not as cut. Its close-up crops render slowly (a huge canvas with a border).
- New in the builder: `kind: "grid"` (a curved closed slab: sail, flag) and `specular` (the preview's shine; 0.15 keeps
  dark paint dark). `.planning/skins/outline_tools.py` now holds the outline helpers the Mech's and the Pirate's
  `make_spec.py` share.
- AAR, proposed and not applied (Alan's OK needed): one line in the concept-to-blender skill, step 8.5: "render straight
  from behind and check fin height against the rest of the plane before showing".
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- b230128b8 Pirate built in Blender (round 12): wooden hull, raised gold strips and rivets, bellied sails; fins cut to three quarters
- a649dc5d4 Pirate round 13: shallower hull, two big top beams, straight nose, deeper gold, flag that waves sideways
- 32177b56e Alan's rulings: no more long tail fins on new skins; the Pirate's fins are right; the Rocket's plates stay painted
- 288560009 Alan: the Mythicals come next; the four built Legendaries' sizes, movement and trails wait
- d657149c7 Alan: the Golden Scarab is dropped; five Mythicals are left to make
- (+ this handoff's commit. Other commits in the range are the beta lane's.)
- Queued: steps 1 to 4 above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the Pirate's build and my calls, the fins at three
  quarters, no more long fins, the Pirate taken, the Rocket left, the Mythicals next, the Golden Scarab dropped.
- `docs/workshop/lessons.md`, sheet-views lesson: point 15 (edging as a slab through the wing, strip thickness, reading
  gold by a colour mask, where views disagree, a filled sail's shape, the preview's grey veil, a perspective camera).
- `state/STATE.md`: the Pirate, the Rocket, the fin rule, the Mythicals next. Memory: `no-long-tail-fins` (new).
- Checker: docs OK (356 pages) at the last commit.

## POINTERS
- `.planning/skins/pirate/measure/`: `traced.py` (every number and my calls), `make_map.py`, `gold_probe.py`.
- `.planning/skins/pirate/build/`: `make_spec.py`, `paint.py` (`wood()`, `gold()`), `for_alan.py`, `fit_camera.py`,
  `tones.py`, `whole.sh`; `r13/pirate-for-alan.jpg`, `r13/pirate-back-view.jpg`.
- Mythicals: sheets `.planning/skins/model-sheets/mythical/<id>/<id>-sheet.png` (`make_briefs.py`, `run.sh` there),
  concepts `.planning/skins/next-round/mythical-*.png`.
