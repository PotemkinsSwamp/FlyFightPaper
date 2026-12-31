# The new Crash Course, flown by Claude (2026-12-30, real Studio, FFP Test place)

A test pilot that reads the note and flies to the lit thing, on a PC screen and at iPhone 13 size. Not flown by Alan, not on a real phone, not with two real people.

| What | Result |
|---|---|
| From the tap to flying | 0.6 to 0.7 s |
| The quick lesson | about 35 s for a pilot who never misses; all five parts; hands off, the plane still gets home |
| Back at the desk of the match | 0.2 s; the small map is gone after |
| Whole course, start to chest | about 70 s for the same pilot |
| A match beside it | 11 bots went on flying; a match that ended meanwhile did not touch the lesson, and the player joined the next one |
| Longest frame when the map goes up | beside a match 22 to 36 ms, measured again in the evening (60 to 148 ms before; the first version of this page called it fixed when it was not); 26 to 31 ms when it comes down |

**The big one, found by Alan on my pictures, not by me:** "why is the ground so high up?" The wooden panel along the bottom of the walls filled the whole room up to 160 studs, over the rug, the desks and the lower floors of the buildings. The hidden PC version, where he approved the map, was right; the real place gave the copy a panel lying the other way. Fixed, looked at from above and flown again start to chest on the phone size.

**Found and fixed on the way:** the yellow distance tag lay on the Lift bar and on the note; the running plane was caught in 1.5 s, or flown into, so it keeps its distance; the last plane was too hard to hit; the note covered the cards in the hangar and, on a phone, the parts board's buttons; the chest's strings were hidden behind the note on a phone; a brake turn too small would have waited for ever.

## The bug check in the evening (Alan: "Did you thoroughly test them?")
Two reviewers read all of the day's code (Crash Course, rooms of six, slow heal, slow phones), then it was played again. Found and fixed, all from the day's own work:
- The quick lesson was not saved when somebody else was in the room, so it would have been asked again.
- Lesson enemies and practice targets came looking half shot down; they are whole now (30 of 30).
- The fan's wind was not drawn in Fan Circle.
- The copied chalkboard built the whole Top Pilots board in one frame: that was the long frame.
- Low mode: Flight School's yellow line did not know the hidden buildings. Now 263 pieces of line looked at, none through a wall.
- Whoever skipped the whole course in under 15 seconds saw the chest but did not get it; it could also be asked for without the hangar part. The chest now goes by the hangar part.
- The screen could stay in "lesson" after a lesson; a lone beginner's room left the list during the course; a parked big trail could stay missing for a life; a bot leaving could take a lesson's enemy along.
- After healing in the air, the shop floor and the tips no longer called a plane whole while it was not.

Played: start to chest beside a match, a match ending meanwhile, asked for three times in a row, out of another lesson, left through Menu, Back in the hangar, every step skipped, a beginner match to its end, low mode. No error from our scripts. **Not explained:** one frame of 1.2 s after the first match of one session; five more match ends, one in a fresh session, stayed under 70 ms.

**Checked on the phone size:** every word fits its paper; the gun and wings steps can be tapped.

[Tutorial](../systems/tutorial.md) · Back to [playtests](README.md)
