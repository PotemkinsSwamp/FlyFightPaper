# Crystal Jet measurement review

First stop. No Crystal Jet model has been built. Alan's consent is pending on the marked picture. Step 0 passed with Python 3.10.11, Blender 5.1.1 and the temporary file written, read and removed. The separate UFO dome was saved first.

## Which drawing governs

The sheet is usable for the spear, wing plan, underside and height. Its own original brief explicitly ignored the small rear drawing. That explains why its back repeats the front and loses the centre light. Keep the sound measurements. Use the actual approved inset to resolve the tail. Do not regenerate the whole sheet or treat its rear as authoritative.

All pixel coordinates refer to the original 1672 by 941 pictures. The internal map stacks the design 941 pixels below the sheet. The two camera fits still use each original picture's coordinates. In the measured sketch, X runs aft from the nose, Y across and Z up. All design decisions below are proposals. The lower two drawings on the approval page are measurements, not evidence of a fit in 3D.

| Source | Bounds including tips | Use |
|---|---|---|
| Top | 557 by 389 at 19,436 | Length 556 between extreme pixel centres. Wing tips at X433. |
| Bottom | 556 by 390 at 1096,435 | Confirms wing plan and the broad dark violet belly face. |
| Side | 555 by 73 at 19,201 | Nose at 19,256. Roof to +55, belly to -17. Ignore the extra staggered points. |
| Front | 466 by 84 at 606,199 | Diamond section. Scale to span 483 and this would be about 87 high. |
| Back | 467 by 85 at 606,576 | Nearly duplicates the front, including the cyan nose. No reliable rear detail. |
| Angled sheet | 530 by 258 at 1123,105 | Direction and facet check only. |

Top and bottom raw outline overlap with the same hand trace is 0.9770 and 0.9712 respectively before changing the span or tail. This is trace against art only. The plan's 388 span is 20% narrower than the target 483.48. Multiply its transverse measurements by 1.2461. Keep length 556 including the tips. Final starter size would be 16.8 by 14.61 by 2.15 studs. Use the side height of roughly 72 over the thicker front. Proposed 71 from -17 to +54. The front and rear drawings compress the wings and distort the body depth. Keep real diamond sections and slim points. The three sharp ends are not truncated.

## Decisions for Alan

- The approved inset spans 500 pixels from 1113 to 1613. Its tail tips span 155 from 1285 to 1440. This implies 149.9 on the new ruler. Use 149, or about 31% of span, against 75 after scaling the sheet. Two equal rearward spikes start inside the body at 324 and end at 556, height +5. No growths on the wings. The roof facets stay low. The tips extend 71 past the centre. Moderate work to make both rear and side silhouettes read.
- The large painting projects the tips only about 110 pixels apart, obliquely. That reading alone is not a transverse dimension. Fitting the same six landmarks independently in perspective confirms the disagreement. The wide proposal fits the inset within 6 pixels on each axis. With narrow tips the inset misses by up to 38 pixels. The wide solution misses one tip of the big painting by 173 pixels horizontally. No single view fit should be claimed as a match to both. Prefer the wider rear. After approval fit the main camera on the nose, wing points and shoulder, then report the actual tail difference separately.
- The inset shows a blue polygonal end surrounding cyan light. Its apparent outer width is about 54 of 500, giving 52 on the ruler. Use an eight-sided 52 by 40 collar and a 34 by 28 cyan face sunk 3. Height, internal depth and facet count are estimates. The long upper crystal still ends in a point over this collar. No pointed solid plug or flying trail. Straightforward.
- Three nested V shapes in the rear suggest three overlapping violet stones, two shorter ones and one long rear cap. The large painting clearly shows two raised ridges and a longer centre facet. The sheet merges them above. Keep the leading violet slope part of the nose. Proposed peaks at X230, 285 and 339 rise 46, 52 and 54 above nose level. Their buried feet and overlaps are inferred. Moderate work to keep all three visible from chase without tall fins.

## Build references

traced.py records the raw perimeter, side, body widths, roof, keel, wing corners, facet landmarks, three ridge sections, spike sections, outlet and camera fits. The plan and side approval sketches use those arrays. The raw plan and side outlines are on trace-check.png. The ten proposed solids in five groups are in piece-map.json. The two centre outlet parts are marked on the actual rear drawing since they do not exist on the sheet. Counts are for the skin only. Parent fractions use the relevant solid's length. Widths and buried depths are estimates where views overlap. Recheck by direct cuts and projections after building. Do not discard whole wings when comparing silhouettes.

One continuous cut-gem finish. Hard planar changes in colour, soft edge shading and narrow pale reflections. No paper grain or black outlines. Use a shared 1024 colour, normal, emission, metal and roughness set. Paint the cyan core directly into both side facets, from the tip through the white flare near the wing root to the rear aperture. Do not add a tube on top. Repeat the wing colour run on the underside, with a large violet central keel facet. Mark the luminous core and aperture for emission. Keep the crystal dielectric with low roughness. No dependence on transparency, bloom or a particular sky for the core to read.

Nine-pixel-square RGB medians in the big art: sapphire (1050,454) 57/85/252, deep blue (882,401) 20/1/184, outer violet (1330,493) 121/43/251, inner blue (894,498) 32/176/253, core (633,458) 253/253/254, ridge (804,277) 207/95/252, spike (1035,197) 114/17/251. Inset cap (1363,750) 241/171/253 and aperture (1363,845) 238/253/254. Match colours by comparing rendered samples. Keep emission strength for Roblox.

Run python -B on traced.py, make_map.py and review.py. From the project root run python -B .claude/skills/concept-to-blender/sheet_tools.py map .planning/skins/crystal-jet/measure/piece-map.json. The map tool checks marks and declared counts only at this stage. No build was supplied. Keep the numbered map internal per this assignment. Review picture checked at reduced size, in colour and grey.
