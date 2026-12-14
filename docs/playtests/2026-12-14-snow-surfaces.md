# Snow Day | Tower and park

## Local trial
The [standalone place](../../future/snow-day/README.md) uses the [existing classroom](../decisions/2026-12-14-snow-surfaces.md). Matched camera views were taken in a running session at 2177 by 812. The local comparison is FlightTest/SnowStudy/index.html. This was a staged inspection, not a human flight test.

- The first upper strips floated. The highest vertices belonged to the corner blocks. Measurements of the existing mesh showed the blue strips at 326.5 with studs at 328.6, and 194.8 with studs at 196.6. Refit both, then checked from beside and below the shelf.
- Inspected individual layers and the complete view. Checked the four paths, three benches, basin and open belfry. The offline checks sample bank and ice faces against the walks and seats. All icicle vertices leave the central 82 studs clear.
- Toggled the layer twice in each direction. Counts were 0, 7, 0, 7. All seven parts are anchored, noncolliding, untouchable and ignored by queries. The server has no winter folder. The final layer has 17,960 triangles. Compared serialized Workspace, Lighting and ServerScriptService with the source and found them identical.
- Studio reported texture pack throttling on unbaked cosmetic swatches in early trials. The local fallback removed the errors. One client logged a chat initialization error which did not recur on restart. The final fresh session loaded all seven parts at the ordinary menu.

## Fresh snowfall

The first pass looked like thawing patches. The follow-up in FlightTest/SnowStudy/snowfall.html shows five pairs from matching cameras and the approach from the street. The same three-tier fountain, roof, ledges, icicles and ground ice are byte-identical in the packed geometry. Snow also settles on bench slats and nearby toy tree crowns.

Clipped the bank triangles at rug height 0.6 and measured their combined top-down area inside the 90-stud park, excluding the central plaza, paths and three seat clearances. Coverage rose from 36.9% to 94.0%. Peak drift height went from 2.24 to 4.48 studs above the rug. The first wider skirt crossed two building footprints and the pavement. Rechecked the adjusted skirt against the city plan with zero overlap there or in the parking areas.

In Play at 2177 by 812, toggling twice returned 0, 8, 0, 8 parts. The updated set has 23,020 triangles. All are visual only. No client errors during the final inspection. Restarted Play at the menu without test camera overrides.

## Still to check
This session measured roughly 15 to 16 FPS with the winter layer off and on. That cannot establish 60 FPS. Review from a player's flight path and check independent device performance before expanding across the room.
