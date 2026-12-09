# HANDOFF — 2026-12-09 — Skins: six Mythicals, four built and taken; the Dragon's and Crane's gun pictures wait for Alan

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/codex-mythical-prompt.md, .planning/skins/phantom, .planning/skins/boombox/edge, .planning/skins/dragon/gun, .planning/skins/crane/gun, docs/decisions, docs/workshop
**Time:** 2026-12-09 00:27 -05:00

★ START HERE: get Alan's verdict on two concept pictures of themed guns: four hatchlings flying under the Dragon's
wings (`.planning/skins/dragon/gun/hatchlings/concept.png`) and four folded paper blossoms under the Crane's
(`.planning/skins/crane/gun/concept/concept.png`). Tell him the drawing mistakes first (below). Done = he has said
yes, or what to change, for each. Then the three guns still to build go to Codex as small jobs he pastes himself.
Start nothing else on your own. Lane goal now: 16 Common / 12 Rare / 9 Legendary / 6 Mythical.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, the last five
> entries → `.planning/skins/codex-mythical-prompt.md` (sections 3b, 3d, 4) → `docs/workshop/lessons.md` "Reviewing a
> Codex skin round" and "Matching front and rear views". Memories: mythical-reads-from-behind,
> prove-with-the-real-thing, codex-prompts-alan-runs, weapons-need-no-explaining, soft-edges-not-outlines,
> layered-parts-are-real-layers, ask-what-his-problem-is, explain-plans-in-text.

## STATE (verify before acting)
- HEAD `6e2b4b86d` + this handoff's commit (main), pushed by the commit hook. Confirm: `git rev-parse --short HEAD`.
  Codex and the beta lane commit to the same branch: commit by exact path.
- Tests: not run (no game code, config or asset touched by this lane). No upload, no place save. Studio: untouched
  since the see-through test's folder was deleted.
- Mythicals: Dragon and Origami Crane in the game. Built in Blender and taken, not uploaded: Pixel Invader (r03),
  UFO (r08), Crystal Jet (`crystal-jet/build/r09`), Phantom (`phantom/build/r11`, up to 6,000 triangles, cloth
  joints). Dropped: Golden Scarab, Boombox. No skin is queued in the Codex prompt.
- Guns: built for Pixel Invader, UFO, Crystal Jet. To build: Phantom's lantern, Dragon's hatchling, Crane's blossom.
- Cost since the last handoff: no agents; 9 Codex pictures, about 300,000 Codex tokens (Alan's ChatGPT plan); eleven
  Phantom reviews. The primary ended near 62% of its context.

## NEXT ACTION + PLAN
1. **Alan's verdict on the two gun pictures.** Mistakes to name first. Dragon: the picture lines the four hatchlings
   up in a row, side-on; the design is two under each wing, side by side, facing forward, just below the wing with a
   gap. Crane: the side view is smaller and its blossoms face the viewer; the print differs a little from the model.
2. **One rule he has not answered:** do shots leave from the themed gun's spot (hatchling, blossom) or from where
   the plane's guns sit today? Claude recommends the themed gun's spot, so what is seen is what fires.
3. Then three small Codex jobs he pastes (section 4 of the prompt is the pattern): the Phantom's lantern; the
   hatchling (the Dragon's own model scaled down, three sizes, hover spots under the wings); the blossom (bud,
   half open, full bloom; tucked under the wing by a paper pleat). Check = each beside its picture.
4. After the guns: the gun-swap code, the hover spring (crystals, ghost-flames, hatchlings), the Phantom's cloth
   sway (copy `src/client/NinjaMotion.luau`), screen sizes, hit copy, uploads, trails; then the four Legendaries'
   sizes, movement and trails.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.
- **Stop rule:** Claude does not take a Codex model over unless Alan asks. A review is the round's page, one
  close-up and, for light, the brightness numbers; no agents.

## DECISIONS & WHY (this session; all in the decisions note)
- **Stop at six Mythicals** (Alan). Boombox dropped as "too complex" after three concept passes.
- **Phantom taken at round 11.** Its eyes are gaps between overlapping folds of cloth on the nose, not eye parts;
  depth must be real AND its shadow baked, because Roblox casts no shadows that small.
- **Dragon's guns = hatchlings** hovering under the wings (his idea), after he turned down orbs held in its feet
  ("too far back ... it needs to be to the side"). The Dragon's legs stay tucked: nothing shipped is rebuilt.
- **Crane's guns = folded paper blossoms**, four, in the crane's own paper.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above; the global rule on a ruled picture.

## CARRY NOTES / GOTCHAS
- Words failed three times on the Phantom's nose. What worked: Alan's own red marks on the picture
  (`phantom/eyes-edges-marked.png`) as the checklist, and a plain grey shape test before any paint.
- Codex flattened an approved grey study when fitting it to the plane; ask for a same-angle grey comparison after
  any fit or repaint.
- Picture tool: two views in one picture disagree; draw the second view from the first (`boombox/edge/c/run.sh`).
- The orbs-in-claws picture (`dragon/gun/concept/dragon-orbs.png`) was never shown to Alan; that idea is out.
- AAR, proposed and not applied (Alan's OK needed), for the concept-to-blender skill: step 0 "from the chase camera,
  beside the plain plane, is it more than a recoloured plane?"; step 6 "say back every unclear part on a marked
  picture"; step 8.5 "render straight from behind and check height"; new: "a plain grey shape test before paint".
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- f60a896a9 Handoff: skins lane, Crystal Jet taken at round 9; the Phantom builds from picture D
- 0524599a8 Alan: the Phantom may use up to 6,000 triangles; his notes on round 1
- cad06af0e Phantom: Alan's crop of the concept showing the eyes
- 1a0041595 Phantom: Alan's marked picture of the edges round the eyes
- 04d49667b Alan: the Phantom is taken at round 11; the Boombox is next
- 97408934a Alan: the Boombox is dropped; six Mythicals, the seventh open
- 3eba69f89 State: the Crystal Jet's gun is built; only the Phantom's lantern gun is left
- 6e2b4b86d Alan: six Mythicals; hatchlings for the Dragon's guns and paper blossoms for the Crane's
- (+ this handoff's commit. Codex's own: Phantom rounds 1 to 11, b5c59580d..32a9ace41, and the Crystal Jet's gun.)
- Queued: steps 2 to 4 above; older: the doubled Graffiti letter, Cherry Blossom's glow, the moving undersides' cost.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: 6,000 triangles for the Phantom, Phantom taken,
  Boombox dropped, six Mythicals, the Dragon's and Crane's guns.
- `docs/workshop/lessons.md`: "Matching front and rear views from the picture tool: two steps".
- `.planning/skins/codex-mythical-prompt.md`: no skin queued; the Phantom's 3b kept as the worked example.
- `state/STATE.md`: the Mythicals line. Checker: docs OK at this handoff's commit.

## POINTERS
- Gun pictures: `.planning/skins/dragon/gun/hatchlings/`, `.planning/skins/crane/gun/concept/`.
- Built guns: `.planning/skins/pixel-invader/gun/`, `ufo/gun/`, `crystal-jet/gun/`. Loose pieces:
  `crystal-jet/floaters/`, `phantom/floaters/`.
- Previous handoff: `handoff-2026-12-08-1552-skins-lane-crystal-jet-taken-phantom-design-picked.md`.
