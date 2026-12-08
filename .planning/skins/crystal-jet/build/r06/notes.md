# Crystal Jet round 6

Alan approved the six-slab layout for a build. The finished skin awaits his verdict. The controlling view is edge/d/rear-rules.png. The larger concept governs the finish. No Studio, upload, animation or place change.

## Review

Built the left wing alone first and registered its crop to the drawing using nose and span. The first exposed step walls went grey because the rim highlight covered an entire vertical face. Restricted the glint to the edges, deepened the walls and folded the front eight units down to a narrow edge. Six separate overlapping solids above and three below form each wing. The opposite side reflects every triangle. There is no covering sheet or upright growth.

Kept the original nose, core, collar, outer dimensions and attachment positions. Added three swept flank slabs on each side and cut small notches in the outer bevels of the arrows, shield and blades. The initial flank highlights traced too many triangles. Moved the cyan to the ridges, toned down the pink and checked the assembled back, straight rear, underside and chase views. The rear comparison uses the same nose and wing span on both sides, with extra sky at the margins. The large view pulls back slightly for the loose crystals.

The retained blades project farther aft than the new drawing. The broad wing layers are cleaner and have fewer little cuts. The collar is shallower and the shoulders have less reflected detail. The separate underwing accessories, trail and shots in the concept are absent. The preview halo uses the visible emission pass. In-game brightness remains untested.

## Checks and dimensions

Reopened both files. Four opaque mesh objects, five packed 1024 maps, RGB colour, 32 closed islands. All islands connect by intentional intersections. Checked edge winding, manifold edges, positive area, volume, mirrored triangles, UV bounds and nonadjacent triangle crossings within each island. The straight rear render shows no new high protrusion. The wing's full vertical range is 29.53 drawing units. The overall envelope remains 556 x 483.48 x 71, or 16.8 x 14.61 x 2.15 studs. CoreGlow 368 triangles, BodyShell 572, Wings 724, CrestSpikesCollar 1160. Total 2824 of 4000.

The rear silhouette overlap is .7917 including the drawing's underwing accessories and excluding loose stones. The projected wing tips match within two reference pixels. Blade tips reach y=1144 versus about 1025 drawn. The older survey remains a secondary size check. Full width-corrected overlap is top .8653, bottom .8581, side .8207, front .7539, back .7934. Outside the original exceptions top .9284, bottom .9355 and side .9300. Median violet RGB in the concept and raw hero is 131/52/252 and 132/53/255. Sapphire is 31/47/232 and 58/76/255. Cyan is 29/241/254 and 41/244/255.

## Positions

Coordinates are aft from the nose, across and up, in drawing units. Divide by 556 for Blender coordinates. Four original empty positions are (290, +/-80, -9.91667) and (342, +/-135, -5.64987), negative side first. Verified against the wing underside and saved file.

The separate double-pointed stone in ../../floaters/crystal.blend has 32 triangles, one closed mesh and two packed maps. Six copies add 192 triangles in the preview only. The saved skin contains named empties with orientation and PreviewLength. No motion is baked.

| Marker | Aft | Across | Up | Preview length |
|---|---:|---:|---:|---:|
| Float1 | 451 | -198 | 1 | 35 |
| Float2 | 451 | 198 | 1 | 35 |
| Float3 | 467 | -222 | 1 | 19 |
| Float4 | 467 | 222 | 1 | 19 |
| Float5 | 501 | -103 | 1 | 22 |
| Float6 | 501 | 103 | 1 | 22 |

## Rebuild

From build run python -B paint.py. Run Blender in background on ../floaters/build.py. Run blender.py with the absolute r06 directory after -- and the argument wing, then python -B review.py wing. Inspect the isolated pair. Repeat blender.py without wing, then run python -B check.py and python -B review.py. The local Blender files are excluded by the GitHub mirror.
