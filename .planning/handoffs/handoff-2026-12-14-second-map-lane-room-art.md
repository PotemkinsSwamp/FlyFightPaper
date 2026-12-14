# Room 14 | Classroom art

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab
**Time:** 2026-12-14 00:34 -05:00

★ START HERE. [Art and build notes](../../future/science-lab/README.md), [decision](../../docs/decisions/2026-12-14-lab-decor.md), [Play review](../../docs/playtests/2026-12-14-lab-decor.md).

## STATE
e912e0e41 locally, backed up as dbd22ce24 on the separate GitHub lab snapshot. Both local lab files rebuilt. UpdateOne-FlightTest.rbxlx left at the Play menu. Compare the concepts and Play captures in FlightTest/Room14-Decor/play.html next to the isolated checkout.

## NEXT ACTION + PLAN
Get Alan's reaction in flight. Check mobile graphics memory and a full match before any integration. Keep the original shared assets and no publishing.

## DECISIONS & WHY
Follow the individual wall concepts. Alan wants the furniture buried in fog and the locker against the wall. Preserve all shared objects including hangars.

## CONSTRAINTS / PRINCIPLES
Use only the science lab vault and the combined local lab. The art loads in Play from a single local sheet. See rebuild notes before moving the lab. Leave the other Studios, first-visit work, beta and cloud places alone.

## CARRY NOTES / GOTCHAS
Keep all print data children with LabPrints. The temporary photo camera ended on restarting Play. No test override remains. Review the ellipsoid note in [lessons](../../docs/workshop/lessons.md).

## WHAT SHIPPED
git diff 93b106aa5..e912e0e41. Run python -B future/science-lab/build.py when the standalone test is closed and follow the existing update-one instructions for the combined copy. No agents launched. About 19 minutes of build work. Token count unavailable.

## KNOWLEDGE UPDATED
Decision and playtest indexes, state, lessons and the trial README. python tools/check_docs.py passed 403 pages.
