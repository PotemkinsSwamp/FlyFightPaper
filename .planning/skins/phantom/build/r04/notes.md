# Phantom round 4

Awaiting Alan's review. The full page is phantom-for-alan.jpg. Chase-detail.jpg compares rounds 3 and 4. Nose-comparison.jpg uses eyes-reference.png and a closer render through the hero camera. Tail-comparison.jpg uses the same registered rear crop on each side. These are Blender previews. No upload, Studio change or animation.

## Cloth and shape

The approved swatch now covers 3.45 times the previous distance. Filtering along the threads removes isolated flecks. Nearby samples on the same side of each piece soften the curvature and occlusion. The normal map follows broad relief. Exposed worn lips catch light, while the actual overlaps darken the cloth beneath. The six spars retain their round 3 geometry. Dark rough iron and a wider contact shadow give them more weight.

The trailing cuts vary in depth. Five ribbons overlap near the hood and narrow into curved tips. The two mirrored cheek openings have a nearly straight brow and bowed lower lid over a green-white light. Each measures 33.15 by 8.11 on its sloped surface, or 4.09 to one. Length is 14.7% of the 226-unit nose.

## Rear brightness

Same registration, mask and luminance method as round 3. Raw rear render before preview halo.

| View | Mean | Tenth percentile | Ninetieth percentile | Below 30 |
| --- | ---: | ---: | ---: | ---: |
| Drawing | 84.42 | 41 | 151 | 1.78% |
| Round 3 | 82.34 | 49 | 127 | 1.21% |
| Round 4 | 84.36 | 42 | 152 | 4.14% |

Rear outline overlap is 0.8176 against 0.8042 last round. See rear-overlay.png. The darkest pixels remain more common than in the drawing. The tail ends are smoother and narrower than the painted tatters. The wing highlights are broader and the cuts more angular. The eye reads a little steeper in perspective.

## Checks

The first close-up showed a sliver of light outside the eye. Matched the backing to the opening and checked the new render. Restored the inner hem corner where the first cut changed shoulder triangles. Inspected module crops, rear, chase, nose, tail, hero, level rear and underside.

Reopened model.blend. One mesh, 25 closed solids, 2,784 vertices, 5,504 triangles of 6,000. Five packed 1024 maps. Smooth faces, consistent winding and no self intersections within individual solids. Separate layers overlap intentionally. Size remains 16.800 by 14.603 by 1.964 studs. All 15 bind transforms, eight marker transforms and four underside contacts passed. Positions remain in spec.json and the round 3 notes. All 14 moving joints passed temporary pose tests. Rest pose restored.

Compared fixed parts and central hood against round 3. The opening walls match, including all 76 central tear triangles. Of 2,178 rail samples, 1,243 were covered and none protruded. Each wing retains the original 14 tear wall triangles, 24 lining triangles and matching colour and glow pixels. Both bars remain visible through openings in rear and chase views. Preview flames are separate from the skin count.

## Rebuild

Keep the earlier rounds, shared helpers and floaters. Run Python with -B on finish.py. Run Blender in background with the absolute blender.py path and -- modules, then again without modules. Reopen model.blend with check.py in background. Run Python with -B on compare.py and review.py.
