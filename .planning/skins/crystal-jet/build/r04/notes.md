# Crystal Jet round 4

Alan declined round 3. The rear inset governs the new top and back. This is a local art review. No Studio, upload, accessory or place change. The saved shell is opaque. Only its material opacity changes for the second pair of renders.

## Review order

The modules pass builds isolated display objects and exits before assembling or saving the four production objects. review.py modules uses the nose and both wing tips to register the same crop on both sides. The outlet view includes the exposed end of the continuous core. The summary shows one wing large. compare-wings.jpg shows both.

The first isolated crops put the arrows too far aft. Moved their steps forward and overlapped the shield beneath them. Narrowed the highlights to the planned folds, removed distracting diagonal lines across the shield, separated the three ring colours and gave the exposed core a diamond cut. Checked the revised crops before assembly. The first assembled view showed a double wing highlight and an abrupt colour change at the blade roots. Carried shoulder colour into the roots, reduced the lower highlight and checked those isolated renders again before the final assembly.

The drawing has a shorter-looking shield point, softer changes inside the purple planes, and a taller, more intricate outlet. The blade roots share colour with the deck but retain a physical fold. The hero painting's bright side streak is deliberately absent. The single centre light follows the rear inset. The side tips keep the approved wider spacing.

## Dimensions and checks

Overall envelope unchanged at 556 x 483.48 x 71, or 16.8 x 14.61 x 2.15 starter studs. Wing tips remain at station 433. Blade tips remain at 556, 149 apart. Four empty positions match round 3 exactly, including height. In drawing units these are (290, +/-80, -9.91667) and (342, +/-135, -5.64987), negative side first. The wing underside retains the original triangles.

The individual overlapping parts changed to make the requested new shapes. The old size checker flags the longer shield relative to the shortened deck and the thinner blades with extended buried roots. Kept the original survey intact. All parts pass its attachment test. Oriented dimensions follow.

| Part | Long | Wide | Thick |
|---|---:|---:|---:|
| Wing | 312.2 | 133.8 | 27 |
| Forward arrow | 104.8 | 42 | 19.2 |
| Middle arrow | 104.3 | 44 | 29.2 |
| Shield | 201.7 | 50 | 33 |
| Shoulder blade | 272.3 | 31.2 | 24.6 |
| Collar | 52 | 40 | 34 |
| Core | 482.9 | 46 | 32.4 |

Reopened model.blend. Four independent materials and mesh objects. CoreGlow 368, BodyShell 320, Wings 48, CrestSpikesCollar 824. Total 1560 triangles across ten closed islands. Checked flat faces, edge directions, positive volume, mirrored triangle and texture coordinates, core glow mask, five packed 1024 maps, RGB colour without alpha and the four saved positions. No nonadjacent triangle crossings within individual islands. Adjacent pieces intersect intentionally, including each arrow with the plate behind it.

Full outline overlap after sheet width correction is top .8718, bottom .8639, side .8221, front .7279 and back .7649. Outside the approved exceptions top .9401, bottom .9446 and side .9334. Raw sheet tool scores .667 top and .855 side before width correction. See overlays. Roblox appearance remains untested.

## Rebuild

Run paint.py. Run Blender in background with blender.py and the absolute r04 directory followed by modules. Run review.py modules and inspect the pairs. Then run Blender again without modules to save the assembled model and render both settings. Run check.py and review.py. The local Blender file is excluded from the GitHub mirror.
