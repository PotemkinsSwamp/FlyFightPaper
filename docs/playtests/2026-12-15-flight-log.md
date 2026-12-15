# ThreeMaps FlightTest | Season and lifetime flight log

## What was checked

In local Studio Play at 2177 x 812, opened My Profile, More stats and Flight log. Verified the matches number and flag sit above the paper. A temporary client view used 84 season matches and 412 lifetime matches to check numbers, rates, averages and fit on both pages. Removed that view and restarted the saved place on a fresh profile.

Run [PassChecks](../../future/update-one/PassChecks.luau) and [AlbumChecks](../../future/update-one/AlbumChecks.luau) on the Play server with the level account at the menu. Each file returns a function to invoke once. Both passed. A short simulated match counted 7.5 flying seconds through a retroactive cutoff and excluded practice, desk, service, takeoff and landing. Duplicate results, Prestige, the break, pass replacement and permanent album progress passed on temporary profiles. Verified the saved file contains the tested modules.

## Still to try

Check a physical phone and full multiplayer rounds. Cross-session persistence belongs to the [release checklist](../../future/update-one/INTEGRATION.md).
