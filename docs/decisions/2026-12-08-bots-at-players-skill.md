# Bots at the players' skill: a pilot rating from every fight, bots a little below the room

**Decided:** 2026-12-08 (Alan)  
**Status:** built 2026-12-08 (Studio; Alan's check with Dev > Bots > Your bot level is next). The tier ratings are
first guesses until bot matches measure them. **Changed 2027-01-01** ([the bots follow each player](2027-01-01-bots-follow-each-player.md)): levels 0 to 5, bots at
the room's level instead of a little below, a wanted share of wins, and places count against people only.

## Decision
- **Every player has a pilot rating** (`statistics.rating`, saved; `statistics.rated` counts the matches it came
  from). It starts at 1000. Alan first got a lifetime folds-per-death level; he asked for "a more accurate portrayal
  of their skill level", so the rating is the standard chess/Halo way (Elo): every fight is scored against who it was
  against.
- **Each fold is a duel**: the folder wins, the folded loses; the change is the surprise, from the two ratings (200
  points apart = the stronger wins about 3 times in 4). Folding someone stronger earns a lot, folding someone weaker a
  little; being folded by someone much stronger barely costs. A crash is no one's duel.
- **The finishing place counts too**, as duels with everyone in the match at a quarter of the weight: beating those
  below, losing to those above. It catches assists, zone play and staying alive.
- **New players move fast, settled players slowly**: a fold moves a new player up to 16 points and a place 4, easing
  to 6 and 1.5 over the first 30 counted matches. Only counted matches (the full-match rule) rate.
- **Bot level** = 1 + (rating - 1000) / 200, from 1 (rookie) to 4 (ace). Bots are rated by tier: rookie 1000, regular
  1200, veteran 1400, ace 1600.
- **The server keeps the room's average up to date** (Alan): the average bot level of the players in the server, worked
  out again whenever a bot is placed, so it follows players joining, leaving and finishing matches. Bots don't count.
- **Bots spawn around it, slightly worse** (Alan): each bot's level is the average minus 0.25, plus or minus up to 0.5
  at random, rounded to a tier. A bot takes a fresh draw as it takes a seat and each time it comes back after a fold.
  Room 2: a quarter rookies, three quarters regulars; room 4: a quarter veterans, three quarters aces.
- **A room with a beginner** (under 5 counted matches) never gets veterans or aces.
- **Aces play in real rooms** (until now Studio only). The old "one veteran per match" cap and the fixed mixes (85%
  rookie / 15% regular, 85% regular / 15% veteran) are gone, and so is the old rulebook line "no adaptive difficulty
  by current rank": this follows measured skill, never rank, level, purchases or a wanted loss.
- **Old saves** start from their lifetime folds per death (with 5 folds and 10 deaths added): 0.5 or less = level 1,
  each 0.5 more a level, 2.0 or more = level 4.
- **Revised 2026-12-14 (Alan): every account starts at 1000; the folds-per-death seed for old saves goes.** His own
  account read 1600 (ace) from the seed (44 folds, 11 deaths, mostly rookie bots), with 0 rated matches and 5
  qualifying ones, so his solo games dealt veterans and aces ([playtest](../playtests/2026-12-14-aim-guide-real-thumb-and-strong-bots.md)).
  Offered: start at 1000, keep the seed capped at regular, or no change; he picked "start everyone at 1000". Saves
  whose rating no match has moved (`rated` = 0) go back to 1000. Not built yet.
- Hidden: no one sees a rating or a bot's level. Alan's later idea, bot lobbies with a visible level, is on the
  [backlog](../plan/RELEASE-BACKLOG.md) (I5).

## Why
- Lifetime folds per death is fooled by who you met: a player who only met rookies looks like an ace, a good player in
  tough rooms looks weak, a crash counts as a lost fight.
- Bots stand in for the players who aren't there (bots only fill empty seats); a fight that is close keeps both
  feeling they can win. Our research page has nothing on matching difficulty, so this is a good bet, not a rule.

## What we measure
**PilotLevel** at each match's end: the player's bot level in tenths and the room's level in halves. Beside it the
existing MatchPlace, MatchFolds, Deaths and LeftGame. Worked if most players fold slightly more than they get folded
and leaving mid-match doesn't rise; retune if top players leave more (too hard) or fold far more than they die.

## Numbers
`config/gameplay.json` `bots.rating`: tier ratings, start, points per level, scale, the new and settled weights,
settle matches, below average, spread. Code: `src/shared/PilotRating.luau`.

## Related
[Bots](../systems/bots.md) · [Beginners' rooms](2026-12-03-beginners-rooms-and-friends-first.md) ·
[Bots are the balance test](2026-11-08-unlock-ladder-and-bot-builds.md)
