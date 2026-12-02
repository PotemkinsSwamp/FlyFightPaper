# Daily and playtime rewards next to Wings Fight (2026-12-01)

Alan asked (2026-12-01, [decision](../decisions/2026-12-01-daily-gift-direction.md)): how do our daily gift (all 28
days) and our playtime map compare with Wings Fight; is 2 hours the right time for the map's chest or should it be
longer; and what should saving a missed day cost. Wings Fight facts come from the
[teardown](WINGS-FIGHT-TEARDOWN-2026-11-29.md) of Alan's one recorded visit; ours from `config/economy.json`,
`config/looks.json` and the [playtime plan](../plan/PLAYTIME-REWARDS-PLAN.md).

## The short answer
- **Wings Fight gives very little free money and a big item at the end.** Its day-1 gift (500 coins) is about 20
  seconds of fighting; a play-time gift (+100 coins) about 4 seconds. The pull is the thing at the end: a plane on
  day 7, a jet as the last play-time gift. Adopt Me does the same over 30 days (small Bucks climbing, a legendary pet
  egg on day 30).
- **Ours gives much more free Paper.** Our day-1 gift (100 Paper) is about 1.3 minutes of play, four times Wings
  Fight's share. The playtime map adds about 35% on top of what two hours of matches pay (80% with its chest); Wings
  Fight's gifts add about 1% plus the jet. **The map is the outlier, not the daily gift.**
- **Our 28-day row is already big at the end.** Its four chests are worth 22,500 Paper at shop prices (the day-28
  Golden Star chest alone 12,000 Paper or 539 R$, 57% Legendary, 10% Mythical). What's weak is its first week and
  that the Paper days repeat the same 100-300 every week.
- **Roblox ranks games by days played, not hours.** Its recommendations track each player's days played on day 1,
  days 2-7 and days 8-28 ([playtime plan](../plan/PLAYTIME-REWARDS-PLAN.md#what-keeping-players-is-worth-looked-up-2026-11-25)).
  So value is better moved from one long day (the map) to many days (the gift). Opinion built on that fact.
- **Saving a missed day:** Snapchat does exactly Alan's idea (first save free, then paid; $0.99 in early reports,
  now set per country). Wings Fight sells Skip Day for 25 R$ (it skips waiting, it doesn't save a missed day). Adopt
  Me's paid subscription stops resets. No Roblox game with a paid save was found.

## What was found
### Free money as minutes of play
| | Wings Fight | Fly Fight Paper |
|---|---|---|
| What playing pays | about 1,500 coins a minute (Alan, rank 8) | about 78 Paper a minute (about 4,000 an hour) |
| Daily gift, day 1 | 500 coins: about 20 seconds | 100 Paper: about 1.3 minutes |
| Daily gift's big prize | day 7: an exclusive plane | day 7, 14, 21, 28: Paper, Sticker, Blue Ribbon, Golden Star chest |
| Daily row length | 7 days | 28 days, then it starts over |
| Play-time gifts | 7 a join, a few minutes apart (timers seen at 3:29 and 4:40), start over every join; +100 coins: about 4 seconds; the 7th a jet | 16 stops, one every 7.5 minutes, keep the day's progress; 1,800 Paper, four boosts and a chest by 2 hours |
| Missed day | restarts at day 1 | restarts at day 1 |
| Paid shortcut | Skip Day, 25 R$ (20 with Plus) | none |
| Smallest Paper/coin pack | 25 R$: about 40 seconds of play | 99 R$: about 19 minutes |

### Our 28-day row today
Every week: 100 Paper, 150 Paper, 15 min 2x XP, 250 Paper, 300 Paper, 15 min 2x Paper, then the week's chest. Over 28
days: 3,200 Paper, eight 15-minute boosts, chests worth 1,000 + 3,000 + 6,500 + 12,000 Paper. Day 29 starts over.

### How long players stay (GameAnalytics 2025, from the playtime plan)
The median player plays about 17 minutes a day; the median game keeps 10% of new players to the next day, 1.6% to a
week, 0.5% to a month (the top 1%: 22%, 9%, 4.7%). So most players see the map's first box or two and the gift's
first days; day 28 and the map's chest are for a few.

### Everything costs
Owning every part takes 167,400 Paper, about 36 hours of play ([pacing](../systems/economy-and-shop.md)). A player
who fills the map every day earns up to 80% more, so gets there in about 20 hours.

## What it means
- Bring the daily gift up and let it climb each week, so a player who comes back every day gets more each week (Alan:
  "it should reward players who are playing every day"). The end prizes already hold up next to Wings Fight and
  Adopt Me.
- Take some Paper out of the playtime map, or stretch it, so the map stops out-paying everything else. Our Paper packs
  already give far more play per Robux than Wings Fight's (19 minutes for the smallest against 40 seconds), so a
  bought pack still means something; the full balance is the "money talk" in the
  [release backlog](../plan/RELEASE-BACKLOG.md) (F4).
- Not measured: nobody has played the live map or gift yet, so every number here is a guess to check against
  Roblox's day 1, 7 and 28 returns after the beta.

## Sources
- [Wings Fight teardown](WINGS-FIGHT-TEARDOWN-2026-11-29.md) (Alan's recording, 29 Nov 2026)
- Snapchat: [Snap newsroom, Mar 2023](https://newsroom.snap.com/keep-the-streak-with-restore);
  [iMore on the paid restore](https://www.imore.com/apps/social-apps/snapchats-snapstreak-restore-feature-will-soon-cost-you-money-via-in-app-purchase)
- Adopt Me: [30-day star rewards guide](https://allthings.how/adopt-me-star-rewards-how-to-get-the-gemstone-egg-and-amethyst-penguin/)
  (a fan guide; amounts after day 4 not confirmed)
