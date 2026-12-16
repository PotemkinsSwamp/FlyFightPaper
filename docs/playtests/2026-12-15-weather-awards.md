# Weather discoveries in FlightTest | December 15, 2026

## Setup
Use the local ThreeMaps Play server. See the [rules](../decisions/2026-12-15-weather-awards.md). WeatherAwards.spec.luau uses short controlled clocks and separate records. HazardBurst.spec.luau needs a player in an active Snow Day room.

## Linked reward check
The revised WeatherAwards.spec.luau checks that a locked discovery shows its title and hint. Earning the second survival title also grants Storm Chaser and exactly one Blue Ribbon chest. Repeating a milestone leaves the stock unchanged. The Update 1 vault owns the catalogue and payout rules.

## Results
- Six hidden goals passed threshold, duplicate, locked title, wear and Prestige tests.
- Simulated full storms counted once. Late arrival, desk start, interrupted round, changed record and a fold followed by respawn earned nothing.
- A lethal falling cluster counted for the pilot who released it. Natural drops, a second trigger, a nonfatal hit, a teammate and a disconnected pilot gave no credit.
- Snow Day checks passed nine cumulative thresholds, partial hits, a shared final hit and the Precision Paperclip exception. A separate Studio test interpreter loading lab flight code while the lab was parked warned that Dry ice was absent. Use the running server context for map checks.
- This was a controlled attribution test. Recheck five real eruption runs and cross-player attribution with multiple clients before release.
