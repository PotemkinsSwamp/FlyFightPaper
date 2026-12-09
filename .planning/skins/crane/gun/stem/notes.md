# Origami Crane | Folded blossoms | 9 December 2026

Ready for Alan's review. Open blossoms-for-alan.jpg for the drawing, model, rear, chase and attachment views. Opening-stages.jpg shows all three shapes at the same scale. These are Blender previews. No upload, Studio change, effects or animation.

## Models

Blossoms.blend opens with the four starter full blooms visible. In the Outliner, hide that collection and show any other fit and stage. Each collection contains four individual rigid flowers. The original crane is used only for the renders and fit checks. Each object's origin is the middle of the square tab where it meets the wing. The faces look along positive Y in the crane's Blender frame. The tab follows the wing slope while the stem drops vertically and folds forward.

The fbx folder holds the twelve individual starter shapes, with their origins at the tabs. Left and right tabs slope in opposite directions. The Blender collections also include the swept and heavy fits. All share one 512 by 512 colour picture and a separate 512 by 512 glow mask. Both are packed in Blender. The bud is dark. Only the open centres and stamens emit light.

| Stage | Starter width in studs | Triangles per flower | Four together |
|---|---:|---:|---:|
| Closed bud | 0.507 | 132 | 528 |
| Half open | 1.014 | 262 | 1,048 |
| Full bloom | 1.510 | 262 | 1,048 |

The full bloom is about one sixth of a sloping half-wing. The five petals have notches cut into their silhouettes. The reverse has five pointed folds between petals. The bud uses a closed pleated shell so there are no daylight gaps at its tip.

## Fit and review

The inner pair is 34.5% out along the half-span and the outer pair is 57% out. The tabs are staggered under the sheets. Moving them towards the middle of the wing hid the flowers from the chase camera. The chosen positions show all four, though the high chase angle still hides part of each blossom. In exact profile the body can overlap the stems. The isolated side views show the actual bends.

Measurements.json records each fit in the crane frame, with the gallery spacing removed. Across 36 models the largest tab corner discrepancy was below 0.000011 studs. Minimum sampled flower clearance was 0.059 studs. The build also tested all triangles except the glued tabs for intersections with the actual crane. None crossed it.

The saved Blender models and all 12 reimported FBXs passed the closed edge, winding, positive volume, texture coordinate and triangle budget checks. Each flower is one mesh with overlapping closed paper pieces. The pieces touch or overlap and no individual piece crosses itself.

## Rebuild

Run paper.py in Python, then build.py in background Blender with Python exit code 1 on error. It reads the original crane without saving it and runs render.py. Reopen blossoms.blend in background with check.py. Run review.py in Python to assemble the review images.
