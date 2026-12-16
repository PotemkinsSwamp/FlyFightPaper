# Player interaction plan: how players meet each other

**Status:** started 2026-12-15, being talked through with Alan. Nothing is approved for building and nothing is built. Why: "it's not
a traditional Roblox game ... we need some way for players to interact with each other" ([what he decided so
far](../decisions/2026-12-15-players-interact-and-the-break.md)).

## The idea in one line
The classroom is our lobby: all 12 avatars sit in it the whole match. Players need more to do to each other there, and
in the moment one folds another.

## What Roblox allows (read 2026-12-15)
- **Voice:** players age-checked 13+ who switched it on. Plain voice fades with distance, and our desks are far apart, so
  switching it on is not enough. A game can choose who hears whose mic, at any moment
  ([voice](https://create.roblox.com/docs/chat/voice-chat), [who may hear a mic](https://create.roblox.com/docs/reference/engine/classes/AudioDeviceInput)).
- **A mic can't be recorded or played back.** Roblox's recorder isn't out yet, and its page says it won't take microphones
  ([AudioRecorder](https://create.roblox.com/docs/reference/engine/classes/AudioRecorder)). Live only.
- **Typed messages must go through Roblox's own chat** (TextChatService): it hides bad words, checks ages and takes reports.
  A home-made way to chat can get the game taken down ([rules](https://create.roblox.com/docs/chat/guidelines)).
- **Ready-made phrases must be about the game:** no trash talk ("Hostile"), no questions, no greetings, under 25 letters,
  at most 12, 10 s between sends. By May 2027 they must be Roblox's own Quick Words, each one reviewed
  ([rules](https://create.roblox.com/docs/chat/preset-system-guidelines), [Quick Words](https://create.roblox.com/docs/chat/quick-words)).
  "Nice shot" and "Well played" are allowed; "Lucky shot" and "I'm coming for you" most likely are not.
- **Pictures are not named in those rules.** Claude's reading: a few fixed doodles are fine as long as they can't spell out a message.

## The moment people share
Alan's test for the whole plan: does it make player-to-player moments worth sharing? What the shared games have in common (Claude's
reading of Warzone 2's open mics, TTK and the crash games): another real person, something to lose, a reaction you can hear or
see, and a stranger gets it in two seconds. Most pieces below are good company, not that. These aim at it.

### A. You hear whoever is close (proximity voice)
**Alan likes it (2026-12-16), but it needs more talking:** "it can be kind of difficult because the planes move fast."
Every mic is open in every mode, and a voice comes **from that pilot's plane**: loud on your tail, gone across the room. Your own team
is also heard everywhere.
- It keeps Alan's open free-for-all without 12 voices at once.
- It gives the Call of Duty moment by itself: folds happen up close, so you hear them panic, go down and shout. After a fold the two
  of you stay connected 5 more seconds, so nobody is cut off mid-word.
- Enemies hear your team talk when they're close. That is the fun of it: Warzone 2's version made clips people passed around
  ([PC Gamer](https://www.pcgamer.com/call-of-duty-warzone-2-proximity-chat)).
- **The open question, speed:** planes fly 45 to 155 studs a second, so two that cross are near each other for a moment only; by distance alone
  you would hear half a word. **Claude's answer, brought to Alan 2026-12-16, not yet decided: you hear who you're fighting, not who is near.**
  1. The first hit, either way, opens both mics to each other. How far apart the planes are no longer matters.
  2. It stays open until 5 s after the last hit; if one is folded, until the end of their fold cam. (A fold takes about 4.5 s from the first hit.)
  3. The voice comes from the side their plane is on, and their face and name show while they talk, so a stranger watching a clip knows who it is.
  4. The rest of the time: team modes, your team only; free-for-all, everyone quietly in the background, and your fight loud over it.
  5. At most two rivals loud at once.
  6. Asked once: rivals may hear you in a fight, or team only. Mute is one tap.
  To test first, with two accounts and mics: the loud-and-quiet part. Roblox's pages say who hears whom can be chosen; they don't say whether it can be done per listener's volume.

### B. Three ways someone becomes worth folding
Alan's split (2026-12-16). His words are marked; every other number is Claude's suggestion until he OKs it.

**1. Most Wanted: the game marks them.** Alan: "definitely", and it must be someone dangerous, "on a really high streak", not someone with 4 folds
(Claude's first version). "This person is doing so good they need to be taken down." It pays **Paper, not points: about 100** (Alan), about
half of what an ordinary match pays.
- **8 folds without going down** (Alan). Estimated from the veteran bot matches (68 folds a match, 12 pilots): about 1 match in 10 when the
  room is even, about once in most matches when one pilot is far stronger.
- **The mark is only their outline, red instead of the enemies' orange** (Alan: a big tag would be too much). Like every outline it never shows through
  walls. Today's orange is already reddish (255, 120, 80), so a plain red may not stand out: try a deep red that pulses, and look at it in Play.
- *Suggested:* the room reads who is wanted, and later who claimed it. A crash with nobody to credit pays nobody. In team modes only the other team can claim it.
- *Suggested:* bots can be wanted and can fold the wanted pilot (no Paper for a bot); at most two hunt them on purpose.
- Dropped: the whole room hearing their mic.

**2. The leader: not marked.** Alan: folding whoever is top of the leaderboard pays extra points, with no mark on the screen; "you just get it".
Name: **TEACHER'S PET** (Alan).
*Suggested:* +50, once a minute has passed and one pilot is alone in first place.

**3. Player bounties: Alan likes it.** "If someone's really annoying you, you could put a bounty on it and someone could claim it."
- **The claimer gets the whole bounty,** no cut for the game, and **one bounty on a player at a time** (Alan). (Da Hood takes 30%:
  [guide](https://sportskeeda.com/roblox-news/how-set-bounty-da-hood).)
- *Suggested:* 100 Paper, set from the fold cam or the scoreboard, one a match, given back if nobody claims it; nobody can claim their own. One a
  match keeps it from being a way to hand Paper to a friend (Paper is sold for Robux).
- *Suggested:* in the first update after the beta opens, because it needs real players.
- Roblox bans betting with anything of value; a bounty isn't a bet if the one who sets it can never win from it (Claude's reading). Read Roblox's own
  rules page before building.

### C. Bonus points for moments
In the game today, beside the fold: first fold, combo, streak, revenge, finishing shot, fold at a distance, paper targets
([points](../systems/modes-and-scoring.md)). **Alan (2026-12-16) wants all ten of these in,** and picked every name. The points are Claude's suggestion, except FINAL BELL's (his).

| # | For | Points | Name |
|---|---|---|---|
| 1 | Ramming someone down and living (a ram then counts as a fold; today it doesn't) | +50 | **RAMMED** |
| 2 | Folding someone with under 20% health left | +50 | **CLUTCH** |
| 3 | Folding someone who hit you first | +25 | **TURNED THE TABLES** |
| 4 | Folding an enemy who is shooting your teammate | +50 | **BODYGUARD** |
| 5 | Your last shot folds the pilot who just folded you | +50 | **BEYOND THE BIN** |
| 6 | Folding every rival at least once in a match | +200 | **CLASS DISMISSED** |
| 7 | Someone you just hit flies into a wall | +25 | **WALLED OFF** |
| 8 | A fold in the last 5 seconds (several pilots can get it) | +100 | **FINAL BELL** |
| 9 | Folding whoever just folded your teammate | +25 | **AVENGED** |
| 10 | Folding someone without taking a hit | +25 | **CLEAN FOLD** |

## The pieces
### 1. Voice: who hears whom
| When | Team modes | Free-for-all |
|---|---|---|
| In a round | your team everywhere; enemies when they're close (A) | everyone, by distance (A) |
| Winners' circle and the vote | everyone, both teams | everyone |

Alan: free-for-all stays open for everyone. The distance part is Claude's proposal.

### 2. Last words
Alan's Call of Duty idea. The last 5 seconds can't be replayed (see above), so it is live, and A covers it. Without A: the mic opens
when your plane is under 30% and someone is on you, and closes 5 s after the fold or when you get away.

### 3. The scoreboard
Tap a name: a small card with their level, their plane, **Mute** (voice and notes both) and **Challenge** (piece 6). A **Mute all**
switch sits on the report card itself. The live standings already open on a tap (phones) or Tab (PC). The full profile page stays in Update 1.

### 4. Paper balls in the winners' circle
Today 3 kids perform for 27 s and 9 watch. The 9 get two buttons: throw a paper ball, clap. The balls fly in from the desks and
bounce off the winners during their emotes; winners can throw back. Bots throw too. (Only paper thrown by the seated kids: no
fighting between avatars.) Alan hasn't said yes or no to it yet.

### 5. Pass a note (Alan's version)
1. After a fold, either of the two may write one note to the other: type it, or pick a crayon doodle.
2. Writing goes on after the fold cam if it was started in it; LAUNCH closes it.
3. **A typed note** arrives as a paper airplane that glides across the screen and unfolds. **A doodle** is drawn stroke by stroke
   straight on their screen. Both sit away from the aim while they fly; a note unfolds in the middle only at their desk.
- **Typed:** about 60 letters, through Roblox's chat, so bad words come out as # and it only works between players Roblox lets
  chat. Where typing isn't allowed, only the doodles show.
- **Doodles** (a crying face, a plane on fire, a trophy, a thumbs up) need no reading, can be cheeky where Roblox's phrase rules
  can't, and bots can send them.
- One note a fold, one answer. A typed note to a bot gets no answer (the same accepted cost as voice).

### 6. Rivals and challenges
- **Rival (Alan: yes):** the pilot who folds you twice becomes your rival for the match, marked for both of you.
- **Challenge (Alan's change to dares):** click a name, invite them; a small message pops up on their screen. If they accept, you two
  are rivals on purpose: a count of who folded whom more, until the round ends. What the winner gets is open.

## Dropped
**Giant hands** (grabbing a plane that flies past your desk): "I don't like that idea" (Alan 2026-12-16). Class photo, crayon pranks, recess tag. Tag is now an Update 2 game mode ([backlog](RELEASE-BACKLOG.md) J4b).

## Order
To settle with Alan. Claude's proposal:
1. **Before the beta:** Most Wanted and the bonus points he picks (they work with bots, so also in a quiet room); voice, with mute and mute all; rivals.
2. **First update after the beta opens:** notes, challenges, paper balls if he wants them.
3. **Update 1 or later:** full profiles.

## What we count
Players with a working mic; how many allow last words, and how many turn it off again; mutes; balls thrown per player; notes sent and
answered; and whether players who used any of these stay longer and come back more.

## Watch out for
- With few real players in a room, voice is silent. Balls and doodles still work, because bots join in.
- Voice needs two real accounts with mics to test. Studio alone can't.
- Strangers on open mics will sometimes be nasty: Mute must be one tap, and Roblox's own report stays in reach.
- The [rating answers](CONTENT-RATING-ANSWERS.md) already say players can talk and share; read them again when notes go in.

Back to [HOME](../HOME.md)
