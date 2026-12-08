# UFO round 2

Review only. The approved painting and Alan's eight changes take precedence over the old sheet. No Studio, upload, gameplay or flight effects. The Blender chase render uses the project camera. The rear inset angle is approximate.

## Review files

- model.blend includes four separate decorative green lenses and their preview lighting. hull.blend is the single skin mesh with the packed 1024 colour, glow and normal set. The GitHub mirror excludes Blender files.
- ufo-for-alan.jpg compares the painting, rear inset and rendered views. measurements.jpg numbers the new dimensions on the actual top render. fork.png and detail.png show the two slots and the recessed lights. design-overlay.jpg puts the projected hull in orange on the painting.
- The model still shows less nose from behind. Its gem has broader, simpler reflections. The painted wing arcs sit farther back in the angled picture. Alan explicitly kept the round 1 plan. The four front lights disappear from the rear because they sit inside the rim. The reference shows two lights below the wing. No round outlet or trail.

## Build and checks

Core width 94.27 to 68, shoulders 90. Overall 478 x 415.65 x 59, including the low gem. Six-sided frame 144 x 54. Two raised silver rails border green channels that taper into the fork. The two open gaps continue through the end. The underside has a folded blade, paired jade panels and silver side folds.

The dark lower lip has enough local depth for flush insets. The rest follows the earlier saucer correction. Actual depths at offsets 55, 112 and 175 are 31.23, 24.24 and 11.68 against 31, 24 and 12. The maxima lie 73%, 80% and 85% back. The upper bands, threads and dashes match round 1 vertex for vertex. Lower details retain their plan coordinates and follow the changed lower surface. Span unchanged. The four display centres in drawing units are (194.27, +/-82, -2.8) and (225.65, +/-132, 1.5), negative side first in each pair.

Reopened the review scene. Hull 3498 triangles, four separate lenses at 112 each, 3946 total. Shared shell check 50 of 50 closed on the hull. All pieces connected by the overlap check. The old body cards no longer describe this design. Original sheet silhouette overlaps are top 0.9399, bottom 0.9363, side 0.6847, front 0.5515 and back 0.5501. These measure disagreement with the superseded sheet. Orange is drawing only, teal model only, white shared. Silver median in the same colour filter moved from 210/211/223 to 191/191/204 against 185/185/197 in the painting. Wing green 12/104/61 against 1/104/59.

The first close views showed washed out lenses, channels hidden behind the rails, a scalloped lip and alternating rectangular facets on the gem. Adjusted the light falloff, raised the channel floor below the rail edges, smoothed the lip and staggered the jewel folds. Checked the front, fork, underside, rear, angled overlay, numbered sheet and reduced grey comparison.

Run python -B make.py, then Blender in background with --python-exit-code 1 -P and the absolute blender.py path, followed by -- and the absolute r02 directory. Run python -B check.py and python -B dimensions.py. The latter also builds the review page and checks the retained wing details against r01. Run the shared hot_rod/build/roblox_check.py on r02. Round 1 files remain intact. Its generator is in git history.
