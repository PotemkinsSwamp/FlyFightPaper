# Crystal Jet round 9

Alan kept the shape and replaced the rim treatment with transmitted light. The large rear view uses the raw render. Both chase views include the same preview halo. No upload, Studio session or game change.

## Light placement

One field in aircraft coordinates feeds the colour and glow maps. Four broad patches on each side carry the body light across adjacent faces. Their centres in drawing coordinates are (229, +/-37, 21), (279, +/-48, 18), (307, +/-94, 16) and (328, +/-77, 12). Cyan falls away before the outer third. The pink tips retain their colour. Crest and blade light fades outward from the ridges. Small reflections are restricted to part of an inward-facing lip, away from both endpoints.

## Blur check

Registered the drawing and raw rear render to the same nose and span. Applied a Gaussian blur with radius 3% of the matched picture width to each before resizing for display. The first pass separated the shoulders into two strong blue patches. Narrowed the pools and brightened the central stone. The final pair has one central region fading outward. The model still has more concentrated cyan at the shoulders and darker middle wing faces. The drawing has finer, more scattered reflections.

## Line check

Examined the rear, wing crop, enlarged joint and chase views. No slab or plate has a continuous bright outline. The baked paint check sampled 25 positions along both sides of each edge on 49 pieces. A bright sample exceeds 150 and its nearby face by 19 brightness levels. Every perimeter has an entirely unlit edge under this test. The highest length-weighted fraction of bright perimeter samples was 20.8%.

The first diagnostic also flagged a small triangle on layer 5 on each side. It included vertical and internal edges. Kept that diagnostic and checked the actual outward perimeter separately. The enlarged view shows a bloom crossing the joint, without a ring around the piece.

## Secondary measurements and asset checks

The drawing, round 8 and round 9 respectively measure 101.86, 103.59 and 101.75 mean brightness. Round 9 has 41.35 and 176.95 at the tenth and ninetieth percentiles and 6.30% below 30. The brightest tenth is dimmer than the drawing's 195.17. These are context only. See brightness.py for the common sky filter.

Reopened the saved files. All four mesh objects, 3788 triangles, texture coordinates, transforms and ten markers match round 8. The shell is opaque. Five maps are packed. The fracture normal, roughness and metal pictures are unchanged. The loose stones remain preview copies. The GitHub mirror excludes the Blender file.

From build run python -B paint.py. Run Blender in background with blender.py and the absolute r09 directory after --. Then run python -B check.py and python -B review.py. The latter creates all four comparison pairs and the combined page.
