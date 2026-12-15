# HANDOFF | 2026-12-15 | Full mini profile themes

**Labels:** kind=ui | lane=update-one | branch=codex/update-one | issues=none | areas=future/update-one,docs
**Time:** 2026-12-15 17:57 -05:00

★ START HERE. Review the saved local ThreeMaps FlightTest with Alan. Open My Profile and switch between Cursed Plush, Honeycomb and Mint Lines. The theme should continue through the last stat row. Read the [mandatory checklist](../../future/update-one/album/CARD-CHECKLIST.md) before any further pilot art.

## STATE
- Before this note local 3c754392b and snapshot c571fe3c0 had matching trees. Verify with `git diff --stat HEAD origin/codex/update-one`.
- `python -B future/update-one/flight_album.py` validated 17 themes. `python tools/check_docs.py` passed. See the [Play checks](../../docs/playtests/2026-12-15-whole-profile.md) for coverage and limitations.
- Existing ThreeMaps-FlightTest.rbxlx saved locally, both changed modules verified, Play restarted. Verify with `python tools/studio_cli.py list_roblox_studios`. Everything unlocked, Cursed Plush, Golden Claw and Master Collector on the main menu.
- Codex only, no agents or paid services. About 20 minutes including Play and documentation. Token and context totals unavailable.

## NEXT ACTION + PLAN
Review with Alan. Check real phone readability and live podium and fold cam before release. Resume the [Update 1 backlog](../../future/update-one/BACKLOG.md) when asked.

## DECISIONS & WHY
See [Alan's choice of B](../../docs/decisions/2026-12-15-whole-profile.md) and the [vault guide](../../future/update-one/README.md#pilot-album). Keep the tall paper and public banner separate so neither texture needs downsampling.

## CONSTRAINTS / PRINCIPLES
Update 1 vault only. Follow AGENTS.md and the [integration checklist](../../future/update-one/INTEGRATION.md). No beta edits, asset uploads or publishing.

## CARRY NOTES / GOTCHAS
Reinstall the vault texture cache after Studio updates. Run both server suites on a level pilot. The unlocked test pilot correctly rejects trial progress operations. Stopping Play discards the test selection.

## WHAT SHIPPED / OTHER QUEUED
- 3c754392b includes all 17 full themes, narrow exports, neutral paper and crayon art, catalogue palettes, packer, checks and checklist.
- Earlier payout and perks design review still open. No change to account data or reward rules.

## KNOWLEDGE UPDATED
Ranks, vault guide, card checklist, decision and playtest updated. Docs check passed on 424 pages. No incidents.

## POINTERS
The sibling Vault folder contains BeforePlush.jpg, WholeProfileFinish.jpg, FullPlushProfile.jpg, LiveFront.jpg and LiveBack.jpg. The last two are temporary review layouts captured in Play. The editable layout study is in PilotIdentity/WholeProfile.html.
