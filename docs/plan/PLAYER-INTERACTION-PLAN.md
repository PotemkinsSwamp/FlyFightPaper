# Player interaction plan: how players meet each other

**Status:** talked through with Alan 2026-12-15 and 16. **All of it goes in before the beta** (Alan 2026-12-16: "we need these things now, because
it's about driving engagement"), and all of it works with bots standing in for people. Building started 2026-12-16 with the scoring rules. Why: "it's
not a traditional Roblox game ... we need some way for players to interact with each other" ([what he decided so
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

**3. Player bounties: yes.** "If someone's really annoying you, you could put a bounty on it and someone could claim it."
- **Steps of 100 Paper, 1,000 at most** (Alan; no typing an amount, so nobody puts down a pile by accident). The claimer gets all of it, no cut. One
  bounty on a player at a time.
- **Everyone sees it being set** (Alan): an animated, menacing notice, so the target knows, and knows from whom. **Look (his pick of three, 2026-12-16): torn black paper on red,
  "the only one that looks like our theme", with a classic target mark, a circle with perpendicular lines, instead of the skull**
  ([picture](../../.planning/interactions/bounty/picked-target-1.png)). Words: "[name] has put a 300 Paper
  bounty on [name]". The names must fit by themselves: each on its own line, measured by the game as the kill feed does (`NameLine`).
- **One a match per player** (Alan OK'd). Set from the fold cam or the scoreboard's name card, one a match per player; nobody can claim their own; given back if nobody claims it by the
  end of the round, or if either of the two leaves. The save itself notes the Paper put down, so a server that stops gives it back at the next join.
- **Only players can claim** (Alan 2026-12-16): when a bot folds the target, the bounty stays live. A crash leaves it live too. Bots can be targets.
- **Bots can set bounties** (Alan OK'd): at most one bot bounty a match, 100 to 300 Paper. That Paper comes from nowhere, so it stays rare.
- **Roblox's rules, read 2026-12-16** ([Community Standards](https://about.roblox.com/community-standards)): nothing names player bounties. Three rules come near:
  - *Gambling* with anything of value is banned. Claude's reading: this isn't a bet, because the one who pays can never win and the hunter risks nothing.
  - *Paid item trading:* a game that lets players trade things Robux can buy must shut out players whose local law forbids it
    (`IsPaidItemTradingAllowed`). The page doesn't say whether a bounty is a trade, so treat it as one: a player Roblox says no for gets no bounty
    button, and can't claim (the bounty stays live, as when a bot folds the target).
  - *Singling out a player* for ridicule or abuse is banned. One bounty on a player at a time, and the notice only ever states names and Paper.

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

How each is judged (Claude's working rules, for the code):
- RAMMED: the plane that lives gets the fold; if both go down, nobody does. CLUTCH: judged at the moment of the fold.
- TURNED THE TABLES: in this fight (no 10 s gap without a hit between the two), the first hit was theirs.
- BODYGUARD: they hit one of your teammates in the last 3 s, and that teammate is still flying. AVENGED: they folded a teammate in the last 10 s, once per
  fallen teammate. Team modes only.
- WALLED OFF: a crash you get the fold for, as today. FINAL BELL: 5 s or less on the round's clock.
- CLASS DISMISSED: every rival now in the room folded by you at least once this match, once a match.
- CLEAN FOLD: they were at full health when you started, all the damage was yours, and nothing hurt you meanwhile. Without that, about every second fold
  would be a clean one.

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
**Changed the same night (Alan): the report card has no buttons,** a tapped name shows the mini profile only; "they're two separate things". Challenge, Bounty, Mute and Mute all are on the [scoreboard](../systems/menus-and-hud.md) (built 2026-12-16).

### 4. The audience in the winners' circle
Today 3 kids perform for 27 s and 9 watch. **Alan (2026-12-16): yes.** The 9 get small buttons: **clap** (the sound plays and little
pictures pop up at the side) and **paper** (throws paper balls at the winners). *Suggested:* winners can throw back, bots join in, the pictures are drawn
in crayon. (Only paper thrown by the seated kids: no fighting between avatars.)

**How it plays (Alan 2026-12-16: "yes build it with tapping a winner and throw back"; every number here is Claude's).** The time there is: about 12 s, from the first spotlight until
the camera leaves; less when 1st's emote ends the shot itself or covers the screen.
1. The first spotlight comes on: the nine who watch get a **Clap** button, and a slip that says "Tap a winner to throw paper!". They sit at the bottom between the name plates.
2. **Clap:** one press, one clap; keep pressing and it keeps going. Everyone hears it. A crayon pair of clapping hands with your name pops up at the left side and floats off.
3. **Paper:** tap a winner and a crumpled ball flies from the bottom of the picture at that kid, the same on every screen. It bounces off and stays on the desk.
   A small paper ball with your name pops up at the side. One ball a second. It never stops or bends a winner's emote.
4. **The winners** get one button, **Throw back**: the ball goes to whoever hit them last, and on that player's screen it smacks the glass and slides down.
5. The camera leaves: buttons and balls go. While an emote covers the screen they wait.
- **Bots:** about half clap in short bursts, about a third throw one or two balls; a bot winner throws back about half the time.
- **Ours already:** the paper ball (Sneaky Toss), the clap sound, the strips. **New:** one crayon picture of clapping hands (Codex), shown to him before one upload.
- Counted: claps, balls, throw-backs, and by how many players.
- **Built and checked in Studio 2026-12-16** (PC, iPhone 7, iPad): [you throw](../../.planning/crowd/built-you-throw.jpg), [you won](../../.planning/crowd/built-you-won.jpg),
  [one smacks your screen](../../.planning/crowd/built-smack.jpg), [iPad](../../.planning/crowd/built-ipad.jpg). How it works: [modes and scoring](../systems/modes-and-scoring.md#the-winners-scene-clap-paper-balls-throw-back).
  Its one picture (hands and a paper ball) is uploaded (his go, 2026-12-16); live after the next save and publish.

### 5. Pass a note (Alan's version)
1. After a fold, either of the two may write one note to the other: type it, or pick a crayon doodle.
2. Writing goes on after the fold cam if it was started in it; LAUNCH closes it.
3. **A typed note** arrives as a paper airplane that glides across the screen and unfolds. **A doodle** is drawn stroke by stroke
   straight on their screen. Both sit away from the aim while they fly; a note unfolds in the middle only at their desk.
- **Typed:** about 60 letters, through Roblox's chat, so bad words come out as # and it only works between players Roblox lets
  chat. Where typing isn't allowed, only the doodles show.
- **Doodles** (a crying face, a plane on fire, a trophy, a thumbs up) need no reading, can be cheeky where Roblox's phrase rules
  can't, and bots can send them.
- One note a fold, one answer (no answers since 2026-12-23: only a fold gives you one). A typed note to a bot gets no answer (the same accepted cost as voice).

**Alan's new version (2026-12-16): ready-made reactions instead of notes and doodles.** "Some custom doodles that just show like anger": click one, it folds
into a paper airplane and flies away; on their screen it flies in and opens up at the side, with a tag at the bottom with the sender's name.

**Alan's OK the same day:** "build it with the little paper planes", and the one who folds may send one too: it opens when the folded player is back at their hangar.
**Built and checked in Studio, PC and phone size (2026-12-16);** how it works: [modes and scoring](../systems/modes-and-scoring.md#reactions). Its three
pictures are uploaded (his go, 2026-12-16); live after the next save and publish. Looks: [after you fold someone](../../.planning/reactions/built-after-you-fold.jpg),
[one arriving](../../.planning/reactions/built-arrives-in-flight.jpg), [the fold cam](../../.planning/reactions/built-fold-cam.jpg),
[back at the hangar](../../.planning/reactions/built-back-at-the-hangar.jpg), [a phone](../../.planning/reactions/built-phone-hangar.jpg), [an iPad](../../.planning/reactions/built-ipad-hangar.jpg).
- **Drawing your own (Alan asked 2026-12-16): possible to build, but Roblox then keeps the whole game at 16 and over**
  ([the rule](https://create.roblox.com/docs/production/promotion/content-ratings), "Free-form user creation"): any drawing another player can see, also one that vanishes, also
  coloured squares on a grid. No switch for younger players only was found. Claude's nearest idea: the player mixes our own drawings (a picture, an extra, a colour), nothing placed by hand.
- **Typed notes: Claude's advice is to leave them out of the beta.** From May 2027 only Roblox's own chat box may show what players type
  ([the rule](https://create.roblox.com/docs/chat/platform-integrated-chat)): our script can't read the words any more, so a note written across our paper stops working. What
  stays possible is their box laid on our paper, with our font and background but not our letter size or colour. Never through the text filter for signs: Roblox counts that as chat outside its chat.

### 6. Rivals and challenges
- **Rival (Alan, 2026-12-16):** whoever has folded you the most this match, from 2 folds on. Someone else takes over only by folding you more times (3 when the
  rival has 2). When they fold you, the fold cam shows the score, "You 1 - 3 Mia", for as long as it is there (nowhere else: Alan, after his first look).
- **To be replaced by Duel in the 0.5 update** (Alan, 2026-12-30; [how](REAL-OPPONENTS-PLAN.md#the-duel-button-inside-a-match-alan)); until then:
- **Challenge (Alan's change to dares):** tap a name, invite them; a small message pops up on their screen. If they accept, you two
  are rivals on purpose: a count of who folded whom more, until the round ends. Bots accept, and sometimes invite.
  After a no you may ask once more; two noes end it for the round (Alan 2026-12-23).
- **The winner of a challenge gets two buttons (Alan 2026-12-16): GLOAT or GOOD GAME;** the loser then sees the winner's avatar do it. He expects little use
  ("kind of useless, to be honest"), so it is kept cheap. **(Alan OK'd)** GLOAT holds up the loser's crumpled plane, points at them and laughs (Roblox's own
  point and laugh moves, which work on blocky hands); GOOD GAME plays our Good Game emote.

### 7. Outline colours
**Alan (2026-12-16): four planes get their own outline** instead of the enemies' orange, never through walls, **with one word above the pilot's name:** WANTED (red),
BOUNTY (gold), CHALLENGE (green), RIVAL (purple). The whole room sees WANTED and BOUNTY; RIVAL and CHALLENGE only the two of you.
A plane that is several shows the first of: wanted, bounty, challenge, rival. Look at it in Play: red is also the arrow of a plane locking on to you.

## Dropped
**Giant hands** (grabbing a plane that flies past your desk): "I don't like that idea" (Alan 2026-12-16). Class photo, crayon pranks, recess tag. Tag is now an Update 2 game mode ([backlog](RELEASE-BACKLOG.md) J4b).

## Order
Everything before the beta (Alan 2026-12-16). Claude's building order:
1. **Scoring rules:** the ten bonuses, TEACHER'S PET, Most Wanted, who your rival is. **Built 2026-12-16, 993 tests pass, not yet played.**
2. **What shows in flight:** the outlines and words, the feed's news, the rival's score in the fold cam. **Built 2026-12-16, checked in Claude's Play.**
3. **Voice** and mute. **Built 2026-12-16** ([how it works](../systems/modes-and-scoring.md#voice)). Not heard yet: needs a test with two accounts and mics.
4. **Screens, from papers already in the game:** the name card, the bounty notice, the challenge messages, GLOAT and GOOD GAME, the fold cam's Bounty and Challenge buttons.
   **Built, and checked in Studio at PC and phone size 2026-12-16.** Alan tried them the same night: [his notes](../playtests/2026-12-16-bounties-and-the-scoreboard.md) come before notes and doodles: the Paper note is built; [a scoreboard of its own](../decisions/2026-12-16-scoreboard-of-its-own.md), so the cards can be clicked in flight, is picked and next. The one new picture, the
   [target mark](../../.planning/interactions/bounty/target-512.png), is uploaded (his go, 2026-12-16; `Assets.ingame.bountyTarget`). The name card shows the
   mini profile at once instead of behind a "See profile" button.
5. **Bounties' Paper** ([how it is saved](../systems/saving.md#bounty-paper)). **Built 2026-12-16;** set, claimed, left live by a bot's fold and given back at the end were all seen in the PC version, with the same code (a player claiming another player's bounty only in rule tests). **Challenges built 2026-12-16** (`RoundRuntime:challenge`), won and lost against a bot in the PC version. Claude's own choices: a no, or no answer, means that pilot can't be asked again by you this round; one bot asks one player a round, 1 to 4 minutes in (`gameplay.json` rounds.challenge); nothing is paid.
6. **Still to write:** the audience's clap and paper, notes and doodles.
7. Full profiles stay in Update 1.

**The challenge's server side, as built** (`RoundAction` in, `CombatEvents` out to the one player):
- In: "challenge" with a pilot's id; "challengeAnswer" true or false (15 s on the screen, the server waits a little longer, then no); "challengeDone" "gloat" or
  "goodgame" from the winner.
- Out: `challengeAsk` { name }; `challengeOn` { name } to both; `challengeNo` { text }; `challengeEnd` { won = true, false or nil for a tie, me, them, name };
  `challengeSaid` { said, from = the winner's pilot id, name } to the loser.
- On the player: `ChallengeOk` (may invite somebody now: the Challenge buttons stay hidden without it), `ChallengeId`, `ChallengeMe`, `ChallengeThem`.
- One challenge a player at a time, enemies only; the count starts when it is accepted. Bots accept, invite now and then, and pick GLOAT or GOOD GAME at random.

## What we count
Alan (2026-12-16): count all of it, how often it happens and how often it gets used. Each bonus by name; Most Wanted marked, claimed and crashed; rivals made;
bounties set, their size, claimed or given back; challenges sent, accepted, won, GLOAT or GOOD GAME; claps and paper balls; notes sent and answered; players with
a working mic, yes or no to enemies hearing them, mutes. And whether players who used any of these stay longer and come back more.

## Watch out for
- With few real players in a room, voice is silent. Everything else works with bots.
- Voice needs two real accounts with mics to test. Studio alone can't.
- Strangers on open mics will sometimes be nasty: Mute must be one tap, and Roblox's own report stays in reach.
- The [rating answers](CONTENT-RATING-ANSWERS.md) already say players can talk and share; read them again when notes go in.

Back to [HOME](../HOME.md)
