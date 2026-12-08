# Pixel Invader, first complete build

Alan approved the numbered structure, the longer first wing step, the notch, the low fins and the belly and rear details. This is the second review stop. No upload, Studio session, place change, effects or separate accessory yet.

## What still differs

1. The outer rear squares disappear behind the fins in the chase view. All three show straight behind. Consider moving the outer two to the rear ends of the fins. This changes the approved placement, so wait for Alan.
2. The raised ridge hides much of the forward cyan fin pads at the design angle. Both pads are present. The fins reach 70, exactly level with the cyan ridge, below the lime tile at 70.65.
3. The middle nose steps look broader and the long cyan tread starts higher in the picture than the corresponding feature in the original. The side walls and the transitions between colours are cleaner and flatter than the illustration. The wing notches, longer first step, square tips and lime inserts read from both sides. The far lime tile is partly hidden at this angle.
4. The bright colours clip slightly in this light. Median RGB in the original and render respectively, sampled by review.py, are cyan (4,252,254) and (16,255,255), lime (196,252,29) and (229,255,38), wing (244,2,195) and (255,12,218), navy (33,49,119) and (37,52,115), tip (253,3,229) and (255,14,255). Keep the sampled paint. Try less light on the bright faces if revisiting.

## Checks

Blender 5.1.1 reopened the saved file. One mesh, 1780 triangles of 4000, 32 closed solids, 24 numbered types. All joins passed the shared attachment check. Three packed 1024 square images form one set. The normal image is neutral for flat pixel faces. UV shading softens edges. No painted black outlines. Measured envelope in drawing units is 480 by 418 by 71.35 including the shallow raised inserts. At the reference length of 16.8 studs that is 16.8 by 14.63 by 2.50. Runtime sizing and appearance are untested.

Each group was checked on its supports before assembly. Counts below include supports. The checks.txt in each folder gives individual sizes, parent shares, attachment and triangle counts. The final checks.txt covers the assembled mesh. All size checks passed. The shared principal-axis test initially measured a diagonal on a perfectly square light. Saving the same coordinates at Blender vertex precision resolved that ambiguity. The actual square is 15 by 15.

| Group | Solids | Triangles | Close comparison |
|---|---:|---:|---|
| Hull | 2 | 988 | Removed lip at stripe end and extended the tip joint inside the hull. |
| Stripe | 10 | 1084 | Closed dark break at the first riser. Seven treads plus nose cube. |
| Wings | 7 | 1376 | Restored pink at the inner leading edge. Both steps and rear notch follow the approved trace. |
| Tail | 9 | 1064 | Changed tall cyan side bands to navy. Three cyan tops per side. |
| Lights and belly | 11 | 1424 | Three rear squares, two belly tiles and three stripe sections. Outer rear squares obscured after assembly. |

Outline intersection over union against the approved pre-build dimensions is 0.9905 top and 0.9794 side. These measure construction against the plan, not likeness to the illustration. Against the original uncorrected sheet, with two pixels of halo removed and no exceptions masked, the scores are 0.7882 and 0.8311. The approved wider span, changed wing steps, continuous deck and lowered fins explain the large differences. Orange is reference only, blue is model only. The perspective fit uses twelve marks. The largest projection miss is about 45 pixels at the start of the long cyan tread. The drawing cannot be matched exactly from one camera. The review uses the full uncropped chase frame with the same perspective and position as the game's reference script. The rear check is orthographic. Review page checked in colour, grey and blur. Text contrast 14.8 to 1.

## Attachment points

Coordinates are back from the nose, across, up from the keel. Divide by 480 for Blender coordinates. Each point has room for a 30 by 30 square entirely under its wing and clear of the belly tile. Verified names and positions after reopening.

| Name | Back | Across | Up |
|---|---:|---:|---:|
| Gun1 | 266 | -69 | 16 |
| Gun2 | 266 | 69 | 16 |
| Gun3 | 311 | -133 | 16 |
| Gun4 | 311 | 133 | 16 |

## Rebuild

Run Python with -B in the build directory. camera.py fits the design view. For each group hull, stripe, wings, tail and lights, run make_spec.py r01 GROUP then check.py r01/GROUP. Run Blender in background with --python-exit-code 1 -P and the absolute path to blender.py, followed by -- and the absolute group directory. compare.py r01 pairs the crops. For the assembled version use whole as the group and r01 as the output directory. Run the shared sheet_tools.py views on mesh.npz into r01 before review.py r01. Use a fresh round for changes. The local stepped builder preserves right angles and independent changes of width and height. It writes the same mesh data used by the shared checks. The GitHub mirror omits Blender binaries. The local model includes all images.
