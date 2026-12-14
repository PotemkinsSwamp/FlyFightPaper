# Lab worktop, cover and flight samples

## What Alan reported
A few seconds after launch the camera sometimes jumped back three or four times, then settled. The powder needed to reach past the magnet with readable space inside. Alan wanted winners on an existing surface. See the [decision](../decisions/2026-12-14-lab-worktop.md).

## What changed
- The star beaker moved onto the goggles cart and the extinguisher moved alongside the crater. A first placement crossed the books supporting the ruler. Moving 25 studs toward the crater cleared the books.
- The [trial](../../future/science-lab/README.md) now uses the neutral worktop in front of the chalkboard. Removed the temporary platform and ordinary stacks. Kept the prop for Book Kicker.
- The local flight service now resets previous position and correction history when takeoff hands control to the pilot. It measures displacement from the last changed position with limited credit for a repeated reading. The velocity, turn and climb checks retain their previous limits.

## Checks
- Used collision checks on both exhibits, ray checks for their support and the measured worktop width. Checked 16 hangars, the magnet and a point beyond it. Also checked visibility along all three axes, duration, refill, a hidden pilot, clear tube and the floor haze. During the powder burst the camera at the magnet could see the nearby exhibits with zero visible pilot tags and outlines. Scanned 22,004 clearance samples and 304 corridors.
- Simulated a half-second legal dive with a stale reading halfway through. The old timing rejected it. The revised check accepted it, rejected an excessive step and excessive velocity, and capped extra credit after a long gap.
- Measured camera and body travel separately across a throw and a runway launch on the combined local server. The throw's first 590 flight frames had no backward movement. The runway sample had no backward movement of the plane and under one stud of camera pullback in the first 816 frames. Neither recorded a server correction. A later forced view of the cloud was excluded from flight measurements.

- Checked the winners at 2177 by 812. Widened the view after a tall winner reached the top of the shot. One Studio run reported Roblox's intermittent built-in ChatScript startup message.

## Open
The original intermittent jump was not reproduced. The delayed sample was a controlled case, not a recording of Alan's flight. If it happens again, inspect the current pilot model for the trial correction count and the time since launch before stopping Play.
