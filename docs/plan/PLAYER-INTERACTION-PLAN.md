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
see, and a stranger gets it in two seconds. Most pieces below are good company, not that. These three aim at it; none is approved.

### A. You hear whoever is close (proximity voice)
Every mic is open in every mode, and a voice comes **from that pilot's plane**: loud on your tail, gone across the room. Your own team
is also heard everywhere.
- It keeps Alan's open free-for-all without 12 voices at once.
- It gives the Call of Duty moment by itself: folds happen up close, so you hear them panic, go down and shout. After a fold the two
  of you stay connected 5 more seconds, so nobody is cut off mid-word.
- Enemies hear your team talk when they're close. That is the fun of it: Warzone 2's version made clips people passed around
  ([PC Gamer](https://www.pcgamer.com/call-of-duty-warzone-2-proximity-chat)).
- "Let enemies hear me" is a switch, asked once; a small mic picture shows while an enemy can hear you.

### B. Giant hands (only our game can do this)
At your desk you are a giant. When an enemy plane flies close, you can reach out and grab it: your own avatar's hand closes round it,
it's held up to your face, then crumpled or thrown back out. They see a huge face looking at them. Flying near the desks becomes a dare.
It's the picture already on our store page, as something players do to each other. A new mechanic: its own note, fairness (how
often, how close, how to slip away) and a rough test before anything else. `ArmBend` already puts a hand on a point.

### C. Most Wanted
The pilot on the longest streak is marked for the whole room and, if they allow it, heard by the whole room. The longer they last, the
more they are worth. Eleven planes after one shouting person. (Grows backlog B9.)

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

## Dropped (Alan 2026-12-15)
Class photo, crayon pranks, recess tag. Tag is now an Update 2 game mode ([backlog](RELEASE-BACKLOG.md) J4b).

## Order
Waiting on Alan. Claude's proposal:
1. **Before the beta:** voice with A, mute and mute all, rivals.
2. **At the same time:** a rough test of B in Claude's test copy, for Alan to try. If it's fun, it's worth holding the beta for; if not, it's gone.
3. **First update after the beta opens:** notes, challenges, paper balls if he wants them.
4. **Update 1 or later:** C, and full profiles.

## What we count
Players with a working mic; how many allow last words, and how many turn it off again; mutes; balls thrown per player; notes sent and
answered; and whether players who used any of these stay longer and come back more.

## Watch out for
- With few real players in a room, voice is silent. Balls and doodles still work, because bots join in.
- Voice needs two real accounts with mics to test. Studio alone can't.
- Strangers on open mics will sometimes be nasty: Mute must be one tap, and Roblox's own report stays in reach.
- The [rating answers](CONTENT-RATING-ANSWERS.md) already say players can talk and share; read them again when notes go in.

Back to [HOME](../HOME.md)
