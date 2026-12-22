# Plane into plane plan: the rammer's screen decides, and the other screen is made to show it

**Status:** approved by Alan 2026-12-22 ([decision](../decisions/2026-12-22-ramming-the-rammers-screen-decides.md)); step 1 is done (2026-12-22): **go on**, it is worse than the plan said. Step 2, you against bots, is built the same day behind a switch that is off in the public game, and passes; it waits for Alan to fly it. His words: "when it said the planes collided a
lot of the time the planes were actually not colliding, sometimes were not even close", and, on the first version (each
player pays only for what their own screen showed): "the idea is you should be able to ram planes ... we can eventually make
a weapon where the whole point is to ram planes ... there really must be a way." The last try was
[rolled back](../decisions/2026-12-04-plane-collisions-rolled-back.md); this plan has to meet what that note asks for.

## What goes wrong
Your screen shows your own plane where it is now, and every other plane where it was about a quarter of a second ago (the
trip through the internet, plus the smoothing Roblox adds). At these speeds that is about 25 studs, well over a plane's
length. Today the server judges collisions, with its own third version of where everybody is.

Claude simulated thousands of close passes between you and a bot with the game's real speeds and the delay measured in
Studio (plain boxes the size of a plane; a sum, not a recording of matches):

| | Normal planes, 50 ms ping | Fast planes, 110 ms ping |
|---|---|---|
| The server said "hit" and your screen showed one | 46% | 12% |
| Closest the planes came on your screen, middle / worst tenth | 18 / 33 studs | 33 / 50 studs |
| Touches you saw that the server missed | 54% | 85% |

**Measured in the game (step 1, 2026-12-22):** real bots flown past a real plane in Studio, 704 passes in two minutes, with
the game's own rule deciding and the exact paper shapes laid over what the screen drew:

| | Normal planes, 50 ms ping | Fast planes, 110 ms ping |
|---|---|---|
| Collisions the server called | 79 | 61 |
| Your screen showed a touch too | 11% (9 of 79) | 8% (5 of 61) |
| Air between the planes at their closest on your screen, middle / worst tenth | 17 / 32 studs | 37 / 53 studs |
| Touches you saw that the server missed | 92% (37 of 40) | 94% (33 of 35) |

A plane is about 15 studs long. Head-on was the best (about 3 in 10 looked right, middle gap 6 and 11 studs), from the side
and going the same way almost never. **Why it is worse than the sum:** the server also sees *your* plane late (0.17 s at
50 ms, 0.20 s at 110 ms), which the sum left out; with the bot drawn 0.20 to 0.23 s late, the two add up to about 0.4 s.
Limits: the passes were staged from every direction, not a real match; one player against bots, not two players.

So about nine in ten of today's collisions look wrong. Both complaints are one fault: planes
folding with air between them, and planes flying through each other.

**Why the earlier tries failed.** They kept the server as the judge and tried to make the screens agree with it, first by
stretching its check, then by drawing every plane where it was guessed to be now. Moving the drawn planes broke the aim ring,
and guesses about fast planes put collisions off screen.

## What other games do (read 2026-12-22, three web helpers)
No game found makes a fast crash between two real players look the same on both screens. They pick one of these:

| Way | Who | Price for us |
|---|---|---|
| The attacker's screen decides, the server checks it | [Dead by Daylight](https://comicbook.com/gaming/news/dead-by-daylight-hit-validation-feature/), Battlefield 3's bullets, and **our own shots today** | The one who is hit saw a gap |
| The host decides, then both screens play one shared impact that pulls the two together | [Halo: Reach's assassinations](https://slidetodoc.com/i-shot-you-first-gameplay-networking-in-halo/) | A small tug on screen |
| Everybody drawn where they are guessed to be now | [Rocket League](https://www.youtube.com/watch?v=ueEmiDM94IE), [War Thunder](https://warthunder.com/en/news/4116--en) (which says it has "no good online solution" for players colliding), Roblox's own [Server Authority](https://create.roblox.com/docs/projects/server-authority) | Moves every target, so the aim ring and shots change; for Server Authority, flying is rebuilt too |
| Guess harder only when a crash is about to happen, play it, then blend back | [Watch Dogs 2](https://media.gdcvault.com/gdc2017/Presentations/Matt_Delbosc_Replicating_Chaos.pdf) | A visible slide |
| A wind-up before the charge, so both screens know it is coming | Charge attacks; Claude's reading, no maker's page found | None for a ram weapon: it is part of the weapon |

**Wings Fight:** nobody has written how it does it. Alan only ever saw his own screen, where it looked exact. That is what the
first way looks like to the person flying (a guess, not a finding).

## The plan: the first two together
1. **The rammer's screen decides.** Your game checks the planes exactly as drawn, along the whole way they moved since the last
   frame, so a slow phone can't skip a fast pass. Paper has to touch paper, and the other plane must have been on your screen.
2. **The server checks it could be true,** against the record it already keeps of where every plane was (the one shots use),
   with the same limit on delay as shots. A cheater can't ram somebody across the room.
3. **Both planes take it, by today's rule:** the plane with less health folds, the other loses that much and 15 more. If both
   screens saw it, it counts once.
4. **The other player's screen shows the same crash.** As the word arrives, the rammer's plane is pulled the last stretch
   into theirs in about a tenth of a second, then the crumple, paper burst and knock, and the fold cam as ever. How far it
   is pulled (simulated at 50 and 110 ms ping):

   | | Middle | What they see |
   |---|---|---|
   | Head-on | 11 to 17 studs, about one plane | They are looking at it: it looks like a crash |
   | From the side | 36 to 45 studs | The plane flying at them arrives sooner than it seemed |
   | From behind | 47 to 57 studs | They weren't looking, as when shot from behind |

   **Likely longer than this (worked out from step 1, not measured):** these sums also left out the server's own delay. From
   the side it could be about 55 to 65 studs and from behind 80 to 90; head-on stays about the same. Step 3 measures it.

5. **You and a bot:** your screen decides for both, with nothing to hide. Most fights today are with bots. Bots ram each other
   as today, by the server.
6. **At the touch, not later:** the rammer sees both planes crumple in that frame, as at a wall; the server confirms.

**Not touched:** the aim ring, shots, how planes are drawn while flying, flying itself. Teammates, lessons and the launch
bubble stay safe. One live switch puts today's rule back without a publish.

**The honest price:** a player hit from the side can feel they had got clear, as happens with shots now. No game found removes
that. If the pull looks wrong in step 3, the next thing to try is Watch Dogs 2's way, only in the last moment before a touch.

**The ram weapon later** stands on this: a wind-up of about a third of a second that everyone sees and hears, a charge, then
the same rule. The wind-up warns the other player and gives their screen time to catch up, so it is the fairest ram of
all. What it is and costs: its own plan.

## Steps, each with a stop
1. **Measure, change nothing. Done 2026-12-22: go on** (the second table above). A silent test in Studio with added internet delay writes down, for every collision today's rule
   calls, how far apart the planes were on the screen, and every touch it missed. If the first table is wrong, stop here.
2. **Build it beside the old rule,** still silent, and compare on the same flights. Pass: no collision with air between
   the planes on the rammer's screen, no visible touch missed; shots landing and the aim ring's error the same as before.
   **You against bots: built and passed 2026-12-22, waits for Alan to fly it** (how it works and the switch: [damage and deaths](../systems/damage-and-deaths.md)). Same flights as step 1, both rules at once:

   | | Normal planes, 50 ms ping | Fast planes, 110 ms ping |
   |---|---|---|
   | Passes flown | 374 | 330 |
   | Rams the new rule called | 64 | 43 |
   | With paper on paper on your screen | 63 (the other: 0.75 studs) | 43 |
   | Touches on your screen it missed | 0 of 63 | 0 of 43 |
   | Rams the server agreed with | 64 | 43 |
   | The old rule, same flights: collisions called, with a touch on your screen | 79, 8 | 83, 5 |

   The check that looks for paper moves in 1.5-stud steps, so it can skip a graze as light as that 0.75. Shots and the aim
   ring: the same frame read with the switch off and on, 3,412 rings and 71,196 shot checks, none different; no file that
   aims, fires or flies was changed. Switched on in Play, bots sent from ahead, the side and behind: the weaker plane
   crumpled in the frame of the touch, and the server agreed 0.06 to 0.10 s later. It costs about 1.4 ms, only in frames
   with a plane within reach. Not tried: a phone, a ping over 120 ms, real Roblox.
3. **The pull, seen from the other side,** with two players in Studio's own test and added delay: head-on, side and behind,
   filmed on both screens. Then Alan flies it, with a dev button to swap old and new and one that sends a bot at him head-on.
4. **Publish on his go,** then read the live records: rams a match and what they did.

Back to [HOME](../HOME.md)
