# Phantom round 3 | Left wing approval study

Stop here for Alan. The hood sample shows the shoulder transition. The rest of the plane remains at round 2. No Studio installation or full assembly.

## Shape and tear

Three thin dark spars sit on the cloth. The sample uses the existing hood surface with 36 shared smooth edges across the shoulder. The round 1 tear has its original 14 wall triangles and 24 light triangles. The colour and glow pixels match the original patches exactly. New light spill fades onto the surrounding fabric.

The study uses 1,080 triangles including the hood sample. Check the 6,000 limit again on assembly. The painted reference has more fine tatters along the hem.

## Cloth and shadows

The picture tool used cloth-reference.png from concept D to draw source.png. The repeating cloth-tile.png runs along the middle spar at one repeat per 256 model units. The bake uses 80 rays per occupied texel against the actual folds and spars, with a 42-unit falloff. Signed curvature adds ridge light and valley shading. Both are in color.png. The separate diagnostic pictures show their contributions.

## Checkerboard

The checker uses the same cloth coordinates at 22 units per square. The rear view foreshortens the pattern. On the upper surface the median difference between the two principal scales is 0.83% by area, the 95th percentile is 3.15% and the worst local difference is 19.2%. Underneath these are 1.34%, 5.25% and 21.9%. Tight folds retain some distortion.

## Rebuild and checks

Keep rounds 1 and 2 and the reference images in place. Python uses embreex 4.4.0.post1 for ray tracing, installed for this study. From this directory run Python bake.py, Blender in background with render.py, then Python review.py. Run check.py in Python and again in Blender with wing.blend open. Both passed. The saved geometry and upper cloth coordinates also match the recipe.
