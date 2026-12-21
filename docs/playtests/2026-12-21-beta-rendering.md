# December 21, 2026 | ThreeMaps refresh

[Decision](../decisions/2026-12-21-beta-rendering.md) and [rendering rules](../../future/update-one/performance/README.md#current-renderer).

## Saved build

The read-only comparison covered all 331 pre-beta sources including all 80 test files. 253 matched exactly after newline normalization. The remaining 78 had reviewed Update 1 changes. FlightTest added 87 of its own. The check also covers 40 project inputs and the non-script contents of the local place. The [rendering comparison](../../future/update-one/assets/test_rendering.py) covers 14 unchanged and 13 combined modules across the three performance passes. No scripts were missing. Both Edit sessions had streaming enabled with radii 64 and 1024.

Town retains the larger chalkboard, attached frame, collision guards, vent targets, fan lift, wires and removal of three duplicate street lamps. Checked the board in the room, both directions of all three map pairs with 12 planes, and the winter flight HUD. No client or server errors appeared during the six transfers. One visible lab bubble changed position 18 times in 20 frames, zero in 20 behind the camera and 19 in 20 on return. Snow had 94 visible main icicles in the sample. No change to the hazard rules.

CheckTrails and CheckDistance drove the actual client effects. The six Mythical trails skipped zero of 148 nearby poses each. They skipped 76 or 77 frames behind the camera as the path left the screen. All six drew on the first frame back. Distant rotating effects skipped 104 to 107 redraws. Beam Rings kept its normal visible cadence. No leftover parts. Pencil and Lava also passed.

## Match comparison

Muted local Studio, 2177 by 871, graphics 21. Twelve Mythical planes with matched trails including bots. Twelve seconds per flight with a live player camera and 12 airborne at peak. The full eruption samples averaged 135 to 140 rocks. No change to weather density.

| Build | Calm FPS | Eruption FPS |
| --- | --- | --- |
| Prior saved FlightTest | 43.62, 30.69 | 41.33, 36.74 |
| First merged build | 31.96, 47.28 | 32.50, 39.72 |
| Follow-up with hidden preview and room checks | 30.08 | 12.29 |

The last full eruption sample had 47.98 ms render CPU and 8.43 ms GPU. A subsequent system sample showed about 93% of CPU capacity busy with four FlyFight processes and two Studios among the running programs. A repeat crossed the end of the eruption and averaged 18.31 FPS. Exclude that partial event from the comparison. Other sessions stayed open. These runs cannot establish an overall improvement. Repeat under controlled load to measure the 60 FPS goal.

## Final reopen

Only Audio and WinnersSound changed after the last flight measurements. Five podium song entries were present. Checked muted. The original 76 suites passed 1,112 checks and reported eight known differences. All 106 checks across the six adjusted suites for commerce, missions, ranks, deals, trails and Looks passed. Pass, perk and signature checks used disposable accounts. No verification of real purchases, cross-server routing, live stores, physical phones or audio playback by ear.

One startup logged Roblox ChatScript failing to register its legacy chat connections. Both Edit places use LegacyChatService. A fresh muted Play started cleanly on client and server. Event Horizon, Gravity Well and Singularity were equipped at the desk. No chat setting changed.

## Flight Lab leaderboard and music follow-up

Compared the open pre-beta Edit session against the latest source files. All 331 script paths and content checks matched, with no extra scripts. Brought over the later tutorial and Hangar Range music change. Compared changed gameplay lines against the saved trial, including the Town vent coordinates in the room settings. Identical output from the previous checkpoint and a rebuild from the starting export. Reapplying left the file unchanged. The asset, rendering and parity checks passed. The original and adjusted Studio checks returned the same totals as above.

Started muted in Lab, moved to Town and returned. Both boards displayed the same four top fives and viewer rows with the long sample name, 1.2M and pinned photos. Checked the near, middle and far versions on the existing 900 by 300 slate. Each board had three detail surfaces, only one enabled, and one photo set after returning. Only the active board was in the room. The test uses the built-in sample standings, without writes to live data. No client or server errors during the transfers.
