# Town rebuild: Alan's look at the 38 rebuilt buildings

**Decided:** 2026-11-30 (Alan)  
**Status:** in force; no batch has its go yet

## Decision
Alan looked at the review page (all 38 old-beside-new pictures). No batch goes into town yet. His calls:
- **Cardboard flatness first.** The rebuilt cardboard is one flat beige with no bumps or shadows, and it shows on every
  building (chalk-box depot, monorail station north worst). Before anything else goes into town: plan one shared
  cardboard look (bumpy texture + soft shadows, no per-building pictures), show him a how-it-works note, then try it on
  2-3 rebuilt buildings for his look. This moves the shading pass ahead of the swaps
  ([earlier decision](2026-11-30-town-shading-pass-last.md)).
- **Fix the old models' faults instead of copying them.** Today's buildings came from an AI modelling service and
  could not be fixed; the rebuilds can. So:
  - a toy-brick column keeps one colour on every face (no blue brick turning yellow round the corner, e.g. the
    banner tower's right-hand column beside the banner), and no column half covered in cardboard (banner tower, second
    floor);
  - pencil-tin tower: the metal rim must touch the tin (it floats with a gap today and in the rebuild);
  - block arch: the door is twice the size of the town's other doors; make it the usual size.
- **Sharpener tower:** the blade is modelled wrong (it does not look like a sharpener's blade). The shavings get one
  shared curl shape (one upload, preview first).
- **Sweet shop lollipop:** the swirl becomes one small picture on the kept lollipop (one upload, preview first).
- **Ring-binder tower:** the rings must read as metal (Roblox metal material/colour).
- Also flagged "eraser shavings look poor" (the sharpener's pencil shavings, or the eraser hall's dome shavings: ask
  if unclear).

## Second look (2026-11-30, after the fixes)
- **The new cardboard is approved** ("looks good. It's fine"): the town's cardboard from now on (kraft picture,
  bumps and soft wall shading; [plan](../plan/TOWN-REBUILD-PLAN.md)).
- **Book page edges stay cream.** The porthole book tower's pages round the hole and on its back were painted the cover's
  blue (old model's fault): pages are page colour everywhere.
- **Sharpener tower looks like the original model:** a big blade plate standing up the slope with the screw on its left
  and the slit (with the cutting edge) up its right side, the blade area 20% narrower than first rebuilt; its grey
  parts get a metallic sheen.
- **Shavings are left as they are** ("we'll just leave it"): no shared curl shape for now.

## Why
Flat colour makes the town look bland, and the faults he could not fix before are now cheap to fix.

## Affects
- [Town rebuild plan](../plan/TOWN-REBUILD-PLAN.md); `tools/art/<building>_parts.luau`; the shared kit
  `tools/art/town_kit.luau` (cardboard look, brick columns).
