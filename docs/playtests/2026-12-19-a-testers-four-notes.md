# A playtester's four notes: a freeze, the ceiling, stats of parts you don't own, Move buttons

**When:** 2026-12-19, evening, passed on by Alan. **Where:** the real game, on a computer and a phone. "Everything worked amazing. It runs great."

## What they said, and where each stands
1. **"When it says you're playing wobbed, it freezes you and shift locks the screen forward instantly."** Open: no line in the game sounds like it. My best guess is the moment you are folded, when the
   camera swings to the plane that folded you. Needs their exact words or a clip.
2. **"Add a ceiling tile texture, because it's really hard to tell how far you are from the ceiling."** Alan: "That's a good idea." True: the ceiling is one flat colour (`RoomLook`). Tile lines every 70 studs are
   written, not looked at yet.
3. **"The Swift Fold and Racing Fold bodies don't show their stats, only your current equipped fold stats."** Cause found: a part you don't own was swapped into your build as it was. Those two bodies can't carry every
   gun the others can, so that build isn't legal, has no numbers, and the sheet fell back to your own. The fix tries it on the way Select does (guns that don't fit come off). Written with a test, not seen in Play.
4. **"When you go to settings and change the button layout, it just sends you back to the main menu until you click another button."** Cause found: since Settings became a page laid over the main menu (2026-12-14), only
   Settings stepped aside for Move buttons, so the menu stayed in front of the buttons. The fix puts every menu away meanwhile. Written, not seen in Play.

Alan's own two the same evening: the Hangar's loadout and preset buttons behind Roblox's icons on some phones, and words that run off their paper on phones ([roadmap 32](../plan/BETA-ROADMAP.md)).

Back to [playtests](README.md)
