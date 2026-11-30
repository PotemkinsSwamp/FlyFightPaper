# Town look pass: a material for every piece, soft pencil edges, soft wall shading

**Decided:** 2026-11-30 (Alan)  
**Status:** in force; in Studio (not saved), lines shown only in Play

## Decision
Alan flew the rebuilt town and found it flat: too many light colours of equal brightness, no line work, and only the
cardboard had a texture ("things where there's pages ... paper ... other materials, we need textures to match those
materials"). After a trial on the juice carton, book-stack spire and crayon box, he approved:
- **A material for each real material**, shared town-wide (one tiling picture + bump each): book page edges, book cloth,
  printed carton, crayon wax; toy bricks and other moulded toys on Roblox's own Plastic. Glass, tape, clocks, metal and
  the kept lollipop stay as they were. Assigned by part name (`tools/art/town_materials.luau`).
- **Soft pencil edges**, not ink outlines: a thin, half see-through line round the big blocks only (not trims, frames
  or windows: lines there read as stitching), in a darker shade of the piece's own colour. Light pieces (yellow, cream,
  kraft) get a lighter, more see-through line ("still too strong on the crayon box"; the spire and juice box "look
  great"). Drawn on each player's device, off on Low graphics (`src/client/TownLines.luau`).
- **Soft wall shading** (the cardboard's darker-foot Decal) on every big upright block, any material.
- **Less fill light: dropped.** Lowering the classroom's ambient light made no visible difference on the trial.

## Why
Equal-brightness colours look flat; edges are carried by light and dark (design rule 1.1). Two thirds of the rebuilt
surface was plain smooth colour with no texture.

## Affects
- [Town rebuild plan](../plan/TOWN-REBUILD-PLAN.md); [performance](../systems/performance.md) (8 new files to load,
  ~2,900 lines and ~4,500 shading Decals to draw: frame-rate check before release).
