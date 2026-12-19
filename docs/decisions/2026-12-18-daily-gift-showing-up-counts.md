# Daily gift: showing up counts, gifts wait until claimed

**Decided:** Alan, 2026-12-18 (night). **Replaces** the claim rule in the [daily gift plan](../plan/DAILY-GIFT-PLAN.md)
("Claim opens it"); the 28 days, the streak save and the prestige ladder stay.

## What was wrong
A day counted only when Claim was pressed. A player who joined and pressed X was treated as having missed the day:
the next day the game asked them to save the streak (free once, then Robux) or drop back. Alan: "if one goes unclaimed,
it should stay unclaimed and should still be there. As long as someone keeps showing up every day, it doesn't matter if
they claim it or not, the reward should still be there for them to claim. But we need some way for them to claim them
that isn't just only a pop-up."

## The rule (his yes to all six points, and his three calls)
1. **Showing up is what counts.** The first time a player reaches the main menu on a day (UTC), the calendar moves on
   one day and that day's gift goes onto a waiting pile. No match needed ("menu counts").
2. **Waiting gifts stay until taken,** also after a real miss ("earned gifts stay").
3. **One Claim takes everything waiting** ("one Claim"); boost gifts add their minutes; chests go to the earned chests.
4. **Where:** the page that pops up once a day at the main menu, and the calendar any time (Rewards > Treasure Map >
   Daily gift).
5. **Finding it again:** the main menu's Rewards shows its red "!" while a gift waits, and the map's "Daily gift"
   button shows "!" with the count. Nothing on the hangar's chest ("that would be a menu thing"), no new menu button.
6. **A missed day is a day never joined.** The save note, the free save and the Robux save are unchanged for those.

My calls, his to reverse: while the "You missed N days" question is unanswered, a day the player joins is not counted as
another missed day, and earns no gift until they answer (the row can't move while it may still be sent back).

## Why it should work
A streak holds by what the player would lose ([player psychology](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md),
P2: strong for money, medium for games). Losing it by pressing X is a loss the player did nothing to deserve: my
opinion, not a study. What we count: gift claims by where they were made (pop-up or calendar), and next-day returns.

## Built
See [economy and shop](../systems/economy-and-shop.md) and [menus and HUD](../systems/menus-and-hud.md).

Back to [decisions](README.md)
