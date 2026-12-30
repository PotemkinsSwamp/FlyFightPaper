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
- **Half of it exists:** Challenge on the scoreboard and the fold cam counts the folds between two pilots until the match ends, and works with bots.
- **How a duel plays (Claude's, 2026-12-30, not agreed):**
  - **First to win 3 rounds wins** (first to three and the rematch are Alan's). A round is won when the other goes down, a crash too. Both start each round at their desks with full health, on [maps that hide the other's desk](../world/small-maps.md); sides change every round.
  - **No healing inside a round,** or the one ahead hides and waits.
  - **A round can't drag on:** nobody hit for 12 seconds, both glow through the walls (Alan's idea). At 90 seconds the one with more health left, in percent, wins the round.
  - **Between rounds, 8 seconds at your desk:** change your plane if you like. "You 2, them 1" stays on the screen.
  - **At the end: Rematch or Back to the match.** Leaving in the middle is a loss.
  - **Finding somebody, with only a few people online:** a Duel button puts you on the list and you **keep playing your normal match**; when a second person presses it, both get a card with a yes and a no. Or challenge somebody in your room straight from the scoreboard. No bots as opponents: a win should mean a real person. First only people in the same server, because the small map stands beside the match and nobody has to change servers.
  - **Prize:** your skill rank moves, and a little Paper. The same opponent counts at most 3 times a day, or two friends would trade wins.
  - **2 against 2:** the same rules on River Run and The Gates; whoever is down watches until the round ends.
  - In RIVALS a duel is first to five rounds, from 1 against 1 up to 5 against 5 ([guide](https://www.rivals.wiki/wiki/modes/), not an official page).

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
