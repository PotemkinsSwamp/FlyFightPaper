# Come-back reminders plan

**Status:** how it works, waiting on Alan (2026-11-30). Picked to build on 2026-11-29 ("we definitely need the comeback
reminders as well", [release picks](../decisions/2026-11-29-release-picks.md)). No code until he OKs this note.

## What the player sees
1. **Once, after their first match:** back at the main menu, with nothing else open, Roblox's own box asks whether
   to turn on notifications for the game. The words are Roblox's and can't be changed. Roblox shows it at most once
   a month and never to players under 13.
2. **The next day, at about the time they played:** if they haven't come back yet, a note in their Roblox app and on
   their phone: "Your day 2 gift is ready: 150 Paper. Day 7 is a Paper chest!" On day 7 it reads "Your day 7 gift is
   ready: a Paper chest!" Tapping Join opens the game on the daily gift.
3. **One note per time away.** If they don't come back, no second note. Playing again sets up the next one.

Free and with no code: when we ship something new, Alan can send an update note ("New: 3 Commons and a dragon trail",
60 letters at most, once every three days) from the Creator Dashboard (Engagement > Events & Updates). It reaches
every player who turned notifications on, under-13s too. Pairs with "something new every week or two" from the
[release analysis](../research/RELEASE-ANALYSIS-2026-11-29.md).

## Why it should work
- **The moment:** a player who played yesterday and has forgotten us today. **The feeling we want:** "my gift is
  waiting, and my streak with it".
- **A streak holds players by what they'd lose** (P2: medium for games). The daily gift row already restarts on a
  missed day; the note shows what's waiting and the chest ahead.
- **A reminder at the player's own time** (P13: medium; a person's own when-and-where plan works). We use the time of
  day they last played.
- It builds on what exists (the [daily gift row](../systems/economy-and-shop.md#classroom-treasure-chests)), not a
  second daily thing.
- Roblox's rules ([experience notifications](https://create.roblox.com/docs/production/promotion/experience-notifications)):
  one note a player a day, players 13+ who turned them on, about something of theirs they can act on, nothing false.
  Every word in the note is true when it's sent.

## The catch (bad news)
- **Roblox can't send a note later.** A game server sends it at the moment it's due. In the beta, most hours nobody is
  playing, so a note goes out late (only if still true) or not at all. If that matters, a small free scheduled job
  outside Roblox can send on time; it needs an API key made on Alan's account. Not in this first version.
- **The game needs 100 visits since launch** before Roblox lets it send any.

## Alan's calls
- When Roblox's box shows (proposed: back at the menu after the first match).
- The note's words.
- One note per time away (Claude's opinion: fewer notes keep reach, because Roblox shows a game's notes to more players
  when they get tapped).
- The gift note only at first; a "2 matches from finishing a weekly mission" note later if the numbers say so.

## Alan's one step
In the Creator Dashboard: the game > Engagement > Notifications > Create a Notification String. Name: `DailyGift`.
Text: `Your day {day} gift is ready: {prize}`. Then copy its id (the row's ... button > Copy Asset ID) to Claude.

## How we'll know
- Creator Dashboard > the game > Engagement > Notifications > Analytics: players who turned notes on, how many tap them,
  how many turn them off (counted by Roblox from the first note; there is no "before").
- Roblox's Day 1 return numbers, before and after the reminders go live.
- Rethink if more players turn notes off than tap them (Claude's opinion on the line).

## Building it (after Alan's OK)
- Server: when a player leaves, they go on a list (Roblox's MemoryStore) due about 24 hours after their last join;
  playing again takes them off. Every running server checks the list each minute, works out the gift day and prize
  at that moment and sends through Roblox's Open Cloud package (read its scripts first). In-game sending needs no
  API key.
- The rule (who gets which words, when) as one function with unit tests.
- Client: Roblox's box after the first match.
- Cost: about one session of Claude's time; no uploads, no Codex.

## Related
[Release backlog](RELEASE-BACKLOG.md) (E1) · [Player psychology research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md) ·
[Economy and shop](../systems/economy-and-shop.md)
