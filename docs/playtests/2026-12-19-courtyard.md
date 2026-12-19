# Courtyard continuity in ThreeMaps

December 19, 2026. Local FlightTest with sound muted. See the [staged transfer measurements](2026-12-19-staged-room-transfers.md) for the earlier work.

## Reproduction

Leaving the city, the server removed the exterior toys while they were still in view. At about 1.7 seconds a bench in frame lost its parent in the active room. The next playground appeared around 3.4 seconds. On the winter route the trees vanished while the 34 snow pieces were still visible. The view through the far panes also went from a blank facade to a populated classroom. An initial retest showed that copying the furnishings alone left the glass almost opaque.

## Play checks

One local client and eleven bots, using the Maps shortcut. Run every direction in Team Deathmatch, Airspace Control and Free for All. Check both the active and parked rooms and the twelve pilot identities with RotationChecks on client and server after each trip. Check the team labels and the two groups of six in team modes. Capture pictures separately from the timings.

- Sampled 2667 frames with the temporary playground present, including 1329 winter frames. All three benches, 46 trees and the winter route's 34 snow caps kept their positions relative to the same model through the turn. No snow caps on the other two courtyard routes.
- The distant room was in place 158 to 270 ms after the playground first appeared. The window view uses large pieces of the actual destination. Small details come from the full room as the plane approaches.
- Reviewed all four outdoor routes at 2177 by 871. The playground remained visible. The classroom and lab were visible through their windows on the far side of the yard. The two direct weather transitions don't use the outdoor flight.
- After arrival check for a restored camera, no leftover flyover, original visibility on both sets of trees and benches, the correct weather and a complete roster.

## Timing

Worst client frame in milliseconds per run. The final column lists the ordinary median frame intervals for each mode in the same order. Keep the Studio rendering rate in mind when comparing runs.

| Trip | Team Deathmatch | Airspace Control | Free for All | Median intervals |
|---|---:|---:|---:|---|
| Classroom City to Science Lab | 161 | 118 | 109 | 67 / 17 / 17 |
| Science Lab to Snow Day | 501 | 177 | 158 | 67 / 17 / 17 |
| Snow Day to Classroom City | 85 | 38 | 38 | 67 / 17 / 17 |
| Classroom City to Snow Day | 100 | 38 | 35 | 67 / 17 / 17 |
| Snow Day to Science Lab | 166 | 131 | 123 | 67 / 17 / 17 |
| Science Lab to Classroom City | 196 | 123 | 105 | 67 / 17 / 17 |

The Team Deathmatch return from the lab to Snow Day had a 501 ms interval crossing the room switch. The longest server heartbeat there was 282 ms. Studio shares server and client resources. Do not add the two figures. Recheck this on separate devices with release streaming before integration.
