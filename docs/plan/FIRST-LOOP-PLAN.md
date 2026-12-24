# First loop plan: win, get something, fly something new, all in the first two minutes

**Status: replaced 2026-12-24 by [one lit thing at a time](../decisions/2026-12-24-one-lit-thing.md).** Parts A and B were built 2026-12-23 and are live in version 2448 ([picture](../../.planning/first-loop-built.jpg)). Back to [HOME](../HOME.md).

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
1. **The chest** the first time they go down after a takedown. When it is put away they are at their desk, and an arrow points at the mechanic: "Click me to try a different plane." Nothing is dimmed; a tap on the plane still flies.
2. **The "Try a different plane!" sheet**, from the second time down (Alan 2026-12-23: "the second time they go down ... So technically both happen. So we're giving them 2 opportunities"). If the chest is due on that down, the chest goes first.
3. **Whoever opens the mechanic's sheet** in their first three matches sees an arrow at Presets: "Try ready-made planes with new weapons!", until they have opened that tab.
4. **The mechanic's sign** says "Change planes?", "New weapons?" and "Click me to try other planes." ("Pit stop?" is gone.)

Counted over the 107: 89 went down at all, and only 38 of those had a takedown before their first time down. The chest and its arrow would have reached 35 of them, the sheet on a later down 57, one or the other 76.

## B. The loop (built 2026-12-23)
**Take a plane down, win a weapon, put it on, take down more.** The weapons were already free at levels 2, 3 and 4 (Point Popper, Staple Burst Gun, Thumbtack Shooter); only the showing is new.

**Alan (2026-12-23), his yes with changes:** "you're right about the missing loop. After the first takedown, a bar shows win a new weapon. We need something like a small pop down that kind of comes into their field of view, but doesn't take up the whole field of view ... shows them that they unlock something whenever they unlock it. So it needs to be live synced ... And then kind of like maybe shows them how to go through the hangar and whatnot."

1. **The bar.** After the first takedown the goal note says "Win a new weapon!" with a bar that fills to the next level and the weapon's picture at its end. It ticks when won and starts again for the next one; after the third it says "Finish the match". (Showing how close a prize is makes people keep going: medium evidence, P10.)
2. **The drop-down.** The moment a level gives something, a small board drops in under the match strip for 4.5 seconds: the level, the picture, the name, "Put it on next time you're down." Every player gets it at every such level, not only new ones. It waits while a chest, a sheet or the fold cam is up. The old taped note stays for levels that give nothing and for new ranks.
3. **Put it on.** The next time they are down a third, green button stands beside Launch with the weapon on it. One press puts it on their own plane, saves it and flies. It stays there on every later down until it is used.
4. **The hangar.** With a new weapon waiting, the arrow at the mechanic says "Click me to put on your new weapon!", then one at Customize says "Customize puts on your new weapon.", which opens on the weapons page.

- **Not what the plan first said:** the weapon has no time down of its own. Only 21 to 29 of the 107 would have had one to spare after the chest and the planes; a button in the row is there on every down.
- **How we'd know:** new players flying a second gun or plane (7% now) and still there at 2 and 3 minutes (56% and 43%), at about 100 new players. If those two don't move, the loop isn't why they leave.
- **Checked** in the hidden PC version at PC and phone shape: bar, drop-down, button pressed with a real click (flew off with the Staple Burst Gun on right click), arrow at Customize. **Not checked:** Studio Play, a real phone, the live game; the arrow at the mechanic with the new words (the PC version has no mechanic).
