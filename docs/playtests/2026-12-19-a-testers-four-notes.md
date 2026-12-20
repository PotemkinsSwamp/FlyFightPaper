# A playtester's four notes: a freeze, the ceiling, stats of parts you don't own, Move buttons

**When:** 2026-12-19, evening, passed on by Alan. **Where:** the real game, on a computer and a phone. "Everything worked amazing. It runs great."

## What they said, and where each stands
1. **"When it says you're playing wobbed, it freezes you and shift locks the screen forward instantly."** Asked again: "when like I scraped a building or something, it says the plane wobbled, but it froze, then said the
   plane wobbled", and it froze **every time** he got the message. Open; the cause is not found.
   **The message is real:** "Your plane wobbled and got straightened out" (`Lines.wobble`). It is not the scrape's own line (those say "Your wing is scraping! Pull away."). The server says it when it puts a plane back where it last
   flew properly, because the plane seemed to jump or turn faster than it can (`FlightService`, the check every quarter second). So a freeze on the player's side comes first and this is what follows it, the order he tells it in.
   **Tried in Studio the same night, not reproduced by scraping:** the window wall at 14 to 26 degrees with a ping of 115 and 236 ms, then grazes at the town's towers: no stop, no jump, longest frame 16 ms, touching a building costs
   under a quarter of a millisecond. The message and a pull-back came once, right after a test of mine had hogged the game for a few seconds: a freeze does cause it.
   **Still to know:** his device, how long it freezes, whether the plane turns into a paper ball (his screen would then have called a crash that the server didn't, a stop of up to 1.2 s: `PlaneDeaths.predict`), or a clip. Nothing counts
   these pull-backs today; a record with the reason, the ping and "was scraping" would show how common they are.
2. **"Add a ceiling tile texture, because it's really hard to tell how far you are from the ceiling."** Alan: "That's a good idea." True: the ceiling is one flat colour (`RoomLook`). Tile lines every 70 studs are
   written, not looked at yet.
3. **"The Swift Fold and Racing Fold bodies don't show their stats, only your current equipped fold stats."** Cause found: a part you don't own was swapped into your build as it was. Those two bodies can't carry every
   gun the others can, so that build isn't legal, has no numbers, and the sheet fell back to your own. The fix tries it on the way Select does (guns that don't fit come off). Written with a test, not seen in Play.
4. **"When you go to settings and change the button layout, it just sends you back to the main menu until you click another button."** Cause found: since Settings became a page laid over the main menu (2026-12-14), only
   Settings stepped aside for Move buttons, so the menu stayed in front of the buttons. The fix puts every menu away meanwhile. Written, not seen in Play.

Alan's own two the same evening: the Hangar's loadout and preset buttons behind Roblox's icons on some phones, and words that run off their paper on phones ([roadmap 32](../plan/BETA-ROADMAP.md)).

Back to [playtests](README.md)
