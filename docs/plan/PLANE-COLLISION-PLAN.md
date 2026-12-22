# Plane into plane plan: you only collide with what your own screen showed

**Status:** plan, waiting on Alan (2026-12-22). No code yet. His words: "when it said the planes collided a lot of the
time the planes were actually not colliding, sometimes were not even close." The last try was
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

So at least half of today's collisions look wrong, and more the faster you fly. Both complaints are one fault: planes
folding with air between them, and planes flying through each other.

**Why the earlier tries failed.** They kept the server as the judge and tried to make the screens agree with it, first by
stretching its check, then by drawing every plane where it was guessed to be now. Moving the drawn planes broke the aim ring,
and guesses about fast planes put collisions off screen.

## The plan
**Turn it round: the screen is right, and the server only checks it is possible.** Nothing drawn is moved or guessed.

1. **Your game checks the planes exactly as drawn,** every frame, along the whole way they moved since the last frame, so
   a slow phone can't skip a fast pass. Paper has to touch paper.
2. **It must have been on your screen** for at least half a second in the last second. A plane that comes from behind or the side
   unseen passes through you. That ends off-screen collisions.
3. **You and a bot:** your screen decides for both. A bot has no screen.
4. **You and another player:** each pays only for what their own screen showed (question 1 below).
5. **It happens at the touch:** your plane crumples in that frame, as at a wall, and the bot's with it. The server confirms.
6. **The server refuses the impossible:** the two planes must have been close enough for the delay to explain it. A cheater
   could at worst fold themselves, or never be rammed; not fold another player.
7. **Bot and bot:** as today, by the server.

What it costs stays: a slow brush takes a little health from each; in a real ram the plane with less health folds and the
other loses that much and 15 more. Teammates, lessons and the launch bubble stay safe.

**Not touched:** the aim ring, shots, how planes are drawn, flying. One live switch puts today's rule back without a publish.

**Not chosen:** Roblox's Server Authority (the server flies every plane, each screen predicts). It is the official tool
for fair physics, but it means rebuilding flying, aiming and shots, the very things that must stay.

## Steps, each with a stop
1. **Measure, change nothing.** A silent test in Studio with added internet delay writes down, for every collision today's rule
   calls, how far apart the planes were on the screen, and every touch it missed. If the table above is wrong, stop here.
2. **Build it beside the old rule,** still silent, and compare on the same flights. Pass: no collision with air between
   the planes on screen, no off-screen ones, no visible touch missed; shots landing and the aim ring's error the same as before.
3. **Switch it on in Studio** with a dev button to swap old and new, and one that sends a bot at you head-on. Alan flies it.
4. **Publish on his go,** then read the live records: rams a match and what they did.

## Questions for Alan
1. **Two players, and only one saw the touch. Who pays?** With two people this is the usual case: head-on, both screens show the
   same touch about 3 times in 10; from the side or behind, almost never. Claude's pick: **only the one who saw it.** You fly
   into somebody's side: you pay, they fly on. The price: a ram on a player often won't fold them. The other way, both pay,
   folds people with a plane 25 to 50 studs away on their screen, which is today's complaint.
2. **Half a second in view** before a collision counts: Claude's number, to tune by feel in step 3.

Back to [HOME](../HOME.md)
