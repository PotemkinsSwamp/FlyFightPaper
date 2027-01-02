# Flight Club | January 1, 2027 | Volcano concept review

**Labels:** kind=product+ui · lane=update-one · branch=codex/update-one · issues=none · areas=future/flight-club,docs/playtests
**Time:** 2027-01-01 21:10 -05:00

**START HERE.** Alan continued in Codex. Compare the ten paintovers against the actual walkable shell in [the Studio record](../../docs/playtests/2027-01-01-volcano-plaza.md). Wait for his visual feedback before building final pieces.

## STATE

- Before this note, local 4c4add385 matches remote snapshot 544772769 by tree. Check with `git diff --exit-code HEAD origin/codex/update-one`. Leave unrelated files alone.
- Existing unpublished FlightClub.rbxlx in local Play at last check. Verify via `python -B tools/studio_cli.py list_roblox_studios`. No published changes.
- In future/flight-club, `python -B town.py`, `python -B build.py --check` and `luau checks.luau` passed. No subagents. About 18 minutes elapsed. Token details unavailable.

## NEXT ACTION + PLAN

Take Alan's notes on the concepts and location. For an accepted station check measured approach and side clearances with real pilots, then build and compare against the matching view when directed. Keep the physical layout authoritative where drawings disagree.

## DECISIONS & WHY

The full chamber and matching photographs were explicit instructions. [Plaza direction](../../docs/decisions/2027-01-01-flight-club-plaza.md). Autopilot was the additional opportunity, now settled.

## CONSTRAINTS / PRINCIPLES

One local file, no public code, uploads or publishing. Only the volcano layout changed. Same map, six inward-facing stations, opposite decks, independent player progression.

## CARRY NOTES / GOTCHAS

Use assembled visitors for body size. Check bench release, crowd paths and mobile in real Play. Keep four court signs and one main crest per exit. Generated pictures are suggestions.

## WHAT SHIPPED / OTHER QUEUED

4c4add385 Center the Flight Club walkthrough in the volcano and open both decks. The finished stations, actual queue and live bot takeover remain out of scope.

## KNOWLEDGE UPDATED

Updated the guide, design record, decision, Studio camera table and state. Documentation checker passed for 552 pages. No handoff helper in this checkout.

## POINTERS

[Menu history](../../future/flight-club/DESIGN.md) and [local controls](../../future/flight-club/README.md). Gallery and portable pack are in the local art folder listed in the Studio record.
