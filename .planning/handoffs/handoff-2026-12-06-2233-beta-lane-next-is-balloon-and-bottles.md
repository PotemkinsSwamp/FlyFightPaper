# HANDOFF — 2026-12-06 — Alan's order: the other two boosters next; the propeller's sound, streaks and name wait

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=docs/decisions, state/STATE.md, .planning/handoffs
**Time:** 2026-12-06 22:33 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo. The Propeller Booster is in the
game and spins. Alan, reading the last handoff: "next we need to make the other two boosters". So next: **the Balloon
Booster's measured plan** from its model sheet (`.planning/boosters/sheet-balloon.png`), shown to Alan; done when he
OKs it. The bottles follow the same road (`sheet-bottles-2.png`). This note only changes the order: everything else is
in the [22:24 handoff](handoff-2026-12-06-2224-beta-lane-propeller-in-game-spinning-next-sounds.md).

> Read on demand: CLAUDE.md → AGENTS.md → this file → the 22:24 handoff (state, decisions, carry notes); then the
> [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md) and the
> `concept-to-blender` skill. Memories: measure-concept-before-brief, soft-edges-not-outlines, no-meshy-blender-only, parallel-art-batches.

## STATE (verify before acting)
- Unchanged since the 22:24 handoff except this note's commit: the booster work's last code commit is `9fbf9a15d`; tests 895/895 in Play there. Confirm: `git log --oneline -8` (the skins lane commits to main too).
- Studio and place: as in the 22:24 handoff (booster unsaved in the open Studio, Rojo off, place not saved since v1488).
- Cost of this note: docs only, no Play, no agents.

## NEXT ACTION + PLAN
1. **Balloon Booster** (replaces the Elastic Booster, `boost_band`): measured plan to Alan → build and paint in Blender → preview on planes → Roblox pieces and a spot per body → upload (his go) → the game learns it → its motion (shrinks with the tank, puffs on a speed bolt, limp near empty, an air jet while boosting). Check at each stop: Alan's OK on what he is shown; at the end tests green and Play on all six bodies, as for the propeller.
2. **Twin Bottle Rockets** (replaces the Twin Elastic Booster, `boost_twin`): the same road.
3. Then, for all three together: sounds (three licensed choices each), wind streaks and sprays, the new names, frame rate with 12 planes, and clearing the old boosters' skin copies.
- Still waiting on Alan's go from the 22:24 handoff: the place save.
- HOLDS (Alan's go each): new mechanics or numbers; uploads (models, sounds, pictures: preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC.
- Review stop rule: the balloon and the bottles each get ONE reviewer pass on the assembled preview plus close-ups; in-game work is judged by Alan.

## DECISIONS & WHY (this session)
- **Order (Alan, 2026-12-06):** the other two boosters come before the propeller's sound, wind streaks and new name. The last handoff had those first because the session's opening message listed them first.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; match-the-approved-concept; look-at-textures-before-upload; assembled-preview-before-upload.

## CARRY NOTES / GOTCHAS
- All of the 22:24 handoff's carry notes stand. For the new boosters: `booster_preview.py` reads propeller-shaped keys (`strap_top`, `hub`, `disc_radius`), `upload_paper.py` needs their folders in `FOLDERS`, `plane_pieces.py` takes a new entry in `BOOSTERS`, and `BoosterMotion.luau` only knows the propeller's spin and bands.

## WHAT SHIPPED / OTHER QUEUED
- (this note's commit: the note, LATEST, STATE's next line, the order in the decision note.)
- Queued after boosters: fair progression, then going public.

## KNOWLEDGE UPDATED
- Decision note (boosters): the order. STATE.md booster line: next is the balloon. Checker: OK.

## POINTERS
- `.planning/boosters/sheet-balloon.png`, `sheet-bottles-2.png`, `concepts-2.png`; `.planning/boosters/propeller/` (the propeller's piece map, cards and rounds, as the pattern); `tools/art/propeller_booster.py`, `booster_preview.py`.
