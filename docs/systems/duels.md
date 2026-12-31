# Duels

One against one, or two against two, on a small map of their own beside the running match. Part of the
[0.5 update](../plan/COME-BACK-TOMORROW-PLAN.md) (January 7, 2027); the plan with Alan's rules is
[REAL-OPPONENTS-PLAN](../plan/REAL-OPPONENTS-PLAN.md), the screens are [BETA-05-SCREENS](../plan/BETA-05-SCREENS.md).

## Where it stands
2026-12-31: **built, in FFP Test's Studio window only; not published anywhere.** The rounds, the four maps, the bot, the Paper, rematch,
leaving and going back work, and so do the screens inside a duel (score and clock between rounds, the pencil strip while flying, how a round
went, the end card), looked at on a PC's and an iPhone 13's screen. Start one: Dev menu, Match, "Duel a bot (test)". No new uploads: the
papers are ones the game has, tinted; a bot's face is drawn by the game. The way in from the menu works too: Duel under Play, 1 v 1 or 2 v 2, asking a friend in your room, looking for somebody in
the same server, the three buttons after 35 seconds, the bot's card, and who was found. The Duel button in a match took Challenge's place, on the scoreboard and the fold cam. Two against two has its own
screens: four small planes on the strip (grey once down), your partner in blue through the walls, watching them once you are down (a googly eye and their health), and
Rematch, New rivals, Back at the end. **Not built yet:** the bot's change of plane, your last ten matches as its start,
the rank bar on the end card.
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
- Paper by the minute, more for the winner; the same two people pay each other three times a day at most. Its takedowns count for nothing in the match.
- **The bot never gets more health, speed or damage.** It flies between two of the four [bot skills](bots.md), starts at its player's level and
  goes a little up or down every few seconds with who is ahead.
- **From inside a match:** Duel under a pilot on the scoreboard, or in the fold cam. They get a question for 15 seconds; no answer is a no; after two noes the
  button is grey for that match. One duel at a time, teammates too, nobody in their first match. A bot says yes and never asks. The match goes on, both see DUEL
  over the other's name, and after it they are pulled into the duel: when both have put their report card away, or when the card's time is up. Whoever leaves first calls it off.
- Numbers: `duel` in `config/gameplay.json`.

## How it works
`DuelService` opens a [small map](../world/small-maps.md) (`FlightService:openArea`), takes the players out of the match and seats everybody. `DuelRules`
says what happens when; the service launches, brings home, pays and closes the map. A plane in a duel carries `duel` and `area`: it can only hit planes of its own map,
and the match's scoring never sees it. A small map gets its own list of clear points for the bots (`BotService:areaAir`).

## Code
| File | What it does |
|---|---|
| `src/shared/DuelRules.luau` | Rounds, points, the bot's skill; pure, tested in `tests/unit/DuelRules.spec.luau` |
| `src/client/DuelScreens.luau` | The score and clock between rounds, how a round went, the end card, the strip's words |
| `src/client/DuelSight.luau` | The glow's rings, and watching your partner once you are down |
| `src/client/DuelMenu.luau` | The windows over the main menu (choose, invite, look, found, the bot) and a friend's question |
| `src/server/DuelLobby.luau` | Friends together, looking for somebody in this server, the yes of both, the bot |
| `src/server/RoundRuntime.luau` | The Duel button in a match (`askDuel`, `answerDuel`, `startDuels`); tested in `tests/unit/RoundRuntime.spec.luau` |
| `src/server/DuelService.luau` | The map, the planes, the bot, the Paper, what the screens are told (`DuelView`) |
