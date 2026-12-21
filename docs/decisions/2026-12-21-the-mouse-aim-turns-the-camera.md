# The mouse aim works more like Wings Fight's: the camera turns with the hand

**Decided by:** Alan, 2026-12-21, 04:10: "yes, build the aim", to a plan in words. **Built and tested in Studio the same night, not
published. He has not flown it yet: the numbers are a first try.**

> "We shouldn't be allowing the blue circle to travel as far as it does. So maybe we should just [...] lock the cursor movement in a dome"

## Decision
1. **The blue circle keeps its place,** a little above the middle, with a little give. In a steady hard turn it is now about 60 pixels from the
   middle; it was up to 150, more on a flick (Studio's 871-high view).
2. **The camera turns with the hand at once;** the plane swings round after it. In the hardest loop it stays clear of the instruments.
3. **The hand moves less:** slow, careful aiming exactly as before (0.12 degrees a pixel up to 150 pixels a second), three times as much from
   600 pixels a second, blended between. Three, because his hand moved about that much faster than in Wings Fight.
4. **The aim gets at most a quarter turn ahead of the nose,** or a flick would end up behind the plane and turn it the other way.

Not changed: how fast planes turn, weapons, phones and controllers, the Hangar Range, the sensitivity setting.

## Trying it
In Studio, **P** swaps the new aim and the old one in the air; a small line at the bottom says which is on. The key, its line and the old
aim go once he has picked.

## Why
[The mouse kept leaving the game](../playtests/2026-12-21-the-mouse-leaves-the-game.md): a pointer Windows has let go of leaves the window
because the hand travels so far. The renewed hold on that page is what keeps it in; this makes the hand travel less.

Back to [decisions](README.md)
