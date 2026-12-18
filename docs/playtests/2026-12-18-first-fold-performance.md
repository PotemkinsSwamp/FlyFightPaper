# First Fold startup and effect cleanup (2026-12-18, Studio)

## What we checked

Engineering test only. One Studio player at the desk with 11 bots, not a 12-client test or Alan's visual sign-off.
The existing First Fold place had the concurrent pit stop work in it. The [performance page](../systems/performance.md)
describes the changes. No change to flight, damage, graphics settings, spawn rates or artwork.

## What changed

Compared the previous client code with the new code in the same Studio session, alternating order for nine runs.
These are median times for each operation alone. They do not measure the entire load or frame.

| Check | Before | After |
|---|---:|---:|
| Find the same 176 animated pieces among 26,946 objects in Edit | 39.0 ms | 10.3 ms |
| Prepare copies of 157 town shapes with matching mesh and texture IDs | 3.25 ms | 2.39 ms |
| Extra children copied then discarded | 96 | 0 |
| Update poses and streaks for 96 offscreen parts per frame | 0.140 ms | 0.065 ms |
| Streak updates over 80 frames, including shots reversing | 6,640 | 462 |
| Idle parts after two bursts of 48 fire and 48 pixel shots, simulated clock | 480 | 16 |

The shot comparison included effects without streaks, themed shots and ordinary shots. All 7,680 poses,
streak visibility states and visible streak endpoints matched. The next burst produced all 480 pieces again.

## In Play

- All 157 town shapes arrived, no reported load failures. All 176 animated parts moved or blinked. The 67 suites
  passed 1,031 checks, including concurrent desk work. No client errors appeared during the sample.
- Set the Studio player's DevTrail to gold_stars and the client root's DevShot to pixel for about 26 seconds.
  Restored both to nil. Three seconds later there were 655 idle shot parts and 284 stars. After another
  36 seconds there were eight of each. Other trails and ordinary shots continued. This is a real cleanup count.
- Earlier comparable lobby samples showed 3,008 to 3,010 MB total. The later test showed about 3,152 to 3,156 MB
  after loading. Workloads and Studio history differed. No total memory saving established.
- Two short samples with ordinary cosmetics averaged 18.3 and 20.7 FPS. Another Studio was playing concurrently
  and the viewport measured 749 by 381. No matching earlier FPS sample. This cannot certify 60 FPS or visual quality.
  Repeat with First Fold alone in the foreground at 1280 by 720 or above, same view, builds, and match phase.
