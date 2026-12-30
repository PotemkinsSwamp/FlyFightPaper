# "It's fun, but ...": what the numbers say the "but" is (2026-12-29)

Alan: "Our game is not addicting. It's fun, but it's not addicting. And what is it?" From our match records on versions 2515 and 2516, December 27 to 30, 03:00 UTC: 839 new players. Nothing here is built or agreed.

## What the numbers say
**1. The flying is fun.** Of those who finish a first match, 3 in 4 fly a second one.

**2. How a match goes changes nothing.** Share of first-match finishers who fly again in the same room:

| First match | Fly again |
|---|---|
| Won (264) | 70% |
| Lost (212) | 69% |
| No takedown (116) | 67% |
| 7 or more takedowns (65) | 66% |

So a win gives them nothing they carry on for. Claude's reading: each match is a finished story, and a finished story is a good place to stop.

**3. They are alone.** 767 of 837 (92%) had no other real person in their first match.

**4. They leave with nothing of their own.** 10% opened the first gift and 15% of those with two matches ever flew another plane shape ([counts](../plan/AFTER-THE-FIRST-MATCH-PLAN.md)). Next-day return: 1.7% on December 26, 3.5% on December 27.

**5. 43% never finish the first match.** Slow phones do worse ([numbers](2026-12-29-feedback-button-and-new-ad.md)).

## A leak found on the way: the Crash Course after the second match
Share who play on in the same room after finishing a match:

| After their | 1st | 2nd | 3rd | 4th |
|---|---|---|---|---|
| Plays on, same room | 70% | **26%** (70 of 274) | 76% | 69% |

- On version 2509 it was 77% after the server's second round; on the new one 24%.
- **Most likely cause:** at the second break the Crash Course card opens by itself for whoever hasn't answered (`MenuController`, `HangarBreak`; at the first break it waits behind the gift, which 1 in 10 open). "Play" moves them to a lesson room on another server.
- **How many come back:** 59 people turned up in a new beginner room with exactly two matches played, about five minutes later in the middle case. Counting them, 47% of those who finish a second match play a third. At the usual 70 to 76% about 65 more people would have played on.
- **Seen live:** in 33 minutes of the join log on December 30 (02:26 to 03:00 UTC), 4 players were sent to a lesson room, and 2 lesson rooms sent somebody back.
- **Not proven:** that the course itself loses them. Roblox's own counts run to about December 26, paid testers included: 48 pressed Play on the offer, 23 finished the course. "Left game at step 1" (45) can't be used: the move to the lesson room is most likely counted as leaving.
- **Watch out:** the build in FFP Test opens the gift by itself and then offers the course after the first match, so every finisher meets it one match earlier.

## Claude's ideas, not agreed
- The course without leaving the room, or offered only to players who struggle.
- Something of theirs that is unfinished when they leave: they pick a part, the mechanic works on it overnight, and it stands half done on their workbench. Hits such as Grow a Garden keep going while you are away ([research](../research/CHARTS-HITS-2026-12-01.md)); that it would work here is a bet.
- Real people in the first matches (roadmap row 15).

## The second look: people, not prizes
Alan, the same evening: "I don't think this is the solution. I think you're looking from the same lens."

**Rewards alone don't hold a dogfight game.** Players online, Roblox's counts, both Tuesdays about 22:00 Eastern:

| Game | December 22 | December 29 | Likes |
|---|---|---|---|
| Wings Fight (about [30 reward hooks](../research/WINGS-FIGHT-TEARDOWN-2026-11-29.md); about 5,400 on November 29) | 396 | 156 | 97% |
| Afterburn | 376 | 206 | 89% |
| Plane Duels (1 against 1 up to 5 against 5) | 744 | 582 | 85% |
| Tiny Skies (players and AI, bases to bomb) | 1,199 | 1,605 | 82% |

RIVALS, a shooter of short duels between real people (1 against 1 to 5 against 5), had 172,740, two and a half years after it was made. Why any of them holds or falls is not published.

**Fighting a real person seems to matter, a person merely in the room does not.** Share who flew again after a match they finished, their first six matches:

| | Alone with bots | People there, no fight | Took down or was taken down by a real person |
|---|---|---|---|
| Versions 2515 and 2516 | 57% of 842 | 51% of 59 | 86% of 21 |
| All public versions, paid testers in | 66% of 2,864 | 68% of 284 | 75% of 182 |
| 2509 and before, outside paid campaigns | 42% of 336 | 22% of 23 | 44% of 16 |

A hint, not proof: small groups, the old version shows nothing, and whoever fights more may simply like the game more. Lab studies point the same way: people enjoy a human opponent more than a computer, a friend most ([Ravaja and others, 2006](https://typeset.io/pdf/spatial-presence-and-emotions-during-video-game-playing-does-35sqtvw8iy.pdf); read as a search summary, not in full).

**Claude's reading:** beating a bot means nothing because nobody lost. That fits the 70% and 69% above better than missing rewards do. The mechanic's overnight job comes second.
**Ideas from it, not agreed:** short duels (they need two people, not twelve); "you against them, 2 to 1" and a rematch; the one-minute lesson flown inside the player's own first match, where bots leave them alone until it is done.
**Agreed:** [beginners face each other](../decisions/2026-12-29-beginners-face-each-other.md).

Back to [playtests](README.md)
