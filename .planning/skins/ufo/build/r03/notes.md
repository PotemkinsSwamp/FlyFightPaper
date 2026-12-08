# UFO round 3

Review only. The big approved picture leads. No Studio, uploads, flight effects or adjustments to dome lighting. Open model.blend for the review with the four separate lenses, or hull.blend for the single skin mesh. Blender files stay local under the mirror rules.

## Side by side

review-top-closeup.jpg retains the concept half of Alan's supplied comparison. The right half uses the same camera and crop as his round 2 image, registered to the original hero render. ufo-for-alan.jpg includes the inset comparison, straight rear, chase, underside and front. measurements.jpg marks the new dimensions. The chase camera is reproduced in Blender.

The near edge partly hides the green floors when viewed at a grazing angle. The collar and shoulders are broader and the gem facets simpler than the painting. Less nose shows from behind. The joint crosses the slots' centre lines at 355 on the 478 ruler, about 74 percent back. This follows the angled picture and leaves room for separate pointed ends. The original fork tips stay open. No light trail.

## Measurements and checks

The nose widens in a straight line to the shoulders. The collar is 177 by 70 on the drawing ruler. The gem went from 117 by 44 to 140 by 52.8. Overall height is 74 against 71.9 in round 1 and 59 in round 2. The main body is 86 wide at the collar and the shoulders flare to 102. The silver plates narrow toward the fork. The long openings run from 243 to 344, the short ones from 397 to 464. The floors sit below the plate edges. The close-up exposed an abrupt bend in the aft leaves and too much occlusion on the near side. Adjusted both and checked the crop again.

Round 2 preservation checks passed. All wing triangles including the bands, lower faces and dashes have identical coordinates. All 94 triangles from station 438 to the end match in position and texture coordinates. Compared the four lens meshes and positions in the two saved Blender scenes. All match. Mount centres remain as recorded in r02. Wing section depths still measure 31.23, 24.24 and 11.68.

Hull 3870 triangles of 4000. All 55 shells closed and connected by overlap. One packed 1024 map set. The four separate decorative lenses add 112 triangles each, so the whole review scene has 4318. Keep the skin separate. Original sheet outline overlap is 0.9630 above, 0.9593 below, 0.7697 side, 0.6138 back and 0.6154 front. The old elevations disagree with the approved thinner wings. The orange outline on the painting shows the actual projection. Silver median 201/202/213 versus 185/185/197 in the concept. Checked colour, reduced grey, the crop and the numbered page.

Run python -B make.py, then Blender in background with --python-exit-code 1 -P followed by the absolute blender.py path, then -- and the absolute r03 directory. Run python -B check.py and dimensions.py. Run the shared hot_rod/build/roblox_check.py on r03. Keep r02 for the fork texture coordinates and comparison tests.
