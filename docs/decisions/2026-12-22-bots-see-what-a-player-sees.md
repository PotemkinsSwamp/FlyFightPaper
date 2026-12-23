# Bots see exactly what a player's camera shows

**Decided:** 2026-12-22 (Alan)
**Status:** built 2026-12-22 for every bot and every mode, no switch. Alan flew it the same day in Studio ("now it doesn't seem like they just know where you're at") and said to put it in the public game: live since version 2428 (21:10).

## Decision
"The bots should have the same view as a player. Full stop." Not through walls, and behind them only as much as a player:
"they have somewhat of a wide view. They can still see to their sides and slightly behind them. So someone could dodge a ram if
they had fast enough reflexes and their plane had enough turn. But they have a certain camera view, and the bots should have the
same exact view as the players."

## Why
He tried to ram rookies and they turned away every time: "a person would not be this good at it". Every bot knew where every
plane would be 1.5 seconds on, behind it and through walls ([what was measured](../systems/bots.md)).

## What a player's camera shows
The numbers live in one file, `src/shared/ChaseView.luau`: the player's camera flies by them and the bots see by them, so they
cannot drift apart. 24 studs behind the plane (about 13 more at full speed, as it trails) and 6 above, looking where the pilot
steers and tipped down about 4 degrees; 72 degrees up and down, which on a 16:9 screen is about 104 across (52 to each side). It
widens by up to 12 when faster than cruise, and pulls in when a wall is behind. Because it hangs back, it shows some 45 studs to
each side of the plane and a little behind it, close by. Far away it is **narrower** than what bots saw before (a cone of 60
degrees every way from the nose), so bots also lose planes at the sides sooner.

## What a bot may know
- What its picture shows, with no wall or chalk cloud between, up to 900 studs (as before; a player can make out planes further).
- What a player is told too: where a shot that hit it or just missed it came from, at that moment (the red mark), and who is
  locking on to it (the red arrow).
- What it remembers: a plane it lost sight of is carried on along its last course, never followed to where it really went.
- **Not** the orange arrows a player gets for planes behind them within 800 studs. "Not behind it" was the decision; the arrows
  would give bots more, not less. Claude's reading, for Alan to overrule.
- The lesson's Pals are staged for the lesson and are not held to this.

Back to [decisions](README.md)
