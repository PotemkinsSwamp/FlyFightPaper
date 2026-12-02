# Charts research plan

**Status:** go from Alan, running (2026-12-01; [decision](../decisions/2026-12-01-aim-for-the-charts-loop.md)). Alan: "being on the charts is what gets you players"; the first pass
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
