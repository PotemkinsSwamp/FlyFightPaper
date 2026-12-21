# Event Horizon

## Where it stands

Alan selected [option B](concept.png) for the Supernova achievement set. The [measured skin](measure.pdf) is a local ThreeMaps draft. [Gravity Breaker](../Achievements.luau) grants it to new and existing earners. A separate Gravity Well trail is still pending. See the [rear profile correction](../../../docs/decisions/2026-12-20-event-horizon.md) and [FlightTest checks](../../../docs/playtests/2026-12-20-event-horizon.md).

## Art and scale

- The [original](concept.png) controls the materials and shows the Gravity Well trail. Ignore its old core position. The revised centre is 10.43 from the nose, between the 8.415 midpoint and 13.80 fin roots. Its perspective is approximate. The rear view is for visibility.
- The [plan and profile](elevations.png) show the six raised crescents and low core. The [clearance sheet](sheet.png) shows resting and expanded ring diameters. The [piece cards](map.json) identify 17 elements in five groups. One marked element can include multiple faces. This count does not set a runtime part count.
- The [underside](underside.png) controls the lower print. Page four of the sheet overlays the fitted edges and the two measured starter wing mounts. Match the upper perimeter before laying out the print.

Read the starter template bounds from ThreeMaps at 1.10 scale. In the plane frame the nose and tail are at -8.415 and +8.415. The wing tips span -7.484138 to +7.484138. Measure height from the wing root at 1.067. Mount centres are at lateral positions +/-4.07, world-local height 0.4378 and fore-aft position 1.199 before moving the origin to the nose. These are reference attachment points. The [screen sizes](sizes.json) follow the method in tools/skin_sizes.lua using the assembled mesh set. Each body has six wing measurements, five nose factors and five tail factors. The normal weapon fitter samples the sloping underside. This draft keeps the original hit shapes.

## FlightTest

The [tail revision](../../../docs/decisions/2026-12-20-event-horizon.md) uses a smooth central fold and a curved return from 2.01 studs off centre. Each fin runs from 0.56 out to 0.788 at the centre of the flared base, reaching 1.70 at the raised tip. The conical lip tapers from 0.98 to 0.794 across. Roblox Metal and the shared atlas give a consistent finish without requiring locally resolved texture packs. Outer and inner spirals move together with a slight phase offset. The arc stays upright and the moving lights follow the disk.

Page one shows the proposed growth limits. A 4.80 diameter disk passes above the inner plates and stops 0.97 ahead of the fin roots. The sphere grows to 2.16 with its floor fixed. The pulse and rotating spiral run at rest. The first six folds light alternating wing plates. Seven charges the ring and nozzle. Eight swells the core and pulses the arc. A new life uses the server streak. TEST > Replay Event Horizon previews all eight without changing score. For the angle and proportions of the original, the fitted perspective has about 45 pixels of RMS error over seven anchors. Do not trace it as a plan view.

## Upper finish

[finish.py](finish.py) paints a star field, violet gas, reflective pearl curves and crests in local wing coordinates. The six crests are swept surfaces with submerged perimeters. Their streak lights are thin centre inlays so both pearl flanks remain visible on a fully charged plane. The fins flare into the rear shoulders and taper to a narrow edge.

The desk and flying models share the same six surface highlights. Each uses the small Glint.png texture and a curved Roblox Beam aligned with the fold. The engine scrolls each reflection. Speed rises with the streak. Include the beam texture and Spectrum.png when registering the approved set. The fixed Looks thumbnail is a temporary review crop.

## Checks

From the Update 1 checkout, run `python -B .claude/skills/concept-to-blender/sheet_tools.py map future/update-one/event-horizon/map.json` to verify the annotated reference counts. The output is in the sibling Vault/Supernova directory. Run `python -B future/update-one/event-horizon/check.py` to verify the closed mesh surfaces, measured bounds and moving clearances. [build.py](build.py) bakes a shared colour atlas and 12 native pieces in the sibling vault. Use its --studio flag with the active Studio executable to stage the review art before applying the [ThreeMaps binding](integrate.py). [Flight.luau](Flight.luau) handles the existing pilot, preview and cleanup paths. Replace local references with registered assets after approval.
