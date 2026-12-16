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

## The pieces
### 1. Voice: who hears whom
| When | Team modes | Free-for-all |
|---|---|---|
| Flying, or at your desk in a round | your team | nobody |
| Last words (piece 2) | plus the pilot folding you | the pilot folding you |
| Winners' circle and the vote | everyone, both teams | everyone |

Free-for-all was first proposed as everyone hearing everyone. Quiet is Claude's pick now: 12 open mics are noise, and quiet
makes the last words a surprise. Open for Alan.

### 2. Last words (Alan's Call of Duty idea)
Call of Duty lets you hear the player you just folded for a moment. We can't replay the last 5 seconds, but we can open the mic
**live**, a little early:
1. Your plane is badly torn (under 30%, the red edge): the pilot shooting you starts to hear you, live.
2. They fold you: it stays open 5 more seconds. You hear them too, over your fold cam.
3. You get away: it closes.
- **Only if you allow it:** asked once, the first time your mic is on; a switch in Settings after that.
- A small mic picture shows while someone can hear you, so it is never a secret.
- Muted players are never heard.

### 3. The scoreboard
Tap a name: a small card with their level, their plane, and **Mute** (voice and notes both). The live standings already open on
a tap (phones) or Tab (PC). The full profile page stays in Update 1.

### 4. Paper balls in the winners' circle
Today 3 kids perform for 27 s and 9 watch. The 9 get two buttons: throw a paper ball, clap. The balls fly in from the desks and
bounce off the winners during their emotes; winners can throw back. Bots throw too. With everyone's mic open at the same
time, this is the moment to clip.

### 5. Pass a note (Alan's version)
1. Someone folds you. In the fold cam you may write one note to them: pick a crayon doodle, or type.
2. Writing goes on after the fold cam if you had started; LAUNCH closes it.
3. It reaches them as a paper airplane that glides across the screen and unfolds. They can send one back.
- **Typed:** about 60 letters, through Roblox's chat, so bad words come out as # and it only works between players Roblox lets
  chat. Where typing isn't allowed, only the doodles show.
- **Doodles instead of ready-made sentences** (Claude's pick): a crying face, a plane on fire, a trophy, a thumbs up. They can be
  cheeky where Roblox's phrase rules can't, need no reading, and bots can send them.
- **Where it unfolds:** in the middle when they're at their desk. While flying, smaller and near the top: the one who folded you is
  usually still fighting, and a paper in the middle hides what they're aiming at.
- One note a fold, one answer. A typed note to a bot gets no answer (the same accepted cost as voice).

## More ideas, not yet discussed
- **Class photo:** the round ends with all 12 kids in one posed picture, winner in front. Save or share it with Roblox's own
  button: every share is free marketing.
- **Rivals:** the pilot who folds you twice becomes your rival for the match, marked for both of you. Fold them back and it says so.
- **Dares:** in the break, pick a name: whoever places higher next round wins. The loser's kid wears a paper dunce hat for a round.
- **Crayon pranks:** fold someone and draw a moustache on their next plane for one life.
- **Room-wide paper fight (Update 1):** once the break is spent at the desks, the paper balls work for the whole break, desk to desk.

## Order
Claude's proposal, waiting on Alan:
1. **Before the beta:** voice, last words, Mute on the scoreboard, paper balls. All happen at moments that exist today.
2. **First update after the beta opens:** notes (a new screen, Roblox's chat behind it, a set of doodles to draw).
3. **Update 1:** the room-wide paper fight, full profiles, then the best of the other ideas.
- **Recess tag: not worth it.** Update 1 ends the flying in the break, so it would be built to be thrown away.

## What we count
Players with a working mic; how many allow last words, and how many turn it off again; mutes; balls thrown per player; notes sent and
answered; and whether players who used any of these stay longer and come back more.

## Watch out for
- With few real players in a room, voice is silent. Balls and doodles still work, because bots join in.
- Voice needs two real accounts with mics to test. Studio alone can't.
- Strangers on open mics will sometimes be nasty: Mute must be one tap, and Roblox's own report stays in reach.
- The [rating answers](CONTENT-RATING-ANSWERS.md) already say players can talk and share; read them again when notes go in.

Back to [HOME](../HOME.md)
