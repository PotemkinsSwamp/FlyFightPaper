# Yo-Yo Pro

In ThreeMaps FlightTest, spawn bots for a full podium and use Dev > Match > End with Yo-Yo Pro. Both runners perform the routine once so you can compare sides. First place keeps the usual selection. The spotlight order starts third about a second before second. The regular emote pool, pass ledger and Emotes shop stay unchanged.

[Original concept](../concepts/yo-yo-pro.png) and [measured prop](measure.html). See the [decision](../../../docs/decisions/2026-12-18-yo-yo-pro.md).

## How it works

[Build](build.py) supplies the choreography and developer button to [FlightTest](../flight_test.py). The [Wind Me Up baker](../wind-me-up/build.py) samples one 13-second routine at 30 frames per second. Reflecting the joint rotations and swapping the limbs produces the other clip. Second uses the right hand, third the left. The throw stays on the outside of the podium.

[YoYoPro](YoYoPro.luau) builds the pink star toy from 11 cylinders and 40 wedges, plus nine cylinders for the flexible cord. The toy responds to the wrist, keeps momentum while unwinding and reels in on the tug. Each return ends with a full stop in the palm. The cord bends with slack and checks for intersections with the body. Test against short and tall pilots because the camera gives each outside hand limited room.

After the first drop and a short forward pass, the runner looks up around 3.1 seconds, checks the winner, hunches and looks down. The remaining throws are quiet drops. No streak, spin around the body, sound cue or camera change.

## Before release

Review the [podium checks](../../../docs/playtests/2026-12-18-yo-yo-pro.md) and the motion with Alan. Verify phone views and large accessories. Both clips now play from [uploaded assets](../assets/registry.json). Wire the Free Stage 10 reward into the runner-up collection and shop preview. Leave developer shortcuts out of release builds.
