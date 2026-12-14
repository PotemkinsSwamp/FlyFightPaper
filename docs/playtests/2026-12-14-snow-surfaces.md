# Snow Day | Tower and park

## Local trial
The [standalone place](../../future/snow-day/README.md) uses the [existing classroom](../decisions/2026-12-14-snow-surfaces.md). Matched camera views were taken in a running session at 2177 by 812. The local comparison is FlightTest/SnowStudy/index.html. This was a staged inspection, not a human flight test.

- The first upper strips floated. The highest vertices belonged to the corner blocks. Measurements of the existing mesh showed the blue strips at 326.5 with studs at 328.6, and 194.8 with studs at 196.6. Refit both, then checked from beside and below the shelf.
- Inspected individual layers and the complete view. Checked the four paths, three benches, basin and open belfry. The offline checks sample bank and ice faces against the walks and seats. All icicle vertices leave the central 82 studs clear.
- Toggled the layer twice in each direction. Counts were 0, 7, 0, 7. All seven parts are anchored, noncolliding, untouchable and ignored by queries. The server has no winter folder. The final layer has 17,960 triangles. Compared serialized Workspace, Lighting and ServerScriptService with the source and found them identical.
- Studio reported texture pack throttling on unbaked cosmetic swatches in early trials. The local fallback removed the errors. One client logged a chat initialization error which did not recur on restart. The final fresh session loaded all seven parts at the ordinary menu.

## Still to check
This session measured roughly 15 to 16 FPS with the winter layer off and on. That cannot establish 60 FPS. Review from a player's flight path and check independent device performance before expanding across the room.
