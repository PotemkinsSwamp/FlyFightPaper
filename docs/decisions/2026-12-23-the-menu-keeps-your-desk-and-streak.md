# The menu keeps your desk and your streak; the shop bag moves left and puts on a show

**Decided:** 2026-12-23 (Alan)
**Status:** built 2026-12-23, not published. Checked in the hidden PC version and in Studio's editor; not yet pressed on Roblox or on a phone.

## Decision
Alan, after seeing the first shop bag:
- "going to the menu shouldnt lose your streak. you should still be at ur desk in the same hangar."
- The shop bag "needs more style and needs to pop more and probably have an animation it needs to draw your attention", on the left where the toolbox was; the toolbox "slightly behind the mechanic to the left to his side"; the
  present "on the right at the end of the hangar closer to the wall".

## What was built
- **The menu:** the desk is kept until the player is back, starts a lesson, leaves the game or the next round starts without them. Streak, MOST WANTED and the plane's damage come back too. A trip is no longer counted as going down.
- **The bag** ([picture](../../.planning/shop-bag-hangar.jpg)): purple stripes, a gold "Shop!", bright tissue. Every 8 seconds it hops and a plane in one of this week's three dearest deal skins shoots out in a burst of paper, turns on show and dives back
  in (`HangarWalls`, `showDeals`). Only in your own hangar and while you are parked; none on a first visit's desk. A phone loads one of the three; with the plainer picture (light mode) the bag hops without a plane.

## Claude's choices, for Alan to reverse
- **Leaving a fight for the menu still costs:** hit in the last 10 seconds and not at the desk, it is that enemy's takedown and the streak ends. Without it the menu would be a way out of every fight you are losing.
- **One bot fewer flies while you are at the menu:** there are 12 desks for 12 pilots.
