# HANDOFF | 2026-12-15 | Integrated ID and title selection in FlightTest

**Labels:** kind=ui+data · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one,docs
**Time:** 2026-12-15 16:50 -05:00

★ START HERE. Alan chose B and requested the Titles tab in the existing FlightTest. Review the profile with Alan. The headshot, rank, title and stamp should stay readable through changes of card and title.

Read [the album guide](../../future/update-one/README.md#pilot-album) when needed.

## STATE
- Before this note, c72ce14ba matched snapshot ef4f08381 by tree. Verify with `git diff --stat HEAD origin/codex/update-one`.
- [Play checks](../../docs/playtests/2026-12-15-integrated-id.md) passed. Run both returned functions on the local Studio Play server at the menu. Recheck docs with `python tools/check_docs.py`.
- ThreeMaps-FlightTest.rbxlx saved locally and restarted. Check `python tools/studio_cli.py list_roblox_studios`. Local file only, no cloud place.
- No agents or paid services. About 20 minutes including Play and verification. Primary context and token counts unavailable.

## NEXT ACTION + PLAN
Get Alan's visual feedback on the ID and picking a title. Phone input still needs real hardware. The [backlog](../../future/update-one/BACKLOG.md) covers later achievements, rewards and integration. Agree on the map goals before implementing them.

## DECISIONS & WHY
[B keeps the photo and lettering intact](../../docs/decisions/2026-12-15-integrated-id.md). The mint paper means trying on. A check means equipped.

## CONSTRAINTS / PRINCIPLES
Follow AGENTS.md and the [integration checklist](../../future/update-one/INTEGRATION.md). Keep changes in the isolated vault until authorized.

## CARRY NOTES / GOTCHAS
- Stopping Play clears the practice purchases and preview loadout. Refresh album_cache.ps1 if Studio updates.
- The earlier flight log audit found different scoring definitions for team place and targets. Agree on overall place versus podium and uncapped hits versus scoring hits before changing those definitions. The Last Paper payout and Prestige paper redesigns remain separate concepts.

## WHAT SHIPPED / OTHER QUEUED
- c72ce14ba integrated the two IDs, album tab and wearable title checks. Snapshot ef4f08381.
- No changes to the beta, live account records, reward definitions or prices.

## KNOWLEDGE UPDATED
Updated the vault guide, goals page, ranks code list, decision and playtest record. Docs checker passed on 419 pages. No incidents.

## POINTERS
The sibling Vault folder contains PilotIdentity/Integrated.png, PilotIdentity/Titles.png, IDAlbumFinal.jpg, IDProfileFinal.jpg and IDPhoneTest.jpg. PilotCard.luau renders the ID. PilotAlbum.luau manages preview state. FlightProgress.luau and Achievements.luau check the title.
