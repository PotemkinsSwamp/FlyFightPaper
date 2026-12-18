# Crystallized | December 18, 2026

Used the existing local ThreeMaps FlightTest and its unlocked test profile. The Dev > Looks bot action ran from the desk. The pilot view was 2177 by 812. See [Crystallized](../../future/update-one/fold-effects/README.md#crystallized).

## Flight

Checked the starter plane and Crystal Jet. The first coat repeated the same pattern in rows. Varied the facet positions, length and direction, made the center cooler and added fine fracture branches. In the revised Crystal Jet run, 4 shards were visible at 0.24 seconds, 38 at 0.46 and all 79 by 0.89. The plane held still before the shatter. At impact the lens went from about 65 to 79 degrees and the flash peaked at a sampled 0.17. With Reduced Shake forced through the hit, the lens held at 72 degrees and the flash sampled 0.04. Restored the original setting. Fold Cam began about 2.85 seconds after the effect started, once cleanup was complete.

One binder capture was blank after Replay. Later captures showed scattered pieces. Changed the ending to hold the frozen pose and checked Replay again. The command view used the same Shard Dust mesh and texture as the regular trail cache. Removed the test view. No client or server errors in the final check.

## Shape and load checks

The 19 starter-kit profiles passed the Crystallized growth, stillness, fracture, breakup and cleanup assertions. This is a motion test, not a visual sign-off on every shape. Also ran the original Mint fit check on all 19 after sharing the table reader.

Three waves of twelve local requests on each setting checked collision flags, visible textured shards and fissures, spread on all three axes, local priority and cleanup.

| Setting | Active presentations | Peak parts | Average step time per wave |
| --- | --- | --- | --- |
| Normal | 3 | 249 | 0.80 to 0.95 ms |
| Forced low | 2 | 116 | 0.31 to 0.40 ms |

Every wave ended with zero visible parts. Final active effects, renderers and pooled parts were all zero. Physical phones, unusual custom kits and a remote player remain untested.

## Uneven growth revision

Alan still saw a uniform sheet. The first side check of the new clusters showed air under some of the roots. Measured the Crystal Jet's upper and lower surfaces and moved those roots inside. Compared the held pose from two directions, then ran the desk bot again. This flight showed 4 pieces at 0.23 seconds, 32 at 0.45 and 78 at 0.88. The camera switched at 2.79 seconds after cleanup. All 19 shapes passed both full and reduced presentations. The profile checks now test distinct growth angles, varied lengths, staggered timing and movement away from buried roots.

With 12 local requests in each of three waves, normal quality peaked at 242 visible parts and 0.59 to 0.66 ms per effect step. Forced low peaked at 114 and 0.27 to 0.28 ms. All six waves cleared. The effect cache was empty after each run.

## Paint and opening splits

Checked live local bot folds on the paper plane and Wind-Up Rex in Classroom City. Replaced the even zigzag with different bends and thinner branches. The final Rex run showed 0 visible shards at 0.24 seconds, 65 at 0.88 and 81 at 1.14. The paint and crank stayed in view. Fold Cam started at 2.86 seconds. The desk was restored and neither side reported errors.

The fixture passed all 19 starter shapes at full and reduced detail. It checks an opening dark seam, light before growth, original colors, finish and child artwork, growth angles, hold, shatter and cleanup. Only the paper and Rex fits were reviewed visually this pass.

Three waves of 12 simulated simultaneous folds at each setting in the same Studio client. Total client memory in MB includes the running match. Figures are warm, sampled peak and finish.

| Setting | Peak parts | Start | Effect step | Total MB | Parts MB before and after |
| --- | --- | --- | --- | --- | --- |
| Normal | 364 | 7 to 9 ms | 0.60 to 0.94 ms | 5391.59 / 5396.64 / 5381.18 | 218.47 / 218.66 |
| Forced low | 158 | 3 to 4 ms | 0.25 to 0.27 ms | 5388.34 / 5389.52 / 5367.75 | 218.56 / 218.55 |

Both finished with zero active effects, loaded renderers or pooled parts. Actual mobile hardware and a second player remain untested.

## Translucent spread

Replaced the dark strips and bright center lines with faceted cores and raised sides that separate. The first wide layers extended beyond the wing tips. Checked the revised Wind-Up Rex from above and the side, then watched the spread on the starter kit in the pilot camera. The red paper remained visible. Fold Cam took over around 2.84 seconds after onset.

Full and reduced versions of all 19 shape tests passed, including opening depth, translucent spread, original materials and cleanup. Visual review was limited to the paper plane and Rex. The layers are a visual effect over the intact hull.

Three local waves of 12 simulated folds per setting in Lab. Normal peaked at 376 visible parts, with 10 to 19 ms startup and 1.72 to 2.22 ms per step. Total client memory in MB went from 5374.87 to a sampled peak of 5376.40 and ended at 5375.96. Parts went from 222.65 to 223.72 MB. Forced low peaked at 162 parts, startup 5 to 10 ms and 0.74 to 1.08 ms per step. Total MB went from 5372.94 to 5373.15 and ended at 5370.76. Parts went from 223.16 to 223.40 MB. Both cleared all effects, renderers and pooled parts.

The Lab run was below the 60 FPS goal. The normal waves recorded 78 to 93 frames in just over three seconds. The desk measured about 22 FPS over two seconds with the effect idle afterward. This run cannot isolate the cause. Recheck frame rate on an unloaded machine before release. No second client or mobile check.
