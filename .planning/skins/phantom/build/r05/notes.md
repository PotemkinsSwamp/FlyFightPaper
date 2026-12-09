# Phantom round 5

Nose only, awaiting Alan. See phantom-for-alan.jpg. The close-up uses the round 4 hero camera and lens shift. The front pair clips the rest of the plane behind the nose for inspection. Front-context.png shows the uncut view. Chase uses the same full camera frame in both rounds. These are Blender previews only.

## Shape and light

Two mirrored glowing solids sit in recessed cloth sockets under overhanging brows. The centre fold, brow and cheek breaks are actual edges. The dark inner corners and shaded upper lids give way to light on the lower lips. Long creases run back along the cloth. No exposed skull parts.

Each eye measures 34.95 by 7.19 in drawing units. The perpendicular recess is 2.68, about 37% of eye height. The far eye shows less light at the reference angle than in the painting. The near socket is darker and its upper edge more pronounced.

## Checks

The first pass exposed a seam and intersecting cloth inside the brow. Matched the paint at the old boundary, repaired the underside of the recess and rechecked after sweeping the eyes outward. Reviewed both front angles, the reference crop and the chase pair.

The reopened file has one skin mesh with 2,854 vertices and 5,636 triangles. No cuts elsewhere were needed. All 70 specified crease edges are sharp. Closed solids, consistent winding, no self intersections within individual solids. The eye inserts seat into the backs of their sockets. Five packed 1024 maps. Bounds remain 16.800 by 14.603 by 1.964 studs. All 15 bind transforms, eight markers, four underside contacts and 14 temporary joint poses passed. Rest pose restored.

Verified unchanged coordinates and texture placement for all other parts and the 2,472 shroud triangles continuing beyond the nose patch. The new paint occupies a previously unused strip between the original light patches and the main atlas. All five maps are byte-identical outside that strip when decoded. The marker positions remain in spec.json. No Studio change, upload or runtime animation.

## Rebuild

Keep round 4 and the shared floaters. Run Python with -B on paint.py, which also builds the nose. Run Blender in background with the absolute blender.py path. Reopen model.blend in background with check.py. Run Python with -B on verify.py and review.py.
