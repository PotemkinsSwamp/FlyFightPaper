# Crystal Jet round 2

Hull review only. Alan wanted jagged ridges, rearward rays and blue light inside translucent crystal. The approved outside dimensions and tip spacing remain unchanged. Round 1 is preserved. No upload, game changes or Studio check.

## Visual review

The first revised render had clear chevrons but pale blue strips either side and too little light through the side. Darkened the aft shell, sharpened the last V and lit the side of the internal prism. Compared the final whole views and isolated parts. The painting still has more broken reflections around the shoulder, a brighter white wing edge, more small cuts on the tail stones and a taller, more intricate blue end. The main painting draws the tips closer than the rear inset. Kept the rear spacing. No trails or accessories.

The shell uses variable alpha in the colour map. The nose and sides are clearest. Wings and raised stones retain more colour. A separate emissive inclusion inside the same mesh supplies the cyan light. This approximates crystal without refraction. Roblox transparency, brightness and chase sizing still need integration tests. The two control renders hide only that inclusion after saving the complete model. Over 39,000 hero pixels and 9,300 rear pixels changed by more than 40 channel levels. Sampled prism vertices and face centres lie inside the hull.

## Measurements and checks

Reopened the packed Blender file. One mesh, 442 of 4000 triangles, 11 closed connected pieces individually manifold, including one new internal prism beyond the ten original pieces. Five packed 1024 square maps. Flat face normals, neutral normal map, zero metal. Checked alpha connection, UV bounds, edge directions, enclosure, original card sizes and attachments. All passed.

Drawing units are 556 long, 483.48 wide and 71 high. Starter size is 16.8 by 14.61 by 2.15 studs. Prism length 474, width 43. Measured oriented sizes in descending order per original card follow.

| Piece | Count | Dimensions |
|---|---:|---|
| Hull | 1 | 482 x 100 x 51 along drawing axes |
| Wing | 2 | 313.8 x 118.2 x 27 |
| Front crest | 1 | 108 x 42 x 23.3 |
| Middle crest | 1 | 108.2 x 44 x 29.9 |
| Rear crest | 1 | 171.4 x 50 x 33.8 |
| Side tip | 2 | 243.6 x 37 x 28.1 |
| Collar | 1 | 52 x 40 x 33 |
| End light | 1 | 33.9 x 27.9 x 6 |

Full outline overlap after correcting sheet width is top .8682, bottom .8605, side .8249, front .6923 and back .7215. Outside the agreed exceptions top .9366, bottom .9429 and side .9381. The separate raw sheet tool scores .665 top and .876 side using the sheet as drawn. See both sets of overlays. The raw top includes the original narrow span.

Run paint.py and paint.py parts. Run blender.py in background Blender with each absolute round or part directory after --. Run check.py and review.py. Only detail.png is needed from each isolated group. The local model.blend is excluded by the GitHub mirror.
