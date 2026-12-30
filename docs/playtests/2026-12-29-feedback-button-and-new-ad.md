# The feedback button and the new ad's first evening (2026-12-29)

Alan: "Have we gotten any feedback from the feedback button, or has the analytics shown any changes? Because I started a new ad campaign, so I'm really worried about like today." Match records up to 2026-12-30, 02:03 UTC, and Roblox's analytics, read through its analytics API with the key in `.env` (Chrome did not answer at first); the ad's page was read at about 21:20 Alan's time.

## The feedback button
**No player has ever sent anything.** The only report is Alan's own test of December 20. Roblox lists one store of reports, and `FeedbackSent` has never arrived. The Feedback page was open for 19 seconds in total, all players together, up to December 25 (the newest day Roblox had filled in): hardly anybody opens it. Not proven: a live report since version 2284, because the storing changed afterwards (one store per player, 2026-12-20).

## The new ad
New arrivals jumped at about 18:30 UTC (1:30 pm Alan's time), from 1 to 6 per half hour to about 20. The ad's page counts 249 plays, so most of them come from the ad. The same public version (2516) throughout.

| New players | Dec 28 03:00 to Dec 29 18:00 (352) | Since Dec 29 18:00 (296) |
|---|---|---|
| Finished the first match | 51% | 69% |
| Played a second match | 35% | 50% |
| Left within the first minute | 18% | 9% |
| Flew 5 minutes or more | 15% | 24% |
| Middle frames a second | 48 | 38 |
| Under 30 frames a second | 22% | 30% |
| Slow devices (sum over 2 ms) | 32% | 48% |

- The first two rows are far more than chance. The same hours a day earlier (107 new) give 48% and 36%, so it is not the time of day.
- The frames fell because half of these players have slow devices. Under 30 frames a second 61% finished and 46% played again (83 people); above it 77% and 57% (194).

**The ad's page** (its numbers can run up to 48 hours behind):

| Campaign | Spent | Seen | Clicked | Plays | A play costs |
|---|---|---|---|---|---|
| New: "Only longer plays", all players, still "Learning" | $1.77 | 5,470 | 7.6% | 249 | 0.7 cents |
| Old: "Roblox Kids and Select", December 22 to 26 | $63.93 | 83,465 | 3.5% | 1,421 | 4.5 cents |

Alan does not want a one-tap thumbs up or down after the second match (2026-12-29: "No, don't add it").

## Roblox's own numbers

| Day | Players | Average session, minutes | New players back the next day |
|---|---|---|---|
| Dec 26 | 260 | 4.6 | 1.7% |
| Dec 27 | 237 | 4.1 | 3.5% |
| Dec 28 | 252 | 5.6 | not out |

- December 27 is the first day of version 2515. 3.5% is about 8 of 227 people: better, too few to be sure, and shooters' middle is 8.2%.
- New players from Home who left within a minute: 26%, 17%, 13% on December 26, 27 and 28.
- Votes: 8 up, 6 down.

Back to [playtests](README.md)
