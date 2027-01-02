# The bots follow each player, and a bot is a list of skills with weights

**Decided by:** Alan, 2027-01-01, after hearing that the first numbers rested on 600 matches, 20 of them by good players.

> "You haven't gotten a good sample. So ... the bots are going to have to adapt as new players come in."
> "To each player from their own fights. To everyone as more people play. And a level above the hardest, yes."
> "They're all skills that the bots have. To adapt, all they need to do is the percentages of things need to be adjusted. Essentially like weights need to be adjusted."

## What it means
- **One ladder, 0 to 5.** Every skill is a number on it: how well a bot aims and turns, how often it does a thing, how much it likes each move. No yes-or-no is left: a habit is a share, asked again every few
  seconds. 1 to 4 are rookie to ace; 0 is below the rookie, 5 above the ace. No bot gets more health, speed or damage.
- **Each player moves along it by their own fights with bots** until they win the share Alan wants: 65 of 100 (levels 0 and 1), 60, 50, 40 (4 and 5). Only between matches, at most three quarters of a level at a time.
- **The finishing place no longer counts against bots** (it did since 2026-12-08): walls cost places, and a wall is not a fight lost. Against people it still does.
- **For everyone:** the match records now carry each bot's level, and `python tools/read_matches.py` shows what people really win at each level. Nothing is changed by itself yet: from 300 fights and 30 people a level, Alan
  decides on moving a level's numbers.
- **Crashing is a skill too** (Alan, the same evening: "yes, build the crashing next"): weak bots see a wall late now and then, aces almost never. Less often than real new players, so there is still somebody to shoot down.

Builds on [bots at the players' skill](2026-12-08-bots-at-players-skill.md) and [the curve](2027-01-01-bots-on-a-curve.md). The page: [bots](../systems/bots.md).

Back to [decisions](README.md)
