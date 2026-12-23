# First loop plan: win, get something, fly something new, all in the first two minutes

**Status:** part A built 2026-12-23, not published. **Part B is a proposal, waiting for Alan's yes; nothing of it is built.** Back to [HOME](../HOME.md).

**Alan (2026-12-23):** "a lot of people are saying ... I wish I could try more weapons. I wish I could try different planes. And there is a way, they're just not seeing it ... They're playing the first minute and then
they're leaving after the first minute. ... I don't think we're showing a core gameplay loop. They're not seeing like the customization of the planes."

## What the live records say
First matches ever, `python tools/read_matches.py`, read 2026-12-23 at 16:40.

| | Versions 2414 to 2440 (210 people) | 2441, the new first minute (107) |
|---|---|---|
| Took a plane down | 28% | **61%** |
| First takedown, the middle one | 1 min 57 s | **45 s** |
| Still there at 1 minute | 75% | 83% |
| Still there at 2 minutes | 53% | 56% |
| Still there at 3 minutes | 41% | 43% |
| **Flew a second kind of plane** | **58%** | **7%** |

- **Winning sooner has not made them stay longer yet.** The differences at 2 and 3 minutes are small enough to be chance.
- **The new first minute hid the planes.** The mechanic's call moved to after the first match (Claude's plan, his yes to the order), and 85% leave before that. Before, it was how nearly everyone found them.
- **They earn a new weapon and never see it.** Two takedowns are enough for level 2, which gives the Point Popper for free. 48 of the 107 took two planes down. But the note says "See them in the main menu", and the backpack opens only there.
- Not proof that either makes people leave. Those who changed planes stayed longer, but only people who stay get to change.

## A. Show them the planes (built 2026-12-23)
How it works is on the [tutorial page](../systems/tutorial.md). One thing at a time, each on its own time down:
1. **A takedown first (most players now):** the chest the next time they go down. When it is put away they are at their desk, and an arrow points at the mechanic: "Click me to try a different plane." Nothing is dimmed; a tap on the plane still flies.
2. **Down first, with no takedown:** the "Try a different plane!" sheet, as built that morning.
3. **Whoever opens the mechanic's sheet** in their first three matches sees an arrow at Presets: "Try ready-made planes with new weapons!", until they have opened that tab.
4. **The mechanic's sign** says "Change planes?", "New weapons?" and "Click me to try other planes." ("Pit stop?" is gone.)

Counted over the 107: the sheet alone would have reached 54 of them; with the arrow, 83.

## B. The loop (proposed)
**Take a plane down, win a weapon, put it on, take down more.** The weapons are already free at levels 2, 3 and 4 (Point Popper, Staple Burst Gun, Thumbtack Shooter); only the showing is new.
1. **A goal they can see.** After the first takedown the goal note changes from "Finish the match" to "Win a new weapon!" with a bar that fills with every hit and takedown. (Showing how close a prize is makes people keep going: medium evidence, P10.)
2. **The weapon arrives in the match.** The next time they are down after level 2, it pops out at the desk, turning in 3D: "New weapon: Point Popper!" and one big button, **Put it on and fly**. It takes one Pellet Gun's place on their own plane. The backpack in the main menu stays for everything they didn't open.
3. **Then the next one.** The bar starts again for the Staple Burst Gun, then the Thumbtack Shooter.
4. **One thing each time they are down:** the chest, then a new weapon, then the planes. Never two at once.

- **Reach:** 45 of the 107 took two planes down and then went down again while still playing: they would have seen it.
- **How we'd know:** new players flying a second gun or plane (7% now) and still there at 2 and 3 minutes (56% and 43%), at about 100 new players. If those two don't move, the loop isn't why they leave.
- **Size:** about an hour. No upload, no new prices or gun numbers.
- **Left out for now:** Customize itself. Putting a gun on with one button shows that a plane can be changed; the full screen can wait for a second visit.
