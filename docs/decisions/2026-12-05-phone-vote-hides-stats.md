# Phones: the desk's stats sheet steps away while the end-of-match vote is up

**Decided:** 2026-12-05 (Alan)  
**Status:** not built yet (next beta session's first job)

## Decision
On a phone, while the end-of-match vote cards show at the desk, the desk's stats sheet (Health, Speed, Lift, Boost)
is hidden, and it comes back when the vote ends. Nothing changes on a computer, where the cards already sit clear.

## Why
On a phone the vote cards lay over the stats sheet ([picture](../../.planning/beta-checks/phone-vote-over-desk.jpg));
nobody needs the stats during the vote. Pages: [menus and HUD](../systems/menus-and-hud.md), `src/client/DeskHangar.luau`
(the stats sheet and its rows are separate pieces of the desk's left group), `src/client/RoundEnd.luau` (the vote).
