# After a chest: back where you were, Buy another, papers made like the chest

**Decided:** 2026-12-15 (Alan)
**Status:** built and checked in Studio at PC and phone size. The papers are **stand-in files in Studio's own folder until
his upload go**: not for publishing yet.

## Decision
- **Done (and Wear) go back to the page you were on** ("if that's the chest menu it should take you there"): the chests, on
  the same chest, or the Shop's cards. Before, the chest page closed and left you on the main menu.
- **Buy another** beside the opened chest, "so people can easily continuously buy the same chest over and over", with a
  **Robux button under the Paper one**.
- **The papers the words and buttons sit on match the chest that was opened, in layers:** ruled notebook paper on kraft
  (Paper), coral on pink with the stickers (Sticker), teal on cardboard with the rosette (Blue Ribbon), golden orange on
  navy with the foil star (Golden Star). The big prize sheet shows the chest's two papers round its edge.

## Claude's smaller calls ("we need QOL adjustments like these")
- Earned or bought chests still in stock open first ("Open another, 2 left"); short of Paper the sign says "Need 800 Paper".
- Prizes & odds opposite Buy another: the odds moved with the last chest, and Roblox wants them in reach of every buy.
- A tap while a chest opens hurries it, and a chest from Buy another skips its rise (about 1.8 s instead of 2.3).
- The page behind no longer changes while the chest opens (its new numbers and "X is yours!" gave the prize away).
- Back on a buy page opened from a Shop card returns to the Shop. Closing Roblox's window without buying gives the
  button back instead of "Waiting for the purchase".
- The buy buttons ignore the first 0.4 s, and on phones the two prices' tap areas meet without overlapping.
- Only chests opened from a chest page offer it (not the welcome chest, gifts, missions or the Free chest).

## Code
`HangarChests` (`Chests.another`, `receive`), `ChestOpening`, `ChestPapers` and `ChestPapersLayout`, `MenuController`
(the page behind waits). Pictures from Codex's four sheets, cut and packed by `.planning/chest-sure/build/pack.py` into
`assets/ui/chestpapers/ready/`. Presses are counted as the screen "buy another" (seconds after the prize showed). Looks:
`.planning/chest-sure/for-alan-3-papers.jpg`. The chance bar: [its own note](2026-12-15-chest-chance-climbs.md).
