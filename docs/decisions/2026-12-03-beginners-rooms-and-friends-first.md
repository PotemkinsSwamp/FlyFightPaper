# Beginners' rooms: every public room is one, others move during loading; friends first

**Decided:** 2026-12-03 (Alan)  
**Status:** built 2026-12-03; only testable in the published game ([tutorial](../systems/tutorial.md), [plan](../plan/FIRST-MINUTES-PLAN.md))

## Decision
- **Every public room is a beginners' room.** A new player never changes rooms. Anyone else is moved to a room of their
  class while their first loading screen is still up, so it is one longer loading screen, never a second one (Alan:
  "I don't like the extra loading screen"). Regular rooms are private rooms the game opens; bots fill every room.
- **Roblox's custom matchmaking is not used:** it only picks among open public rooms and opens a new one only when all
  are full, so it can't make a beginners' room. Alan: "There should always be the ability to create a beginner's room."
- **Not switched by numbers.** Alan asked whether rooms should flip to regular when regulars far outnumber beginners;
  kept as one rule (a shared count across servers is more moving parts to save regulars a few seconds).
- **Friends first, whatever either one's level** (replaces the 2026-10-17 rule "a beginner joins a friend's regular room
  after one counted match"): a player with a friend in the room stays; one who followed a friend in (Roblox's Join) or
  came by a friend's invite goes to that friend. Alan: the room type "doesn't matter for that. It's just about the
  people they're playing with"; the first visit's arrows and held gift work in any room.
- **Beginner** = fewer than 5 counted matches (`rookie_qualifying_matches`), not just the first game.
- **Bots only fill empty seats** (Alan's correction): with enough players there are few bots; rooms are players of your
  level plus bots where seats are empty. His direction for later: bots spawn around the average skill of the players in
  the match, a little above or below ([backlog](../plan/RELEASE-BACKLOG.md) I4).

## Related
[First visit](2026-12-02-first-visit-guided.md) · [Bots](../systems/bots.md)
