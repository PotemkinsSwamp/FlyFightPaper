# Wind Me Up

In ThreeMaps Play, join a round and use Dev > Match > End with Wind Me Up. It ends the round and puts the actual first-place avatar through this routine once. For a full podium use Dev > Bots > Spawn bots first. The pick clears on the next winner selection. No inventory edits or account grants.

[Premium Stage 1 concept](../concepts/wind-me-up.png) and [direction](../../../docs/decisions/2026-12-18-wind-me-up.md). The approved animation is separate from the shop and season entitlement. Keep First Fold unchanged.

## How it works

[Build](build.py) uses NumPy and SciPy to pose the R15 joints at 30 frames per second. [FlightTest](../flight_test.py) checks the poses against the [approved animation](../assets/registry.json) and adds the emote module beside the other podium emotes. The scene holds the first pose until the spotlight, just as for the other first-place clips. Play uses the Roblox animation ID. No live joint solver or external video is needed.

[WindMeUp](WindMeUp.luau) fits the gold key from Rex behind the upper torso. The handle, collar and spindle shrink together on short characters. Read the clip time for rotation and sound cues. The seven clicks use the TV switch, the release uses the old crayon spring, the steps use Book Kicker's landing and the salute uses the coin chime. These are trial cues.

## Before release

Check [podium tests](../../../docs/playtests/2026-12-18-wind-me-up.md). Connect the earned emote to the inventory and TV, and test replay and account restrictions. Keep the draft and the test button out of release builds.
