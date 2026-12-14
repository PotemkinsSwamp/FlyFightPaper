# Pilot album in the two local FlightTests

## Feedback
Alan approved the [two-page album](../decisions/2026-12-13-pilot-album.md) after the original menu picker left too little space to grow. [How to try it](../../future/update-one/README.md).

## What was checked

- Studio Play at 2177 x 812. [Cards in Room 14](../../future/update-one/board/PilotAlbumDesk.jpg) and [stamps in the original classroom](../../future/update-one/board/TownPilotAlbum.jpg). Browsed both collections, changed each layer, removed a stamp, switched pages, clicked the equipped name and reopened My Profile. Wheel and mouse drag on the collection turned pages. The binder remembers the two positions independently.
- The local content loader scaled the large sheets to 1024 pixels wide. Adjusted source rectangles accordingly. On a temporary 844 x 390 scaled panel inside Studio, six items fit per page. The original text wrap setting disabled scaling. Removed the override, then checked 12 combinations of three names and four sizes, including a 20-character name. All passed the text bounds check. This was a panel test on desktop, not a physical phone.
- After equipping Spring Sky with the bee, the [solo results podium](../../future/update-one/board/AlWinners.jpg) showed the combination and points. Exercised the [actual fold camera](../../future/update-one/board/BloomFold.jpg) using its developer preview on the local pilot's plane, with the three normal equipment panels. The album's own previews use still backgrounds.
- AlbumChecks passed in both rooms. Checked 240 combinations, including each card without a stamp, page boundaries through 101 items, invalid selection, removal, replay and wallet isolation. The perk and pass checks passed. Both local saves were compared with their staged scripts.

## Still open
Test another human pilot seeing the correct choices, reconnects and real touch input. The current beta has newer fold cam art. Reconcile that layout before integration. No permanent ownership, sales, pass grants or live changes.
