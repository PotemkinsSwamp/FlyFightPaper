# Prestige token wallet | December 22, 2026

**Labels** kind=gameplay | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time:** 2026-12-22 04:27 -05:00

## STATE

[The wallet and Customize shortcut](../../future/update-one/PRESTIGE-PLAN.md#permanent-unlock-tokens) are saved in the local ThreeMaps place. Check the session using `python -B tools/studio_cli.py list_roblox_studios`.

## NEXT ACTION + PLAN

Alan can compare the four coins with a full inventory. Before release verify real ownership migration and retries between servers.

## DECISIONS & WHY

[Wallet design](../../docs/decisions/2026-12-21-prestige-tokens.md#wallet-design). Ordinary gear clicks still equip. Keep and Use token are separate.

## CONSTRAINTS / PRINCIPLES

Update 1 only. Mock profile, existing art, no publication. Keep the five saved loadouts. Do not sync the token binder into First Fold.

## CARRY NOTES / GOTCHAS

The current disposable pilot has all purchases only for this Play session. The rebinder in assets/sync_beta.py applies the Customize shortcut to FlightTest. Preserve it in future pre-beta refreshes.

## WHAT SHIPPED / OTHER QUEUED

[Play checks](../../docs/playtests/2026-12-22-prestige-tokens.md#token-wallet). Run NavigationChecks.luau on the fresh Play client and the returned PerkChecks.luau function on the server with the level pilot outside a match.

## KNOWLEDGE UPDATED

Plan, decision, system page, test record and current state. Run `python -B tools/check_docs.py`.

## POINTERS

[Previous checkpoint](handoff-2026-12-22-update-one-lane-token-respec.md).
