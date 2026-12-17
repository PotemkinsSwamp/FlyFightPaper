# The phone aim guide takes no skill; the React menu fights the kill feed (2026-12-17, Alan's phone)

## What was tried
Alan played on his phone (which published version is not known).

## What he found
- **React menu and kill feed:** "it makes the fold feed like flash in and out. But it also does cover it." His lean: the feed goes away while
  the menu is there.
- **A setting:** some players won't want the menu coming up in the middle of their game. Off = "they can still receive Reacts from people",
  the menu just doesn't come up.
- **The aim guide:** "requires no skill whatsoever. It's just like aimbot. As long as your thumb is on the trigger, it just jumps from people
  to people ... we had talked about it needs some sort of skill."

## What the code shows
- **The flash:** two scripts set whether the feed shows. Reactions hid it, the flight display turned it back on ten times a second.
- **The guide, three reasons:** a thumb at rest counts as trying and gets the full pull; it pulls at full strength from 25 degrees off; when a plane
  goes, the nearest other one is taken at once. All three were set on 2026-12-14, when it "barely helped" ([history](../decisions/2026-12-14-phone-aim-guide-approved.md)).

**Measured** (simulated thumbs, four weaving planes, a plane folds after 1.2 s of hits; average of 8 one-minute runs; folds a minute):

| | Thumb still, never steers | Shaky thumb | Skilled thumb |
|---|---|---|---|
| No guide | 1 | 2 | 7 |
| **Today** | **31** | 17 | 32 |
| Proposed | 1 | 12 | 22 |
| Firmer | 1 | 8 | 17 |

A mouse player, with no guide: 11. It is a rough test, good for comparing settings, not for promising real folds.

## What changed
- **Built the same day:** one script decides about the feed; it goes away while the React menu is up on a phone. Settings > Screen > **React menu**, on by
  default ([reactions](../systems/modes-and-scoring.md#reactions)). Seen on a simulated iPhone 16: the feed leaves once and comes back once; with the switch off no
  menu comes up and reactions still arrive.
- **The guide:** he OK'd the four rules; built the same day ([decision](../decisions/2026-12-17-aim-guide-needs-skill.md)), his phone next.

## His second note the same day: the backpack won't unzip
"I couldn't move the zipper ... I had to press skip all." **A real fault, on every phone since the backpack was built:** the code put each touch 58 points (the
top bar's height) lower than it was, and a phone's zipper takes a touch within 50. On a PC the same mistake was hidden by a bigger reach. Reproduced on a
simulated iPhone 16 with the finger on the pull, fixed, and the same drag now opens it. His idea, an **Open** button on the bag's front pocket, is in: the
zipper runs by itself. It took the place of the small Skip, which did the same job (Claude's call).

## His check of the fixes, the same day
The aim guide: "the aim is good now. It works." The backpack he can't try yet: it only comes with a new level, and he hasn't reached one.

Back to [playtests](README.md)
