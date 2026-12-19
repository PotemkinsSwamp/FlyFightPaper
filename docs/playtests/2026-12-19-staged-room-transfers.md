# Staged room transfers in ThreeMaps

December 19, 2026. Local FlightTest only. First Fold untouched.

## Play setup

One Studio client with 11 bots, game muted, streaming disabled. The background client median was 67 ms for Team Deathmatch and Airspace Control, the same as the baseline in the Update 1 vault's December 19 integration test. The Maps shortcut skips results and voting but runs the full camera, room change, pilot rebuild and return to play. Record render intervals and server heartbeats from about 1.2 seconds before each request through 8.7 seconds after it. Run six consecutive routes in each of Team Deathmatch, Airspace Control and Free for All. All runs below used the final team assignment fix. Keep screenshots out of timing runs.

## Longest frame per trip in milliseconds

| Route | Client before | Client TDM | Client Control | Client FFA | Server TDM | Server Control | Server FFA |
|---|---:|---:|---:|---:|---:|---:|---:|
| Classroom City to Science Lab | 632 | 129 | 258 | 73 | 54 | 147 | 72 |
| Science Lab to Snow Day | 689 | 173 | 215 | 140 | 85 | 100 | 176 |
| Snow Day to Classroom City | 88 | 87 | 70 | 61 | 37 | 31 | 58 |
| Classroom City to Snow Day | 85 | 75 | 89 | 49 | 32 | 42 | 46 |
| Snow Day to Science Lab | 606 | 156 | 139 | 107 | 86 | 74 | 111 |
| Science Lab to Classroom City | 2020 | 188 | 302 | 108 | 89 | 137 | 137 |

The median of the four lab route peaks was 660.5 ms before. Across the eight lab trips at that same background pace it was 180.5 ms, down about 73%. Free for All ran at a different pace (17 ms median on every trip). Like Control, it started in the lab, followed the same loop and ended back in the lab. Keep those results separate from the matched comparison. The two-second baseline was a single outlier. Each baseline route has one sample. Studio shares server and client resources. These measurements cannot establish 60 FPS.

## Checks

- Ran RotationChecks on server and client after all eighteen trips. Checked the active and parked scenery, no leftover transfer groups, city train, desk pieces, tubes, rug, weather, pickups, students and 12 pilots with live match identities.
- The client saw 190 to 365 ms between arrival of the first and twelfth planes on lab transfers. Active play followed the final plane every time. Direct weather swaps preserved the roster.
- An earlier Team Deathmatch ballot exposed a planning error when seated humans had no teams yet. Pass these humans through the pending queue until the round assigns real teams. Verified six per side in both team modes. Separately ran all 36 roster plans for one through twelve pending humans across three modes. This checks planning only.
- A fresh 20-second ballot selected Airspace Control in the lab. Both desk checks passed. Reviewed the courtyard flight, lab entry and desk return at 2177 by 871 separately from timing runs.

## Remaining

Look at the final handoff out of the lab next. Retest with foreground rendering, separate clients, phones and release streaming before integration.
