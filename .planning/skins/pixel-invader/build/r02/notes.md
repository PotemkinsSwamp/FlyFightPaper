# Pixel Invader, slimmer upper body

Alan asked to keep the existing measurements and underside, sharpen the nose taper, reduce thickness and show the back beside the concept. The first build remains in r01. This revision is awaiting visual review.

## What changed

The old hull carried the full belly width up its sides. The new one has independent upper widths on the same steps. Height including belly details fell from 71.35 to 48.7 on the 480 ruler. The wing wall went from 32 to 17. Length and span remain 480 and 418. The nose cube has a smaller upper face and the stripe grows from 14 to 28 across. The lime deck tile sits a step below the ridge. The fins descend toward the back at 48, 46 and 44. The highest point matches the ridge. The centre light stays put. The lime and pink squares now sit on the fin ends so the player sees all three. Their original lower seats retain their underside colours.

The rear inset shows a broad rectangular transom. This build keeps the narrower fork and projecting centre of the approved underside. Filling the gaps or widening that base would change the bottom outline. The outer lights sit higher in the straight rear view. The concept has stronger shading and shorter-looking cyan blocks. Its accessories and effects are outside this skin.

## Checks

The top row compares the original inset with a Blender view at a similar angle and matching wing span. The middle row uses identical game-camera settings on both models. The side views share one orthographic scale. No camera change in the game. No upload or Studio test.

All five groups and the whole passed count, attachment, size, winding and closed-edge checks. The cards use the revised upper heights and widths. The previous side silhouette is deliberately superseded. Each folder has measured sizes in checks.txt. The assembled file has 32 solids in one mesh, 3592 triangles of 4000, and three packed 1024 maps. At 16.8 studs long the envelope is 16.8 by 14.63 by 1.70. The extra triangles come mainly from the stepped shoulder intersections. The four attachment positions are identical to r01, recorded in spec.json in drawing units.

The direct bottom comparison partitions both meshes at every projected rectangular boundary. Of 4980 intervals, 18 differ in height or paint family. All 18 were the undersides of three tiny overhanging cyan stair lips above the belly. Their combined area is 1.96 of 53336.96 square units. No belly surface or marking moved. Bottom renders may differ in lighting and soft shading.

Run the group and whole commands described in r01 with r02 as the round. upper_shape.py now defines the solids. Run side.py in background Blender with the absolute round path after --. Then run compare.py, rear_review.py and verify_revision.py with r02 from the build directory. The original round is reproducible from its Git revision. The GitHub mirror excludes Blender binaries. The local model is packed.
