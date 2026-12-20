# Back goes back to where you were

**Decided by:** Alan, 2026-12-20, after the shop's "All skins and trails are in the hangar": Back left him in the Hangar's room, not in the shop.

> "Back takes you back to where you were, not back to somewhere else. And that should apply globally."

## What it means
- Every page's Back or X returns to the page or thing it was opened from, as it was left: the shop on the same tab, the part you were trying on, the Pit stop sheet, the report card.
- A page opened over the live game goes straight back to the game, never to the Menu's clipboard.
- The Hangar opened straight on Customize leaves from there: its room is not where you were. Customize opened from the room goes back to the room.

## How
`MenuController` keeps a trail of the pages under the one that shows (`goBack`, `Menu.show`); every page's Back is that one function. A new page gets it by being opened with `Menu.show` and given `back=goBack`; a thing in the world that
opens a page passes what to open again (the Pit stop's Customize). Checked with `backs` and `backs2` of [the click check](../workshop/testing.md#the-click-check).

## The same night, in the shop
- **The starter pack's green price buys the pack.** No chest page between; its chest's prizes and chances are behind a "Prizes & odds" button on the pack, and the chest opens by itself when it comes.
- **A deal clicked opens as a pop-up over the Deals** (the drawn sky, the tier, the name, the price), instead of turning the shop to Featured.

Back to [decisions](README.md)
