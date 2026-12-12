# Science lab | isolated FlightTest

This is a future map, outside all live projects. The [approved sketch](../../.planning/second-map/layout/index.html) sets the layout and [flight plan](../../.planning/second-map/layout/flight-plan.svg) shows this trial. No new game scripts, fog, moving hamster, swinging planets, or interactive exhibits. Two existing updrafts and six speed pickups use the game's systems.

## Rebuild

Use a directory named science-lab containing the isolated FlyFightPaper checkout and a sibling FlightTest folder. Keep the unedited December 10 FlightTest.rbxlx in FlightTest. Close only the generated test, then run `python -B future/science-lab/build.py` from the checkout with Python and NumPy. The build checks all routes before exporting.

- Open FlightTest/ScienceLab-FlightTest.rbxlx in Studio. Keep Rojo disconnected. This is a solo local preview with sound muted and bots off. It omits unbaked cosmetic swatches so the editor doesn't try to create thousands of texture packs. The original test remains intact.
- FlightTest/ScienceLab/Arena.rbxmx is the separate script-free map asset. Its sibling map.json records the settings for a future integration. Keep them together. That future work needs a map loader, desk and game settings, performance checks and Alan's approval. Importing the model alone would leave the old train collisions and pickup locations in effect.
- The archive does not need Tripo or Blender to run. All new geometry uses Roblox parts. Hangars, runway pieces, school chairs and fans are reused from the test.

## Measurements

The cage follows the second Tripo model, 280 by 125 at the base, with the top open. The old sketch had a deeper tray. The entrance is centered at X -450, Z 950 in the rear bench gap. Turn toward the center of the lab on the way down. The cage has about 38 studs clear at the lip. The inner tube has 54 clear, Y 30 at the center, with the wall below the planned Y 60 fog line except at the mouths. The five other mouths face up. Every climb has a 42-stud center radius. The loop corners have 140-stud radii except for two 118-stud bends around the southeast fork. The branch elbows have 126 and each fork gives a 106-stud turning radius in either direction.

Across all 36 body and wing fits, the broadest is the second heavy body with wings 2 at 31.10 studs, the narrowest the slim body with wings 4 at 12.66. Measured again on the assembled planes in Roblox. Two planes leave 10.24 studs to divide between walls and wingtips. The clearance tests use 32 by 12 by 28 and 13 by 8 by 20 boxes and exchange lanes at every sample. Mouths and vertical elbows are single file.

The volcano uses the second Tripo model. The cardboard base is 350 across. Fourteen horizontal sections define the tapered shell, with a ribbed base, overlapping newspaper, a recessed top, separate lava branches and an open east-west portal. The ruler and hose span from the north benches onto the volcano table.

- [North benches](north-measurements.md)
- [South benches and volcano corners](south-measurements.md)
- [Islands and room](island-measurements.md)
- [Carts and other exhibits](extras-measurements.md)
