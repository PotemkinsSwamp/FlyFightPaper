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

### A. Voice: kept simple
**Decided by Alan 2026-12-16** (who hears whom: [piece 1](#1-voice-who-hears-whom)). The moment to share is Call of Duty's: fold an enemy and you hear them for 5 s.
Dropped as too complicated with planes this fast: hearing whoever is near, mics opening on the first hit, a talker's face popping up.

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
**Alan, 2026-12-16: "the simplest, best way."**

| When | Team deathmatch, Airspace Control | Free-for-all |
|---|---|---|
| In a round | your team; an enemy only when one folds the other, for 5 s | everyone, always |
| The break | everyone, both teams | everyone |

- The game asks once whether enemies may hear you (Alan: yes to asking). Mute is one tap.
- *Claude's reading, to correct if wrong:* after a fold the two hear each other, not only the winner hearing the loser.

### 2. Last words
Alan's Call of Duty idea, now the fold row above. The last 5 seconds can't be replayed (see above), so it is live.

### 3. Tap a name
**Alan (2026-12-16):** tap a name and a card opens with **Challenge, Bounty, Mute** and **See profile**. No notes here: a note only comes from a fold
(piece 5). See profile shows the mini profile (today's student ID card is drawn for your own menu only); the full profile comes with Update 1.
A **Mute all** switch sits on the report card itself. The live standings already open on a tap (phones) or Tab (PC).

### 4. The audience in the winners' circle
Today 3 kids perform for 27 s and 9 watch. **Alan (2026-12-16): yes.** The 9 get small buttons: **clap** (the sound plays and little
pictures pop up at the side) and **paper** (throws paper balls at the winners). *Suggested:* winners can throw back, bots join in, the pictures are drawn
in crayon. (Only paper thrown by the seated kids: no fighting between avatars.)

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
- **Rival (Alan, 2026-12-16):** whoever has folded you the most this match, from 2 folds on. Someone else takes over only by folding you more times (3 when the
  rival has 2). Each time one of you folds the other, the score shows: "You 1, Mia 2" (on the fold cam for the one who was folded).
- **Challenge (Alan's change to dares):** tap a name, invite them; a small message pops up on their screen. If they accept, you two
  are rivals on purpose: a count of who folded whom more, until the round ends. *Suggested:* bots accept too. Prize open; suggested: the winner
  throws a paper ball that splats on the loser's screen (no Paper, so friends can't farm it).

### 7. Outline colours
**Alan (2026-12-16): four planes get their own outline** instead of the enemies' orange, never through walls: Most Wanted red, rival purple, the challenge and the
bounty each a colour too. *Suggested:* bounty gold, challenge green; one word by the pilot's name with it (WANTED, BOUNTY, RIVAL, CHALLENGE), because four
colours are hard to remember and some players can't tell them apart. The whole room sees WANTED and BOUNTY; RIVAL and CHALLENGE only the two of you.
A plane that is several shows the first of: wanted, bounty, challenge, rival. Look at it in Play: red is also the arrow of a plane locking on to you.

## Dropped
**Giant hands** (grabbing a plane that flies past your desk): "I don't like that idea" (Alan 2026-12-16). Class photo, crayon pranks, recess tag. Tag is now an Update 2 game mode ([backlog](RELEASE-BACKLOG.md) J4b).

## Order
To settle with Alan. Claude's proposal:
1. **Before the beta** (all work with bots in the room): Most Wanted, TEACHER'S PET, the ten bonuses, rivals, the outline colours, voice with mute and mute all.
2. **First update after the beta opens** (need real players, or new screens): bounties, challenges, the name card, clap and paper balls, notes.
3. **Update 1:** full profiles.

## What we count
Players with a working mic; how many allow last words, and how many turn it off again; mutes; balls thrown per player; notes sent and
answered; and whether players who used any of these stay longer and come back more.

## Watch out for
- With few real players in a room, voice is silent. Balls and doodles still work, because bots join in.
- Voice needs two real accounts with mics to test. Studio alone can't.
- Strangers on open mics will sometimes be nasty: Mute must be one tap, and Roblox's own report stays in reach.
- The [rating answers](CONTENT-RATING-ANSWERS.md) already say players can talk and share; read them again when notes go in.

Back to [HOME](../HOME.md)
