# HANDOFF | 2026-12-12 | Prestige board and deferred rewards

**Labels:** kind=product+docs | lane=update-one | branch=codex/update-one | issues= | areas=future/update-one
**Time:** 2026-12-12 18:50 -05:00

START HERE. Open Vault/StartHere.html beside the standalone checkout. Read [previous work](handoff-2026-12-12-1804-update-one-lane-pilot-progress.md) for isolation and build details.

## STATE
Saved the local preview and left Play on the board at Prestige zero. Run git status -sb and git log -3 --oneline. The existing first-visit, art helper and hook files are local, unrelated dependencies. No workers or usage totals.

## NEXT ACTION + PLAN
Ask for the player's reading of the board. The [ladder](../../future/update-one/PRESTIGE-PLAN.md), [hangar plan](../../future/update-one/HANGAR-PLAN.md) and [skin ideas](../../future/update-one/COSMETICS.md) are the memory for later. Do not design the deferred cosmetic rewards yet.

## DECISIONS & WHY
[Alan's direction](../../docs/decisions/2026-12-12-prestige-board.md). Emphasize what another pilot can see. No extra emote slots. Keep the level emblem recognizable.

## CONSTRAINTS / PRINCIPLES
No desktop control. Only the local vault file through its project connection. Do not enable purchases, grant actual inventory or alter beta saves. Main has one requested backlog entry. Preserve the distinction between the temporary level skip and permanent ownership.

## CARRY NOTES / GOTCHAS
Studio uses a blank local place. The sample server runs Checks before exposing Preview. The board shows all proposed perks but only sample match XP and Paper use the new rates. Test numbers and art are provisional. Review the grandfathering cutoff with old receipts before changing it.

## WHAT SHIPPED / OTHER QUEUED
Vault build and plans a7d44a070 on origin/codex/update-one. Main docs-only 3c53a8be4 put the warning on Claude's BETA-ROADMAP 1b list. No release.

## KNOWLEDGE UPDATED
[Play review](../../docs/playtests/2026-12-12-prestige-board.md), roadmap, state, decision, plans and saved pictures.

## POINTERS
The [build page](../../future/update-one/README.md) lists the separate test and integration files. Use the existing approved art. Rebuild StartHere.html after plan changes.
