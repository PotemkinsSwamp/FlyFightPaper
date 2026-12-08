# Crystal Jet round 8

Alan accepted round 7 geometry. This review changes colour and emission only. Narrow indigo shadows sit below the slab lips. Light replaces shadow in the inner seams and fades out before the outer third. The outer rims catch pink light. The underside uses a quieter version. The centre ridge and blades are brighter.

## Rear brightness

| Raw picture | Mean | 10th percentile | 90th percentile | Below 30 |
|---|---:|---:|---:|---:|
| Chosen rear drawing | 101.86 | 35.44 | 195.17 | 7.17% |
| Round 7 | 77.08 | 16.72 | 139.80 | 15.32% |
| Round 8 | 103.59 | 36.05 | 191.84 | 6.92% |

Every round 8 measure is within 4% of the remeasured drawing and within Alan's 10% tolerance. The original supplied figures were 102, 35, 195 and 7% for the picture and 77, 17, 141 and 15% for round 7. My round 7 bright cutoff rounds to 140. The exact original sky selection was unavailable.

Run python -B brightness.py from build. Use the complete original rear-rules.png and both full concept-rear.png renders before cropping, resizing or halo. Estimate sky from the median RGB of the top 24 rows. Include every pixel more than 46 RGB units away by Euclidean distance, including the visible floating stones. Use display RGB on the 0 to 255 scale weighted 0.2126 red, 0.7152 green and 0.0722 blue. The tenths are percentile cutoffs. Only the hero and chase comparisons add a preview halo.

## Checks

Reopened both Blender files. All four mesh objects, vertex coordinates, ordered faces, texture coordinates, transforms and ten attachment and hover markers match. Still 3788 triangles. All five maps are packed. The normal, roughness and metal pictures match pixel for pixel. The shell remains opaque. Round 7 notes hold dimensions, positions and outline checks. No game changes, upload or Studio test.

The first paint pass lifted the darkest tenth too far. Restored deeper sapphire on inward cuts while retaining brighter seams. The final model has more continuous rim reflections and broader cyan areas at the roots than the drawing. Roblox brightness remains to be checked later.

Rebuild with python -B paint.py and Blender in background on blender.py followed by -- and the absolute r08 path. Then run python -B check.py and python -B review.py. The local Blender file is excluded from the GitHub mirror.
