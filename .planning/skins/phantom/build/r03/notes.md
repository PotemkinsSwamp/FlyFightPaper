# Phantom round 3

Awaiting Alan's review. Open phantom-for-alan.jpg for the full page, chase-detail.jpg for the previous and current chase crops and rear-progress.jpg for both rear renders. The full chase frame uses the same camera as round 2. These are Blender renders. Nothing was uploaded or changed in Studio.

## Cloth and shape

Alan approved the isolated wing treatment and requested more ragged trailing edges. The hood and both wings now share one closed membrane. Each trailing edge has extra cuts of uneven depth. Three exposed spars follow the folds on each side. The narrower nose carries thin slanted side slits. Five overlapping ribbons and the upper lap bend together before their tapered ends separate. The overlap varies as they peel apart. The loose lights remain at their original markers.

The fabric comes from the picture tool swatch in wing/. The wing uses the study's measured cloth coordinates extended to the new edge. Each tail surface is flattened separately at the same scale and turned along its length. The hood blends into the shoulder. The colour includes 80 occlusion rays per sample and signed curvature from the actual folds. The normal picture follows the cloth. Green spill follows the openings. The isolated checker sheet documents the approved wing study only.

## Rear and chase review

The first assembled pass had crosswise bands on the tail and too much green over the hood. Turned the textile along the ribbons, reduced spill, added finer torn corners and adjusted highlights. Inspected the module crops, matched rear, blur pair, hero, chase, level rear and underside. Both lantern bars show through the central tear. At dead level the hood hides the spirit. The tail ends still look heavier than the painted wisps, and the wing hems have less fine fray. The drawing has longer trails and hanging accessories omitted from this skin preview.

Rear outline overlap against the same hand trace is 0.8042, compared with 0.8005 in round 2. See rear-overlay.png. Mean brightness is 82.34 against 84.42. The tenth and ninetieth percentiles are 49 and 127 against 41 and 151. Below 30 is 1.21% against 1.78%. The painting has stronger contrast. The raw rear comparison uses the same registration as round 2. Other previews include a soft halo.

## Saved model checks

One mesh, 2,922 vertices, 5,780 of 6,000 triangles. Five packed 1024 maps. Bounds remain 16.800 by 14.603 by 1.964 studs. Each solid is closed, winds outward and has no internal self intersections. Separate layers deliberately overlap. All 15 bind transforms and eight markers match the original. All 14 moving joints passed temporary pose tests. Rest pose restored. No runtime motion added.

The 76 central tear wall triangles, curled lips, spirit and internal bars match round 2. Of 2,178 rail samples, 1,243 were covered and 935 were under openings. None protruded through cloth. Both wing tears match the 14 wall triangles and 24 lining triangles per side in round 1. Compared both original colour and glow texels against the final atlas.

Marker positions in drawing units, divided by 1040 in Blender, are also in spec.json. The four underside contacts still meet the wing. In order they are (373,-87,0.128), (373,87,0.128), (414,-188,-12.707), (414,188,-12.707). Loose lights are at (565,-408,8), (577,411,13), (864,-219,1), (872,175,6). Preview copies are outside the skin count.

## Rebuild

Keep the parent round 2 helpers, both previous rounds, wing study and shared floaters. From this directory run Python with -B on finish.py. Run Blender in background with the absolute blender.py path and -- modules, then again without modules. Reopen model.blend in background with check.py. Run Python with -B on compare.py and review.py. The checks above passed on the saved round.
