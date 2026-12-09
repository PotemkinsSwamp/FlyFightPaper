# Phantom round 11 | Nose cloth

The nose uses the hood's cloth tile, thread filtering, scale, direction and teal palette. Broad folds also feed the normal map. Shadows still come from the assembled geometry. The brightest strokes taper off in the colour map so the exposed underside does not shine through the channel.

## Greyscale check

Same camera and fixed patches as round 10. Median brightness runs from 0 for black to 255 for white.

| Patch | Approved study | Round 10 | Round 11 |
|---|---:|---:|---:|
| Under eye | 58 | 40 | 56 |
| Lower channel | 43 | 41 | 43 |
| Outer crease | 61 | 48 | 72 |
| Top cloth | 138 | 132 | 119 |

The channel matches the study at both its median and its dark tenth (37). The outer crease is lighter and the textured top is darker on average. See shadows.json for all percentiles.

## Scope and checks

Blender review only. The round 10 mesh, rig specification, glow, metal and roughness files are identical. Only the nose strip of the colour and normal maps changed. All 6,000 triangles remain in place.

## Rebuild

Use the unchanged mesh.npz and spec.json from round 10. Keep the earlier rounds and shared floaters. Run paint.py in Python and blender.py in background Blender. Reopen model.blend separately with check.py and weights.py. Run verify.py, review.py and shadows.py in Python.
