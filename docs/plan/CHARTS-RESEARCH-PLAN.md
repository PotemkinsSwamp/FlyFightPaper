# Charts research plan

**Status:** research done 2026-12-01 (phases 1-3 below), waiting on Alan's picks; chart tracker running (go: [decision](../decisions/2026-12-01-aim-for-the-charts-loop.md)). Alan: "being on the charts is what gets you players"; the first pass
([discovery research](../research/ROBLOX-DISCOVERY-2026-12-01.md)) said how Roblox ranks games, not how a game gets
there, and wasn't thorough enough. This pass comes before the calendar and playtime map are finished
([daily gift plan](DAILY-GIFT-PLAN.md)); the first three minutes come after them.

## The goal
1. Know, from current information only, every way Roblox decides which games get players.
2. Then learn what player behaviour and marketing move those numbers.
3. Then decide what we change in our rewards, gameplay, reminders, group and launch to work that system for us.

## Only current information
- Roblox changed how Home ranks games on 2026-06-15. For Home: only Roblox sources dated on or after that day, or
  Roblox's live docs read on the day. An older source counts only if a current one repeats it.
- Charts, search, notifications, events, ads: Roblox's own sources from 2025-2026; outside sources from 2026 only,
  marked as outside guesses.
- Every fact on the page carries its date, its source and how sure it is: Roblox said it, we measured it, or an
  outside claim.

## Phase 1: how Roblox decides
1. **Home (Recommended For You):** the full signal list and their weights (a picture in Roblox's June post: read it
   myself); the test thread and the later staff replies; the analytics docs that define a play day, a bounce, a
   real session, co-play and a spend day; whether a load screen counts toward a bounce.
2. **Every chart:** the rule for each (Top Trending, Top Revisited, Up-and-Coming, Fun with Friends, Top Rated, Top
   Earning, Top Playing Now, genre charts), the time window, how often it updates, phone vs PC, by country; read live.
3. **Search:** how titles, descriptions and Roblox's newer meaning-based search rank games.
4. **The other doors:** experience notifications (who they reach, limits), Events & Updates ("Notify Me"), Ads
   Manager (cost; ad players don't count for Home), Sponsored, curated picks and Standout Games (how to apply),
   "friends are playing", Continue Playing, Creator Rewards.
5. **Who sees what:** under-13 and 13+ differences; phone vs PC.

## Phase 2: what moves those numbers
1. **Games that charted fast in 2026** (a third of today's top 99 didn't exist before October; Wings Fight: 3.5
   million visits in 25 days): their first three minutes, update rhythm, launch push (YouTubers, ads, events), group
   size, title and thumbnail style, from their pages and public numbers.
2. **The first three minutes:** what holds a new player for one and three minutes, from game research and the top
   games' openings.
3. **Days played:** calendars, streaks, reminders, timed events, weekly updates: what has evidence.
4. **Loops that keep players online** (Alan's aim, from Steal an Egg at ~500,000 online): what makes a loop hold
   people (losing things to others, a progression treadmill), idle play (does it count for charts and Home; Roblox's
   idle kick; its rules), and the player count on the tile as a draw. Steal an Egg is a case study.
5. **Friends on purpose, spend days, clicks:** what gets friends playing together, small repeat buys, and thumbnails
   and titles clicked (with Roblox's giveaway-title penalty in mind).
- Builds on what we have: [player psychology](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md),
  [release analysis](../research/RELEASE-ANALYSIS-2026-11-29.md), [Wings Fight teardown](../research/WINGS-FIGHT-TEARDOWN-2026-11-29.md).

## Phase 3: what we change
A ranked list for Alan: each signal, what in our game feeds it (calendar, playtime map, missions, first three
minutes, reminders, group, launch), the change, how sure we are, and the number to watch in Creator Analytics.
It answers his open questions: is there value in the playtime map past an hour (players online count for Top
Playing Now; Top Trending counts time spent); the calendar after day 28; what the first three minutes need.

## Results: what we change (2026-12-01; Alan's picks)
Facts: [how Roblox picks games](../research/ROBLOX-DISCOVERY-2026-12-01.md), [how the hits climbed](../research/CHARTS-HITS-2026-12-01.md).
Ranked by how much each should move us. "Roblox's rule" = published by Roblox; "opinion" = Claude's reading.

1. **Launch is a one-time 28-day window.** Up-and-Coming takes only games "published within the last 28 days sorted
   by user growth" (Roblox's rule); our game is still private, so it hasn't started. That it starts on going public is
   our reading (a game made in February is on it today). So: stay private until the launch version is ready, then
   land everything on day 1 (calendar, first three minutes, reminders, an event, thumbnails, the Standout Games
   application) and grow week over week, which is also what Top Trending ranks. **Alan (2026-12-01): private until
   the launch version is ready.**
2. **Days played** (a top Home signal, and Top Revisited): the 28-day calendar and its saved days, reminders (13+,
   one a day), weekly updates (Grow a Garden's maker), an update note at most every three days. In progress.
3. **The first three minutes** (leaving inside one or three minutes counts against us): Roblox's own advice is fun
   fast, the essentials taught, goals on screen, a moment of joy, a starter gift. Next after the calendars (Alan);
   [how-it-works note](FIRST-MINUTES-PLAN.md), waiting on Alan.
4. **A loop that keeps players online and brings them back** (Alan's aim; the hits share these; all opinion for our
   game, ideas to pick from):
   - a. *Something that grows while you're away* (Grow a Garden's key, its maker says): e.g. a Paper press at your
     desk that fills over hours up to a cap, so players come back a few times a day to empty it. Feeds play days,
     sessions per player and Creator Rewards (paid when we're a spender's first game of the day). Fits the classroom.
   - b. *Something you can lose to other players:* **no** (Alan: no overlap with our game; keep only the principle
     of a strong psychological pull).
   - c. *Progress while online, even idle* (Steal An Egg's treadmill): something that slowly improves while you're
     in the game. Roblox disconnects after 20 minutes idle; whether idle time counts for Home isn't published, but
     players online always count for Top Playing Now.
   - **Alan (2026-12-01): plane mastery (a part's mark grows with minutes flown) and a streak that grows while you
     stay alive: both liked; still needed: something that carries from match to match.** **Answer (Alan,
     2026-12-01): tally marks:** a pencil tally for each properly played match (two for a top 3), 1% Paper each up to
     20%, where it stays; leaving more than 15 minutes rubs them out; shown on the desk or hangar, not the plane;
     prestige may raise it later. How-it-works note with numbers first.
   - **Alan (2026-12-01): a and c may be one thing, if it fits a dogfight shooter (design pass); d yes, plus surprise
     events (a chance-based mode such as a giant paper warship).**
   - d. *A weekly live event at a fixed time* (the hits' admin events): e.g. the backlog's boss, Saturdays (when Home
     traffic peaks), listed as a Roblox Event with Notify Me (a Trending Events chart needs 1,000 sign-ups).
5. **The playtime map past an hour:** the first hour feeds Home's ranking; past an hour only the players-online count
   (Top Playing Now and the number on our tile). Alan: stays 2 hours, with a 15-minute grace.
6. **Friends on purpose** (a Home signal and the Fun with Friends chart): bring friends is built; days with friends
   who joined through a join, invite or private server count.
7. **Spend days:** small repeat buys already exist (10 R$ boosts, the 25 R$ saved day).
8. **Clicks:** thumbnails stay last (Alan), but at launch 3-5 of them so Roblox tests them against each other (+8.5%
   on average); no giveaway titles. Apply to Standout Games then: "shooter" is a genre Roblox says it lacks.
9. **Paid players:** Alan's money, his call. Ads players don't count for Home's ranking but are daily players for
   Up-and-Coming and Trending; Roblox advises getting next-day returns into the usual band (about 12-19%) first.
10. **Account:** Creator Rewards' 35% share on new players needs an ID-verified account: the new account (at the end)
   should be verified.

## Cost
- In this session: web-reading helpers for single pages and Claude's own reading of pictures. About 25-35 pages:
  roughly 1 million tokens, about 1% of a week's use (the 41-helper video teardown was ~19 million, 18%). No Codex,
  no Studio, no uploads, no money.
- **The chart tracker (Alan's go, running):** `tools/chart_snapshot.py` saves every chart Roblox lists (26 lists: Top
  Trending, Up-and-Coming, Top Revisited, Top Earning, Top Rated, the genre charts...) for PC and phone, all countries
  and the US, with each game's place, players online, created date, visits and favourites, from Roblox's public lists
  (no key, no account). One file a day in `.planning/charts/` (about 1.2 MB), first on 2026-12-01; it stops after
  2026-12-15. The Claude app runs it daily at 6 pm (scheduled task "FlyFightPaper: save Roblox charts"; a missed day
  runs when the app next opens). Shows how fast games enter, climb and leave each chart.

## Related
[Discovery research](../research/ROBLOX-DISCOVERY-2026-12-01.md) · [Daily gift plan](DAILY-GIFT-PLAN.md) ·
[Come-back reminders](COMEBACK-REMINDERS-PLAN.md) · [Release backlog](RELEASE-BACKLOG.md)
