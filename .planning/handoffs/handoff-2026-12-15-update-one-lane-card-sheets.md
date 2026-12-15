# HANDOFF | 2026-12-15 | Full-height pilot artwork and complete test collection

**Labels:** kind=ui+data · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one,docs
**Time:** 2026-12-15 17:16 -05:00

★ START HERE. Open the [card checklist](../../future/update-one/album/CARD-CHECKLIST.md) before any new pilot card. Review the saved local FlightTest with Alan. Mint Lines should be one sheet from top to bottom, and switching back to the level account should restore the previous design.

Read the [vault guide](../../future/update-one/README.md#pilot-album) on demand.

## STATE
- Before this note, local 84ad82e9a and snapshot 1c88146027 had matching trees. Verify with `git diff --stat HEAD origin/codex/update-one`.
- Run `python -B future/update-one/flight_album.py` and `python tools/check_docs.py`. Both passed. See the [test record](../../docs/playtests/2026-12-15-card-sheets.md) for Play checks.
- Existing ThreeMaps-FlightTest.rbxlx saved locally and reopened. Check `python tools/studio_cli.py list_roblox_studios` for local Play. The test pilot was left with everything unlocked, All Aboard, Golden Claw and Master Collector.
- No agents or paid services. About 22 minutes including Studio and docs. Primary token and context figures unavailable.

## NEXT ACTION + PLAN
Review profile and album choices with Alan. Try actual phone input before release. Next [backlog](../../future/update-one/BACKLOG.md) item is choosing map achievements with Alan. Hold implementation of new goals until requested.

## DECISIONS & WHY
See the [full-height card decision](../../docs/decisions/2026-12-15-card-sheets.md). New designs start tall. The original 17 cards have a dedicated retrofit path. New cards use Pack card in CardSheets.html.

## CONSTRAINTS / PRINCIPLES
Follow AGENTS.md, the vault's AGENTS.md and [integration checklist](../../future/update-one/INTEGRATION.md). No beta sync or live profile grants.

## CARRY NOTES / GOTCHAS
- Reinstall the local textures with album_cache.ps1 after a Studio update. Errors should point back to the checklist. Visual seam and readability checks still need human review.
- Stopping Play discards the test account. Use Dev > Account to switch after restarting. Achievement ownership is separate from actual telemetry.
- Earlier flight log scoring differences and the separate payout and perks art studies remain open.

## WHAT SHIPPED / OTHER QUEUED
- 84ad82e9a added full-height sheets, checklist, validation and the complete test collection. Remote snapshot 1c88146027.
- No new reward models, beta edits or publishing.

## KNOWLEDGE UPDATED
Updated project memory, vault instructions, album guide, rank and achievement notes, decision and playtest. Docs checker passed on 422 pages. No incidents.

## POINTERS
The sibling Vault contains MintFinish.jpg, TrainFinish.jpg, WorldGallery.jpg and WorldGalleryTail.jpg. The saved place was checked against the changed module sources. CardSheets.html and flight_album.py define the sheet contract.
