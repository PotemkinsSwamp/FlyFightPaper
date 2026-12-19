# Toybox Takeover polish | December 19, 2026

## Where

Local ThreeMaps FlightTest. One client and 11 bots, muted. Desktop 2177 by 871 and the iPhone 16 landscape simulator. All profile changes were disposable. No new assets, prices or rewards.

## Chase fit

The older length and wingspan fallback could give Plush 1.83 times the base footprint on slim builds. Measured [Rex and Plush](../../future/update-one/toybox-sizes.json) with the same 1280 by 720 ray grid, 72 degree field of view and four-pixel spacing as [skin_sizes.lua](../../tools/skin_sizes.lua). Measure on the client because the two trial shapes exist only there. Use the live shared Aircraft and SkinFit modules, a client WorldModel under ReplicatedStorage and the bound toyMeshes lookup in SkinShapes for mesh IDs. Skip the invisible lining. The world must have a parent to receive ray hits. Start from a build without the two new rows to compare the old sizes.

For each skin run six bodies with six wings at the default nose and tail, then five other noses and five other tails with standard wings. The solved footprint was within 1% of the base on these 192 samples, comparing reported screen percentages rounded to two decimal places. The full combinations use the usual multiplied adjustments. [ToyboxChecks](../../future/update-one/ToyboxChecks.luau) verifies 2,592 lookups and builds 72 mixed planes, with motion, fit, material, clear and collision flag checks. The user sees the fitted skin. Server hit shapes and flight are unchanged.

## Motion and art

- The approved material replacement used to remove Rex's easing function. Fix the replacement boundary in assets/bind.py and verify after binding. On the actual plane the preview cue left the jaw still through the wind-up, gave 25 closures and returned both joints to rest. Flew Rex with Snap Attack.
- The pass preview reuses the motion calculations on anchored parts. It does not join the list of in-flight pilots. The reveal for each set names and shows the matching trail. The premium reward and Looks show a black silhouette when locked. The locked prize contained no live 3D plane. The unlocked preview had an animated ear, an awakening signal and Loose Threads. A resize with a detail page open used to leave Rewards under the top bar. Repeated desktop to phone, Rewards, Premium 50 and both returns successfully after moving the header on resize.
- [Plush checks](../../future/update-one/cursed-plush/Checks.luau) on a disposable model with a test clock covered three defensive snaps, tongue, return, idle lick, heartbeat, damage seam and repair. Ignore the separate paw attachments when collecting facial joints. Exercised the live stuffing pool at full, 90%, 70%, 49%, 23% and zero health. One simulated second produced 0, 2, 6, 11, 19 and 0 tufts respectively. All cleared. Saw the bright wake in flight.
- Playmat covered 93 samples, with both wing layers on all 12 wing pieces and no leftovers after removal. Verified four moving layers on the flying plane with Rush Hour. Snap Attack and Loose Threads checks passed. One earlier Studio run failed to fetch the base nose_1 left paper mesh. The issue did not recur on fresh tests.

## Performance and limits

The busy test temporarily changed all 12 visible loadouts to Rex and Snap Attack on one client and triggered the wind-up. Initial baseline 15 FPS, then 12 and 14 in the two five-second windows. Peak sampled Studio memory rose by 19 MB. After staggering distant mesh work the repeat stayed at the 15 FPS baseline, with a sampled increase of 9 MB. These were different rounds and short samples. Neither proves 60 FPS or a device memory budget.

For a paired timing check, used 12 loaded Snap Attack effects with one close, three at 245 studs and four each at 460 and 850. Alternated the previous 50 ms far schedule and the new schedule in 30-frame blocks on the same client. At 30 simulated steps per second, time for all 12 steps averaged 4.80 vs 3.79 ms, median 1.61 vs 3.65 and 95th percentile 9.85 vs 4.94. The extra work on previously light frames reduced spikes. These numbers measure effect updates only.

Recheck foreground FPS, real phone and controller use, sustained memory and physical weapon and booster clearances on legal builds before release. The crowd was simulated locally.
