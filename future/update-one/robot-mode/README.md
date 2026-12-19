# Robot Mode

In ThreeMaps, join a round and choose Dev > Match > End with Robot Mode. This ends that round and gives the first-place avatar the emote once. Use Dev > Bots > Spawn bots for a three-player podium. The normal emote pool, inventory and season rewards stay unchanged.

[Original concept](../concepts/robot-mode.png), [measurements](measure.html), [decision](../../../docs/decisions/2026-12-18-robot-mode.md) and [Play checks](../../../docs/playtests/2026-12-18-robot-mode.md).

## How it works

[Build](build.py) gives the [FlightTest builder](../flight_test.py) an 11-second R15 clip from the [shared pose baker](../wind-me-up/build.py). The time between each pair of moves is a real hold. The head checks each side, the arms square up, the pilot alternates the two poses, powers down and restarts. Every pose change sends a kick to the spring. The kick table is generated from the same stop times as the body.

[RobotMode](RobotMode.luau) makes the helmet, tabs, caps and antenna from noncolliding Roblox parts. A local copy of FFP Cardboard uses the existing color and normal maps at a smaller repeat size. The seven moving sections bend from the socket to the red tip. They keep swinging after each lock. The actor is grounded on the books. The rig adjustments and headwear hiding affect only the winner copy. Very short arms use slightly more open elbows to keep the fists beside the ear caps.

## Before release

Review on more avatars and phones. The motion now plays from the [approved upload](../assets/registry.json). Check the reused cues again on device. Wire Premium Stage 10 to ownership, the picker and TV replay separately. Leave the draft and test button out of First Fold.
