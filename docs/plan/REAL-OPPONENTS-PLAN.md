# Somebody real to beat, even when nobody is online (2026-12-29; being talked through, nothing built)

**Status:** ideas for Alan. Only [beginner rooms open to beginners](../decisions/2026-12-29-beginners-face-each-other.md) is agreed.
**Why:** beating a bot seems to mean nothing to players, and fighting a real person seems to make them fly again, a hint and not proof ([numbers](../playtests/2026-12-29-fun-but-nothing-to-come-back-for.md)). Alan: "we only have 6 active players, how can we get the duels to work?"

## How many people are really there (match records, December 28 to 30)
| | Before the ad | Since the ad |
|---|---|---|
| People flying at once, average | 0.8 | 4.1 (most: 14) |
| Rooms they are spread over, average | 0.7 | 3.8 |
| Two or more people flying | 18% of the time | 85% |
| Six or more | never | 26% |
| A new player arrives every (average) | 6 minutes | 1.5 minutes |

**So with the ad four people fly in nearly four rooms:** we split them ourselves. Without the ad nobody else is there most of the time, and only an answer that works for one person helps.

## 1. The Crash Course brings them straight back
Alan, 2026-12-29: it stays a course of its own; its end puts them at once into a beginner match with other people ([ruling, and what happens today](../decisions/2026-12-29-no-planes-fighting-while-away.md)). Claude's lesson inside the match is dropped.

## 2. Beginner rooms with other people
- A lone beginner joins the nearest beginner room with fewer than 4 people, else gets their own, and the next one comes to them. The rooms already announce how many are inside every 15 s; nothing reads that list yet.
- A person joining takes a bot's seat at once (exists).
- To solve: two arriving at the same moment, and it can only be tried live, not in Studio.

## 3. Duels
**Alan, 2026-12-29: liked, on a smaller map of its own, and not the Challenge we have** ([ruling](../decisions/2026-12-29-no-planes-fighting-while-away.md)). This replaces Claude's "inside the match you are in".
- **How small:** our room is 2,800 by 2,200 studs. A standard plane flies 116 studs a second, so crossing it takes 24 seconds; half of all takedowns happen within 105 studs. About 650 studs across (under 6 seconds) would bring two planes together about 3 seconds after the start.
- **The place (Alan, the same evening): the same classroom town, condensed:** 2 desks, the same buildings and assets with a lot taken out, still the monorail, still a fight between the buildings, a lower ceiling. Less to draw, so it should run better on slow phones (not measured).
- **Duel replaces Challenge (Alan, 2026-12-30):** [below](#the-duel-button-inside-a-match-alan).
- **Half of it exists:** Challenge on the scoreboard and the fold cam counts the folds between two pilots until the match ends, and works with bots.
- **How a duel plays (settled, Alan 2026-12-30: "Yes, settled"; what is marked as Claude's below is agreed with it, the numbers to be checked in the first test; [Alan's changes](../decisions/2026-12-29-no-planes-fighting-while-away.md)):**
  - **First to win 3 rounds wins** (first to three and the rematch are Alan's). A round is won when the other goes down, a crash too. Both start each round at their desks with full health, on [maps that hide the other's desk](../world/small-maps.md); sides change every round.
  - **No healing inside a round,** or the one ahead hides and waits.
  - **A round can't drag on (Alan: a pulse, not a steady glow):** nobody hit for 12 seconds, both see where the other is through the walls for a moment, then it is gone; again every few seconds until somebody is hit. No other round limit; *Claude's safety net, not agreed:* at 3 minutes the one with more health left, in percent, wins the round (3 rounds in 100).
  - **Between rounds, 15 seconds at your desk (Alan, 2026-12-30; before that at least 10):** change your plane if you like. **A Ready button: when both have pressed it, it goes on at once.**
  - **Nobody can hide in the hangar (Alan):** every round launches both planes by itself, at the same moment, no matter what. Whoever is away from the screen flies on, goes down and loses the round. The winner of such a duel earns little, since it pays by the minute.
  - **On the screen between rounds:** "You 2, them 1" stays on the screen.
  - **At the end: Rematch or Back to the match.** Leaving in the middle is a loss.
  - **Finding somebody (Alan): a real player is always looked for first.** After 30 to 45 seconds without one, three buttons: **Keep waiting, Play a bot, Leave** (to a normal match). Keep waiting asks again after the same time. **All of it happens in windows over the main menu, not in the hangar (Alan, 2026-12-30);** the hangar comes first with the 15 seconds between rounds. *Claude's detail:* the looking goes on while the buttons are up. Or ask somebody in your room [straight from the scoreboard](#the-duel-button-inside-a-match-alan). First only people in the same server, because the small map stands beside the match and nobody has to change servers.
  - **The bot (Alan): Play a bot says first what it is,** "a bot closely matching you, adapting to the way you play". It changes finely **while you fly**, not from one duel to the next: "if not, I can see it being easy for them". And it should end up a little weaker than you, "so that they feel like they still had to struggle, but they feel like they beat it".
    - *How (Claude's, not agreed):* our bots' skill is already a row of numbers (how fast they react, how far their aim wanders, how hard they turn, how often they dodge). Today there are four fixed sets, rookie to ace; here it slides between them. It starts at your player profile (next point) and moves a little every few seconds: you are clearly ahead, it sharpens; you are losing or haven't hit it for a while, it eases off.
    - **It looks at how you play (Alan):** missed shots, unskilled flying, bumping into things now, and how much you crash and bump in your normal matches. "All these kind of things we can build a profile and the bot can adapt to. And then in the match it can adapt to as well."
      - *Checked:* 1,590 times a player flew two matches in a row: how well does each sign of the first tell the takedowns a minute in the second? (0 = nothing, 1 = everything)

        | Sign | Beginner matches | Normal rooms |
        |---|---|---|
        | Damage done a minute | 0.62 | 0.66 |
        | Takedowns a minute | 0.61 | 0.65 |
        | Share of shots that hit | 0.48 | 0.49 |
        | Time flying without a fight (more = weaker) | 0.47 | 0.44 |
        | Crashes a minute (more = weaker) | 0.34 | 0.27 |
        | Bumps a minute (more = weaker) | 0.34 | not recorded |
        | Today's hidden skill number | 0.04 | 0.28 |

        So all of Alan's signs count, and today's number says almost nothing about a beginner. The signs overlap: all together tell little more than takedowns alone (0.55 against 0.53 for the next match's takedowns minus times down), but hits, misses and bumps show within seconds, a takedown only after a minute or so. Paid testers are in these numbers.
      - *How (Claude's, not agreed):* the profile is the last ten matches, the newest counting most. In the duel damage, hits and misses, and bumps move the bot. Shots that hit are compared with other people's **with the same weapon**, or a pencil flyer looks weak beside a pellet flyer.
      - *Somebody who crashes a lot* loses rounds to the walls whatever the bot does, so the bot also fights up in the open with them, not down between the buildings.
    - *What never changes:* its health, speed and damage, and it never stops fighting or flies into a wall for you. Never anything like this against a real person.
    - *How often you should win:* about 6 of 10; about 8 of 10 for somebody who is likely to leave ([below](#can-we-tell-who-is-about-to-leave-2026-12-30)). Not every time, or it is the easy bot again.
    - *Your rank moves by how strong the bot really flew,* so an eased-off bot gives little.
    - *Its plane (Alan: it adapts to what you have):* in the 15 seconds after a round it lost, it takes a plane that does well against yours, from the [simulation's](../systems/weapons.md) who-beats-whom, and only parts your level has.
  - **How long it takes** (4,000 pairs of random planes in the balance simulation, open air, with the crashes real people have; not the small map, where walls are closer). **Alan: don't plan with weak players' numbers; aim for 3 minutes, let it run over.** So the last row counts:

    | | A round, the middle | A duel with its breaks, the middle | Most between |
    |---|---|---|---|
    | Players with 10 matches or more | 28 s | 2.7 min | 1.6 and 4.1 |
    | Newer players | 20 s | 2.1 min | 1.3 and 3.2 |
    | **Good players (counted as never crashing), no 90 second limit** | 42 s | **4.2 min** | 2.4 and 6.6 |

    First to 3 is 3 to 5 rounds, 4.1 on average.
  - **The weak spot: about half of all rounds would end in a crash, not a takedown** (7 of 10 for newer players). Watch it in the first test on the small map.
  - **Prize: your skill rank moves, and Paper just under what a normal match pays for the same time (Alan).** *Claude's numbers, not agreed:* **50 Paper a minute for the winner, 30 for the loser.** 3 minutes: 150 and 90; 5 minutes: 250 and 150. A normal match pays the middle player about 42 a minute (250 to 270 in 6 minutes; free-for-all and team, 201 full matches of the normal rooms). By time, not by round, so a long duel between good players is worth it too and crashing on purpose brings nothing. The same person pays and counts at most 3 times a day.
  - **Showing the rank (Alan):** the end of a duel shows how your rank moved; the end of a normal match too, but "a lot smaller, not super important or noticeable".
  - **One rank for everything (Alan: "we keep the one rank").** With so few people, two badges would each mean less, and a duel would move only the one nobody sees. Beside it on the profile page: duels won and the longest row of wins. A second one can come once many people duel.
  - **Screens it needs (Alan: "a special UI"):** the Duel button; the windows over the menu ([the way in](#from-the-menu-into-a-duel-alan)), the search with its three buttons; what the bot is, before you play it; the card with who it is, their rank and yes or no; the round score at the top; the 15 seconds between rounds with "change plane"; the end with the Paper, the rank bar and Rematch.
  - **2 against 2:** [its own section](#3b-duels-two-against-two).
  - In RIVALS a duel is first to five rounds, from 1 against 1 up to 5 against 5 ([guide](https://www.rivals.wiki/wiki/modes/), not an official page).

## 3b. Duels, two against two
Alan, 2026-12-29: 2v2 too, on two maps of their own; 2026-12-30: "Let's work on the stuff with the 2v2s because we didn't do any of that." **Settled (Alan, 2026-12-30: "Yes, like that"):** winning a round, watching your partner, seeing each other, who sits where, leaving, the prize and the rank. The rest below is Claude's detail. What isn't named here is the same as one against one. The nearest thing in other shooters is Call of Duty's Gunfight: two against two, first to six rounds, no healing and nobody comes back within a round ([official guide](https://www.callofduty.com/guides/blackops6/modes/call-of-duty-guides-black-ops-6-multiplayer-mode-guide-gunfight)).

Alan to the first version (2026-12-30): the pictures "look okay"; it is not much of a risk, "it's kind of just modifying the 1v1. Plus, we already have the maps built"; and [the way in](#from-the-menu-into-a-duel-alan) is his.

**How a round is won.** Both of the other team down, by shots, rams or crashes. Down means out until the next round. First to 3 rounds. Your own shots don't hurt your partner. All four launch by themselves, two desks at each end; sides change every round. Maps: [River Run and The Gates](../world/small-maps.md), taking turns.

**When you go down first,** you watch your partner from behind, with their health on the screen. There is no button to press and nothing to help with. The strip at the top shows four little planes; one that is down turns grey.

**Seeing each other.** Your partner always shows through walls, in blue, as in team matches. The pulse works as in a duel: nobody hit for 12 seconds, and everybody sees the others for a moment. Safety net after 3 minutes: the team with more health left, both added up, wins the round.

### From the menu into a duel (Alan)
2026-12-30: "You shouldn't be in the hangar. You still be in the menu"; "you're with your friend, so you invite your friend ... and then you press start matchmaking."
1. **Duel** on the menu opens a window over it: [1 v 1 or 2 v 2](../../.planning/beta-05/10-duel-choose.jpg).
2. **2 v 2:** [you and a plus, "Invite friend"](../../.planning/beta-05/16a-2v2-set-up.jpg). When the friend is in, [both pictures stand there](../../.planning/beta-05/16b-2v2-with-a-friend.jpg). Then **Start matchmaking**.
3. **1 v 1:** [the plus is on the other side](../../.planning/beta-05/10b-1v1-set-up.jpg): invite a friend to play against. *Claude's:* once the friend is in, the big button says Fight!, there is nobody left to look for.
4. **[Looking](../../.planning/beta-05/16c-2v2-search.jpg),** still in the menu. The three buttons come after 30 to 45 seconds: Play bots, Keep waiting, Leave.
5. **[Found](../../.planning/beta-05/16d-2v2-found.jpg)**, and off you go.

**People are shown by their Roblox profile picture, not a plane (Alan, 2026-12-30):** "the profile picture that you see on the quick profile". In the windows here, on the bot's card, in the invitation and at the end. The game's own photo frame and sky, the head shot straight from Roblox, so nothing to upload for it. Planes stay where the plane itself is meant: the 1 v 1 / 2 v 2 cards, who is still flying, "Mia flies".

*Claude's details, not agreed:*
- The plus shows friends who are in your room first; one tap asks them. Below that, "Invite from Roblox" for everybody else: whoever accepts lands in your room and beside you.
- A friend who is in a match gets [a small note at the side](../../.planning/beta-05/16h-duel-invited.jpg), Join or No. Joining takes them out of the match; what they earned so far stays theirs.
- Start without a friend works too: the game gives you a partner.
- After the duel the two of you are back in the window, still together.
- Four friends: not in this version; the red side can get the same plus later.

### The Duel button inside a match (Alan)
2026-12-30: "We're replacing the challenge with now the duel button."
1. The green button on [the scoreboard](../../.planning/beta-05/17a-duel-button.jpg) and the fold cam says **Duel** instead of Challenge.
2. The other one gets [the question](../../.planning/beta-05/17b-duel-asked.jpg): Accept or No.
3. The match goes on as normal. **At its end both are pulled out of it and into their duel.**
4. After the duel [both are asked](../../.planning/beta-05/15-duel-end.jpg): Rematch or Back to match, every time again. **If one of the two says no, both go back to the match.**

5. **Only players start a duel (Alan, 2026-12-30).** "You can challenge a bot to a duel, but a bot will not challenge you." Today bots send a Challenge now and then; that goes.

*The details (Claude's; Alan, 2026-12-30: "Your filled-in details are correct"):*
- The question comes and goes as Challenge's does now: 15 seconds, no answer is a no, you may ask once more, after the second no the button is grey for that match. One duel at a time.
- The Paper and the results of the match come first, then the duel instead of the clothesline vote. Bots take the two seats meanwhile. Back means into the match that is running then.
- Until then both see a green DUEL over the other's name where CHALLENGE stands today. Counting folds between the two during the match goes away with Challenge, and with it GLOAT and GOOD GAME.
- 15 seconds to answer at the end too, or somebody who is away holds the other one.
- One of them leaves before the match is over: the other one is told and stays. A bot you ask says yes and flies as [the bot that matches you](#3-duels).
- In a team match only enemies can be asked today; for a duel afterwards teammates can be too.

**Partners**
- Players in one Roblox party are partners by themselves, if they are in the same room.
- Nobody invited: the game gives you one.

**Who sits where, with as few people as we have:**

| Real people looking | What it becomes |
|---|---|
| You alone | after 30 to 45 seconds the three buttons; Play bots: you and a bot against two bots |
| You and a friend | you two together; after the same wait against two bots |
| Two who don't know each other | **against each other,** each with a bot partner, because beating a person is what counts |
| Three | two against one with a bot; friends stay together |
| Four | two against two; friends stay together, otherwise the strongest with the weakest |

**Bots.** The two partner bots are equally strong when two strangers meet. When you play against bots, each enemy bot matches one of you two and adapts, as in one against one; your partner bot is as good as the enemy ones, never better, so that it doesn't win it for you.

**Somebody leaves in the middle.** A bot of their level takes the plane at the next round; until then the partner flies alone. Leaving counts as a loss for the one who left. Whoever stays loses no rank if it is lost and gets everything if it is won. Somebody who doesn't touch anything for two rounds in a row is replaced the same way.

**Between rounds** the 15 seconds and Ready as before; it goes on early when every real player is ready. You see your partner's plane beside yours.

**At the end** three buttons: **Rematch, New rivals** (you and your partner stay together and look for somebody else), **Back**. A place whose player doesn't want a rematch goes to a bot.

**Prize.** The same Paper a minute, 50 and 30, for each. **The same one rank, moved half as much as one against one,** because half of it is your partner. The limit of three a day counts for the same *opponents*; you can fly with the same friend all day.

**How long** (3,000 rounds each in the balance simulation with random planes in the open, one against one beside it; not the small maps):

| | A round, 1 v 1 | A round, 2 v 2 | A 2 v 2 duel with its breaks | You watch, once you are down first |
|---|---|---|---|---|
| Good players (never crash) | 37 s | 47 s | 4.4 min | 24 s in the middle, 1 in 10 over a minute |
| With some crashes (0.6 a minute) | 21 s | 31 s | 3.2 min | 17 s |

The team that loses a plane first still wins 11 to 18 of 100 rounds, so it is worth staying to the end.

**What it costs to build:** on top of one against one it needs the partner and the four places, watching your partner, a bot as partner and a bot taking over a plane. Four planes on a small map are less to draw than twelve in the town. The order: 1 v 1, then 2 v 2 on top of it, both for January 7.

**Screens:** the way in as above, [found](../../.planning/beta-05/16d-2v2-found.jpg), [flying](../../.planning/beta-05/16e-2v2-flying.jpg), [watching](../../.planning/beta-05/16f-2v2-watching.jpg), [the end](../../.planning/beta-05/16g-2v2-end.jpg). Between rounds it is the page of the duel with a second plane.

## Can we tell who is about to leave? (2026-12-30)
Alan's idea: work out who is more likely to leave and let the bot ease off for them. Match records without the paid testers, 2,709 plays, nearly all in beginner rooms, so read it as a hint.
- **Many leave in the middle:** 1,154 of 2,709 plays ended before the match did, half of those within 79 seconds.
- **While somebody plays, a little:** in any 20 seconds 6 of 100 leave. In the 10 seconds after going down it is 10; after a takedown 4; down at least once and no takedown yet 9; under 20 frames a second 10. All signs together: the fifth most likely to leave go 4 times as often as the fifth least likely (11 against 3 in 100). So it shows the risky moments, never the person for sure.
- **After the match, no:** of those who finish, 54 of 100 play again, winners and losers alike, whatever the place or takedowns. Guessing from the result is a coin toss. *So a win alone hasn't kept people; these were easy bots.* Whether a win you had to struggle for does is not tested.
- **Elsewhere:** EA changed difficulty by how likely players were to quit, in several games, and reports up to 9% more play ([paper](https://www.researchgate.net/publication/322414816_Dynamic_Difficulty_Adjustment_for_Maximized_Engagement_in_Digital_Games); only the summary read).
- **The simple version for duels (Claude's, not agreed):** no learning machine. A number that goes up when you go down, haven't hit anything for a while, or lost your last duel, and falls with every hit and takedown. The bot eases off as it rises.
- **How to know it works:** half of the bot duels with it, half without; compare who starts another one.

## 4. Turned down: your plane keeps fighting while you're gone
Alan, 2026-12-29: "There's no other shooter game that's like that. ... We're not a tycoon game" ([ruling, and his own version of it](../decisions/2026-12-29-no-planes-fighting-while-away.md)). Don't bring it back.

## 5. Pull the good things to the front (Claude's ideas, not agreed)
Alan: "shift left". What we give players to want sits late, and they leave early. Of 841 new players since version 2515:
- **76% fired one weapon or none in their whole visit** (93% Pellets, 17% Thumbtacks, 9% the Popper, 5% Staples). Nobody fired the Eraser or the Pencil. The Eraser unlocks at level 22.
- 15% start a third match.

**A. Weapons that switch after every takedown: turned down, for beginner matches too** ([why](../decisions/2026-12-29-no-planes-fighting-while-away.md)).

**B. Last plane flying: a game mode for later** (Alan).

**C. Kill streaks, in every match (Alan: they help; surviving should be really easy in the first matches).**
First matches ever, beginner rooms, versions 2515 and 2516 (843 players). This corrects the 31% and 20% written here earlier, which counted takedowns with one plane, not in one life:

| | |
|---|---|
| Reached 2 / 3 / 5 / 8 takedowns in one life | 40% / 28% / 13% / 2% |
| Flying time per life, middle player | 47 seconds |
| How they went down | **80% crashes**, 9% shot, 9% rammed |
| What ended a run of 2 | 78% of the time a crash |
| What ended a run of 3 or more | 56% a crash, 22% shot |

- **So surviving means not crashing.** Bots are hardly a danger to them. A streak lost to a wall annoys, one lost to a plane makes you want revenge.
- **The help near walls ([roadmap row 25](BETA-ROADMAP.md)) is already in these numbers:** it is live since 2515. In first matches, crashes a minute of flying went from 0.72 (all players since 2441) or 0.87 (without the paid campaigns' hours) to 0.58. Other things changed in the same version, so not all of it is the help. 71% of the crashes happen with no bot credited, 7% within 15 seconds of takeoff. **Why they still crash:** [about three wall hits add up, because health never comes back](../playtests/2026-12-29-how-beginners-crash.md).
- **Turned down:** one Guided Eraser or Pencil shot as the prize. Alan wants real kill streaks: support, defense or attack, classroom themed.

*Alan's list ([ruling](../decisions/2026-12-29-no-planes-fighting-while-away.md)); on the [backlog](RELEASE-BACKLOG.md) as J4e, not first. Each is a real classroom thing that does what it looks like:*

| Kind | Streak | What you see | In other shooters |
|---|---|---|---|
| Attack | **Paper Ball Barrage** | Your kid stands up at the desk and hurls giant paper balls at the enemies nearest you | Airstrike |
| Attack | **Stapler Turret** | A stapler lands on a roof and fires staples at enemies who come near, about 20 seconds | Sentry gun |
| Attack | **Wingmen** | Two little paper planes fold out beside you and shoot what you shoot | Drones |
| Defense | **Textbook** | An open book flies behind you and takes the shots; pages fly off until it is used up | Shield |
| Support | **Tape** | Tape wraps round your plane and mends it; in team modes the teammates near you too | Repair drop |
| Support | **Projector** | The classroom projector switches on and its light sweeps the town: every enemy is pointed out to your team | UAV |

- *How many takedowns each takes: open.* Claude would put the Textbook first, because it helps you live to the next one.
- *Later:* you choose your three in the hangar, like your guns, and unlock more; this belongs to the flow of choosing and buying that Alan protects.
- The kid already throws your plane at the first launch and lobs a paper ball in the Sneaky Toss emote, so the barrage starts from movements we have.
- *To settle:* how strong each is; what bots get; free-for-all and team modes; that several at once keep the frame rate on slow phones; the button on a phone; your own marks that fill with each takedown.
- Today a third takedown in one life pays 25 points and nothing else.

**Not looked up:** how long these modes hold players; nobody publishes that.

## 6. More ideas
- **Dare a friend:** after a win, one button sends a friend an invite, and they land in a duel with you or your plane. Roblox's [invite prompt](https://create.roblox.com/docs/production/promotion/invite-prompts) can carry up to 200 letters, enough for whose plane it is; developers report it sometimes gets lost. It brings new people for free.
- **Recess, one fixed hour a day:** double Paper and everybody in one room. Six people spread over a day are nobody; six in one hour are a match.
- **Class against class** (on the update backlog since 2026-12-29, as clans): every player is on the red or the blue class for the week. Every takedown counts for it, also alone at 3 a.m., and Saturday the winners get a prize.

## The order Claude would take
Open again: Alan wants to talk it through before anything is planned (2026-12-29).
**The numbers to watch:** how many who finish a match fly again, and how many come back the next day.

Back to [HOME](../HOME.md)
