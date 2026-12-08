# Phantom round 2

Awaiting Alan. See phantom-for-alan.jpg, nose-comparison.jpg and tail-comparison.jpg. The chase view uses the same project camera as round 1. These are Blender previews. No Studio change, upload or runtime animation.

## Nose

The apparent stretch was largely a width problem. In the main view the hood grew from 9.2% to 13.0% of apparent span at eye level. D is about 14.3%. Rear width grew from 6.6% to 9.1% against an estimated 9.8%. The broader cheeks now meet the leading cloth at a shallower angle.

| Projection | Tip to root / fixed body | Hood at eyes / projected span |
| --- | ---: | ---: |
| Main drawing | 46.4% | 14.3% |
| Main round 1 | 44.9% | 9.2% |
| Main round 2 | 43.8% | 13.0% |
| Rear drawing | 28.9% | 9.8% |
| Rear round 1 | 27.9% | 6.6% |
| Rear round 2 | 28.2% | 9.1% |

Measure in each picture along the projected body axis, from tip to the midpoint between leading wing roots, divided by tip to fixed end. Exclude streamers and smoke. Width crosses the hood perpendicular to this axis at eye level. Divide by the distance between wing tips. The body end is hidden in both drawings. I estimated it at (646,321) on the full painting and (468,510) on the 937 by 690 rear crop. The rear hides the eye centres, so I transferred their fractional position along the nose from the main view. The drawing percentages are estimates. Pixel landmarks are in nose-measures.json. The model uses the projected fixed end at station 790. Both model views retain the previous cameras.

## Cloth and light

Five broad ribbons now end in uneven tears across their width. Each carries an overlapping flap weighted to the same joints. The three ridges per wing are folds in the membrane. No separate rods are exposed on the wings. Four turned lips sit on the larger cuts. The rip walls meet the recessed wing light backings. Smooth faces, tapered edges, lengthwise threads and a non-flat tangent normal map carry the folds. The spirit has five differently shaped tongues painted on its solid inner surface. The green spill samples distances to the openings across adjoining pieces. The rear comparison uses the raw render. Some other previews include a soft halo. Final glow strength depends on Roblox.

The module review caught overlapping end faces on the curled lips, excessive green spill and a sky gap through a wing slit. Rebuilt the lip caps, reduced spill and seated the wing lights inside deeper cut walls. Rechecked modules.jpg, both main views, the chase close-up, straight behind, underside and the 3% blur pair. The lantern remains visible from chase. At wing height the cloth hides it. No continuous white perimeter. The folds are still more regular and the tail ends squarer than the painting. The central tear still has a recognizable peak from chase. The floating flames are unchanged.

## Numbers and checks

Reopened model.blend. One skin mesh, 30 closed solids, 3,040 vertices and 5,996 triangles of 6,000. Five packed 1024 maps. No self intersections within any solid. Separate overlapping cloth pieces deliberately touch. The loose flame stays in the shared floaters folder. Four preview copies are outside the skin count.

All three bounds match round 1 at 16.800 by 14.603 by 1.964 studs. All 15 bind transforms, bone ends and eight marker transforms match the previous Blender file. Positions are in spec.json and the round 1 marker table. All four underside contacts still hit the corresponding wing. All 14 temporary joint rotations moved cloth and left fixed vertices in place. Rest pose restored. No new animation.

At three offsets across the two bars, sampled every drawing unit, 1,243 samples were beneath fabric and 935 were under openings. No covered sample protruded above the hood. Both rails remain visible through the main tear in the rear and chase renders.

| Rear brightness | Drawing | Round 1 | Round 2 |
| --- | ---: | ---: | ---: |
| Mean | 84.42 | 73.87 | 83.15 |
| Tenth percentile | 41 | 42 | 45 |
| Ninetieth percentile | 151 | 115 | 144 |
| Below 30 | 1.78% | 2.75% | 1.20% |

Same traced masks and registration method as round 1. Rear outline overlap with the hand trace is 0.8005, down from 0.8468. The new broad torn ends depart from the original pointed silhouette. See rear-overlay.png. Brightness is closer, although the upper highlights are still dimmer than D.

## Rebuild

From build run python -B paint.py. Run Blender in background with the absolute blender.py path and -- modules, inspect the crops, then run without modules. Reopen r02/model.blend in background with check.py. Run python -B review.py and python -B nose.py. Keep r01 in place for the original rig, markers and comparison. The round 1 builder is in git history.
