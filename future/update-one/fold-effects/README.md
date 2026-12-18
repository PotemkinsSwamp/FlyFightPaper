# Fold effects in ThreeMaps

[Stuffing Burst reference](../concepts/stuffing-burst.png) | [Live checks](../../../docs/playtests/2026-12-17-stuffing-burst.md) | [Ownership and camera choice](../../../docs/decisions/2026-12-17-fold-effects.md)

## Try it

In ThreeMaps, ordinary opponents start with Jack in the Box. Dev > Bots > Bot folds cycles through Jack in the Box, Stuffing Burst and Classic, including future spawns. This leaves human choices unchanged. A normal enemy fold uses the attacker's setting. For a quick check, use Dev > Match > Fold cam (a bot folds you).

From the desk use Dev > Match > Test Jack in the Box or Test Stuffing Burst. This launches a plane and uses the existing server hit path. When the test is solo with bots disabled, one temporary opponent called Button appears and leaves after 16 seconds. The test button forces the attacking bot's effect for this one hit. Try a normal solo crash too. For an outgoing test use Dev > Bots > Spawn bots and Dev > Match > Fold a bot.

In the main menu, open Free Stage 35 or Premium Stage 45 in Flight Pass to equip an earned effect or go back to Classic. Jack takes priority once earned if the player has never made a selection. Explicit choices always take priority, including Classic. The new Looks binder is still a separate concept.

## Runtime budget

[FoldEffects.luau](FoldEffects.luau) reads equipped effect IDs after joining. A shared renderer starts once for each effect in use. A three-second grace absorbs respawns. A departing wearer cannot cancel an active animation. Release pooled parts and templates on exit or after the grace period and the last active instance. The Plush can still need its cotton on its own.

The manager batches one frame of fold requests. Local defeat comes first, followed by credited outgoing folds, then nearby events. A normal client gets one detailed slot and two reduced slots. Low quality uses two reduced slots. A background request that misses the budget uses a few shared paper shreds. A non-local event beyond 460 studs skips the special display. The inactive pool holds at most 244 props across effects and at most 72 of any one kind per effect. All limits are FlightTest tuning. Use [the checklist](../COSMETIC-CHECKLIST.md) for new effects.

## Repeat the load test

Use the local ThreeMaps place in Play with one starter plane at the desk and 11 bots. From this worktree run `python -B future/update-one/fold-effects/check.py`. Append `--jack` for Jack in the Box, optionally `--plush` to fit 12 Cursed Plush copies or `--low` to exercise reduced presentation limits without changing device settings. [The runner](check.py) reads the saved presentation code from the place and runs a temporary [client test](LoadCheck.luau) against that code. It never modifies the place, sends game actions or changes scores. The test instances are behind the camera. It exercises creation and movement costs, not screen fill. The 50 catalog stand-ins contain no art. For real gameplay counters, set the client workspace attribute MeasureFolds to true and read the Fx_ attributes on workspace.PlaneDeaths. Turn off the diagnostic flag afterward.

See [the measured results](../../../docs/playtests/2026-12-18-fold-load.md) and the [decision](../../../docs/decisions/2026-12-18-fold-budget.md).

Run `python -B future/update-one/fold-effects/check.py --walls` for [nine clearance fixtures](WallCheck.luau) with a starter plane at the desk. Tests use temporary local walls away from the match. The incoming hull can already be touching the building during its first 0.24 seconds. Loose paper and impact marks can cross a surface.

## Toy box impact timing

The painted panels use a private copy of the room's wood finish at toy scale. Remove it when the last wearer leaves. The base appears first and the flattened panels hold until 0.37 seconds. The side pair connects just before the front and back at 0.65. The lid locks at 0.785. The handle turns once from 0.92 to 1.48. After the bell the lid pops at 1.65 seconds. The box recoil drives the local camera via Deaths.foldKick. Reduced Shake suppresses that camera movement. Box motion, the wood and latch sounds and the short gold impact marks still play.

## Implementation

- [Jack.luau](Jack.luau) uses the [measured toy](../concepts/fold-effects/Jack.html). The folded pilot's visible hull shrinks between four hinged walls. A single crank revolution and bell cue precede the spring. The costume has a separate fit for each whole shape and one shared fit for paper prints. Normalize the larger horizontal dimension to 1.91 box widths. The Y fractions count up from the bottom and Z fractions count back from the tip. The rotating spring end tracks the ship. The hat rotates across the hull. Any new mount naming scheme must also pass the weapon exclusion check. The folded toy banks and drifts around an anchor selected once at impact. Check space for the flat cross, lid, crank and extended plane. Compare the forward angle with turns of about 15 degrees either way. Use the hit surface normals to move clear if rotating alone cannot work. In a tight enclosure the fallback is best effort. Return after 2.80 seconds. [Studio results](../../../docs/playtests/2026-12-18-jack.md).

- [install.py](install.py) adapts the offline build after the Plush and orbit steps. The server uses credited ownership and sends the result in the death event as well as on the defeated model. The normal paper hit is suppressed only for the final impact of a custom fold.
- [StuffingBurst.luau](StuffingBurst.luau) compresses the plane before releasing the approved tufts and Loose Threads buttons, stitched patches, wedge stars and striped cylinder cords. All pieces are solid geometry. Gravity, air resistance and arena sweeps animate the groups. The camera follows their average position until cleanup at 2.53 seconds. Only the contact samples hit the scenery. The loose pieces have no gameplay collisions. The pop and flutter reuse existing sounds. The renderer borrows props from the shared manager.
- [FlightPass.luau](../FlightPass.luau) stores the selection with the profile extensions. The [pass checks](../PassChecks.luau) run in a fresh ThreeMaps server before entering a match or enabling the unlocked account.
- The Fold Cam waits for client completion, with a 3.2-second failsafe. Classic keeps its usual delay. Do not advance the camera using only elapsed server time. Recheck multiple simultaneous folds and walls on a phone before release.
