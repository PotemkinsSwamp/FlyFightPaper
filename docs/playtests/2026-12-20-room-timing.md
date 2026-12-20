# Room animation timing | December 20, 2026

## Where

Local ThreeMaps FlightTest, muted, Studio client at 2177 by 871, quality 21 and streaming on. Other sessions continued as requested. The [previous flight test](2026-12-20-chase.md) used the same six-launch protocol. This is [Studio testing](https://create.roblox.com/docs/studio/testing-modes). MapRotation requires Studio and place ID zero. The local export has no Roblox Player destination. No cloud changes.

## Checks

- Before the change, one instrumented 12-second eruption recorded 292 displayed frames, 1,085 simulation callbacks for each of RoomLife and LabGerbil, and 15,184 hangar callbacks. These rates can differ between sessions. After the change two 15-second flights ran 719 and 530 full pose updates for 745 and 530 frames. The engine itself issued one simulation callback per frame in those flights, so the change in total counts cannot all be credited to the scheduler.
- The [clock checks](../../future/update-one/performance/README.md#room-animation-clock) covered high refresh, 60 FPS, multiple simulation ticks per frame, a 300 ms hitch, staggering and disconnects. The tests used four and five simulation steps per frame at 30 and 24 FPS. Full poses ran only 30 and 24 times respectively in one second. Needed joint corrections still ran between frames.
- Compared Dragon billows and Phantom ribbons on individual [Luau workers](https://create.roblox.com/docs/scripting/multithreading) against the direct path using the same curves, real editable mesh updates and result samples. The test timed computation, scheduling and synchronized writes. No GPU or live combat timing is inferred from it. A repeat with reused history had 14 mismatched samples. Repeated after warming every worker and its reference with the same 86 frames. Reversed workload order and measured 80 frames per count. No late, missing or mismatched results in the warmed comparison.

| Detailed mesh effects | Serial median / 95th, ms | Workers median / 95th, ms | Samples in two live flights |
| --- | --- | --- | ---: |
| 1 | 0.794 / 1.176 | 1.468 / 1.882 | 266 |
| 2 | 1.298 / 1.791 | 1.610 / 2.455 | 27 |
| 3 | 2.035 / 2.667 | 1.839 / 2.444 | 0 |
| 4 | 2.513 / 3.401 | 1.839 / 2.421 | 0 |

The counts are attached close Dragon and Phantom trail hosts, not all trail types. The four-worker case is a stress scenario. The saved version keeps serial updates. No measurement actors or timers remained for the launch series.

## Result

Each of the six valid free-for-all samples kept the six Mythical pairs twice, checked every second. All twelve were airborne together in every sample. All ended in flight. Captured the end of each flight and compared to the earlier views. The aircraft travelled about 1,272 studs in each 12-second window.

| Run | FPS | 95th ms | Render CPU ms | GPU ms | Draws | Triangles | Shadow draws | Flying | Meteors | Peak Studio MB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Calm 1 | 48.47 | 28.59 | 13.28 | 3.23 | 1480 | 881353 | 100 | 11.54 | 0 | 5816 |
| Calm 2 | 55.91 | 30.17 | 11.23 | 3.13 | 1234 | 779033 | 78 | 12 | 0 | 5853 |
| Calm 3 | 42.19 | 32.48 | 14.32 | 3.85 | 1398 | 832498 | 105 | 12 | 0 | 5896 |
| Eruption 1 | 39.88 | 36.44 | 16.38 | 4.65 | 1349 | 806687 | 81 | 12 | 136.23 | 5728 |
| Eruption 2 | 50.4 | 27.53 | 12.45 | 3.43 | 1253 | 824706 | 68 | 11.69 | 137.85 | 5894 |
| Eruption 3 | 40.69 | 33.23 | 14.7 | 3.95 | 1532 | 899180 | 74 | 12 | 138 | 5902 |

Calm averaged 48.8 FPS versus 57.9 before. Eruptions averaged 43.7 versus 41.1. Frames over 33.3 ms rose from 0.8% to 1.7% calm and fell from 10.4% to 4.8% erupting. The 16.67 ms budget was missed on 76.6% and 86.6% of frames respectively. No general speedup established. These fights had more airborne pilots and different weapon, smoke and concurrent application loads.

Science Lab to Classroom City to Snow Day to Science Lab passed. Each room had twelve moving heads, one hopping chest of twelve at the parked desk, a moving mechanic arm, a moving landing ring and 20 turning pickups. No sparkle or visibility mismatches in 7,351 checks away from the activation boundary. The gerbil disappeared in both city variants and returned in Lab. No client or server errors in the final samples. Normal roster and weather restored. Ended muted in Edit.

## Still open

A steady 60 FPS remains open. Compare the same recorded shots, positions, visual load and room animation clocks before inferring a speedup or regression. A standalone test would need an isolated player-compatible build and private destination, outside the current local-only map setup.
