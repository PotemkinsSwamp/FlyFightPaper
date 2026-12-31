# FFP UPD 1 startup | December 31, 2026

## What happened

The original upload stopped the server on its first line. The old export accepted only an unpublished Studio file. Roblox kept spawning ordinary characters before the plane system could run. Looks, maps, trial rewards and weather had separate local-only checks.

## What ran

Checked the [private target](../decisions/2026-12-31-private-update-one.md), saved version 3 and confirmed version 4 published to that private place. Verified 467 editor sources against the expected private changes. The ID test accepted the exact published pair outside Studio and rejected the public place, a different universe and a zero place ID outside Studio.

Muted Studio Play in the private place reached the gift calendar, menu, pilot profile data, pass data, a 12-plane Science Lab game, takeoff and Snow Day. Default character loading was off. Confirmed the shop was simulated. After enabling the rendering feature in Creator Dashboard, reloaded the page and verified that only the Mesh / Image checkbox was checked. A fresh Play client created and released a mesh and an image, reached FLYING with 12 planes and had no client errors.

## Still to check

Join a fresh private server in Roblox Player. Studio Play cannot verify every published-server behavior. Studio data access remains disabled. Studio reported rejected data store calls for its availability test, leaderboard reads and load recording. The session account still loaded. No durable progression or paid transaction tested.

The earlier [flight tests](2026-12-31-public-refresh.md) are simulation checks. A loop probe showed no direction change or unwanted roll. Applying the live frame correction removed the failure. The first aim assertion exited before clearing beginner assist. On an independent standard-assist run the marker test passed. At the exact release threshold the simulated thumb's reconstructed magnitude changed the timing. No edits to targeting or steering.
