# The menu keeps your desk and your streak; the shop is a market stall in your hangar

**Decided:** 2026-12-23 (Alan)
**Status:** built 2026-12-23, not published. Checked in the hidden PC version and in Studio's editor; not yet pressed on Roblox or on a phone.

## Decision
Alan, after seeing the first shop bag:
- "going to the menu shouldnt lose your streak. you should still be at ur desk in the same hangar."
- The shop bag "needs more style and needs to pop more and probably have an animation it needs to draw your attention", on the left where the toolbox was; the toolbox "slightly behind the mechanic to the left to his side"; the
  present "on the right at the end of the hangar closer to the wall".

## What was built
- **The menu:** the desk is kept until the player is back, starts a lesson, leaves the game or the next round starts without them. Streak, MOST WANTED and the plane's damage come back too. A trip is no longer counted as going down.
- **The stall** ([built, beside the picture he picked](../../.planning/shop-stall-hangar.jpg)): the bag was "ugly also why does it have to be a bag"; from [four ideas](../../.planning/shop-thing/picks-close.jpg) he picked the market
  stall: "it just cant be too big and it should be synced with the featured items in the shop". It is about three quarters of the picture's size. The turntable holds Featured's big look, the strings its two beside it, from the same list
  (`Deals.shown`), so a new week or a look you buy changes both. The first one flew out and looped every 9 seconds; Alan, in Studio the
  same day: "way too much ... doesn't look natural, or like it draws your attention in a bad way", and the skins had "very weird jittering effects". Now the big plane stands on its stem and eases slowly from side to side, its top to you
  (`HangarWalls`, `showFeatured`). The jitter was the skins' own flying movements, which took the turning plate for hard turns in the air: a plane on show stands still (`Still`), with no particles, lights or shadows of its own. A trail is shown as its printed card; so is everything on a first visit's desk. Light mode had cards too, until Alan's PC fell into it: "it's not loading in the actual skins".

## Claude's choices, for Alan to reverse
- **Leaving a fight for the menu still costs:** hit in the last 10 seconds and not at the desk, it is that enemy's takedown and the streak ends. Without it the menu would be a way out of every fight you are losing.
- **One bot fewer flies while you are at the menu:** there are 12 desks for 12 pilots.
