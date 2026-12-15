# HANDOFF | 2026-12-15 | Pilot journal

**Labels:** kind=ui | lane=update-one | branch=codex/update-one | issues=none | areas=future/update-one,docs
**Time:** 2026-12-15 18:31 -05:00

★ START HERE. Review the [new pilot journal](../../docs/decisions/2026-12-15-profile-journal.md) with Alan in the existing local ThreeMaps FlightTest. Check that he likes the My Profile and Level rewards spreads before further design work.

Read the [vault guide](../../future/update-one/README.md#flight-log) on demand.

## STATE
- Local 8f3316783 and snapshot a23d17e93 matched before this note. Verify with `git diff --stat HEAD origin/codex/update-one`.
- [Checks](../../docs/playtests/2026-12-15-profile-journal.md) passed, including NavigationChecks in new Play. Run `python tools/check_docs.py` and `python -B future/update-one/flight_album.py`.
- Saved ThreeMaps-FlightTest.rbxlx locally. Play restarted with My Profile open on the unlocked pilot, Cursed Plush, Golden Claw and Master Collector. Confirm with `python tools/studio_cli.py list_roblox_studios`.
- Codex only, no agents or paid services. About 30 minutes with Studio. Token totals and context unavailable.

## NEXT ACTION + PLAN
Review the player view with Alan. Check physical phone input before release. Follow the [backlog](../../future/update-one/BACKLOG.md) on request.

## DECISIONS & WHY
Use the existing album art and desk. All regular actions remain accessible with test controls hidden. See the decision above.

## CONSTRAINTS / PRINCIPLES
Keep this in the local Update 1 vault. Follow AGENTS.md and the [integration checklist](../../future/update-one/INTEGRATION.md). No beta changes or publishing.

## CARRY NOTES / GOTCHAS
The combined screen uses the normal Preview flight snapshot. Its presentation and routing live in ProfileView. The standalone sample keeps its own legacy screen. Do not reinsert the old profile layout patches in the Python installers. Use the level account to see the Test tab. NavigationChecks starts from the main menu and waits for the opening animation.

## WHAT SHIPPED / OTHER QUEUED
- 8f3316783 updated profile, rewards, award and Prestige presentation and the button checks. No new texture uploads, stat rules or reward changes.
- Carry forward the [pilot art checklist](../../future/update-one/album/CARD-CHECKLIST.md).

## KNOWLEDGE UPDATED
Vault guide, ranks, decision and Play checks updated. 426 pages passed. No incidents.

## POINTERS
Sibling Vault includes PilotJournalReady.jpg, JournalLevel.jpg, JournalPrestige.jpg and JournalAchievements.jpg. The earlier full-card work is in [the previous handoff](handoff-2026-12-15-update-one-lane-whole-profile.md).
