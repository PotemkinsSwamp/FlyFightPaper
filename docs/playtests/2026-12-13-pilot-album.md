# Pilot album in the two local FlightTests

## Feedback
Alan approved the [two-page album](../decisions/2026-12-13-pilot-album.md) after the original menu picker left too little space to grow. [How to try it](../../future/update-one/README.md).

## Initial checks

- Studio Play at 2177 x 812. [Cards in Room 14](../../future/update-one/board/PilotAlbumDesk.jpg) and [stamps in the original classroom](../../future/update-one/board/TownPilotAlbum.jpg). Browsed both collections, changed each layer, removed a stamp, switched pages, clicked the equipped name and reopened My Profile. Wheel and mouse drag on the collection turned pages. The binder remembers the two positions independently.
- The local content loader scaled the large sheets to 1024 pixels wide. Adjusted source rectangles accordingly. On a temporary 844 x 390 scaled panel inside Studio, six items fit per page. The original text wrap setting disabled scaling. Removed the override, then checked 12 combinations of three names and four sizes, including a 20-character name. All passed the text bounds check. This was a panel test on desktop, not a physical phone.
- After equipping Spring Sky with the bee, the [solo results podium](../../future/update-one/board/AlWinners.jpg) showed the combination and points. Exercised the [actual fold camera](../../future/update-one/board/BloomFold.jpg) using its developer preview on the local pilot's plane, with the three normal equipment panels. The original still previews were replaced in the revision below.
- AlbumChecks passed in both rooms. Checked 240 combinations, including each card without a stamp, page boundaries through 101 items, invalid selection, removal, replay and wallet isolation. The perk and pass checks passed. Both local saves were compared with their staged scripts.

## Earned collection and 3D previews

- Rebuilt and saved both combined test places, comparing all 226 lab and 224 classroom scripts under the game folders with their staged sources. The two moving thumbnails and full [fold scene](../../future/update-one/board/AlbumFoldView.jpg) and [podium scene](../../future/update-one/board/AlbumPodiumView.jpg) use WorldModels. These are 3D dioramas, not gameplay recordings. Verified both cameras move and that dragging changes the viewing angle. Corrected the avatar height after observing the winner's feet inside the book stack.
- Back and the tabs worked in Play. The lab showed 34 labels with no reported text overflow. Tried on the locked train and claw without changing the saved starter pair. Simulated the first 20 stages and late Premium, then equipped both. A real launch in the lab awarded First Flight, unlocking Blast Off and Rocket.
- The seven [pass prizes](../../future/update-one/TOYBOX-PROPOSAL.md) were checked at their thresholds. Both rooms passed AlbumChecks, PassChecks and PerkChecks with 272 valid combinations, two starter cards and five starter stamps. The server refused valid but unearned items. Changing one equipped layer retained the other one.
- The original classroom logged a Studio texture-pack rate limit. The selected plane and avatar rendered. Recheck every skinned model on a clean Studio load.

## Themed album goals and long pilot names

The [current goals](../../future/update-one/ACHIEVEMENTS.md) replace the original one-launch grants. Free 45 grants two pieces together. Both local files matched the staged output after saving, with 227 lab scripts and 225 classroom scripts.

- [Explorer in Classroom City](../../future/update-one/board/AlbumExplorer.jpg). The 25-button Studio check covered both title pages, six album groups and the routes back to Prestige and level rewards. AlbumChecks passed on both maps. It used path segments against the actual map objects for all eight planets and five vent spots, plus a low crossing over the pond. Checked repeated visits, high passes, the picnic table, crossing below a duct and a jump across the park. These were server checks. Still fly the routes by hand and time the approach to the moving planets.
- Both maps passed PassChecks, PerkChecks and AlbumChecks. Checked every album award, five launches without Tiny Rex, the stage 44 to 45 boundary, daily versus weekly mission credit and both Premium orders. [Free track equipped in the lab](../../future/update-one/board/DinoAlbum.jpg). The level account equipped the pair, wore Toybox Boss and kept all three after the trial Prestige action. On independent records, a Prestige followed by replacing the pass kept earned goal and pass items plus partial counts. This simulates rollover inside one session.
- [Four uses of the same nameplate](../../future/update-one/board/AlbumNameLayout.jpg). Checked short, 20-character and 20 W names. Corrected an overlap between the short name and the badge. All 12 station checks fit the title and pilot name with the badge aligned to the left. Repeated the fit checks inside a scaled 844 x 390 panel with Prestige 10. Very wide names still shrink.
- The Studio classroom texture service again reported a rate limit. The lab logged a built-in chat startup warning. Check both on a clean Studio load.

## Still open
Test another human pilot seeing the correct choices, reconnects and real touch input. The current beta has newer fold cam art. Reconcile that layout before integration. No permanent ownership, sales, pass grants or live changes.
