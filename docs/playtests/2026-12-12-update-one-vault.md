# Local Update 1 profile preview

## What was checked
The isolated preview followed the [vault decision](../decisions/2026-12-12-update-one-vault.md). Only the local UpdateOne-Profile file ran these tests. Synthetic data, no Robux or account saves.

- Tested the Play screens at 1919 by 1079 and with the iPhone 14 landscape simulator. Sample matches advanced the profile and the test run jumped from level 9 to 11. Checked the level bar, next rank, log and the three reward distributions. A startup race on loading PaperUI and a formatting error were fixed.
- A short hold left level 50 untouched. A full hold started level 1 with zero XP and a star. The earlier purchase stayed usable. The later purchase unlocked again at level 5. The Paper purchase went away. Paper and match totals survived.
- The startup checks cover duplicate results, multi-level rewards with a test-only fixture, the cap, saved builds, calendar changes, pending refolds and match restrictions. Compared all 23 saved scripts with the standalone export. Tested 18 planner splits and adding and clearing a chest.
- Open checks for a future release include an entitlement audit, real settlement boundaries, multiple players, persistence and genuine phone input. No timing or payout approval from Alan yet.
