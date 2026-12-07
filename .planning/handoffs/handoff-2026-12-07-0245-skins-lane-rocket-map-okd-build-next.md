# HANDOFF — 2026-12-07 — Skins: the Rocket's piece map is OK'd with the go to build; a Tripo model is a look-at reference for every new shape skin

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins, docs/decisions, docs/workshop
**Time:** 2026-12-07 02:45 -05:00

★ START HERE: build the Rocket (Legendary skin) in Blender from its OK'd piece map. Alan on the two pages: "Yes, build
it". Open with the body module alone, shown close up beside the same crop of the sheet. Done = the whole Rocket passed
module by module, `check.jpg` and the close-up pages in front of Alan with what is still short of the sheet stated
first, at most 4,000 triangles and one 1024 picture set, nothing uploaded.

> Read on demand: AGENTS.md → this file → `.claude/skills/concept-to-blender/SKILL.md` (from step 7) →
> `.planning/skins/rocket/measure/piece-map.json` and its two pages. Then
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the last four entries). Memories:
> 3d-reference-is-not-a-copy, no-meshy-blender-only, visual-qa-before-showing, soft-edges-not-outlines,
> skin-preview-shadows-and-tone, preview-colours-match-reference, show-risks-on-the-plane.

## STATE (verify before acting)
- HEAD `9dc2631c9` + this handoff's commit (main), pushed by the commit hook ("github: pushed"). Confirm:
  `git rev-parse --short HEAD`. The beta lane commits to the same branch at the same time: commit by exact path.
- Tests: not run by this lane (no game code, config or asset touched). The beta lane's last count is 911.
- Studio: not used. No upload, no place save, no Robux product, no Tripo credit spent by Claude.
- Cost this session: 2 reviewer agents (Opus, 149,000 and 146,000 tokens); 7 Codex picture jobs, about 204,000
  tokens on Alan's ChatGPT plan; about 1 hour; the primary's context about 45% at handoff.

## NEXT ACTION + PLAN
1. **The Rocket's Blender build** (skill steps 7 to 9; modules body, wing, rails, portholes, tail). Check: each
   module's gate (count, numbers, close-up, one reviewer on the close-up), then the whole (outline score, chase view).
   The seven rulings he OK'd, all in `piece-map.json`: a whole shape that is the hitbox; two fins side by side at the
   top view's place; one fin shape (swept, clipped top); tailplanes flat and level at wing height; wings flat and
   level on the body's bottom edge; eight real portholes; two deck rails with a groove.
2. Then for the Rocket, each told to Alan first: its screen sizes and hit copy (AGENTS.md, "every new whole-shape
   skin"), how it moves (he wants small animations on every Legendary), its matching trail (none exists yet).
3. Bumblebee, Mech, Pirate, in that order: Alan makes one Tripo model each from
   `.planning/skins/tripo-input/<id>/for-tripo/`; render it beside the sheet; piece map to him; build on his go.
4. The older queue: the 12-plane match cost of the moving undersides (Studio in front, PC left alone), the doubled
   Graffiti letter on the heavy body, Cherry Blossom's glow.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; every Legendary or
  Mythical build after the Rocket.
- **Stop rule:** one independent look per new picture; a trade-off goes to Alan, not into another redo.

## DECISIONS & WHY (this session)
- **A Tripo model is a 3D reference, never the model** (Alan: "you tend to just copy them exactly when they're
  supposed to be just that, a 3D reference"). From it: depth, thickness, how pieces meet, the read from behind. From
  the sheet: outline, paint, sizes. On the Rocket: "good for a 3d silhoutte for structure as long as you dont copy
  the 3rd middle fin and cone".
- **He runs Tripo; Claude prepares the pictures.** Tripo's four slots get the plane standing nose-up (top view in
  the front slot), so no back view is drawn. Views are scaled to one length first: Codex draws them at different sizes.
- **Roblox parts were ruled out** for these skins: no wrapped picture on parts, so no folded-paper look.
- **The opening question ("what do you want from the look") was overtaken**: he went straight to the Rocket.
- **Mythical sheets exist only to feed Tripo.** They do not have his OK as designs. Claude's calls: guns and shots
  left off (separate models in the game); the Crystal Jet has crystals on the body and tail only (his ruling).
- **The UFO sheet is left as it is until the UFO's turn** (Claude's call, told to him): its side view still disagrees
  with its top view after the one redraw the stop rule allows.
- **The reviewer rejected the first piece-map pages**; what changed: two "drawn wrong" boxes on the bottom view were
  removed (the wings hide the portholes there), the fin-shape question was added, the fins stand behind the rails
  (22 px either side of the middle, not on the deck's corners), plain words for every number.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill (no assembly before every module has passed alone; nothing built that is
  not on the map; numbers in the script). The memories named above.

## CARRY NOTES / GOTCHAS
- The Tripo rocket is 137 MB and 4.9 million triangles: on disk only
  (`.planning/skins/tripo-input/rocket/tripo-model/rocket-tripo.glb`), over GitHub's file limit. Never commit it.
- The cut pictures and the Mythical sheets are on disk only, like the other sheets; their scripts are in git.
- The three-quarter view's camera in the map is a rough fit (20 px off on average): likeness only, never sizes.
- The wing's thickness on its card is an estimate (no view shows a wing edge-on); the Tripo render can inform it.
- The front view is drawn from a little above (body 1.27 times too tall, a third block between the rails): directions only.
- Codex cannot save files on this PC: collect pictures from `~/.codex/generated_images/<session id>/` (lessons.md).
- The Hot Rod's build folder is the nearest pattern: `.planning/skins/hot_rod/build/` (`make_spec.py`, `round.sh`,
  `player_view.py`, `roblox_check.py`); builder `tools/art/sheet_model.py`; Blender at `D:/Blender/blender.exe`.

## WHAT SHIPPED / OTHER QUEUED
- 4856d16e1 Skins: a Tripo model first as a look-at reference; sheets cut into single views for Tripo
- 6406c9737 Tool: render a Tripo reference model in its sheet's views, to lay beside the sheet
- 9dc2631c9 Rocket: measured piece map and questions, waiting on Alan; his ruling on the Tripo model
- (+ this handoff's commit: his "Yes, build it", STATE, one lesson line.)
- Queued: steps 1 to 4 above; Mythicals only when Alan says.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: five new entries (Tripo as a reference; Mythical sheets
  drawn; the Rocket's Tripo model; its piece map; his OK and go).
- `docs/workshop/lessons.md`: sheet views differ in size, bring them to one length before Tripo; cut pink or violet
  craft with `keep`.
- `state/STATE.md`: the Rocket's build is next. Memory: `3d-reference-is-not-a-copy`. Checker: docs OK.

## POINTERS
- `.planning/skins/rocket/measure/` (`rocket-map.jpg`, `rocket-questions.jpg`, `piece-map.json`, `make_map.py`,
  `for_alan.py`, `sizes.py`, `grid-*.png`); the sheet `.planning/skins/model-sheets/legendary/rocket/rocket-sheet.png`.
- `.planning/skins/tripo-input/` (`cut_views.py`, `noseup.py`, `render_tripo.py`, `<id>/for-tripo/`, the check pages;
  `rocket/tripo-model/sheet-vs-tripo.jpg`); `.planning/skins/model-sheets/mythical/` (`make_briefs.py`, `run.sh`).
