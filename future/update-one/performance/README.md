# FlightTest rendering

## Current renderer

The [final pre-beta merge](../assets/PARITY.md#december-21-baseline) replaces the earlier Visibility, CrystalAura, PixelGrains and Distant substitutions in the shared trails. The older files below are inputs to the previous rehearsal. Keep the baseline's own distance and crowd rules. Every extra trail gets the visibility check after history capture. The rotating redraw budget is for effects that can move with their carrier between draws. The new effects still run at full cadence in view. The hangar marks hidden warmup models Still. Paper Shredder and Event Horizon honor that flag too.

Science Lab keeps fountain timing and positional sound independent of visible bubble, cap and spray work. The lab skips that drawing outside the camera bounds and while parked. Snow Day uses the same shared motion batch for falling ice and chips, preserving the final size exactly and retiring the highlight normally. Server damage, warning times, weather density and aiming are unchanged. See [live checks](../../../docs/playtests/2026-12-21-beta-rendering.md).

[Runtime research and next measurements](RESEARCH.md) covers Windows memory, idle Studio, map storage and the active eruption.

[Flight results and limits](../../../docs/playtests/2026-12-19-shredder.md#object-isolation). Use only the existing ThreeMaps local file. The [asset checkpoint](../assets/README.md) applies [tune.py](tune.py) to the place after the Shredder integration. No changes to the beta project or to hit detection.

## Room animation clock

[VisualClock.luau](VisualClock.luau) is installed by the offline binder in the replicated Trial folder. Only client decoration callbacks register. PreRender runs the cosmetic updates and opens one pose window. PreSimulation applies the current poses and keeps seated joints from being overwritten between displays. The clock passes accumulated time once after a hitch. Flight, shooting, collision, hit timing and camera movement are outside this clock.

Students, the gerbil, the mechanic, the parked chest, pickup motion and landing rings have a 60 Hz ceiling. Runway lights keep their 20 Hz rate. The clock offsets new jobs, handles self-disconnects and retires the prior chest when the player leaves a desk. The gerbil leaves the scene on the first city update. Do not suspend that first cleanup. Pickup visuals share a batch and retain the server ready time.

Use [CheckClock.luau](CheckClock.luau) in a local Studio Edit command. Replace its CLOCK_BODY comment with VisualClock minus the local Run service declaration to use the synthetic signals. Keep the real production module unchanged. See [room timing and launch results](../../../docs/playtests/2026-12-20-room-timing.md) for the separate worker trial and the limits of the comparison.

## Player camera

[Chase measurements](../../../docs/playtests/2026-12-20-chase.md) use [CheckChase.luau](CheckChase.luau) immediately after Launch in the same local muted match as CheckRoster. Run three calm and three peak eruption flights. Check 12 seconds in FLYING, the full roster throughout and rock counts. Keep the opening six seconds for comparison with older runs. Record any folded or incomplete sample separately. The camera replay is for diagnosis only.

- [AshMotion.luau](AshMotion.luau) shares each group's path and rotation and batches positions, colors and opacity using [EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh#BatchSetValues). An independent smoke lobe may skip motion only when its complete stretched radius plus one stud is behind the camera. Clear its opacity once and restore on the first visible frame. No camera culling in VR, distant held poses or previews. Keep the fire strip's transparent boundary row and all cherry blossom layers.
- [RibbonMotion.luau](RibbonMotion.luau) reuses the four Spirit Wake layers' mesh indices. The seam shares a vertex but needs both texture coordinates.
- [FlightMarkers.luau](FlightMarkers.luau) shares screen projections within the frame and leaves training cards out of arrows. The binder invalidates gun groups on mount or trigger preference changes. Keep aim, lead, occlusion and team rules unchanged.

## Reusing visible effects

The [trail and combat retest](../../../docs/playtests/2026-12-19-shredder.md#mythical-trail-and-combat-retest) covers the earlier changes. The binder applies each change to the local export only.

- [PixelGrains.luau](PixelGrains.luau) indexes the grains by birth within their one-second life. Reuse the original tint and dimensions until a slot changes birth, stride or scale. Hide slots that disappear from the sample. Previews keep their own direct drawing path.
- [CrystalAura.luau](CrystalAura.luau) uses the same attachment for two layers only when their centers coincide. Keep each layer's rotation, opacity and width. The crystal carrier stays stationary while the attachments follow the world path. Batch the moving chips. [tune.py](tune.py) also reuses repeated wave calculations for Spirit Wake.
- Flying rocks keep both active emitters. Detach the impact emitter during movement, return it to the same core for all 32 sparks and restore it on early cleanup. Staging still uses the full model and its original pivot. The server owns flight, collision and shattering.
- Use a pooled point for positional audio only when the themed geometry is ready and the ordinary shot has no other visible duties. Keep the normal fallback, eraser smoke, paperclip glints and spectral equipment on their part path. Both paths share the same shot cap, clock, near-miss checks and aim.
- A local two-worker timing experiment was slower than computing 140 rock poses directly. Keep the direct loop. No extra worker scripts in the export.

## Meteor movement and trail poses

[Clinker.luau](Clinker.luau) creates one anchored core and a matching unanchored, noncolliding BasaltShell held with a WeldConstraint. Clone the entire template so each joint references its own parts. Move only the core with BulkMoveTo. Roblox retains the scaled offset and rotation. A failed shell import still uses the complete original model via PivotTo. Leave all fire and smoke emitters attached to the full-sized core. A smaller carrier would change their distribution.

[CheckRocks.luau](CheckRocks.luau) checks mesh vertices, joint ownership and the pose after moving each core. Its original comparison uses the multi-part prop. Compare to the last two-part implementation separately by moving identical models along identical paths, with only the unjoined pair sending both transforms. Inspect a live eruption through several reuses, including shattering and the final impact. Check each visible shell against the original scaled offset on every frame.

[Distant.luau](Distant.luau) builds each fixed sample color, opacity and width once. The position still follows the current flight path each frame. [tune.py](tune.py) batches the UFO cow and rings in the world and preserves direct poses for previews. [Results](../../../docs/playtests/2026-12-19-shredder.md#eruption-cpu-check).

## Runtime

- [clinker.py](clinker.py) reads the ten rigid panels in the original Eruption kit and packs their outward normals and colors into one shell. The asset registry holds the approved mesh. Recheck its center before replacing the kit. Keep the core separate for light and emitters.
- [Clinker.luau](Clinker.luau) prepares that shell once per lab setup. While unavailable the original model still works. Pooled meteors retain their scale, spin and flight. Move the cores and shells in one call.
- [Visibility.luau](Visibility.luau) keeps recording flight history when the whole previous and current trail are out of sight. Test the last drawn ash separately because distant ash already redraws at 20 Hz. Never cull a visible section or a preview. Keep the transparent boundary row live.
- Ordinary shot and pencil positions are submitted in batches. Themed shots still update immediately. No change to expiry, aim, damage, near misses or physics.

## Projectile drawing

The ThreeMaps binder changes the local FireShot and CombatEffects modules. The shared pre-beta sources and the server projectile simulation stay untouched.

- [ShotBatch.luau](ShotBatch.luau) collects transforms for noncolliding parts and parks fully hidden shots. Keep the ordinary carrier moving for sound and built-in effects. Retain the same global 160-fleck limit per frame. Each theme and color has its own emitter list. An emitter can serve one fleck per frame and its color never changes. Trim excess after two demand windows so live particles have time to finish.
- [ShotMotion.luau](ShotMotion.luau) sizes rigid parts on their first visible pose. The twisting petal, shard roll, wisp flex, flickering flame, pixel gaps and timed laser rings still follow the original equations. Advance path effects even for a parked mesh.
- [ShotBursts.luau](ShotBursts.luau) batches sparks, puffs made of parts and fragments separately. Keep birth time and expiry for hidden parts. Recompute on their first visible frame. The camera check includes a margin around the complete effect and is disabled in VR.
- [compare_shots.py](compare_shots.py) builds a local Studio check using the installed export and the earlier unbatched source plus its existing spare-part behavior. It prints the combined Luau without writing the place. Run the output in a local Studio client at the desk after the timed match. [CheckShots.luau](CheckShots.luau) controls time and randomness, checks placements and emitting positions, and then alternates the order of the old and revised 144-shot workloads. Exclude those synthetic frames from match results. Stop if the earlier source no longer matches the comparison fixture.

## Repeat the checks

Use the Studio client at the desk in a disposable local Play session. Never install the checks as game scripts.

1. In Science Lab, prepend the bound LabEvents source from the start of prepareShell up to the visuals function to [CheckRocks.luau](CheckRocks.luau). Run as one snippet. It checks every original corner and color against the Roblox asset, then alternates which of two groups moves first for 48 paired frames after warmup. The groups are out of view, so only compare movement time.
2. Run [CheckTrails.luau](CheckTrails.luau) from a stationary camera. Read each row as trail, pass, median and 95th percentile microseconds, skipped poses. The two front passes require zero skips, including the first frame after turning. Both rear passes must skip after the tail clears.
3. Trigger the live eruption and fly through a full lobby. Repeat in Snow Day during a blizzard. Record camera direction, number of active meteors, focus and traffic. Do not combine the podium, desk or background Studio with flight.

## Distant opponents

[Distant.luau](Distant.luau) samples the real wake in world space. The full set parks outside the live scene only for other pilots. Switch down at 2.1 pixels per stud and back at 2.45 to prevent flicker. Measure from the nearest side of the padded flight history and never switch inside 150 studs of that bound. Keep close, local, preview and VR draws intact. The UFO still uses the original rings and cow. The other five use compact effects with the same colors, sampled path and timing. Pixel Burst keeps the original native dust. All spawned objects leave with the trail.

[CheckDistance.luau](CheckDistance.luau) runs in a local Studio client. The camera must be stationary. It drives all six effects between near, behind, distant and near again, checks near cadence, shared redraws, visibility recovery and cleanup. It times trail callbacks, not the work of rendering the whole scene.

## Eruption and Mythical checks

[Nearby.luau](Nearby.luau) groups rocks by horizontal position for up to 80 ms. Each bucket includes all adjacent cells in launch order. The filter accounts for the maximum displacement of a projectile, plane and rock before calling the same exact contact code. A turn of 120 degrees, a long tick or a large search area falls back to the full list. [StageStones.luau](StageStones.luau) prepares detached stones during the quarter second before launch. The server clock still decides when they appear. [ZoneArcs.luau](ZoneArcs.luau) moves visible groups of confetti and checks the old and current positions before skipping.

[CrystalAura.luau](CrystalAura.luau) keeps the close mist, paired colors and cross-shaped stars. Far away it combines subpixel rows and dots, adjusting opacity or area. Pixel Burst does the same for the smallest cubes. The distant Phantom meshes still move every frame, with at most 40 ms between shape changes when the curve scarcely moves. Native emitters and trail history continue off camera. No distance grouping for the local pilot, previews or VR.

1. [CheckNearby.luau](CheckNearby.luau) compares filtered and exhaustive traces. In a local Studio server snippet start with empty Events, Lab = Events and Burst tables. Prepend LabEvents from the WARN declaration through pattern, set vent to (0,464.5,0), then include Nearby and the HazardBurst cross and trace functions. Compare first hit, time and possible wing contacts.
2. Run [CheckRoster.luau](CheckRoster.luau) in the existing local ThreeMaps Edit session before Play. Set DevMute and play normally on Lab with eleven bots. Verify each of the six pairs twice in Planes, plus rendered shapes in Appearance. After Stop run the same snippet again to restore. Never save or bind with the test roster installed.
3. Run [CheckFrames.luau](CheckFrames.luau) from the client in a focused busy camera with the eruption active. Read the returned samples in _G.labFrameCheck. Check the active window independently. A background frame cap invalidates an FPS comparison. The test requires a separate normal flight pass.
4. Run [CheckMemory.luau](CheckMemory.luau) from the client before the first eruption. Inspect _G.battleMemory after both events. The engine counters cover Studio. The command's gcinfo values describe its own execution environment and cannot measure allocations of all scripts. Compare with Studio Edit once Play has stopped.
