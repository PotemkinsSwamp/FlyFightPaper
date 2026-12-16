# Slower meteor arcs in ThreeMaps FlightTest

## What was checked

In the existing local place, on a solo lab round with bots off, started a test eruption. Inspected 1,079 unbroken server trajectories from that eruption, including 23 that struck scenery before reaching their crest. Mean flight time was 6.87 seconds, mean descending time 5.10 seconds, longest flight 8.90 seconds. The remaining rock was used to check shattering.

One sample had 125 airborne meteors, 94 descending and 46 past the previous 4.5-second contact window. Every active stop slot in that sample still referred to the correct rock. A controlled Pencil shot intercepted a real falling meteor 8.36 seconds after launch. The server ended its original path and the client reported six fragments. The [contact suite](../../future/science-lab/HazardBurst.spec.luau) passed including the new late and crest tests.

The desk view was reviewed in Play. A brief local Studio sample during the eruption ran around 27 FPS. A full lobby, handhelds and human aiming remain unverified. No changes to the main game.
