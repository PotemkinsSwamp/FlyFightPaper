# Come-back reminders plan

**Status:** OK'd by Alan 2026-12-07 with changes ([decision](../decisions/2026-12-07-reminders-box-timing-and-free-chest.md):
the box after a good match, no reward for it; a Free chest button for joining the group); being built. (Written
2026-11-30, brought up to date 2026-12-07: the daily gift is now
the Gift Calendar and the welcome chest follows the first match; Roblox's rules re-read the same day, unchanged).
Picked to build on 2026-11-29 ("we definitely need the comeback reminders as well",
[release picks](../decisions/2026-11-29-release-picks.md)). No code until he OKs this note.

## What the player sees
1. **Once, after their first match:** when the welcome chest's prize is closed and they are back at the main menu with
   nothing open, Roblox's own box asks whether to turn on notifications for the game. Its words are Roblox's and can't
   be changed. Roblox shows it at most once every 30 days, never to players under 13 or to players who already said
   yes. Saying no changes nothing in the game (Roblox's rule).
2. **About 24 hours after they last joined:** if they haven't come back, a note in their Roblox app's notification list
   (the bell; whether it also pops up on the phone's own screen is not in Roblox's docs: checked 2026-12-15, the first
   real one will show; text only, the game's name as its title, a Join button, no design of ours),
   with the Gift Calendar's real next day: "Your day 2 gift is waiting: 125 Paper. Join to open it!" On a chest day:
   "Your day 7 gift is waiting: a Paper chest. Join to open it!" (The gift opens on joining.) Tapping Join opens the
   game.
3. **One note per time away.** If they don't come back, no second note. Playing again sets up the next one.

## Free rewards panel (Alan 2026-12-07: "that's what this needs to be wrapped around")
A **Free rewards** note on the main menu, each line ticked when done; nothing is needed to play.
1. **No notifications line** (Alan 2026-12-07: "we shouldn't reward people just for getting the box ... if we can't
   figure out whether they said yes or no ... just have the box pop up"). Roblox never tells a game the answer
   (`PromptOptIn` returns nothing, `OptInPromptClosed` carries nothing). Unproven way: if `CanPromptOptInAsync` does
   not count Roblox's 30-day pause, asking it again after the box closes tells yes (false) from no (true); the docs
   don't say and Studio can't show the box. So the live game records that answer after each box (telemetry); if it
   splits, a reward can come later, on Alan's OK.
2. **Join the group: a Paper trail chest** (Alan). The group is Alan's "CatNap Games, LLC" (241387658, open to
   join). Tap: Roblox's join box (`GroupService:PromptJoinAsync`); the server checks membership (`IsInGroup`) before
   it pays, once per save. Roblox's advice: modest rewards, since people can leave.
3. **Invite a friend:** opens the existing "Bring a friend" (its chests); no second invite system. Roblox recommends
   rewards for both sides ([referrals](https://create.roblox.com/docs/production/promotion/referral-system)).
Not offered: likes (no way to ask or check) and favorites (Roblox's favorite box is for avatar items only).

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
- **The game needs 100 visits since launch** before Roblox lets it send any, and Roblox doesn't promise delivery.
- **One note a day per player from our game** (Roblox's limit), and only one kind of note in this first version.

## Alan's calls
- When Roblox's box shows (proposed: back at the main menu after the welcome chest's prize, right after a gift).
- The note's words.
- One note per time away (Claude's opinion: fewer notes keep reach, because Roblox shows a game's notes to more players
  when they get tapped).
- The gift note only at first; a "2 matches from finishing a weekly mission" note later if the numbers say so.

## Alan's one step
**Done 2026-12-15:** he made the string; its id is in `config/economy.json` (`comeback.message_id`), so the notes go on
with his next publish (Roblox sends none until the game has had 100 visits). Not yet seen arriving.
In the Creator Dashboard: the game > Engagement > Notifications > Create a Notification String. Name: `DailyGift`.
Text: `Your day {day} gift is waiting: {prize}. Join to open it!` (Roblox allows 99 letters. Changed 2026-12-15: it said
"Play a match to open it", but the gift now opens on joining, so those words were false.) Then copy its id (the row's ... button > Copy Asset ID) to Claude.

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
