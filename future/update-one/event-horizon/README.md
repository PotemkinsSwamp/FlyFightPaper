# Event Horizon

## Where it stands

Alan selected [option B](concept.png) for the Supernova achievement set. The [measured skin](measure.pdf) uses the approved Roblox geometry and colour sheet in ThreeMaps. [Gravity Breaker](../Achievements.luau) grants it to new and existing earners. Starbreaker now unlocks Gravity Well. Gravity Breaker also includes the [Singularity fold](../fold-effects/README.md#singularity). See the [rear profile correction](../../../docs/decisions/2026-12-20-event-horizon.md) and [FlightTest checks](../../../docs/playtests/2026-12-20-event-horizon.md).

## Art and scale

- The [original](concept.png) controls the materials and shows the Gravity Well trail. Ignore its old core position. The revised centre is 10.43 from the nose, between the 8.415 midpoint and 13.80 fin roots. Its perspective is approximate. The rear view is for visibility.
- The [plan and profile](elevations.png) show the six raised crescents and low core. The [clearance sheet](sheet.png) shows resting and expanded ring diameters. The [piece cards](map.json) identify 17 elements in five groups. One marked element can include multiple faces. This count does not set a runtime part count.
- The [underside](underside.png) controls the lower print. Page four of the sheet overlays the fitted edges and the two measured starter wing mounts. Match the upper perimeter before laying out the print.

Read the starter template bounds from ThreeMaps at 1.10 scale. In the plane frame the nose and tail are at -8.415 and +8.415. The wing tips span -7.484138 to +7.484138. Measure height from the wing root at 1.067. Mount centres are at lateral positions +/-4.07, world-local height 0.4378 and fore-aft position 1.199 before moving the origin to the nose. These are reference attachment points. The [screen sizes](sizes.json) follow the method in tools/skin_sizes.lua using the assembled mesh set. Each body has six wing measurements, five nose factors and five tail factors. The normal weapon fitter samples the sloping underside. This draft keeps the original hit shapes.

## FlightTest

Try Loadout 1 in the existing muted ThreeMaps place. Use TEST > Orbit camera or V and drag with the right mouse button to check the shape. TEST > Test 8-fold streak or J starts a 12-second visual replay. The button is also under TEST > Looks. Press again while charging to jump to eight, or at maximum to end early. The real server streak is restored. A change to real credit interrupts the preview.

## Bare geometry review

[build.py](build.py) joins the wing surfaces, twin nose folds, curved shoulders, six raised crescents, swept tail fins and recessed exhaust into a single closed airframe. Each crest and fin shares the corresponding boundary with the wing. The orb, arc and two parts of the rotating disk are independent. The mid-gray shape review established the reference positions and normals. The largest ring still leaves 0.97 stud before the fins.

## Metallic finish

All five parts use the [registered model](../assets/registry.json) with a new layout for the surface colours. [finish.py](finish.py) assigns the bevel, raised pearl surfaces, fin faces, upper and lower wings, central folds, collar, lens, rings and core to separate regions of one 1024 square sheet. Faint veins and sparse points stay on the darker wing surfaces. Narrow highlights follow the real folds.

[Flight.luau](Flight.luau) uses native Metal with the registered Alloy.png on the airframe and luminous materials on the rings. Each of the first six streak credits picks out the centre of one pearl ridge. The halo accelerates with the rotating disk, which grows from 3.62 to 4.80 studs in the reference frame. All pieces remain visual only. The baker also outputs the roughness and metallic maps for a future finish comparison. Those maps are not in this preview.

## Moving finish

The existing Chrome shine and Holographic glint slide over the top and underside using the Rare skin motion rules. Two lights spiral in from the disk edge, pass over the arch and spill back out in different phases. The arch turns about the centre of the sphere. The clock speeds up with charge. All guide points are relative to the core, so banking cannot pull them into a long trail. Outside 145 studs the finer layers and lights switch off and ring motion updates more slowly.

## Gravity Well

[Gravity Well](GravityWell.luau) follows the plane's last 41 studs of flight. A pale moon has rotating crater marks, Saturn carries its own tilted rings, the small red rock has an orbiting moon and the largest globe is a striped gas giant. Saturn and Jupiter reuse the classroom assets. The moon uses native stone parts. A continuous purple plume follows one downward path from every angle. Its soft lengths overlap and bend along the flight line in both Looks and the world. Only the section right by the camera fades. See [plume checks](WakeChecks.luau).

Event Horizon awakens on the first combo award of each chain (two folds in the same life less than six seconds apart) or when the streak reaches eight. The server uses the existing combo award. A third fold does not start another combo. A 3.5-second visual surge protects a wave already in progress. Charge then follows the actual streak again. Equipping a skin with an old award does not replay it.

Paired with Gravity Well, either trigger recalls the planets. They spiral back from their current positions, disappear in a short pinch of light, then three crests run along the flight path. New planets start at the nozzle. Other skins keep the ordinary trail. Press J twice during flight in the local dev account to go straight to the recall. Scores and unlocks do not change.

## Looks prints

[HorizonArt.png](HorizonArt.png) contains the three full-bleed drawings. [Prints](prints.cjs) places the existing menu dart in front of the Singularity vortex and a sliver of the vortex over its nose. The [shared packer](../looks/pack.cjs) applies the paper edges and creases. With the [Looks dependencies](../looks/README.md#card-art), run `node future/update-one/event-horizon/prints.cjs` from the repository root to rebuild [HorizonPrints.png](HorizonPrints.png). Only the final strip goes to Roblox. The [installer](integrate.py) checks that file against the registered image and assigns all three crops.

## Checks

Run `python -B future/update-one/event-horizon/check.py` to verify closed edges, surface joins, the taper and lens clearance. The build writes to the sibling Vault/Supernova directory. The geometry check compares all triangles and normals with the approved gray model and verifies the registered GLB. The [binding](integrate.py) checks the rebuilt colour sheet against the registered image and uses only Roblox IDs. Run [OrbitChecks](../OrbitChecks.luau) on the parked test account with the dev menu closed to exercise the light path, lens motion, slide and streak controls.
