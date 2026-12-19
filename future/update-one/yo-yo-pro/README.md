# Yo-Yo Pro

Join ThreeMaps FlightTest. In Dev > Match, use End with Yo-Yo Pro. This ends the current round and plays the draft on the actual first-place winner once. Spawn bots first for a full podium. The preview leaves the regular emote pool, the pass ledger and the Emotes shop alone.

[Concept](../concepts/yo-yo-pro.png) and [measured prop](measure.html). See the [decision](../../../docs/decisions/2026-12-18-yo-yo-pro.md).

## How it works

[Build](build.py) supplies the body choreography and developer button to [FlightTest](../flight_test.py). It uses the [Wind Me Up baker](../wind-me-up/build.py) for an 11-second native R15 clip at 30 samples per second. The left hand throws and catches. There are three downward throws with a full catch between each. Only the second cast includes a one-foot turn. After each return the pilot draws the elbow in, holds, then raises the wrist for a separate release. The last catch leads into a raised display pose.

[YoYoPro](YoYoPro.luau) builds the toy from 11 cylinders and 40 wedges, plus nine short cylinders for the flexible cord. The left hand triggers the throw, the spool carries its own velocity and the string can pull only when taut. The spinning axle takes up slack as the hand lifts. At a catch the spool stops, sits in the hand's local frame and stays there with the string wound in. The next downswing starts a fresh cast with velocity taken from the hand. No incoming spin or bounce transfers to that throw. The last catch stays in the palm. The cord bows with slack and bends away from the direction of travel. The solver is a visual approximation. It uses the body's actual hand velocity within the choreographed timing windows, plus an outward guide for the turn. Check the bent sections as well as the segment between the hand and axle. The swing is measured relative to the moving stage. Use that frame for the two fading streaks as well. The trail follows the actual spool positions. Check the full cord against the other visible body parts each frame. Attachments and beams stay in the winner's cast and leave with the stage.

## Before release

Review the [podium checks](../../../docs/playtests/2026-12-18-yo-yo-pro.md) and the motion with Alan. The sounds reuse the game's existing library. Verify phone views, larger accessories and different avatar proportions. After approval, register the clip, verify playback and wire the Free Stage 10 reward into the collection and shop preview. Leave developer shortcuts out of release builds.
