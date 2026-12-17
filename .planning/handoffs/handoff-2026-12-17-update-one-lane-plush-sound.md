# Loose Threads and the Cursed Plush sound trial | December 17, 2026

**Labels:** kind=product · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one
**Time:** 2026-12-17 01:13 -05:00

START HERE. [Sound trial](../../future/update-one/cursed-plush/sound/README.md) and [checks](../../docs/playtests/2026-12-17-plush-sound.md).

## STATE
ThreeMaps FlightTest in Play with Cursed Plush and Loose Threads equipped. Check current sessions with python -B tools/studio_cli.py list_roblox_studios. No subagents or measured token totals.

## NEXT ACTION + PLAN
Review Dev > Sound > Hear all ten Plush guns and test in combat. Try Dev > Match > Awaken Plush in flight. Check with a second client and earn a real scoring streak before release.

## DECISIONS & WHY
Alan accepted the trail and requested upload. Its six images and five mesh parts now use approved Roblox IDs. Kept the ten distinct projectile shapes. Double-sided rendering prevents hollow silhouettes. The sounds are a new trial.

## CONSTRAINTS / PRINCIPLES
Update 1 vault only. Leave First Fold alone. Follow the [approved art process](../../future/update-one/assets/README.md). No sound uploads until review.

## CARRY NOTES / GOTCHAS
The local sound cache needs reinstalling after Studio updates. Run the asset binding step after a fresh build to set the projectile and trail textures. The preview and real combo share the same cue.

## WHAT SHIPPED / OTHER QUEUED
Vault only. No published changes. See [Secret work](../../future/update-one/BACKLOG.md).

## KNOWLEDGE UPDATED
[Combo](../../docs/systems/planes-and-hangar.md#where-it-stands-2026-12-17), audio, trail, asset guide, decision, test and state updated. python -B tools/check_docs.py passed.

## POINTERS
[Previous handoff](handoff-2026-12-17-update-one-lane-awakening.md). See local Vault/PlushReview/Paw/PlushProjectiles.jpg and PlushVoiceFlight.jpg.
