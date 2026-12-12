# Science lab | isolated FlightTest

This is a future map, outside all live projects. The [approved sketch](../../.planning/second-map/layout/index.html) sets the layout and [flight plan](../../.planning/second-map/layout/flight-plan.svg) shows this trial. The planet cradle swings continuously. The hamster is stationary. Two existing updrafts and six speed pickups use the game's systems.

## Rebuild

Use a directory named science-lab containing the isolated FlyFightPaper checkout and a sibling FlightTest folder. Keep the unedited December 10 FlightTest.rbxlx in FlightTest. Close only the generated test, then run `python -B future/science-lab/build.py` from the checkout with Python and NumPy. The build checks all routes before exporting.

- Open FlightTest/ScienceLab-FlightTest.rbxlx in Studio. Keep Rojo disconnected. This is a solo local preview with sound muted and bots off. It omits unbaked cosmetic swatches so the editor doesn't try to create thousands of texture packs. The original test remains intact.
- FlightTest/ScienceLab/Arena.rbxmx is the separate script-free map asset. Keep it with map.json, LabFog.luau and LabEvents.luau. The build adds both shared modules to the disposable test only. The server calls its step from FlightService and the client starts its watch after Camera.start. Airway data comes from the tube geometry under Arena/Dry ice. That future work needs a map loader, desk and game settings, performance checks and Alan's approval. Importing the model alone would leave the old train collisions and pickup locations in effect.
- The archive does not need Tripo or Blender to run. All new geometry uses Roblox parts. Hangars, runway pieces, school chairs and fans are reused from the test.

## Current room

The two outside planets swing about 157 studs from rest, passing motion across the three center planets every 1.48 seconds. The server moves the collision spheres. Each client uses the same clock and pivots to swing the wires and paint.

The room measures 3,200 by 2,600 by 960. Worktops are at 176. The six launch counters are 600 by 228 and two side counters are 250 by 420. Gameplay desk markers remain per hangar. The folded runway tips wrap down the front. The 290 by 164 habitat bench has a 46-stud square cutout and a collar under the top. Two book crossings span the gaps between the fan islands and project benches.

The bottom 138 studs hold dry ice. Open fog allows one second without damage, then removes one seventh of maximum health per second. A full plane folds at eight seconds of continuous exposure. Leaving the fog or entering the tube stops damage and resets the timer without restoring health. The temporary limit lives in layout.py.

Four extra project benches straddle the pipes on steel legs. The [measured concept drawings](concepts/index.html) set the scale of the observatory, sunflower conservatory, waterworks and radio. Each has a separate native part builder in the lab directory. The first two face inward from the windows, the others from the fair display. The first map's Room 12 door, including the original surface maps, sits inside an oak casing on the west wall. It remains scenery. The wall displays use six squares from prints/posters.png on one shared texture.

The flat slate, periodic table and mist use the Roblox images in layout.py. The originals are in prints. The generated chart had incorrect cells. Its illustrated header sits above the 118 elements in chart.html, printed to chart.png. To change a print later, update its source and the corresponding image ID.

## Eruption trial

LabEvents starts a warning one second after the first plane reaches free flight. Four seconds later the crater throws 225 stones at 0.11 second intervals over about 25 seconds. Subsequent warnings are 82 seconds apart while flying. The speed multiplier is 1.55. Gravity scales by its square so the rocks still reach the same lanes. The server stops each meteor at its first solid contact or the fog surface. A sphere swept relative to the moving plane checks its individual collision parts, including the wings. An overlap check covers the beginning of the sweep. A hit immediately folds an unprotected plane. The tube interior, desk, launch and landing are exempt. Client effects reuse the clinker under the crater. The timing is for this test only.

## Measurements

The cage follows the second Tripo model, 280 by 125 at the base, with the top open. The old sketch had a deeper tray. The entrance is centered at X -450, Z 1000 in the rear bench gap. Turn toward the center of the lab on the way down. The cage has about 38 studs clear at the lip. The inner tube has 54 clear, Y 30 at the center, with the wall below the Y 138 fog line except at the mouths. The five other mouths face up at Y 146. The six risers meet the fog at Y 138. Frost behind the submerged plastic hides the room while the inner bands trace the turns. The underpasses are now in hazardous fog. Every climb has a 42-stud center radius. The loop corners have 140-stud radii except for two 118-stud bends around the southeast fork. The branch elbows have 126 and each fork gives a 106-stud turning radius in either direction.

Across all 36 body and wing fits, the broadest is the second heavy body with wings 2 at 31.10 studs, the narrowest the slim body with wings 4 at 12.66. Measured again on the assembled planes in Roblox. Two planes leave 10.24 studs to divide between walls and wingtips. The clearance tests use 32 by 12 by 28 and 13 by 8 by 20 boxes and exchange lanes at every sample. Mouths and vertical elbows are single file.

The volcano uses the second Tripo model. The cardboard base is 350 across. Fourteen horizontal sections define the tapered shell, with a ribbed base, overlapping newspaper, a recessed top, separate lava branches and an open east-west portal. The ruler and hose span from the north benches onto the volcano table.

- [North benches](north-measurements.md)
- [South benches and volcano corners](south-measurements.md)
- [Islands and room](island-measurements.md)
- [Carts and other exhibits](extras-measurements.md)
