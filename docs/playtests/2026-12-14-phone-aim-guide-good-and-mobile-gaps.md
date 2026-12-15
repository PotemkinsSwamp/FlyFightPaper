# Phone aim guide "good enough now"; two weapons break it; mobile gaps (2026-12-14, Alan's phone)

## What was tried
Alan played on his phone after the stronger aim guide (follows the marker, pulls twice as hard, reach 25 degrees;
commit `0809d72f3`, [decision](../decisions/2026-12-14-phone-aim-guide-approved.md)), with one weapon type and then two
(thumbtack shooter and paper pellets).

## What he found
- **Aim guide:** "the aim guide is good enough now... really good now. It just needs a little bit of refining."
- **Two weapon types break it:** with the thumbtack shooter and the pellets on, "it seems to just completely break the
  aim guiding. It just stops working altogether." (Claude's scripted check with the same two weapons, steering at either
  marker, did gain; the difference is not known yet.)
- **A group of planes:** "it's not clear how it decides which plane it wants to target... it just jumps back and forth
  and it gets confused."
- **No standings on phones:** on PC Tab opens the report card mid-match; phones have no way to see it.
- **No Paper count in the hangar:** buying there, you must go back to the main menu to see how much Paper you have.
- **Stuck plane at a round's end:** after the game ended his plane hung in midair and would not fly, then was crushed
  when the next round started.
- He asks how many quality-of-life features phones (and the game in general) lack compared with PC.
- An idea, "might not be a good idea": each extra gun of a type bought separately (an inventory), so four pellet guns
  cost more than one.

## What changed
- **Two weapon types (fixed, waiting on his phone):** with the slow thumbtack as the main gun, the pellets' blue diamond
  sits between the plane and the orange ring; the guide picked the diamond as the nose passed over it and held it there.
  Now the guide flies to orange always, and to blue only while 2 is held (his pick). A scripted hard thumb in Play
  (2026-12-14, about 10 minutes) held orange 24% with both weapon types, 25% thumbtack only, 25% pellets only; blue with
  2 held 35%. (The old build also scored about 24% in that scripted test, so it can't show the fault; a chase sim
  did: 93% one marker vs about 50% two.)
- **A group of planes (built, waiting on his phone):** phones keep the chased plane's ring until the aim circle sits on
  another's ring. PC: no aim guiding at all (his words), the 3-degree shot bend stays.
- **Stuck plane:** not reproduced in Studio (a dev round end with a flying plane: held for the winners' moment, flying
  again at the vote lap, still flying after the next round began). He saw it "frozen all break" (through the vote
  rings). Guard added: the vote lap frees each plane on its own (`FlightService:hold`), so one plane that fails can't
  keep the rest frozen, and a failure is logged with whose plane it was. Not a confirmed cause: watch for it.
- Details: [menus and HUD](../systems/menus-and-hud.md).

Back to [playtests](README.md)
