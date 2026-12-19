# Steam: the plane's nose follows the cursor closer than on Roblox

2026-12-19. Alan, in the Hangar Range of his copy: "the nose is lagging a little bit too far behind the cursor ... it's sliding a lot. It's not very responsive."

## Decision
- **The middle of three feels he tried: "2".** After a quick flick of 19 degrees the nose is there in about 0.35 s. On Roblox, and on Steam until now, it takes about 0.6 s
  and creeps over the last bit. (The third took 0.25 s.)
- **The fastest a plane can turn stays the same**, so builds keep their differences.
- **Bots fly as on Roblox**, so a player has a small edge over them.
- **The Roblox game is not changed.** It has the same trailing, by its own numbers; nobody asked for it there.

## Where it is
In the Steam project's pack maker, the rules for `FlightRules` and `FlightController`: the last of a gap closes at 16 a second (Roblox 8), the turning spring is 70 (Roblox 35).
