# Toybox previews | December 19, 2026

**Labels:** kind=product+ui · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one
**Time:** 2026-12-19 00:46 -05:00

START HERE. [Try the framed previews](../../docs/playtests/2026-12-19-pass-preview.md) on the regular ThreeMaps account. Alan is reviewing.

## STATE
Local 5b8fc7914 and remote ef6358f98 have identical trees. Verify with `git diff --exit-code HEAD origin/codex/update-one`. ThreeMaps running locally. Server tests passed. Rerun `python -B future/update-one/assets/bind.py --checkpoint`. No new uploads. No subagents. Actor and performance measurements are recorded on the playtest page.

## NEXT ACTION + PLAN
Ask for Alan's verdict only if needed. After approval, check assets and resume the [backlog](../../future/update-one/BACKLOG.md). Check real touch and controller input before rollout.

## DECISIONS & WHY
[Final direction](../../docs/decisions/2026-12-18-toybox-podium-and-previews.md). Only the featured pilot. Cosmetic pop-ups only. The Jack camera has to take the whole classroom with it. The card before the finale is a separate prize.

## CONSTRAINTS / PRINCIPLES
[Vault rules](../../future/update-one/AGENTS.md). First Fold stays untouched. Reuse the active ThreeMaps file.

## CARRY NOTES / GOTCHAS
Keep hidden rows out of the 3D renderer. The player-facing silhouette is a black tint on existing transparent art. Use the real effect factories and clean up on close. Studio stress memory and phone checks remain open.

## WHAT SHIPPED / OTHER QUEUED
- 5b8fc7914 Preview Toybox cosmetics on a solo stage and hide the Secret until earned.

## KNOWLEDGE UPDATED
Updated the vault readme, system page, backlog, decision, playtest and state. Docs check passed with 504 pages.

## POINTERS
[Previous grants handoff](handoff-2026-12-19-update-one-lane-toybox-grants.md).
