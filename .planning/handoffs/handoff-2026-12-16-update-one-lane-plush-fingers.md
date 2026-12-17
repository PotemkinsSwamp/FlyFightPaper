# Cursed Plush finger motion | December 16, 2026

**Labels:** kind=product · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one/cursed-plush
**Time:** 2026-12-16 20:36 -05:00

START HERE. [Both poses in ThreeMaps FlightTest](../../future/update-one/cursed-plush/paw/review/poses.pdf) are ready for Alan to judge. The new paw replaces the rigid one.

## STATE
Local Play with the ordinary desk camera restored, Cursed Plush equipped, no changes to First Fold. Confirm with `python -B tools/studio_cli.py list_roblox_studios`. About eleven minutes. No subagents or recorded token totals.

## NEXT ACTION + PLAN
Get Alan's visual judgment. Check the motion during actual flying, performance with a full room and another player. Do not assume the pilot likes the timing based on the controlled pose checks.

## DECISIONS & WHY
[Finger curl at rest and spread on lift](../../docs/decisions/2026-12-16-cursed-plush.md#paw). The new topology shares one material and preserves the original number of visible parts.

## CONSTRAINTS / PRINCIPLES
Only the existing local ThreeMaps FlightTest. The server has no paw geometry. Retain HullMotion and other independent changes. No uploads, cloud edits, or sales.

## CARRY NOTES / GOTCHAS
Use [the current build and check instructions](../../future/update-one/cursed-plush/README.md#paw-trial). Earlier lab-only and classroom staging exports predate the paws. Preserve the independent local changes before any later full rebuild. The older study folder measures the rejected sculpt. Keep its sections.csv for make.py.

## WHAT SHIPPED / OTHER QUEUED
The vault includes the flex poses, animation, material and [checks](../../docs/playtests/2026-12-16-cursed-plush.md#finger-motion). No game balance or other cosmetic changes.

## KNOWLEDGE UPDATED
451 pages passed `python -B tools/check_docs.py`. Updated state, decision, trial results, system and art notes.

## POINTERS
[Prior handoff](handoff-2026-12-16-update-one-lane-plush-paw.md). Packed rig in Vault/PlushReview/Paw/Plush Paw.blend with animated shape keys.
