# Phantom round 10 | Nose review

The approved study supplies the fold profiles, ridge and valley samples and recessed light. The fitted nose keeps both outer pinches and the rolled lower lip. The last part of the cloth tucks into the existing hood. Flat spans and hidden backs use fewer faces. Nothing was taken from the tail or underside behind the nose.

The colour bake traces hemisphere rays against the assembled mesh, checks overhead shelter and uses the signed angles between neighbouring faces for edge light. The cloth tile is quiet. Green spill follows the actual lower lip. Hidden returns share dark texture space. The review colour image adds the usual soft preview halo.

## Greyscale check

Same 1280 by 960 camera frame. Both raw renders converted to grey without exposure changes. The study stops at the nose. The fitted render includes the hood behind it. Median brightness in matching patches, from black at 0 to white at 255.

| Patch | Study | Round 9 | Round 10 |
|---|---:|---:|---:|
| Under eye | 58 | 62 | 40 |
| Lower channel | 43 | 54 | 41 |
| Outer crease | 61 | 103 | 48 |
| Top cloth | 138 | 97 | 132 |

The pocket is darker and the lower lip catches less light than the study. The hood join is more angular than the painting. See shadows.py for the exact patches and shadows.json for percentiles.

## Saved model

6,000 triangles. The 5,200 retained triangles match the original positions, texture coordinates and joint weights. All five maps match outside the reserved nose strip. Closed solids passed the individual intersection checks. Joint poses, markers and bounds passed. Blender review only.

## Rebuild

source.json holds the round 8 study mesh coordinates in drawing units and its polygon indices. Keep the earlier rounds and shared floaters. Run Python on fit.py and paint.py. Run Blender in background on blender.py. Reopen model.blend separately with check.py and weights.py. Run Python on verify.py, review.py and shadows.py.
