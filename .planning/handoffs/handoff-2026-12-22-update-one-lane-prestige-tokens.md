# Permanent Prestige unlocks in FlightTest | December 22, 2026

**Labels** kind=gameplay · lane=update-one · branch=codex/update-one · areas=future/update-one

## STATE

ThreeMaps now uses [permanent unlocks](../../future/update-one/PRESTIGE-PLAN.md#permanent-unlock-tokens). The previous Update 1 snapshot was e0cd7ec2f. Verify matching trees with `git diff --exit-code HEAD origin/codex/update-one`. Check local session state with `python -B tools/studio_cli.py list_roblox_studios`.

## NEXT ACTION + PLAN

Alan to try the item picker and review the first-purchase interpretation. Check release history and persistence separately. Prestige Vault is still a discussion.

## DECISIONS & WHY

[Weapons, boosters and first purchase](../../docs/decisions/2026-12-21-prestige-tokens.md#december-22). Five editable loadouts stay available to avoid taking capacity away from beta players.

## CONSTRAINTS / PRINCIPLES

No First Fold edits, publication, live sales or production save migration. Reuse game art. Keep routine tests muted. Static value changes do not require Play.

## CARRY NOTES / GOTCHAS

The saved place is a Studio export. Ignore no unexplained differences when performing the next pre-beta sync. The older pre-beta drift and the Studio re-save still need review. The server enforces inventory and quantity inside the profile operation.

## WHAT SHIPPED / OTHER QUEUED

[Play checks](../../docs/playtests/2026-12-22-prestige-tokens.md) include test conditions and the open release limits. Rerun PerkChecks on the local Play server outside a match on the level account.

## KNOWLEDGE UPDATED

Prestige plan, saved planes, integration checklist, backlog, decision, playtest and state.

## POINTERS

[Previous checkpoint](handoff-2026-12-22-update-one-lane-pilot-journal.md).
