# Desk Orbit and Checkmate replay | December 20, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one

## STATE

The [parked inspection](../../future/update-one/checkmate/README.md#desk-inspection) and new Checkmate reaction are saved in local ThreeMaps. Muted Play was left at the desk. About ten minutes including reloads and checks. No agents or paid tools. Token cost unavailable.

## NEXT ACTION + PLAN

Alan can review using Test > Replay Checkmate slam. Finish the [asset checkpoint](../../future/update-one/assets/README.md) after playable approval. Captured Pieces is a separate task.

## DECISIONS & WHY

[Checkmate decision](../../docs/decisions/2026-12-20-checkmate.md). Keep the glow with the queen, the burst with the outlet and the full trail independent. The loft now carries both fins without overlapping shelves.

## CONSTRAINTS / PRINCIPLES

[Vault rules](../../future/update-one/AGENTS.md). Keep Orbit and the replay local to Studio. No First Fold changes. Use the existing muted test.

## CARRY NOTES / GOTCHAS

The invisible button over the parked plane consumes mouse input. Restrict the exception to this exact desk control. Check [virtual mouse results](../../docs/playtests/2026-12-16-dev-orbit.md#december-20-parked-inspection) before repeating the flight test. The binder refreshes the Orbit module and replay button even on previously bound files.

## WHAT SHIPPED / OTHER QUEUED

Local preview only. See [desk and flight checks](../../docs/playtests/2026-12-20-checkmate.md#desk-replay-and-fin-roots). Keep the independent pre-beta refresh and material promotion open.

## KNOWLEDGE UPDATED

Vault instructions, decisions, tests, state, model notes and reviewed trial differences.

## POINTERS

Use `python -B tools/studio_cli.py list_roblox_studios` to locate the local Play client. Run [OrbitChecks](../../future/update-one/OrbitChecks.luau) there at the desk. Recheck the mesh with `python -B future/update-one/checkmate/check.py`.
