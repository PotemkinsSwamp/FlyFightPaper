# Flight Club | January 1, 2027 | Volcano stands built

**Labels:** kind=product+ui · lane=update-one · branch=codex/update-one · issues=none · areas=future/flight-club,docs/playtests
**Time:** 2027-01-01 21:39 -05:00

**START HERE.** Review the [Studio captures and play checks](../../docs/playtests/2027-01-01-flight-club-build.md) with Alan. The same unpublished local walkthrough now has the detailed volcano build. He is evaluating the art in Codex.

## STATE

- Local f7d8603e0 matched snapshot 5a1dcd8ac before this record. Check `git diff --exit-code HEAD origin/codex/update-one` in the Update 1 worktree.
- FlightClub.rbxlx last seen in local Play. Verify with `python -B tools/studio_cli.py list_roblox_studios`. Do not start a second place.
- From future/flight-club, `python -B town.py`, `python -B build.py --check`, `luau-compile --null (Get-ChildItem -Filter *.luau).Name` and `luau checks.luau` passed.
- No subagents. Roughly 26 minutes elapsed on this pass. Token usage unavailable.

## NEXT ACTION + PLAN

Get Alan's walking-height feedback. Resolve the visible problems first and measure phone cost before scaling this up. Leave live queues and other locations alone unless directed.

## DECISIONS & WHY

Use the original game pictures and models plus Roblox parts for new scenery. The [plaza direction](../../docs/decisions/2027-01-01-flight-club-plaza.md) covers the rare upload exception. No new asset was needed.

## CONSTRAINTS / PRINCIPLES

Use the local [build guide](../../future/flight-club/README.md). Keep the real map unchanged and both published games isolated. The two older studies retain their earlier geometry.

## CARRY NOTES / GOTCHAS

The normal game camera can claim the view after using a scope. Test walking away, pressing a shortcut while seated and opening and closing a game menu. Practice props and court spots are demonstrations. Check actual phones and full crowds before shipping.

## WHAT SHIPPED / OTHER QUEUED

f7d8603e0 Build the volcano Flight Club with Roblox parts and existing game artwork. Code pushed. Nothing published on Roblox.

## KNOWLEDGE UPDATED

Design, source guide, decisions, playtest and current state updated. 553 reachable pages passed the docs check. No handoff memory helper here.

## POINTERS

[Menu history](../../future/flight-club/DESIGN.md). The Studio record points to built.html with the before, concept and game comparisons.
