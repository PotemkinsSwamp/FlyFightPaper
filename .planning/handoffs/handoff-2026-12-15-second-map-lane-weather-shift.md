# Three maps | Weather and courtyard turn

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab
**Time:** 2026-12-15 02:32 -05:00

START HERE. [FlightTest instructions](../../future/science-lab/README.md#three-map-rehearsal), [timings](../../docs/playtests/2026-12-15-weather-shift.md) and [Alan's direction](../../docs/decisions/2026-12-15-weather-shift.md).

## STATE
The existing ThreeMaps-FlightTest includes the vent whiteout, roof and street thaw and a continuous camera clock across the yard. All six directions passed but the lab switch still drops frames. Matched Studio captures in FlightTest/SnowStudy/WeatherShift.html.

## NEXT ACTION + PLAN
Have Alan judge the shots. Profile the remaining two costly frames on the physical room swap, especially the pilot and avatar replacement and activation of CityToys. Compare server and client costs separately. Check memory with multiple clients and phones before any integration.

## DECISIONS & WHY
City and Snow share a room and pilots. The lab trip uses both exteriors with a common lawn, windows, sky and noon light around the bend. The school originally stood in front of the lab and the lawn covered the play surface.

## CONSTRAINTS / PRINCIPLES
Keep one ThreeMaps-FlightTest file. Never open a fresh place for each change. No desktop input, beta edits, uploads or publish. Only the combined local trial bypasses map streaming. Do not copy that setting to production.

## CARRY NOTES / GOTCHAS
The two rooms face opposite directions. Verify the sky and daylight are restored and that both NativeAssets checks return true after each trip. Never count dynamic students as authored scenery. Allow the existing trial to finish saving before swapping the staged file.

## WHAT SHIPPED / OTHER QUEUED
Local 5280b6529 mirrored as 32a2b9fe3. No agents. Token count unavailable.

## KNOWLEDGE UPDATED
Trial guides, town, state, decision and playtest indexes updated. Documentation check passed 437 pages.

## POINTERS
[Previous window flight](handoff-2026-12-15-second-map-lane-window-flight.md).
