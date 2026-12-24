# Matches are 6 minutes, 3 in beginner rooms; no gun picker; Roblox's Shift Lock is off (2026-12-24)

**Decided:** 2026-12-24 (Alan, in chat). **Built and tested; not published.**

## What he decided
- **Length:** beginner matches 3 minutes; the main matches 6: "8 minutes does feel a little long. I think 6 minutes might be the sweet spot."
- **No new gun in the air** in the first match: "It would be a jarring experience."
- **No "pick one of three guns" screen.** "It's better if we just show them that they unlocked ... you unlocked this thing, equip it in the hangar."
- **Less text, but each note is there for a reason:** "if we're going to get rid of that text, we have to figure out how to get them to understand what those
  texts were showing them intuitively." [Built the same day](2026-12-24-one-lit-thing.md).

## Why (first matches ever on versions 2441 and 2448, 214 players, read 2026-12-24)
| Still playing after | Players |
|---|---|
| 1 minute | 85% |
| 3 minutes | 50% |
| 5 minutes | 28% |
| 8 minutes | 11% |

- 32 of 214 finished the first match; 21 of those played another (they were probably the keenest anyway).
- 63% of the quits come while down or at the desk, which is about a quarter of the time. Part of that is natural: people leave at a pause.
- Changing plane early did not go with staying: of those there at 3 minutes, 46% of 50 early changers were there at 5, against 65% of the 57 others. A hint, not proof.
- **How we'd know it worked:** at about 100 new players, still there at 5 minutes (28% now) and a second match played (21 of 214, 10%, now).

## What changed with the length
- The team targets shrank by the same quarter: team deathmatch 60 to 45, Airspace 240 to 180 (Claude's; else hardly a match would reach them).
- A finished match pays its end bonus after a quarter of it flown: 90 seconds of 6 minutes, 45 of 3 (it was 120 of 8, the same share).
- Missions "in one match" ask about a quarter less. Missions already dealt keep their number.
- **Beginner rooms still end after 3 matches with 15 takedowns, or 5 matches,** so they now last at most about 15 minutes of play instead of 40. Not raised: the
  save checks that number, and an older server would refuse a save above it.

## The missing cursor
A player on a PC: "his cursor randomly didn't appear for him when he opened the menu". **Likely cause:** Roblox has its own Shift Lock, a setting some players have on. Our Boost
key is also Shift, and our place allowed Shift Lock (`EnableMouseLockOption` was on), so each boost swapped the arrow for Roblox's small aiming ring, or back
(read in Roblox's own `MouseLockController`). That fits "randomly", and one friend having it and not the other. Not reproduced: it needs that setting on. The server now switches
it off for everyone (`Bootstrap.server.luau`), and in flight the mouse is also let go whenever Roblox's own menu is open (`FlightController` `busy`).

**A second cause, reproduced and fixed the same day.** The menu, the jar's help note, the welcome chest and the unlock card shared one switch, "something is over the game", and each wrote it itself: the first to
close turned it off for all. The help note shows once, early in an account's life, and leaves by itself after 15 seconds; with the menu opened meanwhile over a flying plane, the cursor vanished and the menu
stayed (seen in the hidden PC version: menu up, cursor off, mouse held in the middle). Now the switch stays on until the last of them has closed (`Overlay.luau`, with a test), the cursor's visibility is checked every
frame, a chest prize, buy note or pilot card in the air frees the mouse too, and two planes arriving at once no longer leave two sets of controls running. Whether it is what that player had is not known: it needs their word.

Back to [decisions](README.md), [modes and scoring](../systems/modes-and-scoring.md), [flight](../systems/flight.md).
