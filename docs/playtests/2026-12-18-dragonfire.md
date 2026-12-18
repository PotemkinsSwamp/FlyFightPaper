# Dragonfire | December 18, 2026

Used the existing local ThreeMaps FlightTest. The unlocked test account equipped Dragonfire from the menu through wearFold. Both the profile and spawned model reported the effect. Called the same devFoldMe action as Test Dragonfire from the desk with an enemy bot. Studio captured the pilot's view at 2177 by 812.

## Flight

The first version turned too dark in Snow Day. Switching to the existing backfire core and delaying the soot kept a yellow center during the coin burst. In Classroom City the hit started at 0.46 seconds. Measured 29 visible mesh coins at 0.72 seconds and Fold Cam at 2.25 seconds after the start, with the local color effect removed. Forcing the Reduced Shake flag during impact kept the lens at 72 degrees through the hit and reduced the sampled heat flash. Restored the original flag. The binder uses a separate silent scene. A brightness adjustment initially broke preview color arithmetic. Corrected it per channel and verified Replay, cleanup and a fresh live fold in the saved build.

## Load

The first fixture attempt refused to run while the test pilot was still folded. Repeated at the desk with 12 planes. Run `python -B future/update-one/fold-effects/check.py --dragon` and repeat with `--low`. The fixture loads the trail's real coin mesh in the isolated command environment. It mutes sounds and suppresses the live screen tint. Three waves each requested 12 presentations at once. Values include the test aircraft copies.

| Setting | Simultaneous presentations | Peak parts | Parts after each wave | Average step time by wave |
| --- | --- | --- | --- | --- |
| Normal | 1 full and 2 reduced | 195 | 0 | 0.52 to 0.53 ms |
| Reduced quality | 2 reduced | 94 | 0 | 0.24 to 0.25 ms |

Both tests kept the victim and attacker slots and released all renderers and pooled parts after the last wearer left. Whole Studio memory rose from 4941.93 to 4952.52 MB and from 4996 to 5001.52 MB respectively, including ongoing match and test activity. A longer soak would be needed to attribute that change. No physical phone or second human client was tested.

[Effect and controls](../../future/update-one/fold-effects/README.md#dragonfire).
