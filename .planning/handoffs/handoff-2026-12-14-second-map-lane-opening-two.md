# Room 14 | Display mounts and opening 2

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab
**Time:** 2026-12-14 01:01 -05:00

★ START HERE. [Current map](../../future/science-lab/tube-openings.svg), [decision](../../docs/decisions/2026-12-14-lab-decor.md), [test results](../../docs/playtests/2026-12-14-lab-decor.md).

## STATE
Local 617e6ada2 mirrored as 0187bee7d on the separate remote lab history. Standalone and combined lab rebuilt. The combined local copy is open in Play. Local gallery at FlightTest/Room14-Decor/cases/index.html.

## NEXT ACTION + PLAN
Alan tries the new curve at speed and checks the cases, title and constellation lettering. Check performance before any integration.

## DECISIONS & WHY
Alan corrected the original map on the top view. Only the marked opening moved. Butterflies must be present on the server, the specimens physically supported and the type legible.

## CONSTRAINTS / PRINCIPLES
Stay in the lab vault. Leave beta, other places and first visit work alone. No publishing.

## CARRY NOTES / GOTCHAS
Printed diagram numbers differ from the pathfinder's spatial sort. The hamster preview used a temporary clock only. No spawn or camera overrides remain.

## WHAT SHIPPED
git diff 746ee1252..617e6ada2. Check with python -B future/science-lab/build.py while the standalone file is closed, then run PetChecks.luau on the local Play server before joining. See [build notes](../../future/science-lab/README.md). No agents. About 12 minutes. Token count unavailable.

## KNOWLEDGE UPDATED
Map plan, diagram, decision, playtest and state. python tools/check_docs.py passed 403 pages.
