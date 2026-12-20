# Checkmate laurels | December 20, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one/checkmate

## STATE

The [combined design](../../future/update-one/checkmate/README.md#style-concepts) is saved in local ThreeMaps FlightTest. Muted Play used Loadout 1 on an unlocked test account. No agents or paid tools. About ten minutes including Studio reloads. Token count unavailable.

## NEXT ACTION + PLAN

Alan is reviewing the new look. After playable approval, follow the [asset checkpoint](../../future/update-one/assets/README.md) for the full skin, including the changed mesh layout, atlas and material maps. Check the [slam timing](../../docs/playtests/2026-12-20-checkmate.md#gold-laurels-and-emerald-squares) again after promotion.

## DECISIONS & WHY

The [selected combination](../../docs/decisions/2026-12-20-checkmate.md) keeps the achievement visible at rest and reserves the emerald move for a credited fold.

## CONSTRAINTS / PRINCIPLES

[Vault rules](../../future/update-one/AGENTS.md) apply. Leave First Fold alone. Use the existing local ThreeMaps file.

## CARRY NOTES / GOTCHAS

The neutral textured tile ignored the intended dark tint in Play. Keep the normal black print on the resting squares. Their inset and rim clear the texture during the pulse. If switching to SurfaceAppearance at promotion, check that the material releases and returns correctly too.

## WHAT SHIPPED / OTHER QUEUED

FlightTest preview only. Trial script and mesh changes were checked against the pinned pre-beta inputs. The separate refresh, Captured Pieces and final illustrated card remain open.

## KNOWLEDGE UPDATED

Model notes, state, test record, decision and saved differences.

## POINTERS

Run `python -B future/update-one/checkmate/check.py` and `python -B tools/check_docs.py`. Locate the active session with `python -B tools/studio_cli.py list_roblox_studios`.
