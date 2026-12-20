# FlightTest performance research

19 December 2026 | Update 1 | Existing local ThreeMaps only

**Follow-up.** The [fresh Studio and paired runs](../../../docs/playtests/2026-12-19-shredder.md#fresh-studio-and-matched-eruptions) supersede the streaming status below. The final binder now restores pre-beta streaming settings. The parked room remains replicated.

**Investigate the editor's idle footprint and the game's frame cost separately.** At 60 FPS the whole frame has 16.67 ms. The [full Mythical match](../../../docs/playtests/2026-12-19-shredder.md#distant-trail-comparison) averaged about 30.7 ms per frame after the distance pass. Removing a few MB of idle objects might help memory without recovering any of those missing 14 ms.

## What occupied the machine with Play stopped?

The process hosting ThreeMaps had been running since December 16 at 7:40 pm Eastern. This is the age of the process, not proof the same map was open continuously. The Windows readings below belong to that process alone. The [Windows working set](https://learn.microsoft.com/en-us/windows/win32/memory/working-set) measures pages currently resident in physical memory. Private committed memory is a different counter. Adding them would double-count memory.

| Observation | Reading | Interpretation |
| --- | --- | --- |
| Windows, Edit, samples every 10 s for 120 s | Working set 6,868.2 to 6,878.8 MiB, range 6,853.9 to 6,878.8 | About 6.7 GiB resident. A high baseline warrants a cold comparison. |
| Same Windows samples | Private bytes 10,599.8 to 10,632.8 MiB | Commit rose 33 MiB. This is not another 10 GiB of physical RAM. |
| Separate Studio Edit sample, every 5 s for 60 s | LuaHeap 3,040.3 to 3,078.5 to 3,004.0 MB, 66,728 instances throughout | Both growth and release with no match. The editor, tooling and plugins still run. |
| Earlier full-roster Play sample | Particle memory about 22 to 25 to 22 MB across eruptions | The particle category returned close to baseline. This does not capture all CPU, GPU, script or instance costs. |

The Studio and Windows samples were sequential. The observer itself runs in Studio for the second check. These are samples, not proof of a leak or proof against one. Roblox's [memory guide](https://create.roblox.com/docs/studio/optimization/memory-usage) includes engine scripts in LuaHeap. Compare PlaceMemory and PlaceScriptMemory, then retained objects across heap snapshots. Do not add category totals or treat a command interpreter's gcinfo value as all game scripts. The earlier [script checks](../../../docs/playtests/2026-12-19-shredder.md#script-memory-follow-up) and these Edit readings can both be true.

## Map residency

The saved 227,466,810-byte XML contains 63,372 serialized items. The following counts exclude each named root. These are object counts, not memory estimates. Counts in nested rows overlap.

| Location while the lab is active | Descendants | Physical parts including meshes |
| --- | ---: | ---: |
| Workspace / Arena | 30,161 | 28,445 |
| Within Arena / Clear tubes | 6,700 | 5,926 |
| Within Arena / Volcano | 1,407 | 1,407 |
| ReplicatedStorage / MapShelf / Town | 26,941 | 19,402 |
| ReplicatedStorage / MapShelf / Winter | 601 | 538 |

The third room reuses the town with a winter layer. There are two large room collections. The stored map is offstage, so do not count its parts as active draw calls. The shelf still reaches players. At the time of the initial investigation both the saved file and Edit had StreamingEnabled off. Roblox [streams Workspace content](https://create.roblox.com/docs/workspace/streaming) and excludes ReplicatedStorage. Flipping streaming on by itself cannot remove the parked town from the player's copy.

[ServerStorage](https://create.roblox.com/docs/reference/engine/classes/ServerStorage) is the candidate for the bulk of the inactive room. The editor and server would still hold the room. A client would avoid receiving it until needed. Moving it wholesale would break current assumptions. MapRotation transfers models in batches. TownLines, Courtyard, RewardScene and LegendaryTrailEffects read the shelf directly. Identify the exact window scenery, preview references, flight paths and landmarks those clients need. Keep a small shared set and prepare the next room during the vote only once the destination is known. Compare transfer cost, readiness and memory for late joiners, both lab directions and the snow transition. Check the next classroom through the windows before the camera crosses. Test the longest sightline and fastest flight for pop-in before considering Workspace streaming.

## Where the eruption spends time

Keep the original collision clock, hit checks and visible meteor count. [Previous work](README.md) reduced each rock to a core and shell. The current server chooses 1,080 rocks across 60 seconds. At the configured rates, each live core emits 33 fire particles and 13 cinders per second. If 120 cores are emitting at once, that is 5,520 new particles per second. Using the midpoint of each lifetime interval gives roughly 1,990 simultaneously alive tail particles in steady state, before impacts and the central fountain. This is a budget estimate, not a measured live count. The observed model count also includes fading impacts.

Roblox's [particle guidance](https://create.roblox.com/docs/effects/particle-emitters) explains why translucent layers drawn over one another can cost time even if their memory stays flat. Measure central smoke, core tails, impact sparks and projectile effects separately. In matched trials suppress emission only for the group being measured and wait out its longest lifetime before sampling. A transparency-only test may leave the CPU work running.

| System | What the code keeps | First test with a safe fallback |
| --- | --- | --- |
| FireShot / EffectSpares | Up to 160 ember emitters per eligible look, with a separate shared budget of 160 specks per frame. The part pool already trims spare parts. It does not own the per-look emitter tables. | Count active, idle and visible separately per theme. Test reclaiming long-idle emitters after their last particle expires. Preserve separate colors. Check for a first-volley hitch. |
| LabEvents | Completed meteors leave Workspace, then a local stash holds them for reuse. Each has a shell, core and three emitters. | Measure stash size after cooldown and after a map switch. Compare keeping the peak pool with gradually releasing excess between eruptions and preparing it again before the next wave. |
| Distant opponents | Full art parks offstage to return instantly at close range. This saves per-frame work while retaining resources. | Check unparented instances after repeated folds and map changes. Each removed trail must release both versions. Compare the same pilot before and after repeated approach and departure. |
| Mythical projectiles | Projectile visuals can include a core, shell, multiple followers, sparks and impact props. | Start with the cost of repeated size and transform writes and effects outside the camera. Keep every visible projectile and its path, hit outcome, sound and near-miss cues. |

The strongest remaining lead is concurrent combat. The [earlier flight results](../../../docs/playtests/2026-12-19-shredder.md#distant-trail-comparison) showed a benefit from detaching shot art, but some runs still missed 60. The same twelve pilots need a paired no-eruption baseline before attributing the rest to the volcano.

## Next controlled run

1. **Get a cold baseline.** Protect unsaved work first. Compare a fresh Studio process with no loaded place, the same file in Edit before Play, first Play, Stop after settling and repeated Play/Stop. Use one existing file and the same editor layout. Track process ID, private bytes, working set, Studio tags and object counts for five minutes per state. If the unloaded baseline grows, profile the editor and plugins separately. If the post-Stop floor climbs each cycle, inspect which objects are retained. No plugins were disabled in this study.
2. **Separate workload from camera.** Run eruption on and off crossed with ordinary and Mythical weapons. Hold the room, mode, pilot builds, firing schedule, trails, quality, camera, resolution and time interval constant. In a diagnostic run replay a fixed shot pattern. Then repeat actual fights. Alternate test order, warm assets, collect at least three 40-second captures per condition and follow each with a cooldown. Include one camera aimed at the vent, one toward the windows and one real flight. Record median, 95th and 99th percentile frame times, counts above 20 and 33.3 ms, server steps and concurrent effects. Report variation between runs.
3. **Find time and allocations.** Use the [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) allocation view, compare CPU and allocation flame graphs from the same windows, and examine slow frames. Match [engine labels](https://create.roblox.com/docs/performance-optimization/microprofiler/tag-table) for dynamic parts, 3D overlays, rendering and garbage collection. Time FireShot.place, ember, flash cleanup, trail sampling and LabEvents separately. Timers can overlap. Never sum a parent and its child times.
4. **Find retention.** Use [Scene Analysis](https://create.roblox.com/docs/performance-optimization/scene-analysis) on client and server separately for script memory, unparented instances, composition and draw calls. Take [Luau heap snapshots](https://create.roblox.com/docs/studio/optimization/memory-usage) before the first wave, after cooldown and after three identical cycles at the same desk. Compare references that keep growing across equivalent low points. A bounded reusable pool and a continuing leak require different fixes.
5. **Verify the result.** Use [real hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware) for client cost. A Studio local test hosts both sides. Compare foreground runs and the same graphics settings. The [December Studio update](https://devforum.roblox.com/t/studio-updates-better-studio-performance-and-new-mcp-capabilities/5035671) describes when agent-driven background rendering stays fast. We still observed a 15 FPS cap in some sessions. Check actual cadence and discard affected runs. Keep the project's steady-60 goal and side-by-side visual checks. No automatic quality reductions or universal part limits.

This research pass used existing playtest evidence, read-only Studio and Windows measurements, saved source inspection and the linked documentation. No new match, plugin change, project setting, published place or gameplay edit was required.
