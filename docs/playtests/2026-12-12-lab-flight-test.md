# Science lab, December 12, 2026

## What changed
Alan asked for a more faithful build and two different clearances for the hamster route. See the [decision](../decisions/2026-12-12-science-lab-flight-test.md) and [measurements](../../future/science-lab/README.md).

## Checked
- The isolated build has 18,600 new parts and 320 existing flight pieces. Run `python -B future/science-lab/build.py` after closing the local test. The 273 checks include 12 launches, the overhead rings, all six vertical openings, bridges, three cart gaps, magnet, magnifier, tape, tunnel and underpass. The build checked 21,424 plane positions with no blocked boxes.
- Studio Play in ScienceLab-FlightTest.rbxlx, local place ID zero, no bots. The client received all 19,324 Arena descendants. The ordinary join and launch actions moved a starter plane from the south desk at (-170,109.8,900) to (-170,137.9,612.2) in the launch sample.
- Roblox measured the assembled heavy Mk II with wings 2 and slim with wings 4. Displayed both on the northwest bend with 24 studs between centers. Temporary display removed. Studio's GetPartsInPart found no obstructions in 21,420 checks against the room. Path rounding in the test changed the sample count by four.
- Separate guided simulation in Play using FlightRules.autopilot, turn speed, dive and velocity response with an oriented 31.2 by 10 by 24.5 box. Tested heavy Mk II with wings 2, heavy with wings 4 and tail 5, slim with wings 4, and the standard starter. Default nose, no equipment. Starting at Y195 above the cage, all four completed the dive, pullout and first fork at cruise and on brake at 60 steps per second, plus braked at 15. Largest deviation was 4.8 studs at cruise. All four also completed the horizontal loop at cruise, largest deviation 1.6. Scripted tracking tests do not measure manual control, camera comfort, boosts or two human pilots.
- Viewport 2177 by 812. Earlier client sample near 15 FPS with 60 physics steps per second. Later short desk sample near 62 FPS. No sustained 12-plane or phone performance result.

## Waiting on Alan
Try the dive, pullout and sight line around the first fork. Static layout only.
