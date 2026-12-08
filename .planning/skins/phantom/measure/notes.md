# Phantom measurement review

Stop 1. No Phantom geometry built. Await Alan on the openings, moving cloth and four wisps. The separate Crystal Jet jewel was built first and reopened. Its one closed mesh has 240 triangles, UVs and two packed maps. Python 3.10.11, Blender 5.1.1 and the temporary write/read/delete test passed.

## Which drawings to trust

Use D for all visible detail. Its rear governs overlap, bat wings, hanging strips and lantern visibility. Its large painting gives the eye shape and colour. Old sheet and original art supply a low, broad, pointed plan only. No replacement sheet needed. A new invented rear would lose the very bar exposure Alan must judge.

On the 1672 by 941 sheet the coloured top spans about x36 to 565 and y449 to 859. Bottom is x1099 to 1624 and the same span. Side is x17 to 565, y225 to 290. Top and side length differ by 3.6%. Top length/span about 1.29 exceeds the target 1.15. Use the target. Front and back spans are about 484 and 482 pixels, 17% larger than top. Even normalizing this, front height 121 becomes 103, far deeper than the side's 66. Back height 74 becomes 63. Keep side depth. The old twin ridges, fork, smooth wings and bare back contradict D. Preserve the folded underside with overlapping satin folds, muted green near openings and a tapered dark keel. No extra belly lantern.

## Scale and traces

One plan unit is 16.8/1040 studs. Width 904, fixed length 790, maximum extra cloth 250. The limit is 263.3. The last strip ends at station 1040. Width, length and thickness in the cards are proposed physical envelopes. Oblique tear measurements on the review sheet are projected bounds. Hidden thickness, overlap, joint lengths and exact viewing angles are estimates. Do not use screen distances as depths.

The raw sheet section tuples record x, approximate hull half width, upper and lower side rows sampled at that same x. Interpolate the side rows at the registered x in registration before lofting. Keep the old long nose and shoulder taper. Use the rear to shape the new wing fan. D has no true elevation. From the 904 px span and 614 px projected length, asin(614/1040) gives about 36 degrees ignoring height. Used 37 for the comparison. The paper render uses existing swept paper parts and omits accessories. Camera axes for angled pictures are starting estimates. Refit to nose and both tips once geometry exists. Ignore effects in scoring.

In trace-check the yellow curves simplify small teeth. The left wing governs both sides. Mirror its three low spars and two large bites. Right tail ends are shorter as drawn. Keep the lopsided centre tear. Fore and wing tears are paired. The narrow flank tear is clearest on the right, with the far side mostly covered. Eye positions are clearest on the large painting. The rear marks for the two outer wisps indicate proposed sites, since D mixes shots and spirits. Markers and flexible hem zones in the cards do not require duplicate solids.

## Proposed construction

One opaque closed skin mesh with joined closed details, 4000 triangles maximum and one 1024 map set. Open the shroud through its thickness. Inside, expose a low solid green flame and two straight charcoal bronze bars, 6 units wide and 50 apart. Hide joins under cloth. No hoops. Across the height of the central opening show roughly three quarters of the left bar and half of the right. Show a short segment in each fore slit. Keep metal out of the side and wing holes. Use a continuous luminous backing at the roots where the side of the spirit shows. Check visibility from the lower chase view before assembly. This is the hardest part.

Sampled from the large painting in the 1100 wide copy, satin runs from RGB 2/45/52 through 12/82/89 to 23/116/118. Spirit runs from 64/237/103 through 111/251/123 to 232/255/230. Use the same soft spill in colour and emission across folds, narrow soft shadows and no bright outline. Bars stay subdued. Match the rear blur and check edges.

Five trailing strips and one hem point per wing get short two-joint chains with fixed roots, following the Ninja bind pose convention. No animation. Keep the central hood fixed. Medium difficulty. Four markers share one separate little flame for later motion, two behind tips and two flanking the tail. Easy. No upper mounts, smoke or shots. Compare each module to both crops before assembly. Review straight behind and below. Nothing sent to Studio.

## Reproduce

Run traced.py then review.py here with Python. From the repository root run python -B .claude/skills/concept-to-blender/sheet_tools.py map .planning/skins/phantom/measure/piece-map.json. The map count check passed without a build argument. It checks marks only at this stage. To refresh paper.png run Blender in background with the absolute path to paper.py.
