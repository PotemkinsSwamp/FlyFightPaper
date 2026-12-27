# The desk's stats sheet steps away while the end-of-match vote is up (phones, then every screen)

**Decided:** 2026-12-05 (Alan)  
**Status:** over: there is no vote any more ([the break in your Hangar](2026-12-26-the-break-in-your-hangar.md), 2026-12-26)

## Decision
On a phone, while the end-of-match vote cards show at the desk, the desk's stats sheet (Health, Speed, Lift, Boost)
is hidden, and it comes back when the vote ends. **Widened 2026-12-05 (Alan): every screen.** The first ruling left
computers alone because we had told him the cards sat clear there; a Play check showed the Free-for-all card over the
Health and Speed rows at 1920 x 1080 and 1366 x 768 too ([before](../../.planning/beta-checks/pc-1080-vote-over-stats.jpg),
[after](../../.planning/beta-checks/pc-1080-vote-stats-hidden.jpg), [phone after](../../.planning/beta-checks/phone-vote-stats-hidden.jpg)).

## Why
On a phone the vote cards lay over the stats sheet ([picture](../../.planning/beta-checks/phone-vote-over-desk.jpg));
nobody needs the stats during the vote. Pages: [menus and HUD](../systems/menus-and-hud.md), `src/client/DeskHangar.luau`
(the stats sheet and its rows are separate pieces of the desk's left group), `src/client/RoundEnd.luau` (the vote; it sets `VoteOpen` on the shared folder while the vote is up).
