# Phantom round 1

First whole review, awaiting Alan. Open phantom-for-alan.jpg. The chase view uses the same 50 mm camera, position (2.2, 0, .7), target (.5, 0, .04) and 16:9 frame as the previous skins. It is a Blender preview. No Studio work or upload.

## What differs

The folded strips look heavier and more angular, with less light on their ends. The central flame has smoother, more regular curls. The small wisps look solid. At wing height the trailing cloth hides the lantern. Both bars show from the higher chase and drawing views. A short end of the left bar is visible in the chase opening. The front comparison fits the nose and wing tips, with remaining perspective differences around the tail. The picture includes smoke, shots and hanging accessories that are absent from this review. The false upper mounts were omitted. The wider bites, shorter tail, two straight bars and four hover spots follow the approved interpretation.

## Measurements and checks

One opaque mesh, 27 closed solids, 2,016 vertices, 3,960 triangles of 4,000. Five packed 1024 maps including RGB colour and separate glow. All edges have two consistently wound faces. No self intersections within individual solids. Adjacent closed pieces deliberately overlap. The independent loose flame is 152 triangles, reused four times in previews. It is saved separately in ../../floaters/flame.blend so it can move independently. The four copies add 608 visible triangles outside the skin budget.

At starter size the model measures 16.800 long, 14.603 wide, 1.964 deep versus 16.80, 14.60, 1.92 planned. Fixed end at 790 of 1040. Longest overhang 250/790 = 31.65%. Two eyes, three spars per wing, five body openings over a single inner spirit, two wing openings with luminous backing, two overlapping belly folds. The centre opening shows about 180 units of the left rail and 113 of the right from drawing D. Ray checks from chase show about 189 and 118. Both small forward openings also show a short rail segment.

One fixed Root and two joints each on OuterL, OuterR, MidL, MidR, Centre, HemL and HemR. Reopened the saved file. All 14 separate temporary rotations moved cloth, left the hood and other fixed vertices still and returned to rest. Weights sum to one. No sway code, keyframes or game test. Preview copies of the wisps are added after saving.

## Picture checks

The first rear outline overlap was 0.7400. Broadened the leading cloth between roots and tips, seated spars on the actual faces, lifted strip ends and increased front light. Final intersection divided by union is 0.8468 against a hand trace of D, registered at the nose and span at 37 degrees. See rear-overlay.png. The trace omits accessories, wisps and effects, so the result is approximate. Old sheet silhouettes are superseded. The module crops and review are alongside the page.

At 3% blur both have a central green source. Ours has less scattered light toward the tail. No continuous bright outline around the pieces in the rear, chase, module or underside views. On the traced drawing and rendered body masks respectively, mean brightness is 84.42 and 73.87, tenth percentile 41 and 42, ninetieth 151 and 115, below 30 is 1.78% and 2.75%. The hand outline includes a little sky. These are comparisons only. Preview halos use the bright green render pixels. The model carries a separate emission mask.

## Markers

Coordinates below use the build units, X aft, Y across, Z up. Divide by 1040 for Blender positions. The four underside markers were checked by upward rays against the wings. Final accessory fit is pending its separate build.

| Name | X | Y | Z |
| --- | ---: | ---: | ---: |
| Gun1 | 373 | -87 | 0.128 |
| Gun2 | 373 | 87 | 0.128 |
| Gun3 | 414 | -188 | -12.707 |
| Gun4 | 414 | 188 | -12.707 |
| Float1 | 565 | -408 | 8 |
| Float2 | 577 | 411 | 13 |
| Float3 | 864 | -219 | 1 |
| Float4 | 872 | 175 | 6 |

## Reproduce

From build run python -B paint.py. Blender background runs blender.py with -- modules first. Inspect the separate crops before running it without modules. Open r01/model.blend in background with check.py. Run python -B review.py for the comparison sheets. Use absolute Blender paths. Python uses NumPy, Pillow, SciPy, OpenCV and the newly installed Shapely 2.1.2, triangle 20250106 and xatlas 0.0.11. The GitHub mirror omits Blender binaries. Source, maps and pictures remain available.
