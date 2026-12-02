# How Roblox picks games for Home and the charts (2026-12-01)

Alan (2026-12-01): "being on the charts is what gets you players"; learn how Roblox's algorithm works first, because it
changes every reward, the reminders and the group. Phase 1 of the [charts research](../plan/CHARTS-RESEARCH-PLAN.md).
Everything here is Roblox's own words or Roblox's live data, read 2026-12-01, unless marked "outside" or "ours".
How the hit games got there: [charts hits](CHARTS-HITS-2026-12-01.md).

## The short answer
- **Two doors: Home's "Recommended For You" and the Charts.** Home shows each player about 100 games picked for
  them; the Charts are the same lists for everyone (split by device and country).
- **Home ranks a game by what the players it sent there did next**, as averages per player (so small games aren't
  at a disadvantage). Most important: how many who see the tile play (play-through rate); how many leave in the
  first minute or first three (bounce); **how many days each player plays** (day 1, days 2-7, days 8-28); and
  playtime per player, **counted up to 60 minutes a player a day**. Also important: days played with friends who
  joined on purpose, real sessions per player, days a player spends Robux, and Robux spent.
- **A new game is tested at once, daily, on small groups**, with no penalty for a weak start; it needs a custom
  thumbnail to be shown on Home at all.
- **The charts have published rules** (each chart's own info text): **Up-and-Coming takes only games published within
  the last 28 days, sorted by player growth.** Top Trending: the biggest relative rise in daily players over the past
  week (also per genre, about 30 games each). Top Revisited: the share of players who come back after a week. Fun
  with Friends: the share of time spent in groups of friends. Top Playing Now: players online now.
- **Our game is still private** (Roblox's public lists show it as "[TITLE UNAVAILABLE]", 0 visits), so its 28 days
  on Up-and-Coming haven't started. They seem to start when it goes public, not when it was made: today's
  Up-and-Coming holds a game created on 2026-02-07 (ours, from the chart data; Roblox doesn't define "published").

## What was found
### Home: Recommended For You
- Picks in two steps: a wide pull of possible games, then ranking for each player. A game needs only "a very low
  minimum number of plays from any source" to be in the pull. About 100 games end up on a player's Home.
- **Roblox's own table** (June 2026 post), two levels, no finer weights given:

| Level | Signal | Window |
|---|---|---|
| Most important | Play-through rate: players who play after seeing it in Recommended For You | |
| Most important | First play bounce rate (counts against): leaving after a short first session | under 60 s; 61-180 s |
| Most important | Play days per player (unique days) | day 1, days 2-7, days 8-28 |
| Most important | Playtime per player, "maximum of 60 minutes per user, per game, per day" | same |
| Important | Intentional co-play days: days back with friends "through join, invites, or private servers" | same |
| Important | Qualified play sessions per player ("filters out accidental clicks or quick bounces") | same |
| Important | Spend days per player (unique days with Robux spent) | same |
| Important | Robux spent per player | same |

- Only players who came from Recommended For You count for it; players first brought by ads, curation, friends,
  search or social media don't. "Running ads does not affect how your game ranks in Recommended For You."
- Since 2026-06-15 the windows run to 28 days ("directly measures long-term retention"); the old qualified
  play-through rate was split into play-through, bounce, session quality and spend.
- **New games:** "Early signals kick in immediately" (play-through and bounce first, then day 1, 2-7, 8-28). It "tests
  your game daily" on a small set of players; "There is no penalty for games that did not perform well at first"; it
  tries different players. A spike of new players that engages and spends well is widened.
- **Must have:** a custom thumbnail ("If your game only has a default thumbnail, it is not eligible").
- **Shown less:** titles "leading with giveaways"; a page that doesn't match the game; near-copies of other games;
  rule breaks. Genre tags don't rank, but wrong ones cause bounces.
- Home traffic "usually peaks on a Saturday and lowers during weekdays".

### The Charts
Same lists for everyone, by device (phone players see phone players' tops) and country. Each chart's rule, from
Roblox's own info text on the chart (live, 2026-12-01):

| Chart | Rule | Who can be on it |
|---|---|---|
| Up-and-Coming | "published within the last 28 days sorted by user growth" | new games only |
| Top Trending | "largest relative increase in daily active users over the past week" | anyone |
| Trending in (genre), 15 genres incl. Action and Shooter | same, within the genre; about 30 games each | anyone |
| Top Revisited | "proportion of users who come back after a week" | at least 5,000 daily users, or top 10% by daily users, or top 30 |
| Fun with Friends | "proportion of time spent as groups of friends" | same |
| Top Rated | "both a high number and proportion of likes" | at least 5,000 daily users |
| Top Earning | "total robux spent in the last 7 days" | same as Top Revisited |
| Most Popular | daily users | same |
| Top Playing Now | concurrent players (online now) | anyone |

- Chart page wording differs once: Top Trending's page FAQ says "spending more time in over the past two weeks";
  the chart's own info text (above) says daily players over a week. The info text is taken as current.
- On 2026-12-01 (PC, all countries): Top Revisited held 25 games under 1,000 players online (smallest 81);
  Up-and-Coming's smallest had 392; Fun with Friends' 476. The [chart tracker](../plan/CHARTS-RESEARCH-PLAN.md)
  saves every chart daily to 2026-12-15.

### How Roblox measures (Creator Analytics)
- Retention counts a new player who returns the next day (D1), on the 8th day (D7), on the 31st day (D30), by their
  first play date. A daily user is one who joined at least once that day. No day boundary or time zone is given.
- Analytics show full numbers once a game has more than 10 daily players and 10 play hours for 7 days in a row;
  comparisons with similar games from 100 daily players. Typical band for D1 (50th to 90th percentile, Roblox's
  example): 12.1% to 18.7%. Roblox's advice: get D1 and session time to the band before paying for players.
- Where players came from is split: Home recommendations, Continue, Today's Picks, Friends, Search, Charts,
  Sponsored, Search ads, other.

### The other doors
- **Notifications:** only players 13+ who said yes; Roblox's own yes/no box, at most once per 30 days a player; one
  notification a player a day; the game needs 100 visits; reach grows with how many players tap them; no false time
  pressure or bait; the game can't require them.
- **Events:** up to 10 at once, shown on the game's page and the group's page; "Notify Me" sends a notice when one
  starts. A "Trending Events" chart needs an event started in the last 7 days with at least 1,000 RSVPs. Roblox may
  feature events off-platform (submit 7 days ahead; picked on "DAU growth, playtime, retention, monetization").
- **Update notes:** to everyone who turned notifications on; 60 characters; once every three days.
- **Ads:** 13+ to run; goals include "Plays" ("initial traffic that can help your game get considered for
  Recommended For You"); daily or total budgets; no stated minimum; a near-copy game may get "no ad spend and no
  conversions". Ad players don't count for Home's ranking, but they are daily players for the charts (ours).
- **Standout Games:** a hand-picked Home row "for novel games"; underrepresented genres named include **shooter**;
  "a copy or reskin of a popular Roblox game" is "a hard sell". Apply by survey with a trailer, gameplay video,
  thumbnails and translations.
- **Thumbnails:** 16:9, 1920x1080, up to 10. With 2-5 active, Roblox shows each to random groups and gives the
  winners more (thumbnail personalization): on average +8.5% plays from Home, some games +50%. Gameplay videos
  can't show what isn't in the game, ads or claims ("Free UGC!").
- **First minutes (Roblox's onboarding page):** "New players typically decide their interest in a game within
  minutes": teach the essentials, get to the fun quickly, leave them wanting more (short, mid and long goals on
  screen; a designed "moment of joy"); low early XP steps; a starter gift; test steps with Experiments.
- **Creator Rewards:** 5 Robux a day for each Active Spender ($9.99+ in 60 days) who plays 10+ minutes, if we're one
  of the first three games they launch that day; 35% of a new or returning player's first $100 for 60 days, if the
  game averages 100+ daily players and the account is ID-verified.

### Idle players
Roblox disconnects players idle for 20 minutes (the `Idled` event fires from about 2 minutes idle, then every 30
seconds). Nothing published says whether idle time counts for Home's playtime; players online count for Top Playing
Now whatever they're doing. Creator Rewards bans bots and automated tools that make "engagement time".

## Sources
- [Roblox docs: discovery](https://create.roblox.com/docs/discovery), [discovery FAQ](https://create.roblox.com/docs/discovery-faq)
- [Roblox newsroom, 2026-06-15](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox);
  [DevForum, 2026-06-15, with the signals table](https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575)
- Chart rules: Roblox's chart lists (`apis.roblox.com/explore-api/v1/get-sorts`, each chart's info text) and pages
  [Top Trending](https://www.roblox.com/charts/top-trending), [Top Revisited](https://www.roblox.com/charts/top-revisited);
  [DevForum 2024: top charts](https://devforum.roblox.com/t/testing-an-enhanced-discover-page-top-charts-and-new-sorts/2954676);
  [DevForum 2025: Top Playing Now](https://devforum.roblox.com/t/introducing-hot-right-now-on-charts/3529809)
- Analytics: [overview](https://create.roblox.com/docs/production/analytics), [retention](https://create.roblox.com/docs/production/analytics/retention),
  [engagement](https://create.roblox.com/docs/production/analytics/engagement), [acquisition](https://create.roblox.com/docs/production/analytics/acquisition)
- Doors: [notifications](https://create.roblox.com/docs/production/promotion/experience-notifications),
  [events](https://create.roblox.com/docs/production/promotion/experience-events),
  [ads](https://create.roblox.com/docs/production/promotion/ads-manager),
  [Standout Games](https://create.roblox.com/docs/creator-programs/standout-games),
  [thumbnails](https://create.roblox.com/docs/production/publishing/thumbnails),
  [onboarding](https://create.roblox.com/docs/production/game-design/onboarding),
  [Creator Rewards](https://create.roblox.com/docs/creator-rewards), [Player.Idled](https://create.roblox.com/docs/reference/engine/classes/Player)
