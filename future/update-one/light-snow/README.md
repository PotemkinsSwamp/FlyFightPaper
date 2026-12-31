# Snow Day on Low

## Where it stands

Private FFP UPD 1 only. [Match checks](../../../docs/playtests/2026-12-31-light-snow.md) cover the changes. High uses the original winter assets. The original geometry stays available for close views, loading failures, transitions and queries. This trades some memory for less drawing and animation work.

## Rules

- [Display](Display.luau) fetches the 13 meshes on the first Low visit. Six sections replace 408 distant tree and vehicle snow caps. Switch out at 285 studs from the section, back at 225. Keep the original powder grid. Leave the big surfaces and moving train in place.
- Both flake layers keep their positions, speeds and density. The 16 moving tiles use four faces per flake instead of six. During blizzards only the overlapping crosswind emits 26% fewer particles on Low, each 9% wider, in batches roughly 30 times a second. Timing, fog, cold and nearby spray stay intact.
- [Snowman](Giant.luau) switches beyond 575 studs and returns inside 500. Four moving meshes follow the existing pose. Keep the snow body, knit folds and expressive brows. The throwing palm still carries its spray. An old PondMood value must never pin him to high detail.
- [Ice](Ice.luau) uses 20 faces instead of 36 only for still, full-grown clusters past 420 studs. Restore inside 350 or immediately before warnings, falls and regrowth. Limit distant switches to six clusters per check. Never delay restoration.
- [Installer](install.py) applies only five client changes through [the source checker](../assets/private_place.py). This includes handling an appearance folder removed during a remote plane refresh. Keep the seven hazard modules identical to the approved baseline. Do not change collision objects.

## Rebuilding

Only rebake if the sources change. [generate.py](generate.py) uses the pinned town generator with [Bake](Bake.luau) on the private Studio Edit model. Inspect the draft and counts before [upload](Upload.luau). Keep the [receipts](receipts.json), then [read back](Readback.luau) the sizes, colors and faces into [layout](layout.json). Verify the same IDs and total placements. Release the draft objects. Never run uploads in a player session.

Use [Measure](Measure.luau) from the private Play client to sample a configured match. It only observes. Do not ship a fixed roster or map.
