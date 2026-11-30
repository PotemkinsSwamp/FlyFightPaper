# Stacking-cup and abacus pilots: go

**Decided:** 2026-11-30 (Alan)  
**Status:** in force; next: the town plan, building by building

## Decision
Alan saw both rebuilt buildings beside today's, in town and up close, and said **go** to each, then approved uploading
the one cup shape.
- **Abacus hall** (`.planning/abacus-pilot/old-vs-new.jpg`): 7 shapes and 24 files -> 126 plain parts and 0 files of
  its own. It wears the shared cardboard (a smooth, fine-grain version of the same picture), the cut edge, and a new
  shared wood cut from today's abacus picture (1 file, uploaded on Alan's go). Beads are Roblox's built-in ball,
  squashed. Up close the cardboard is a little smoother than today's.
- **Stacking-cup tower** (`.planning/cup-pilot/old-vs-new.jpg`): 5 shapes and 16 files -> 1 file (one sloped cup
  shape, used five times at each cup's width and height) + 311 plain parts (windows, door, steps follow the slope).
  The one shape puts each cup's top within 1.5 studs of today's. Alan: the cups had to stay sloped.

## Why
These two pilots test round cups and beads. Both are cheap buildings today, so they save only ~40 of the town's
~2,640 files. They prove the method beyond square boxes; the savings come from the ~24 towers at 57-79 files each.

## Affects
- [Performance](../systems/performance.md) "Where it stands" and Code table (`tools/art/abacus_hall_parts.luau`,
  `tools/art/cup_tower_parts.luau`, `tools/art/cup_shape.py`); shared wood in `assets/materials/`.
- Nothing in the town is replaced yet: the town plan comes first.
