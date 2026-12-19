# FlightTest menu review | 2026-12-19 04:25 -05:00

**Labels** kind=product | lane=science-lab | branch=codex/science-lab | areas=future/science-lab, future/update-one

START HERE. Open the main Hangar and use Customize > Looks. Go back to the showroom and repeat.

## STATE
[Desktop and phone checks](../../docs/playtests/2026-12-19-looks-review.md) passed for both visits. The local ThreeMaps trial is back at the desktop menu and muted. First Fold unchanged.

## NEXT ACTION + PLAN
Check on physical phones before release. Repeat the click test after advancing the pinned pre-beta input.

## DECISIONS & WHY
Keep the plane preview only for the life of the binder. Set the visible layer order explicitly. Use the real controls to reach the page because starting there directly missed the failure.

## CONSTRAINTS / PRINCIPLES
No live purchases, publishing or changes to First Fold. Keep the trial muted unless sound is requested.

## CARRY NOTES / GOTCHAS
The Studio touch simulator offsets the tap by the difference between the safe area and the full screen. The test uses that difference plus the top bar inset. Restore desktop size afterwards.

## WHAT SHIPPED / OTHER QUEUED
- Science lab 6018a7c84 (remote f75253210) fixes preview lifetime, weather and Studio button placement.
- Update 1 7e27d7f64 (remote a8dcbb21e) fixes Looks layers and phone returns, with a button test.

## KNOWLEDGE UPDATED
Planes guide, local playtest and Update 1 Looks README.

## POINTERS
The desktop and phone gallery is in the update-one worktree's Vault/FlightTest-screen-review.html. See [the pre-beta sync](handoff-2026-12-19-second-map-lane-pre-beta-sync.md).
