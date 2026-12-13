# Bots fight back; they run only when hurt

**Decided:** 2026-12-12 (Alan)  
**Status:** built and flown by Alan the same day: "they're where they're supposed to be at now"

## Decision
- **A bot that is shot at turns on its attacker.** How often goes by skill: Ace 90%, Veteran 75%, Regular 40%, Rookie
  15% (Claude's numbers, Alan's yes). It makes the attacker its target for one hunt.
- **It is fair the way a player's red marker is fair.** Alan: "the way a player knows shots are coming ... is the
  little indicator ... that shows you the kind of direction of where you're being shot at from. And the bots should
  kind of have the same skill level as that"; an Ace will "pinpoint you kind of fast and fight back". The bot learns
  where its attacker is from the shots, and still has to turn and see it before it can fire.
- **Run only when losing.** The street run ([bots use the town](2026-11-25-bots-use-the-town.md)) stays, but only with
  under 40% of the bot's health left.
- **Rookies stay easy.** They mostly keep dodging.

## Why
Alan, flying against Veterans and Aces: "I'll attack them, and they will just keep running ... if you attack them,
they just run away. So, fundamentally, there's no difference between the ace and the rookie"; "an above-average player
will not just run away from you ... I'm going to turn around to wherever I'm being shot at, and I'm going to start
attacking the plane that was attacking me". Until now the better a bot was, the more often it ran (80% for an Ace),
and no bot ever chose its attacker as its target, because it only targets planes it can see ahead.

## Where it lives
[Bots](../systems/bots.md); numbers in `config/gameplay.json` (`bots.profiles.*.fight_back`, `bots.run_below_health`).
