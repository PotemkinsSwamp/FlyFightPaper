# Soul Snare | December 18, 2026

Used the existing ThreeMaps FlightTest in local Studio Play. One unlocked account, Phantom with Spirit Wake, the desk bot fold and a temporary copy of the hangar using its real preview code. [Controls and timing](../../future/update-one/fold-effects/README.md#soul-snare).

## Visual checks

The first portal looked like a flat target. The next version had visible steps and showed the world through a gap at the bottom. Compared above and below views. Replaced the stepped interior with a continuously shaded funnel, closed the bottom, brought back the Spirit Wake souls and kept their faces toward the observer. The green center now recedes to dark. The pilot view showed spirits rising from inside and others above the opening while the plane was held. At 1.11 seconds all 80 links appeared. The plane and chains disappeared by 2.08. Fold Cam began at 2.83 seconds. With Reduced Shake held through the fold, the field of view stayed at 72 degrees until the camera changed. Restored the previous setting. No final Studio client or server errors.

The binder at 1365 by 768 showed the equipped row, explanatory note and Replay. One capture after Replay showed a blank viewport while the 3D scene was present. Subsequent captures showed the held pose. Check for an intermittent preview on real devices. The test view was removed.

## Load and clearance

Snow Day, one local Studio client, 12 planes. Three waves of 12 requests per setting from the saved presentation code. The extra desktop check started one stud above the desk. The funnel cleared it by 1.20 studs on both settings. The test checked link orientation, depth, spirits on both sides of the lip, entry of the plane, closure, the final ripple, collision flags, local priority and cleanup. Both runs used the smooth wall.

| Setting | Active | Peak parts | Start | Effect step | Client MB warm / peak / finish | Parts MB warm / finish |
| --- | --- | --- | --- | --- | --- | --- |
| Normal | 3 | 315 | 6 to 7 ms | 1.09 to 1.32 ms | 5349.41 / 5350.25 / 5331.29 | 223.15 / 223.77 |
| Forced low | 2 | 162 | 3 to 4 ms | 0.74 to 0.84 ms | 5327.86 / 5335.78 / 5331.43 | 223.55 / 223.60 |

Client memory includes the running game. Each wave ended with zero visible parts. Both runs ended with zero active folds, loaded renderers and pooled parts. Normal waves counted 149 to 165 frames in just over three seconds. The fixture runs behind the camera and cannot establish steady 60 FPS in flight. A physical phone, a second player and the low-memory fallback still need separate testing.
