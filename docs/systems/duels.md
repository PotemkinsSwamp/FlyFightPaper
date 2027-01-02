# Duels

One against one, or two against two, on a small map of their own beside the running match. Part of the
[0.5 update](../plan/COME-BACK-TOMORROW-PLAN.md) (January 7, 2027); the plan with Alan's rules is
[REAL-OPPONENTS-PLAN](../plan/REAL-OPPONENTS-PLAN.md), the screens are [BETA-05-SCREENS](../plan/BETA-05-SCREENS.md).

## Where it stands
2027-01-01: **in FFP Test since version 389; not in the public game.** Alan's [first duels](../playtests/2027-01-01-alans-first-duels.md) and what was changed after them (not in FFP Test yet). The rounds, the four maps, the bot, the Paper, rematch,
leaving and going back work, and so do the screens inside a duel (score and clock between rounds, the pencil strip while flying, how a round
went, the end card), looked at on a PC's and an iPhone 13's screen. Start one: Dev menu, Match, "Duel a bot (test)". No new uploads: the
papers are ones the game has, tinted; a bot's face is drawn by the game. The way in from the menu works too: Duel under Play, 1 v 1 or 2 v 2, asking a friend in your room, looking for somebody,
"Play bots" on the empty rivals' card from the first second, and who was found. The Duel button in a match took Challenge's place, on the scoreboard and the fold cam. Two against two has its own
screens: four small planes on the strip (grey once down), your partner in blue through the walls with a green arrow to them, a scoreboard of their own (Tab, or a tap on the strip), watching them once you are down (a googly eye and their health), and
Rematch, New rivals, Back at the end.
2027-01-01, evening, built after Alan's answer and **not yet seen in a real Play**: the pay by what you do, the end card with the rank bar (drawn in the hidden PC copy),
the winners on the roof (played in Studio's editor on all four maps with stand-in kids), the slow last hit, and looking for somebody in every server (tested against a pretend
store; real moves between servers can only be tried online).
2027-01-01, later: Alan played that ending, liked the card and the climb, and [asked for more](../decisions/2027-01-01-the-duel-ending-hits.md). Rebuilt, **not yet seen in a real Play**: all 16 emotes
were looked at in stills in Studio's editor, over the four maps, each of the eight winner's emotes alone and with a runner-up; the card's slap and the emote strip in the hidden PC copy at PC, iPad and
phone size, its arrows pressed. Its sounds have been heard by nobody, and a change of emote has not been saved by a real server from there.
The bot starts at your level, changes its plane after a round it lost (seen in Play 2027-01-01), and stays higher against somebody
who crashes a lot (not yet tried in Play).
2027-01-01, the big test, 1 v 1 on a phone's screen from the menu to the end card, and 2 v 2 on a PC's: a duel puts away whatever was open (the
Crash Course's offer lay over it, and the Hangar stayed open while your plane flew off), and no desk tip lies under its board.
Measured with bots alone, five minutes on all four maps: 26 planes down, 24 by fire, 1 by touching another plane, 1 by the planets.

## Rules
- First to 3 rounds. A round is won when the other side is down, by fire or by a crash. Both down in the same moment: nobody's point.
- Everybody starts each round at a desk with a whole plane, launched at the same moment; the sides change ends every round.
- Nothing mends in a round: no landing, no healing in the air. 15 seconds between rounds, sooner when everybody is ready.
- 12 seconds without a hit: the planes glow gold through the walls for a moment, with two rings round them, again every few seconds. After 3 minutes the side with more health wins the round.
- Leaving loses the duel. With a partner left, the partner flies on, and a bot of the same strength takes the place at the next round. Nothing touched for two rounds in a row counts as leaving.
- Two against two: once every person is down and only bots still fly, the round ends 30 seconds later, by health. Two strangers meet each other, each with an equally strong bot;
  players in one Roblox party are partners. A bot beside you is as strong as the weaker bot you meet, never stronger.
- A duel won counts on the chalkboard's Duels column, one or two a side, against people and bots; against the same person three times a day at most.
- At the end each player has 15 seconds to choose: again, or back to the match. One no, or no answer, and everybody goes back.
- **Paper for what you do, never for time** ([decision](../decisions/2027-01-01-duels-pay-by-what-you-do.md)): playing to the end, the health you take (a plane's own health once a
  round at most, as it comes back), planes folded, rounds won, rounds won untouched, and a big bonus for winning, half of it against bots only. No XP. The same two people pay each
  other three times a day at most, whichever server they meet in (`extensions.met` in the save). Its takedowns count for nothing in the match.
- **The end:** the last hit in slow motion, then the tallest flat roof of the map: the camera rushes up the building (1.7 s), whoever won drops onto it with a thud, a knock of the camera and paper scraps,
  the title and names slam in, and they do the emote they have on. It lasts as long as the emotes do (about 11 to 16 s, `EMOTES` and `PARTNERS` in `DuelRoof`; 18 at most). If the front one's emote takes the whole
  lens before the partner is done, the front one waits and the camera stays on the partner. Then scraps from both sides, the picture blurs, and the end card slams down over it. Two winners: who did more (folds, then damage) in front, the other to their left and a little behind, doing a runner-up emote. Skip ends it for you alone. Nobody left to win by, or a draw: no roof.
- **Change the emote between rounds:** bottom right, < and > go through the emotes you own. Two a side: one strip for when you stand in front, one for behind. It is the same choice as on the Emotes page.
- **The end card** shows your Rank Points moving: your badge, the bar to the next one, and the change. Beginners have no points yet, so no bar.
- **Where it is flown:** from the menu everybody looking is searched in every server. In one server with you, and at most 4 duelling there and at most half its places taken by people: beside the
  match. Else everybody moves to a server of its own (15 to 28 seconds), which waits 40 seconds for the last one, then bots take the empty places.
- **The bot never gets more health, speed or damage.** It flies at any level of the [bots' ladder](bots.md), starts at its player's level and
  follows who is ahead every few seconds: for a beginner hardly up at all (0.1) and no lower than a rookie, for the best up to the top and hardly down (0.2), sliding between (`adapt_reach`,
  `adapt_down`; [decision](../decisions/2027-01-01-bots-on-a-curve.md)). Before, every bot could climb 1.2 levels, and a beginner who won a round met a better one.
- **Its start** is your pilot rating once ten matches have moved it; before that your last ten matches and duels have a say (`PilotForm`). Rounds won and lost by shooting or ramming against a bot move the rating at the duel's end (`learn`). A bot with nobody
  beside it, two a side, takes the average of the people it meets. Saved in the profile as `extensions.form`: a match flown to its end and a
  finished duel add one row (seconds flown, damage, takedowns, times down, crashes, shots, hits); under a minute flown is not kept.
  Crashes are every collision, rams too.
- **Nothing of the running match reaches a duel:** not its news, its end, its winners' scene, its safe walls or its new teams (`RoundRuntime:tellRoom`).
- No arrow points at the enemy, except the red one at whoever shoots you or locks on.
- **Its plane:** after a round it lost, a bot that is nobody's partner takes one that does well against yours (`CounterPlane`, parts your level
  has), from the next round.
- **Against somebody who crashes a lot** (a crash a minute or more) that bot keeps above 140 studs (`HIGH` in `DuelService`).
- **From inside a match:** Duel under a pilot on the scoreboard, or in the fold cam. They get a question for 15 seconds; no answer is a no; after two noes the
  button is grey for that match. One duel at a time, teammates too, nobody in their first match. A bot says yes and never asks. The match goes on, both see DUEL
  over the other's name, and after it they are pulled into the duel: when both have put their report card away, or when the card's time is up. Whoever leaves first calls it off.
- Numbers: `duel` in `config/gameplay.json`.

## How it works
`DuelService` opens a [small map](../world/small-maps.md) (`FlightService:openArea`), takes the players out of the match and seats everybody. `DuelRules`
says what happens when; the service launches, brings home, pays and closes the map. A plane in a duel carries `duel` and `area`: it can only hit planes of its own map,
and the match's scoring never sees it. A small map gets its own list of clear points for the bots (`BotService:areaAir`).

## Rank Points
Who is best: the most points ([decision](../decisions/2026-12-31-board-rank-and-duels.md)). Numbers: `config/gameplay.json` `ranks`.
- Everybody starts a season at 0 and never goes below 0. Every 100 points is a rank, Creased at 0 to Phoenix at 900; there is no top. A rank once reached stays for the season
  (`rank.best` in the save); the number goes down as well as up.
- The best rank ever, over all seasons, is kept too (`extensions.topRank`; `RankPoints.top` reads it, older saves included). No screen yet.
- Who you beat counts, as in chess: a duel won against an equal gives 20, against somebody 200 better about 30, 200 weaker 10; lost, it takes the same way. Two a side: half.
  Leaving a duel in the middle is losing it. Against the same person three duels a day count.
- A counted match moves it by every fold, death and finishing place, much less each (`PilotRating.matchChange`).
- A bot counts as its own strength: rookie 0, regular 200, veteran 400, ace 600. Bots alone carry nobody past 799: the two top ranks need real people.
- Beginner matches give no points; the last of them gives the first rank by takedowns a match: 4 Folded, 10 Dart, more than 20 Glider.
- A new season (`season` one higher, then publish): everybody back to 0, and a new board store.
- The badge goes by the best rank of the season on every screen ([ranks](ranks.md)). What a duel gave is on its end card.

## Code
| File | What it does |
|---|---|
| `src/shared/DuelRules.luau` | Rounds, points, the bot's skill; pure, tested in `tests/unit/DuelRules.spec.luau` |
| `src/client/DuelScreens.luau` | The score and clock between rounds, how a round went, the end card, the strip's words |
| `src/client/DuelSight.luau` | The glow's rings, and watching your partner once you are down |
| `src/shared/PilotForm.luau` | How well somebody flew in their last ten matches, as a bot's level. `tests/unit/PilotForm.spec.luau` |
| `src/shared/CounterPlane.luau` | The plane a duel bot takes after a round it lost. `tests/unit/CounterPlane.spec.luau` |
| `src/shared/RankPoints.luau` | Rank Points: what a match or duel gives, the rank they make, the season. `tests/unit/RankPoints.spec.luau` |
| `src/client/DuelMenu.luau` | The windows over the main menu (choose, invite, look, found) and a friend's question |
| `src/client/DuelRoof.luau` | The winners on the roof, with the winners' moment's own emotes. The roofs are in `src/shared/SmallMaps.luau` |
| `src/server/DuelLobby.luau` | Friends together, looking for somebody, the yes of both, the bot; here or in a server of its own, and who arrives there |
| `src/server/DuelQueue.luau` | Everybody looking for a duel, over all servers: who meets whom, the yes of both, the room. `tests/unit/DuelQueue.spec.luau` |
| `src/server/RoundRuntime.luau` | The Duel button in a match (`askDuel`, `answerDuel`, `startDuels`); tested in `tests/unit/RoundRuntime.spec.luau` |
| `src/server/DuelService.luau` | The map, the planes, the bot, the Paper, what the screens are told (`DuelView`) |
