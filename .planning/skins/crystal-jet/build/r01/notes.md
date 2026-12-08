# Crystal Jet round 1

First hull review for Alan. He approved the measured proposal, including the wider rear spacing, the three low stones and the octagonal blue end. The historical measurement files record the earlier questions. No separate accessory, shots, trail, upload, Studio session or place change. The chase view uses the project camera in Blender. The local model.blend contains the mesh and packed maps. The GitHub mirror excludes Blender files.

## What to look at

crystal-jet-for-alan.jpg pairs the two approved drawings with renders. rear-comparison.jpg enlarges the most important comparison. measurements.jpg marks actual dimensions. The orange line in design-overlay.jpg and rear-overlay.png is the projected mesh. The main painting crowds the two spikes together and shows a longer, flatter sweep to the tail. The approved rear takes precedence. The model shows more cyan beside the crown from behind. The blue centre sits slightly lower and has simpler facets. No attempt to imitate flight effects.

## Checks

Reopened the Blender file. One mesh, 438 triangles of 4000, 10 of 10 closed shells, consistent edge directions, no loose parts in the inclusion check. The count map agrees. Every measured part passes the shared size check. Colour, glow, normal, metal and roughness are packed at 1024 square. The normal map is neutral so the real flat faces supply the normals. The gemstone is dielectric. Cyan and highlights are painted into colour and marked for emission. Roblox brightness and screen size checks remain for integration.

Measured overall 556 by 483.48 by 71, or 16.8 by 14.61 by 2.15 studs at starter length. The wing points are at 433. The two low tips end at 556, 149 apart and 71 past the rim. Measured oriented extents from the shared checker follow, in drawing units.

| Piece | Copies | Long | Wide | Deep |
|---|---:|---:|---:|---:|
| Hull, axis extents |1|482|100|51|
| Wing |2|313.8|120.2|27|
| First stone |1|108|42|22|
| Middle stone |1|108.1|44|28.8|
| Rear stone |1|171.3|50|32.8|
| Side spike |2|239.7|36.8|30.8|
| Collar |1|52|40|33|
| Centre light |1|33.9|27.9|6|

The four empty markers in drawing coordinates are Gun1 (290,-80,-9.91667), Gun2 (290,80,-9.91667), Gun3 (342,-135,-5.64987), Gun4 (342,135,-5.64987). Divide by 556 in Blender. Checked the lower surface at each centre and that the wing covers all four corners of a 28 by 20 footprint. No accessory fit claim until that separate asset exists.

## Outline and colour

At equal rear span and nose position, projected wing tips are 4 pixels lower than the inset, spike tips within 2 pixels and outlet centre 8.6 pixels lower. The main camera fits the common landmarks with the deliberately wider tips held out. Its projected tips are (992,135) and (1394,225) against (1165,146) and (1236,230). The main image does not meet a 2 percent landmark match. The wider rear silhouette was the approved choice.

The standard sheet score with original scale and exception boxes is 0.663 top and 0.876 side. The raw top is only 388 wide versus the required 483.48. The initial score using the combined reference page sampled different corner backgrounds and was invalid. Re-ran on the original magenta sheet. The saved score images use that original. Independently comparing all pixels after restoring each drawing's X and Y rulers gives 0.8666 top, 0.8589 bottom, 0.8248 side, 0.7140 front and 0.7439 back. The last two sheet drawings repeat the nose. With the previously marked exceptions removed, normalized top, bottom and side are 0.9339, 0.9415 and 0.9378. No wing was excluded.

Same colour selection in the painting and hero render, median RGB. Violet 125/46/252 versus 125/57/244. Sapphire 37/39/229 versus 52/70/224. Cyan 32/227/253 versus 34/234/255.

## Visual review and reproduction

Inspected five isolated groups before assembly. The first highlights outlined too many triangle edges, the beam bent at the shoulder and the collar looked grey. Reduced minor edge reflections, carried the light across several faces and restored blue contrast. The whole rear view showed a short projection from too low a camera. Matched its elevation to the inset and checked both renders again. Reviewed colour, reduced grey, labels, side, underside and straight rear. parts.jpg retains the detail comparisons. The remaining differences above are for Alan.

Run python -B paint.py parts, then paint.py without arguments for the whole. Use Blender background with --python-exit-code 1 -P followed by absolute blender.py, then -- and each absolute output directory. Keep only detail.png from each isolated group after review. Run check.py and review.py. Use sheet_tools.py map with the measured map and spec.json from repo root, numbers on the map and mesh, views on the mesh, and hot_rod/build/roblox_check.py on r01. For score use the original crystal-jet-sheet.png with top 19 632 556 or side 19 256 554, full length and map exceptions.
