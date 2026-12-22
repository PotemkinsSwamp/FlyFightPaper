# Science lab | isolated FlightTest

This is a future map, outside all live projects. The [approved sketch](../../.planning/second-map/layout/index.html) sets the layout and [flight plan](../../.planning/second-map/layout/flight-plan.svg) shows this trial. The planet cradle swings continuously. The [class hamster](../../docs/decisions/2026-12-13-class-pet.md) rests, runs the tunnels and grabs passing planes. Two existing updrafts and twenty speed pickups use the game's systems.

## Discoveries

[WeatherAwards](../../docs/decisions/2026-12-15-weather-awards.md) reads the LabEvents and Blizzard clocks in the combined rehearsal. Only pilots continuously flying from the start through the final tick qualify. See the [December 21 checks](../../docs/playtests/2026-12-15-weather-awards.md#continuous-flight). Icefall keeps a trigger until the cluster breaks. HazardBurst reports the final hit and LabGerbil reports the catch. All four feed the active player's existing milestone queue. Run [the controlled checks](../../docs/playtests/2026-12-15-weather-awards.md) before changing the clocks or room lifecycle.

## Shattering

In ThreeMaps FlightTest [all classes contribute damage](../../docs/decisions/2026-12-15-weather-damage.md). The Precision Paperclip passes through and cannot contribute or finish a break. Try one Stubby Crayon hit or accumulate the same damage with the Paper Pellet Gun and Thumbtack Shooter. See the [mixed-hit tests](../../docs/playtests/2026-12-15-weather-damage.md). Choose Maps > Science Lab, then Maps > Test eruption. The normal warning still runs. For Snow Day, fly toward the pond within the giant's throwing lane and intercept a snowball after release. The Maps shortcut only affects a local developer in an active lab match.

[Fixed damage rules](../../docs/decisions/2026-12-15-weather-pieces.md) and [Play checks](../../docs/playtests/2026-12-15-weather-pieces.md). The three-map build in rotation.py calls weather_burst.py. LabEvents and GiantSwat consume their original airborne object. HazardBurst.luau handles moving intersections, the six shared arcs, server contact and local art. Its companion HazardBurst.spec.luau runs on the Play server at the desk in an active lab or snow round. Keep the same desk and map epoch during a run.

## Rebuild

Use a directory named science-lab containing the isolated FlyFightPaper checkout and a sibling FlightTest folder. Keep the unedited December 10 FlightTest.rbxlx in FlightTest. Close only the generated test, then run `python -B future/science-lab/build.py` from the checkout with Python, NumPy, Pillow and Node 24 or newer with zlib.zstdCompressSync. The build checks all routes before exporting.

- Open FlightTest/ScienceLab-FlightTest.rbxlx in Studio. Keep Rojo disconnected. This is a solo local preview with sound muted and bots off. It omits unbaked cosmetic swatches so the editor doesn't try to create thousands of texture packs. The original test remains intact.
- FlightTest/ScienceLab/Arena.rbxmx is the separate script-free map asset. Keep it with map.json, LabFog.luau, LabEvents.luau, LabGerbil.luau, LabRoute.luau, LabMotion.luau, LabPrints.luau, LabCloud.luau, LabWarning.luau, LabSound.luau, LabPilot.luau, stationery.png and LabHamster.rbxmx. The build adds the shared modules and articulated pet to the disposable test only. The server calls its step from FlightService and the client starts its watch after Camera.start. The generated RoundRuntime sets the LabStart attribute on Arena at the start of each round and clears it at the finish. Airway data comes from the tube geometry under Arena/Dry ice. The loader below is for local testing. Public integration still needs streaming, performance checks and Alan's approval. Importing the model alone would leave the old train collisions and pickup locations in effect.
- The archive does not need Tripo or Blender to run. All new geometry uses Roblox parts. Hangars, runway pieces, school chairs and fans are reused from the test.

## Three-map rehearsal

[December 19 sync](../../docs/decisions/2026-12-19-pre-beta-sync.md). Keep refresh.py's December 15 archive and the matching Update 1 input unchanged. After the vault overlays, rotation.py calls prebeta.py on the assembled three-map tree. It reads two pinned revisions from the main checkout, combines edits to shared scripts and checks expected overlaps before writing. Change BETA deliberately for a future sync and review changes to the merge rules, especially DeskHangar and the two pilot card modules. HangarBoards.rbxmx contains the three script-free pre-beta board props captured from First Fold. The player shells keep their back edge and grow to 95 studs. Keep the four smaller service hangars untouched in each room.

Use the Update 1 approved asset step after staging. Test the pass and perks before joining on the normal level account. Then compare two identical builds wearing different skins, the workshop after a room transfer, and the desk vote. See [the sync playtest](../../docs/playtests/2026-12-19-pre-beta-sync.md).

Open FlightTest/ThreeMaps-FlightTest.rbxlx with Rojo disconnected. Use Play and join normally. The lobby chooses the opening room and mode. Each new vote pairs each of the three modes with a different map. A repeat destination skips travel. This separate Studio trial does not change the beta or settle the Snow Day release date. See [the decision](../../docs/decisions/2026-12-15-three-maps.md).

Run `python -B future/science-lab/rehearse.py --stage --three` from this checkout. It builds both room intermediates, applies the Update 1 vault, fits Snow Day and stages ThreeMaps-FlightTest.building. Keep the backup in update-one/Vault/ThreeMaps.rollback.gz. Verify the room and source checks, close only the local trial, replace the same ThreeMaps-FlightTest.rbxlx while unlocked and reopen it. Do not attach Rojo. See [Play results](../../docs/playtests/2026-12-15-first-fold-refresh.md).

ActiveRoom is the vote result. ActiveMap names one of two physical layouts for the existing flight services. Classroom City and Snow Day share the corrected tape opening and two repositioned pond boats. The snowman and ice collision parts are stored outside the room between winter rounds. The client preloads the winter surfaces once and parks them and the heaters outside Workspace while the other maps run. LabDesk.luau uses the eruption clock and the existing seated arm solver. Fold reactions and launches have priority.

RoomCurtain.luau controls the camera and reduced-motion dissolve. WeatherTrip.luau handles the [in-room change](../../docs/decisions/2026-12-15-weather-shift.md). Four vent jets hide the winter swap. In reverse the snow surfaces sink, glisten and fade on staggered timers with runoff and mist. MapRotation.luau preserves the pilots for this same-room change.

Courtyard.luau follows the active pilots' planes through the real windows. The two room origins differ by a half turn and a shift of (-4400, 0, -4300) studs. Match the sky and sun at the bank, hide the north school wing and remove the lab's distant lawn from the shot. The lab facade replaces the wing. The schoolyard covers the lawn. Keep the foreground, playground equipment, trees and any snow caps together in one camera model. Move it by the same transform as the camera at the room change. RoomCurtain passes the winter flag for either direction. Use the actual glass transparency and larger destination objects behind the window until the real room takes over. Restore the originals, sky, clock, latitude, glass and camera when the flight ends. See [courtyard checks](../../docs/playtests/2026-12-19-courtyard.md).

The combined Studio trial keeps both rooms loaded. MapRotation moves the city toys, ducts, tubes, rug and smaller scenery in batches during the outdoor shot. The large containers alternate with empty shells so the original pieces remain direct children. The train stays with the outgoing room until the swap. Keep both sides of a partial transfer recoverable. The three-map build in desk_vote.py also spreads pilot replacement over server frames and keeps surface finishes on returning parts. See the [six-route checks](../../docs/playtests/2026-12-19-staged-room-transfers.md). Retest the transfer and memory budget with streaming on before shipping. The local setting in rotation.py must stay confined to the three-map test.

In the local three-map trial press Play and use Maps beside Dev. MapShortcuts.luau shows the active room and the two destinations. In an active Studio match, a developer's selection goes straight to the same transition as the lobby. It keeps the mode, closes the old round without a final reward and starts a fresh one at the destination. The current room, unknown names and requests during a trip do nothing. Regular round endings still use the winners and vote.

## Desk intermission

Use Maps > Test vote during an active Studio match for the [desk ballot](../../docs/decisions/2026-12-15-desk-ballot.md). It ends the test match without a final reward and opens the ordinary ballot directly. To see the return under the winners and the report card, use the usual Dev end-match control instead. The map shortcuts still bypass both winners and voting.

DeskRounds.luau returns pilots to their assigned desks ten seconds into the ceremony. The server blocks early flight, paid refolds and replacement during voting. The original match service controls eligibility, totals, ties and the winning mode. Each card names the room paired with that mode. Voting lasts 20 seconds. The three-second winning banner precedes any room change. On a repeat map the round starts immediately after the banner.

DeskBallot.luau animates the illustrated line. Click, tap or use 1, 2 or 3. The cards retract after voting. Hide, Vote now and Change vote leave the timer running. The closed ticket keeps the chosen map and mode. On narrow screens Menu moves out of the way. Ready to fly queues the usual launch once the next round and camera are ready. Cancel launch or opening the mechanic or another menu clears the queue. A pilot who does nothing stays at the desk.

The `--three` build of rotation.py applies desk_vote.py only to this local trial. The saved ThreeMaps rehearsal uses the approved DeskBallot image from the Update 1 registry. Only an unbound local draft needs `./future/science-lab/ballot_cache.ps1`. The sheet is sampled at 1024 pixels wide. DeskChecks.luau checks parked planes, the slate, art and label fit on server and client during a full vote. See [original checks](../../docs/playtests/2026-12-15-desk-ballot.md) and the [desktop and phone review](../../docs/playtests/2026-12-19-desk-vote.md).

Run RoomChecks.luau on the server before joining. After desks load, run the function in RotationChecks.luau on both sides with Lab, Town or Snow as the expected room. These checks assume a full roster. The trial includes both layouts in memory, so measure on a phone before release.

## Two-room rehearsal

For the two-room intermediate only, use `python -B future/science-lab/rehearse.py --stage`. Without --stage it also installs that older rehearsal when closed. Use the three-room command above for everyday testing.

refresh.py uses December 10 only for local Studio service scaffolding. [The baseline decision](../../docs/decisions/2026-12-15-first-fold-refresh.md) sets the cutoff. The source archive in D:/FlyFightPaper and five checked local art exports under update-one/Vault/FirstFold-2019 are required. Never silently fall back to the latest branch. The three-room builder runs finishes.py on the lab, heater and snowman. The lab ceiling and six lights use the same client treatments as the town. Snow Day uses the same town and surface packs.

For a later refresh, verify the published time and pin its matching source in refresh.py and the Update 1 build.py. Compare code.json from the Studio source containers with the pinned files. Review any differences before allowing an exception. Use Studio serialization for the children of Arena without pilots, the CityRug and RoomLookOld pair, FlyFightPaper.Assets, the Lighting children and the MaterialService variants. Convert the five binary exports to XML with the local Lune reader in Vault/PlaceReader. Keep the originals private. Check baked texture packs and collision references, exclude session state, verify lighting properties against the server, then update ART and the fitted geometry tests for any changes. The working project and cloud place are read only.

Play joins the server directly. The server assigns an opening room and mode. RoomBallot.luau pairs each mode with a room for the whole vote. Both rooms must appear, and the entire slate changes each round. The existing mode vote owns eligibility, changes of mind, ties and totals. The winner determines the room as well. RoomCurtain.luau covers room switches during countdown. A repeat room keeps pilots in place. A changed room seats everyone at a new desk.

MapRotation.luau and MapSettings.luau change the room and update existing references to its settings in place. Both rooms stay in memory in this test. presentation.py places all three winners on the existing west worktop in front of the chalkboard. The hangars and desk stay in place. The lab uses four, three and two books. Classroom City and the shop preview keep their original stacks. First stands 70 studs forward of the two runners-up, with 162 studs from the centerline to each side stack. Before the reveal the lab camera fits the visible outfits, leg lengths and actual stack heights, including the forward offset. The camera aims at the middle of first place's body. Accessories affect clearance only. Magician pulls back, tilts up and returns on the lift clock. Book Kicker moves closer before contact. Skeet Shoot widens through both throws. All other shots keep their base view until an emote takes the lens. See the [camera checks](../../docs/playtests/2026-12-14-lab-lanes.md#camera-motion). FlightWindow.luau restarts the motion sample with each takeoff and credits up to a quarter second of repeated position readings. TrialPullbacks and TrialPullbackAt on the pilot model record server corrections and seconds from takeoff for diagnosis. This applies only to the combined trial.

LabSound.luau plays cues for the crater, nearby impacts, cradle, towers, powder and pet with the existing effect volume. LabPilot.luau reuses the game's steering, chooses hazards within reaction range and checks a way back out before a short dive. A lost target is estimated from the last sighting. The lab uses its own flight grid, control zones, voting lanes, fan columns, pickups and hidden paper signs. Run RoomChecks.luau on the combined Play server before joining. Restart Play after command checks so there is only one simulation.

## Science fair lanes

lanes.py defines the fly-through geometry and pickup positions together. Six lower boosts sit in the volcano, under the ruler, inside the magnet and rubber arch, and through the magnifier and tape roll. Four straw and craft-stick bridges connect the long benches to the exhibit tables. Two upper runs along X and two cross runs along Z contain ten hanging science mobiles. Follow the reels, pencils and atomic orbits around the room. The larger openings use larger bolt art. The normal speed bonus and timer apply.

Airspace Control in the lab draws both circles at their scoring heights. The first classroom still uses the original surface projection. See [the approved materials](concepts/classroom-materials.html) for the greenhouse and radio and [the Play checks](../../docs/playtests/2026-12-14-lab-lanes.md) for the trials.

## Current room

The two outside planets swing about 157 studs from rest, passing motion across the three center planets every 1.48 seconds. The server moves the collision spheres. Each client uses the same clock and pivots to swing the wires and paint.

The room measures 3,200 by 2,600 by 960. Worktops are at 176. The six launch counters are 600 by 228 and two side counters are 250 by 420. Gameplay desk markers remain per hangar. The folded runway tips wrap down the front. The 290 by 164 habitat bench has a 46-stud square cutout and a collar under the top. Two book crossings span the gaps between the fan islands and project benches.

The bottom 138 studs hold dry ice. Open fog allows one second without damage, then removes one seventh of maximum health per second. A full plane folds at eight seconds of continuous exposure. Leaving the fog or entering the tube stops damage and resets the timer without restoring health. The temporary limit lives in layout.py.

Four extra project benches straddle the pipes on steel legs. The [measured concept drawings](concepts/index.html) set the scale of the observatory, sunflower conservatory, waterworks and radio. Each has a separate native part builder in the lab directory. The first two face inward from the windows, the others from the fair display. Room 14 reuses the first map's door behind an editable plaque. It remains scenery. The ceiling displays use suspended models with overhead anchors. Desk kits stay clear of sinks, hangars and runways. The observatory deck has one exposed face per side. The wall displays use six squares from prints/posters.png on one shared texture.

The flat slate, periodic table and mist use the Roblox images in layout.py. The originals are in prints. The generated chart had incorrect cells. Its illustrated header sits above the 118 elements in chart.html, printed to chart.png. To change a print later, update its source and the corresponding image ID.

## Classroom artwork

Room 14 follows the [decoration decision](../../docs/decisions/2026-12-14-lab-decor.md). The local FlightTest/Room14-Decor directory has the concept gallery and the Play comparisons. The [playtest](../../docs/playtests/2026-12-14-lab-decor.md) describes the checks.

The 1020-square prints/stationery.png has five columns of 204-pixel tiles. These are the first eighteen elements in order, layers for the eruption warning, a paper plane and a gold star. The current butterfly case uses native parts built by decor.py. Its bodies and pins exist in Edit and on the server. The mineral feet touch the inner sill. The builder checks support and pin penetration. The editable source is prints/stationery.cjs. To redraw, use Node with @resvg/resvg-js and the Windows Comic Sans bold font. Only changes to the drawings require that step.

The builder packs the sheet as compressed data under LabPrints. LabEvents starts it locally. One shared EditableImage feeds the SurfaceGui cutouts, even on streaming back in. Detailed artwork appears in Play. In Edit the elements have fallback letters. Before release, use a normal approved image asset instead of shipping the test packing and check mobile memory.

## Class hamster

Start a match. The pet rests next to the wheel for 30 seconds. It dives through the cage floor and moves along the exported airway curves. It gets back at 2:30, 5:00 and 7:30 elapsed, with another 30 seconds at home each time. A shuffled itinerary visits all five upward-facing ports in eight minutes. Three watches last a minute and two are nine-second peeks. The order and short stops change each round. At each fork it must take a forward-facing curve. The creature scans with its head and looks toward passing pilots.

The cage is safe. In a level stretch of tunnel or while peeking, the first unprotected plane approaching within 52 studs and in clear view can draw a grab. The animal predicts 0.39 seconds of motion up to 39 studs, commits once and strikes after 0.39 seconds. The closing window lasts 0.15 seconds. A swept test against a 13-stud radius around the predicted point prevents skipping over the paw between frames. The gerbil takes 2.3 seconds between attempts. It cannot reach through solid barriers. A catch uses the normal collision fold. A fast pass or a turn after the windup can escape. The pet's body is visual. Only the grab folds a plane. Timing, reach and the two short stops are trial choices.

- hamster.py makes a script-free model of 113 native parts with 28 Motor6D joints. LabMotion.luau poses them in Play. The four feet have independent steps. At a stop all four paws rest on the far rim with their toes curled over it.
- The lab builder adds a cosmetic contact check to the local copy of CombatService. A paper hit makes the hamster scowl, flatten its ears and shake its head. Repeated hits within 2.6 seconds add alternating paw swipes at rest or perched. In the tunnels it keeps running. The clear cage barrier can register a tap in line with the hamster, with solid props still blocking it. Reactions never cause damage or change the route, cooldown or scoring.
- LabRoute.luau builds connected paths from the same center lines used for fog safety. LabGerbil.luau shares the server clock and committed swat with the clients. LabEvents.luau starts the animal and passes the live flight step to it.
- [Local checks](../../docs/playtests/2026-12-13-class-pet.md). Run PetChecks.luau only in an isolated local Studio server before joining. The test module stays outside the place.

## Powder cover

The extinguisher stands beside the volcano on its northwest corner. The star beaker occupies the safety cart beside the goggles. The powder extends 800 studs along X, 350 vertically and 550 along Z from its center. At full size it passes the magnet without touching the hangars. The bank holds full strength for 30 seconds and fades over 12 more. The extinguisher can be triggered again 75 seconds from activation. Five lights show progress. A segment test through the oval suppresses tags, markers and outlines. The room remains visible inside. The denser floor fog and clear tubes are unchanged. Run WeatherChecks.luau on the local server before joining, then restart Play.
## Tower gushes and eruption trial

The green beaker sits on the south bench beside the battery, across the lab from the blue flask. Its previous spot beside the test tubes now holds the magnet and its speed pickup. The beaker first bursts at 12 seconds and repeats every 31 seconds. The flask starts at 24 seconds and repeats every 37 seconds.

Small bubbles rise continuously. Over the six seconds before a gush the level climbs and the boil accelerates. A pale foam cap spreads across the mouth in the last second. The buildup is safe. Only the 2.65-second jet can hit a plane. Its spray and swept contact volume use the same clock and lip position. Crossing the main column costs a third of OriginalHealth, once per gush. A survivor gets full Lift and an upward push for 0.62 seconds. Loose droplets are decorative.

The eight-minute round has two eruptions. The folding notice counts down at 0:56 and 4:56 on the shared clock. Rocks launch from 1:00 to 2:00 and 5:00 to 6:00 at 18 per second, 1,080 per eruption. The last rocks finish their arcs before cleanup. Two in three follow lower paths. Times follow the match even if nobody is flying. See the [announcement plan](../../docs/plan/SECOND-MAP-PLAN.md).

The server stops each meteor at its first solid contact or the fog surface. A sphere swept relative to the moving plane checks individual collision parts, including the wings. An overlap check covers the beginning of the sweep. A hit folds an unprotected plane. The tube interior, desk, launch and landing are exempt. Client effects reuse the clinker under the crater. [The slower descent](../../docs/decisions/2026-12-15-meteor-arcs.md) starts at full launch speed and eases to 34% of the arc speed by the crest. The render, bot avoidance, direct contact and heavy intercept share LabEvents.arcTime. Scenery sweeps use its inverse to convert the first obstruction into a stop time. The 9.5-second flight window plus impact cleanup, prediction and safety margin require 202 rolling slots. See [the timing checks](../../docs/playtests/2026-12-15-meteor-arcs.md).

## Measurements

The cage follows the second Tripo model, 280 by 125 at the base, with the top open. The old sketch had a deeper tray. The entrance is centered at X -450, Z 1000 in the rear bench gap. Turn toward the center of the lab on the way down. The cage has about 38 studs clear at the lip. The inner tube has 54 clear, Y 30 at the center, with the wall below the Y 138 fog line except at the mouths. The five other mouths face up at Y 146. The six risers meet the fog at Y 138. Frost behind the submerged plastic hides the room while the inner bands trace the turns. The underpasses are now in hazardous fog. Every climb has a 42-stud center radius. The loop corners have 140-stud radii except for the 96-stud northwest bend and two 118-stud bends around the southeast fork. Both volcano branch elbows have radius 126. Each fork gives a 106-stud turning radius in either direction.

The [revised tube map](tube-openings.svg) faces the chalkboard. Alan's #2 is at X -1300, Z -600, near the skeleton on the window side. These map numbers differ from the pathfinder's internal order. Use the physical coordinates to identify a mouth.

Across all 36 body and wing fits, the broadest is the second heavy body with wings 2 at 31.10 studs, the narrowest the slim body with wings 4 at 12.66. Measured again on the assembled planes in Roblox. Two planes leave 10.24 studs to divide between walls and wingtips. The clearance tests use 32 by 12 by 28 and 13 by 8 by 20 boxes and exchange lanes at every sample. Mouths and vertical elbows are single file.

The volcano uses the second Tripo model. The cardboard base is 350 across. Fourteen horizontal sections define the tapered shell, with a ribbed base, overlapping newspaper, a recessed top, separate lava branches and an open east-west portal. The ruler and hose span from the north benches onto the volcano table.

- [North benches](north-measurements.md)
- [South benches and volcano corners](south-measurements.md)
- [Islands and room](island-measurements.md)
- [Carts and other exhibits](extras-measurements.md)
