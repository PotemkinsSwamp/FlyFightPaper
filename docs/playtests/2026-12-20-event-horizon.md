# Event Horizon in ThreeMaps | December 20, 2026

## What was checked

In the muted local 12-plane game, equip [Event Horizon](../../future/update-one/event-horizon/README.md) on Loadout 1. Check the standard desk and chase cameras and orbit from the marked rear angle. Use TEST > Replay Event Horizon at the desk or in flight.

The first pass showed a broken centre stripe, parallel fins, an abrupt cylindrical outlet and a static ring between folds. The revised [rear and vortex](../decisions/2026-12-20-event-horizon.md) replace those features. Local SurfaceAppearance maps rendered gray, so the saved test uses the shared painted texture on native Metal. Reopened and inspected at 2177 x 871. The engine reported all twelve pieces loaded. At zero folds the disk changed orientation continuously and the light varied from about 0.18 to 1.05 over the sample. The maximum replay showed three pink and three cyan plates. The scorer stayed at zero. A credited bot fold lit the first plate during flight.

## Checks

- The closed surface check covered 5,312 triangles and 101 growth positions. The maximum ring leaves 0.97 stud to the roots in the reference frame.
- Measured the resting chase photo using the project camera, precise mesh queries and four-pixel sampling. All 36 body and wing pairings plus 60 single nose and tail variations were within 0.52% of the corresponding plain plane's sampled area at the fitted size. Combined nose and tail factors are estimates.
- 30 Looks, 24 trail and six weekly deal checks passed. The separate progression checks include Gravity Breaker on a disposable account. Only the first fold was tested through normal scoring. The full sequence used the local replay.
## Upper wing revision

The new [earlier upper finish](../../future/update-one/event-horizon/finish.py) passed the closed geometry and taper checks at 5,528 triangles. Rechecked all 96 camera samples on the revised skin. The existing fitted sizes kept the sampled area within 1% of the plain plane. Compared the sloped ridges, fin roots and centre highlights from above, at desk height and in a banked close-up. The first pass in the lab exposed a straight light stripe across the tail. The final Classroom City check showed the corrected join and six moving glints. The local replay lit all six centres and increased the speed of the reflections without changing the actual streak.

## Bare geometry review

Alan rejected the painted model. Inspect the [new unpainted shell](../../future/update-one/event-horizon/README.md#bare-geometry-review) with V and right-drag on Loadout 1, then TEST > Replay Event Horizon for ring clearance. The classroom lighting can give the gray material a warm cast.

The new build has a 3,344 triangle airframe and four movable lens parts, 5,804 triangles in total. The offline check found a closed, connected airframe with the six crescent and fin boundaries sharing vertices with the deck. A separate Blender check found eight intersections at the old nose cap during development and zero on the final rebuild. Retested under the normal FlightTest lighting. The saved model uses five neutral parts with empty texture references. No beams, surface appearances, emitters or lights were present. Both underwing weapons remain standard.

The local twelve-plane test verified the desk, front and rear angles, a credited bot fold and the full eight-step replay. Growth stayed on station 10.43, peaked at a 4.80 disk diameter and returned to 3.62. The actual streak stayed zero through the replay. The starter camera fit was recalculated with the rest of the 96 samples. For Standard Mk2 with Nose 2 the one-pixel sampling pass picked a further 0.4% correction. The final 96 samples were within 1% of the plain plane. The 60 revised Looks, trail and weekly deal checks passed, as did the isolated progression checks. Studio logged a texture pack rate limit on the final launch. Event Horizon has no texture pack and all five meshes loaded.

The shape review stayed local until Alan accepted the geometry. No phone check, Gravity Well or live pre-beta sync in this pass.

## Metallic finish

The [new finish](../../future/update-one/event-horizon/README.md#metallic-finish) passed the expanded triangle and normal comparison against all five gray pieces. Roblox approved the model. Read back the five mesh IDs and dimensions and checked that the model contained no scripts. The [registry](../../future/update-one/assets/registry.json) holds the model revision, owner, child meshes and source fingerprint. The texture remains a local draft.

Checked the first material pass in Science Lab, then the polished version in a muted 12-plane Classroom City match at 2177 x 871. Verified the desk, rear quarter, underside and chase views. All five parts loaded from registered mesh IDs, shared the local colour sheet and were noncolliding. Six light strips appeared in the eight-fold replay with zero real streak credit. A subsequent credited bot fold in flight showed exactly one strip. The model returned to the desk at rest.

The 60 revised Looks, trail and weekly deal checks and the progression checks passed. The saved place rebuilt identically, with only the Event Horizon script and template changed from the prior checkpoint. The live pre-beta gameplay and server configurations are ahead of the pinned comparison. Defer a live rebase to its own task.

## Moving finish and streak test

Alloy.png is now approved, registered and bound in the reopened 12-plane test. Five parts loaded the approved image without failures or local file references. Inspected the surface at different phases, at full charge, and in flight. Over a full cycle at rest a light moved between 0.93 and 2.08 studs from the centre and reached 1.03 studs above it in the reference frame.

[Orbit checks](../../future/update-one/OrbitChecks.luau) passed on the parked plane. The TEST button started the sequence and J skipped to full then restored the real streak. In flight with one credited fold, J reached 4.80 diameter and six lit ridges and returned to one lit ridge at 3.72. The real fold counter stayed at one. The server progression checks and 60 shop, trail and weekly deal checks passed.

The saved export passed the static asset checks, comparison with the pinned input and repeat build. The full checkpoint against newer pre-beta sources remains blocked by unrelated script, test and configuration changes. No pre-beta changes were imported in this pass.

## Gravity Well and Singularity

Played muted ThreeMaps with 12 planes. In the first chase view the cloud hid the fuselage. Retested in the Lab at 1633 by 751 after lowering the wake and adjusting the plume density with viewing angle. Compared the side, chase, ring and crash views and opened the three Looks tabs. The thumbnails use temporary renders. The Looks trail preview uses translucent parts for the nebula.

During the in-flight dev replay the farthest planet moved from 40.6 studs out to zero by 1.41 seconds. The first crest passed 6, 24 and 36 studs by 1.83, 2.54 and 3.05 seconds. [Wake checks](../../future/update-one/event-horizon/WakeChecks.luau) exercised the actual client modules with a disposable model. Starting charged, crossing eight, scoring nine, re-emission, a different skin and collision flags passed. An eight-fold run against live opponents remains untested.

A bot applied Singularity to the test plane. The collapse darkened the view before impact, flashed near 1.49 seconds and released the grade and prop group with the completion flag set by 2.86 seconds. Checked the selected effect in the binder. The 60 Looks, trail and deal checks, progression and [signature tests](../../future/update-one/looks/SignatureChecks.luau) passed, including trail-only, previous unlocks, rejoin and choosing Classic. The saved file passed asset checks and a repeat build against the pinned source. The separate newer pre-beta inputs still differ.

## December 21 plume review

Checked the rear and side views in muted 12-plane ThreeMaps at 1920 by 768. Corrected inward-facing gas layers on the first run. Compared the tightened plume with the wider build. Retested in Science Lab during the eruption, including the ringed planet at the pilot's exhaust. The replay showed the returning wave and planets exiting again. The native objects loaded all eight image and mesh references. A two-second launch sample averaged 95 FPS, too short for a steady match performance claim.

[Wake checks](../../future/update-one/event-horizon/WakeChecks.luau) passed for distinct bodies, no line or timed particle effects, visible plume faces in both directions, equal preview density, the recall, outgoing rings, standalone use and no repeated burst at nine. The saved ThreeMaps file matched its starting bytes after substituting only Gravity Well. Its pre-existing non-script layout already differed from the last reviewed baseline and has not been certified here.

## December 21 combo check

In muted ThreeMaps with 12 planes, two marked bot folds about 0.21 seconds apart triggered the real combo award. The disk reached 4.80, the farthest planet returned to the nozzle by 1.41 seconds, and the first wave reached 16.7 studs by 2.24 seconds. The actual streak stayed at two and the disk returned to 3.83 by 3.98 seconds. Checked the moon in chase, side and Looks views at 1920 by 768.

[Wake checks](../../future/update-one/event-horizon/WakeChecks.luau) passed for stream-in, combo overlap, simultaneous eighth fold, normal charge, standalone trail and the four bodies. Asset checks passed. The only differences from the file opened for this change were the skin, trail, Looks hint and server combo signal.

## December 21 Looks pictures

Rebuilt the [strip](../../future/update-one/event-horizon/README.md#looks-prints) twice with identical output. Roblox approved the single free image under the project owner. After reopening the same muted ThreeMaps, checked each selected picture in its actual tab at 1920 by 768. Each loaded at the expected offset, inside its paper, with the correct label and live preview. Scrolling all collections confirmed 50 skin, 40 trail and 14 fold pictures loaded. Four older skins needed a second pass. The wake checks passed. No client errors were logged. No device simulation in this pass.

The saved asset check found all registered images, meshes, audio and animations with no local content paths. The only changed scripts were HangarCustomize and the two removed temporary picture functions in EventHorizon and GravityWell. The full pre-beta comparison still flags 87 differences including the file layout. Compared with the same test on the saved input before this art change, the list is identical. No refresh or publication was attempted.
