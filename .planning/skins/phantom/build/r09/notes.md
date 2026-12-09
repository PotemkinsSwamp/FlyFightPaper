# Phantom round 9

Alan approved the folded grey nose in round 8. This is the painted whole plane for review. Open phantom-for-alan.jpg for the usual page, nose-comparison.jpg for the reference crop, paint-comparison.jpg for the grey study and chase-detail.jpg for the previous body beside the assembled plane. These are Blender renders. No Studio change, upload or new animation.

## Fit and paint

Round 4 supplies the unchanged plane outside the nose. Its hood and keel now join directly to the folded nose. The isolated study had temporary ends and dense sections. Simplified those sections, mirrored the lower folds and tucked their rear ends into the existing hood. The upper and lower edges still part around the recessed green lights. The nose uses the existing cloth swatch with streaks following the folds. Colour, soft spill, relief and light use spare space in the existing five 1024 maps.

The first close-up exposed cloth crossing the hood and a green speck where the lower fold ran into the light texture. Lowered the rear ends, separated their texture space and checked the new render. The fold behind the glow is still more angular than the painting. The short creases are less distinct than in the grey study. Reviewed the marked reference, grey comparison, module crops, rear, chase, hero, straight rear and underside.

## Checks

One mesh, 3,034 vertices and 5,988 triangles of 6,000. The nose and its join use 788 triangles. Compared the reopened Blender files corner by corner. All 5,200 retained triangles match round 4 in position, texture placement and joint weights. The original occupied pixels match on all five maps. No collapsed texture triangles.

Closed solids with consistent winding and no self intersections within individual solids. Separate cloth layers overlap deliberately. Dimensions remain 16.800 by 14.603 by 1.964 studs. All 15 bind transforms, eight markers, four underside contacts and 14 temporary joint poses passed. Rest pose restored. The 1,243 covered rail samples stayed beneath the hood. Exact marker positions are in spec.json. The four loose flames are preview copies of the shared model.

Rear outline overlap is 0.8166 against 0.8176 in round 4. Mean brightness is 84.37 against the drawing's 84.42. The tenth and ninetieth percentiles are 42 and 152 against 41 and 151. See the registered overlay and metrics.json.

## Rebuild

Keep the earlier rounds and shared floaters. Run Blender in background with the absolute fit.py path, Python with -B on paint.py, then Blender with blender.py both with and without the trailing arguments -- modules. Reopen model.blend in background separately with check.py and weights.py. Run Python with -B on verify.py and review.py.
