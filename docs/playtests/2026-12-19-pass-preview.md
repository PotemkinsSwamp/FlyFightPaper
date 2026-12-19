# Toybox reward previews | December 19, 2026

## ThreeMaps FlightTest

Open Flight Pass at the main menu. Pause over a cosmetic or open its details. Try Free 10, Premium 40 and Free 49. Watch the camera inside Jack Attack hit the desk while the notebook stays level. Compare Premium 49 and 50 on the level account, then try the unlocked collection. [Design](../decisions/2026-12-18-toybox-podium-and-previews.md).

## Checked

- Ran the server [pass tests](../../future/update-one/PassChecks.luau) before joining the match. Tested Premium 49, Free 50, late Premium and replacement of the season record. The silhouette has no model ID or bundle. The earlier album card cannot unlock the Secret.
- Used a local Studio harness to call the pass's own handlers. Inspected the grid, hover picture, larger detail, album samples, all five emotes, skins, matching trails and three fold replays. In Play at 2177 by 871 only 19 of 100 cells had cosmetic pop-ups. Quick enters and exits made no teaser sound. Scrolling removed an active teaser. XP, wallet, revision and Premium status were unchanged. The regular account at Free 50 saw the silhouette. Late Premium revealed the animated skin and trail.
- Removed the extra pilots after Alan's review. Each final emote had one Humanoid. On Jack Attack, the preview lens dropped 4.08 studs, bounced and tilted about 20 degrees. The main camera's position and facing did not change. The scene and sound cleared on exit. The saved file passed the asset check and restarted on Stage 0 with no client or server errors.
- In an earlier two-runner preview with warm caches, a personal Jack Attack frame appeared in 66 ms and the same act on a bot in 81 ms. Background Studio ran near 67 ms per frame even at idle. With the final solo version in foreground Studio, 59 frames during windup had a median of 17 ms and 95th percentile of 18 ms. Two rapid batches of 16 detail changes settled at the same instance count. Studio total memory rose about 16 MB across those batches. No retained viewport after closing. Check longer sessions before drawing conclusions about memory.

## Classroom and Lab revision

After a fresh start at 2177 by 871, all five solo previews showed one pilot, the twelve classroom chalkboard parts and the winner light. Jack's camera dropped 4.09 studs, bounced and tilted 19.5 degrees while the game camera held still. Checked both sizes of the preview. The window aisle photo loaded behind Playmat, Rush Hour, Rex with Snap Attack and all three folds. The Stage 50 Secret remained a silhouette. The 100-slot check still found 19 pop-ups. Leaving quickly and scrolling cleared them without changing the account.

Roblox approved the [window photo](../../future/update-one/FlightLabWindow.jpg) under the project owner. Studio fetched the registered image. A fresh Play without the local draft showed Playmat against the photo and Jack under the spotlight. The saved asset checkpoint passed.

## Emote card art

In ThreeMaps Play at 2177 by 871, compared the old smileys to Bear Hug at Premium 5, Yo-Yo Pro at Free 10, Robot Mode at Free 20, Wind Me Up at Premium 30 and Jack Attack at Premium 40. The drawings moved seven design pixels down for tape clearance. Used the pass's Studio practice purchases to check all five earned cards. Each checkmark cleared the icon by seven screen pixels. The Jack Attack preview started on hover. All 100 hover eligibility checks passed with the Secret locked. Also checked a reduced greyscale crop for shape recognition. Restarted at Stage 0 without the temporary view. After approval, registered the [five prints](../../future/update-one/emote-prints/Props.png) as a single Roblox image. Removed the local copy and verified all five crops on a fresh ThreeMaps client. All 100 reward cells had the expected hover behavior. The Secret stayed hidden and the saved place passed the asset checkpoint.

Robot Mode revision at Free 20. Checked the roof socket and exposed stem in a fresh Play against the previous Stage 20 capture. Compared decoded sheet pixels and confirmed only Robot Mode changed.

## Still to check

The reduced-size notebook used a desktop scale of 689 by 388. Physical touch, controller hardware and lower-end device performance still need testing.
