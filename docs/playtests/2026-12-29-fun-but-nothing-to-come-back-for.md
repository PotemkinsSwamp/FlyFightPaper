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
- **Not proven:** that the course itself loses them. Roblox's counts of who starts and finishes it stop at December 25.
- **Watch out:** the build in FFP Test opens the gift by itself and then offers the course after the first match, so every finisher meets it one match earlier.

## Claude's ideas, not agreed
- The course without leaving the room, or offered only to players who struggle.
- Something of theirs that is unfinished when they leave: they pick a part, the mechanic works on it overnight, and it stands half done on their workbench. Hits such as Grow a Garden keep going while you are away ([research](../research/CHARTS-HITS-2026-12-01.md)); that it would work here is a bet.
- Real people in the first matches (roadmap row 15).

Back to [playtests](README.md)
