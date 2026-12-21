# Event Horizon

## Where it stands

Alan selected [option B](concept.png) for the Supernova achievement set. This is a [measurement proposal](measure.pdf) awaiting review. No model, game changes, trail or upload in this step. The saved achievement keys and counts remain as defined in [Achievements](../Achievements.luau).

## Art and scale

- The [original](concept.png) controls the materials and shows the Gravity Well trail. Ignore its old core position. The revised centre is 10.43 from the nose, between the 8.415 midpoint and 13.80 fin roots. Its perspective is approximate. The rear view is for visibility.
- The [plan and profile](elevations.png) show the six raised crescents and low core. The [clearance sheet](sheet.png) shows resting and expanded ring diameters. The [piece cards](map.json) identify 17 elements in five groups. One marked element can include multiple faces. This count does not set a runtime part count.
- The [underside](underside.png) controls the lower print. Page four of the sheet overlays the fitted edges and the two measured starter wing mounts. Match the upper perimeter before laying out the print.

Read the starter template bounds from ThreeMaps at 1.10 scale. In the plane frame the nose and tail are at -8.415 and +8.415. The wing tips span -7.484138 to +7.484138. Measure height from the wing root at 1.067. Mount centres are at lateral positions +/-4.07, world-local height 0.4378 and fore-aft position 1.199 before moving the origin to the nose. These are reference attachment points. Test every loadout and chase footprint during the eventual build.

## Questions for review

Page one shows the proposed growth limits. A 4.80 diameter disk passes above the inner plates and stops 0.97 ahead of the fin roots. The 2.16 sphere would stay seated as it grows. Page five lists the proposed drawing corrections. Keep three mirrored pairs. Use the top placement and the side thickness. The sequence using six plates, the ring and the core is a proposal. Check mount contact, disk rotation clearance and fin roots in 3D after approval. For the angle and proportions of the original, the fitted perspective has about 45 pixels of RMS error over seven anchors. Do not trace it as a plan view.

## Checks

From the Update 1 checkout, run `python -B .claude/skills/concept-to-blender/sheet_tools.py map future/update-one/event-horizon/map.json` to verify the annotated reference counts. The output is in the sibling Vault/Supernova directory. No geometry has been tested.
