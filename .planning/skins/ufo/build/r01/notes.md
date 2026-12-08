# UFO first review

Waiting for Alan on the hull. Blender only. No Studio, upload, place change, accessory or flight effects. See ufo-for-alan.jpg, rear-comparison.jpg, detail.png and the numbered drawings under ../../measure.

## What differs

The elevated rear inset shows a longer visible nose and a narrower, more pointed tail. The model follows the measured top and side instead of stretching the nose for this one angle. The canopy is more angular and the silver is brighter. The concept shows two green points. Four empty recesses follow Alan's placement, so the rear angle shows four small shoulders. The single round outlet replaces the sheet notch. No fins. The straight rear view hides the surface lights. No duplicate lights on the rim.

The orange line in design-overlay.jpg is the actual projection. The tips and nose are close. The near leading edge and far shoulder extend outside the painted silhouette. The approved drawing and turnarounds disagree here. The rear camera is an approximate match to the small inset. Chase is the project camera reproduced in Blender.

## Checks

Reopened model.blend. One mesh, 3594 triangles of 4000, 50 of 50 closed shells, 29 types. All joined by overlapping solids in the vertex inclusion check. One material with three packed 1024 maps. These tests do not guarantee an intersection-free union. Overall 478 x 415.65 x 71.89, or 16.8 x 14.61 x 2.53 on the starter. Four empty markers in drawing coordinates, divide by 478 for Blender. Gun1 and Gun2 at (191.27, -82, 4) and (191.27, 82, 4). Gun3 and Gun4 at (222.65, -132, 6) and (222.65, 132, 6).

Measured cuts through mesh triangles including plates and lights, excluding the local recesses. Offset, target depth, actual depth and position of maximum from the front follow.

| Offset | Target | Actual | Peak |
|---|---:|---:|---:|
|47|32|32.15|72%|
|55 A|31|31.23|73%|
|112 B|24|24.24|80%|
|175 C|12|11.68|85%|
|193|7|6.79|80%|
|202|4|3.64|69%|

The outer peak sits farther back than the proposed 73%. Thickness falls to zero at the widest point. The lip stays thin except at the four seats. The shared size check still flags differences. See sizes.txt for every measured part and warning. Its enclosing dimensions include curvature, sloped faces and buried material. In particular the arc is 1.4 across locally, narrower than the provisional 2.4, and its full sweep is much wider. Light bars are 2.3 deep vertically instead of 3.4 to stay inside the thin wing. The 17 wide rims include tapered buried backs. The rear ring is 28 across with a 20 opening.

Silhouette intersection over union against the original sheet using the rulers in check.py, including the whole wings and recesses. Top 0.9814, bottom 0.9713, side 0.8256, front 0.6001, back 0.5985. The elevations still show the rejected thick wing. White is shared, orange drawing only, teal model only. The top and bottom use the measured span conversion. These scores are against the drawing, not the revised cuts.

Colour range medians in design then render, RGB. Silver 185/185/197 vs 210/211/223, wing greens 1/104/59 vs 8/102/59, whites 251/254/252 vs 255/255/255. Bright greens 1/130/16 vs 8/202/51 include lamp halos and are not isolated glass samples. Checked page in colour and reduced blurred grey.

## Close review and reproduction

The first separate renders showed broken silver folds, interrupted rails, a checker pattern on the crystal, undersized outlet and protruding seats. Matched the plate seams to the wing stations, raised the rails, split jewel colours by triangle, enlarged the outlet and tucked the seats into the lip. The whole view exposed a sliver across the openings. Shortened the recess depth and checked the close view again. Corrected cap winding, checked closed edges again and added green spill to the upper lights. Remaining differences above are for Alan's review.

Run python -B make.py parts for the six isolated groups and python -B make.py for r01. Run Blender in background with --python-exit-code 1 -P followed by the absolute blender.py path, then -- and the absolute group or round directory. Run python -B check.py and review.py. Run the shared sheet_tools.py numbers with the map and mesh, and hot_rod/build/roblox_check.py with the round directory. Only the detail render is retained for each isolated group.
