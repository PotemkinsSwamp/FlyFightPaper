# Hangar buy row: Paper and Robux side by side; a locked part costs the part plus a skip that falls as you level

**Decided:** 2026-12-05 (Alan)  
**Status:** buy row built ("looks good"); skip price built in the Hangar, shop and fold offer, not yet seen in Play; the
skip products and the prestige wording wait (below) ([planes and hangar](../systems/planes-and-hangar.md),
[economy and shop](../systems/economy-and-shop.md#products), [shop prices plan](../plan/SHOP-PRICES-PLAN.md))

## Decision
- **Layout A:** trying on a part you don't own, the right page's bottom row is a yellow "1,600 Paper" button, a green
  Robux button with its price and a red Cancel. Above your level the Paper button is greyed with a padlock and "Level 20".
- **A Robux price has two halves:** the part (its Paper at the big pack's rate, the approved table) and, above your
  level, a **skip cost: 10% of the part's price for each level away, never more than the part's price**. The total is
  rounded up to end in 9 (`CommerceRules.partRobux`). The page shows both halves: "Level 20, or skip it: 999 part +
  1,000 skip." At your level: "1,600 Paper, or Robux: cheaper than Paper packs." (true for every part; a test checks).
- Cardboard Gunship (999 R$, level 20): level 5 or lower 1,999; level 15 1,499; level 19 1,099; level 20 999 or 18,500
  Paper. Why it falls: Phantom Forces lowers a gun's early price as your rank nears (an old blog and player talk, not
  confirmed); Alan liked it over a flat 1.5x.
- **Roblox's prompt names the skip:** one product per part and levels away, named like "Cardboard Gunship + skip 5
  levels" (Alan: "the part plus skip level requirement", not "early access"). Roblox's own sales page then counts each
  one, which is the measure (who buys how far early); no code of ours needed.
- **Prestige (Update 1):** a part bought with Robux stays yours; a prestige only locks it again until its level, and
  skipping again costs just the skip half (the 10% a level, no part price). Parts bought with Paper go back as now.
  Players are told where they buy, not first at the prestige screen (Alan: telling them only then "feels kind of
  messed up"), plus the prompt name and a line on the prestige screen.

## Why
Alan wants paying to be honest without nagging: the price says what it is made of, the prompt names the skip, and the
prestige rule is said beside the buy button once prestige exists. The skip is the early access; the part is yours.
Research (2026-12-05): no study tests selling an item outright for Robux beside the currency; a small lab study found
people spend more freely in a game's own currency ([Aalto](https://research.aalto.fi/en/publications/economic-decision-making-in-free-to-play-games-a-laboratory-exper/)),
so the direct buy is a convenience, measured by Roblox's sales numbers. Roblox's rules ask only that players know
what they buy ([monetization](https://create.roblox.com/docs/production/monetization)); no rule found against a
prestige re-locking a paid part.

## Still to do
- Before live sales: create the skip products (about 29 parts x 10 steps) and switch them on; until then the server
  refuses a locked part's plain product (`CommerceService` "skip_unmapped"), so it is never sold at the part's price.
- **The Prestige words before the buy box: built 2026-12-13** (Alan 2026-12-12: before the beta; 2026-12-13: "too
  wordy to put as the bottom note", so "the note pops up and then they have to press buy again", and it shows the
  part's price and the price of getting it early). Every Robux part button (the Hangar's buy row and its "Not enough
  Paper" note, the fold offer card, the shop's Featured and Today's parts cards) opens one note of layered paper
  (his word the same day on the first build: no sticky note and tape, "something with layers": a cream sheet, the
  name on a pinned paper strip over its top edge, each price on a pinned notebook slip; yellow on a dark plate
  was "incredibly difficult to see", so the name is white with a dark edge on a blue pinned strip, his pick of three: "blue strip"): the part's
  name, "The part: 599 Robux", above your level "To get it before Level 26: 600 Robux", then "You own this part
  forever. After Prestige, reach Level 26 to use it again for free." and, when a skip is sold, "Only the level skip
  expires."; Buy (the total) opens Roblox's box, Cancel closes (`src/client/PartBuyNote.luau`, words in
  `CommerceRules.prestigeWarning`). Seen in Play in both versions, shown from a script; the four buttons' taps and a
  phone screen not yet seen. Prestige stays off; no price changed.
  **His look, 2026-12-13:** the note works from the Hangar's buy row, its "Not enough Paper" note and the shop. That
  "Not enough Paper" note was still the old sticky note ("I really hate it"; its layers had no depth): rebuilt the same day
  on the buy note's paper (title on the pinned blue strip, the price and "You need N more." in red on pinned slips, Get
  Paper on Paper's yellow strip, Unlock now, X). The fold card needed a bot with a paid part: Dev > Match > Fold card.
- Update 1: the prestige screen's line.
- Open for Alan: parts bought with Robux before Update 1 never saw the prestige line; whether they ever re-lock.
- Starter pack's crossed-out price keeps the wings' plain part price (the lower, safe anchor).
