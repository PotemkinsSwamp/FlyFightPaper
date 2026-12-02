# How Roblox picks games for Home and the charts (2026-12-01)

Alan (2026-12-01): "being on the charts is what gets you players"; learn how Roblox's algorithm works first, because it
changes every reward, the reminders and the group. Facts below are Roblox's own words unless marked; read 2026-12-01.

## The short answer
- **Two doors: Home's "Recommended For You" and the Charts.** Home shows each player about 100 games picked for
  them; the Charts are the same lists for everyone (split by device and country).
- **Home ranks a game by what the players it sent there did next**, as averages per player (so small games aren't
  at a disadvantage). Most important: how many who see the tile play (play-through rate); how many leave in the
  first minute or first three (bounce); **how many days each player plays** (day 1, days 2-7, days 8-28); and
  playtime per player, **counted up to 60 minutes a player a day**. Also important: days played with friends who
  joined on purpose, real sessions, days a player spends Robux, and Robux spent.
- **A new game is tested at once, daily, on small groups**, with no penalty for a weak start; it needs a custom
  thumbnail to be shown on Home at all.
- **Charts we can reach:** Top Revisited (on 2026-12-01 it listed 25 games under 1,000 players online, the smallest
  81), Up-and-Coming (smallest 392), Fun with Friends (smallest 476). Top Trending is "games that players have been
  spending more time in over the past two weeks", so it rewards growth. Top Playing Now is simply who has the most
  players online.

## What was found
### Home: Recommended For You
- Picks in two steps: a wide pull of possible games, then ranking for each player. A game needs only "a very low
  minimum number of plays from any source" to be in the pull. About 100 games end up on a player's Home.
- **Signals, most important:** play-through rate (people who play after seeing the game in Recommended For You);
  first play bounce rate (leaving in under 60 seconds, or 61-180 seconds: counts against); play days per player
  (unique days played, day 1, days 2-7, days 8-28); playtime per player (same windows, "maximum of 60 minutes per
  user, per game, per day").
- **Important:** intentional co-play days (days back with friends through joins, invites or private servers);
  qualified play sessions (accidental clicks and quick bounces filtered out); spend days per player; Robux spent per
  player.
- Only players who came from Recommended For You count for it; players from ads, search, friends or the Continue
  row don't. Ads players generally won't see the game there later.
- Since 2026-06-15 the windows run to 28 days ("directly measures long-term retention"); the old qualified
  play-through rate was split into play-through, bounce, session quality and spend.
- **New games:** "Early signals kick in immediately" (play-through and bounce first, then day 1, 2-7, 8-28). It "tests
  your game daily" on a small set of players; "There is no penalty for games that did not perform well at first"; it
  tries different players. A spike that engages and spends well is widened.
- **Must have:** a custom thumbnail ("If your game only has a default thumbnail, it is not eligible").
- **Shown less:** titles "leading with giveaways"; a page that doesn't match the game; near-copies of other games;
  rule breaks. Genre tags don't rank, but wrong ones cause bounces.
- Our numbers for this show in Creator Analytics > Acquisition > Home Recommendations.

### The Charts
- Same lists for everyone, built "based on statistics"; since Nov 2024 phone players see phone players' tops and PC
  players PC tops, with a country filter. Every age rating can chart.
- **Top Playing Now:** "the highest number of players currently online", live.
- **Top Trending:** "games that players have been spending more time in over the past two weeks".
- **Top Revisited, Up-and-Coming, Fun with Friends, Top Rated, Top Earning:** no rule published. What they showed on
  2026-12-01 (PC, signed out; players online now): Top Revisited 90 games, median 3,200, 25 under 1,000, smallest 81;
  Up-and-Coming 96, median 3,600, smallest 392; Fun with Friends 88, median 4,600, smallest 476.
- Outside guesses, unconfirmed: Trending weighs small games by how fast they grow, big ones by how much.

## What it means for us (Claude's reading; Alan decides)
1. **The thumbnail and title:** play-through rate is a top signal and a custom thumbnail is required. They still come
   last (Alan, 2026-12-01: the pictures show what's in the game, and the game isn't finished; nothing waits on them).
2. **The first three minutes.** Leaving in under 1 minute or 1-3 minutes counts against us, so the first three
   minutes have to hook. Loading isn't the problem any more (Alan's phone: 3-4 seconds, 2026-12-01); what the player
   meets in those minutes is. The first-minutes funnel we built will show where they leave.
3. **Days, not hours.** Days played in each window is a top signal; playtime past 60 minutes a day counts for
   nothing. So: the daily gift's 28 days match Roblox's 28-day window exactly; the playtime map's first hour is the
   part that helps, its second hour only helps the economy; reminders bring players back on more days.
4. **Friends on purpose.** Days played with friends who joined on purpose count. Bring friends is built; the group
   is for news, not co-play.
5. **Spend days.** Days a player spends count, not only how much: small repeat buys (a 25 R$ saved day, 10 R$
   boosts) help.
6. **Charts:** Top Revisited lists games with under 100 players online, so coming back is how a small game charts.
   Top Trending wants playtime growing over two weeks: a launch push (ads, a Roblox event listing, a YouTuber) should
   be one burst, not spread thin. Ads bring players but don't count for Home.
7. **Phones:** phone players see the phone charts, so the phone game is its own race.

## Sources
- [Roblox docs: discovery](https://create.roblox.com/docs/discovery) and [discovery FAQ](https://create.roblox.com/docs/discovery-faq)
- [Roblox newsroom, 2026-06-15: Optimizing Discovery](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox)
- [DevForum, 2026-06-15: Recommended For You values long-term retention](https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575)
- [DevForum, 2024: enhanced Discover page, top charts](https://devforum.roblox.com/t/testing-an-enhanced-discover-page-top-charts-and-new-sorts/2954676);
  [DevForum, 2025: Top Playing Now](https://devforum.roblox.com/t/introducing-hot-right-now-on-charts/3529809)
- Roblox chart pages read 2026-12-01: [Top Trending](https://www.roblox.com/charts/top-trending),
  [Top Playing Now](https://www.roblox.com/charts/top-playing-now), [Top Revisited](https://www.roblox.com/charts/top-revisited),
  [Up-and-Coming](https://www.roblox.com/charts/up-and-coming), [Fun with Friends](https://www.roblox.com/charts/fun-with-friends)
- Outside guess on Trending: [RoLearn](https://rolearn.dev/insights/how-games-reach-roblox-trending-page)
