# First Fold menus and flight progress | December 15, 2026

**Labels** kind=integration | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-15 21:04 -05:00

START HERE. [Play checks](../../docs/playtests/2026-12-15-flight-baseline.md) cover the updated local ThreeMaps-FlightTest. Keep First Fold and its filming session separate.

## STATE
Local and snapshot commits 04e52cd06 and 78563f09f agree on the changed paths. Play restarted on the regular main menu with the session-only account. Inspect with `python tools/studio_cli.py list_roblox_studios`. No paid services or publishing. No delegated edits. Time and token totals unavailable.

## NEXT ACTION + PLAN
Alan can compare all three rooms from Play > Maps. Verify performance on lower-end phones and streaming before integration. Wait for the next task before starting hidden achievements.

## DECISIONS & WHY
[Published cutoff](../../docs/decisions/2026-12-15-flight-baseline.md). Only source from before publish and selected static room and art exports. The connection could not download the published binary.

## CONSTRAINTS / PRINCIPLES
Keep the local trial isolated. No Rojo, cloud saves, publishing, live purchases or notification scheduling. Do not interrupt First Fold for a refresh.

## CARRY NOTES / GOTCHAS
The sibling update-one/Vault/FirstFold-2019 folder is private and required. Review the art and script checks before changing the pin. Run the science-lab rehearsal with --stage --three. The single compressed rollback belongs in the vault. Match timer, podium, desk vote and next map were checked with 12 planes.

## WHAT SHIPPED / OTHER QUEUED
The staged profile build reads the same pinned UI as the maps. Launch progress uses the new server-confirmed player path. Album, pass and 41 navigation checks passed.

## KNOWLEDGE UPDATED
Guide, system notes, decision, Play checks and state updated. 428 documentation pages passed. Local reminders originally stopped startup and are now skipped in the trial.

## POINTERS
[Previous work](handoff-2026-12-15-update-one-lane-journal.md) and [rebuild guide](../../future/update-one/README.md).
