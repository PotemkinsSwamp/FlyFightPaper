# The game must be learnable with every word covered up (2026-12-26, built, in FFP Test 196, not in the public game)

**Alan, after watching people play:** "They don't actually read anything ... we need to make things so intuitive that if all the words were covered up, they could learn how to play the game."

## What Alan decided
- **Every instruction has to work without its words:** a picture, a movement or the thing itself shows what to do.
- **The words stay** for whoever reads: "We should still show people."
- **Playing stays hands-on, learning doesn't:** "this can't be a game where you can play passively ... But the learning of it should be."

## The test (Claude)
Every word on the screen is covered. Somebody who has never seen the game gets the picture and is asked: "What do you press now, and how?" A wrong answer means it isn't done.

### The result (2026-12-26, two fresh AI judges on pictures from the hidden PC version, PC and phone size; no real player yet)
- **Right:** the first desk, steering, shooting with a mouse, Boost and Brake on a phone, choosing a gun, the heart, bolt and brake pictures, the ladder.
- **Wrong at first: going down.** Nobody saw that Launch was the thing to press; the three cards of the pilot who got you looked like the choice. Now the hand taps Launch until a first match is done, and at the break after it. The second judge pressed Launch on both.
- **Still weak:** Brake and Boost with a keyboard (the key says its name, and the judge had that covered too), what the fan means before a first fan is flown into, whether that plane is yours, and the empty bursts and cards beside Launch.

## What leans on words today (read in the code and on [older pictures of the Crash Course](../../.planning/crash-course/rebuilt-2026-12-24.jpg), not tested)
**Alan's yes the same day** to all of it, the first desk and the Crash Course too.

| Moment | Today | Without words |
|---|---|---|
| The desk | a crayon frame round the plane, "Click your plane to fly!" | a hand taps the plane, the plane hops |
| Steering | "Move the mouse to steer." or "Push the stick to steer." | a hand moves the mouse or the stick, the plane leans with it |
| Shooting | "Hold left click to shoot."; the phone's button says FIRE | a hand presses and stays down; the buttons get pictures: a gun, a brake, the yellow lightning bolt for Boost |
| Lift, Boost, Health | three bars told apart by a word and a colour | a picture at each bar: a fan, a heart, the lightning bolt |
| Am I winning? | the strip at the top in a free-for-all: "120 pts 7th"; only first place gets a gold star | a tiny ladder on the strip: your plane climbs it as you pass others, the star at its top; no mark on the leading plane (Alan's yes, 2026-12-26; [why](../research/EIGHT-KINDS-OF-FUN-2026-12-26.md)) |
| Going down | two buttons, Launch and Hangar | Launch shows your plane taking off and moves; Hangar shows the hangar and stays quiet |
| The vote | three mode names | none in beginner rooms ([the new break](2026-12-26-the-break-in-your-hangar.md)) |
| The Crash Course | a line of words at each step, with a glowing ring | the hand does each step first |

One hand for the whole game, with three movements: tap, hold and drag.

## Boost's picture: the yellow lightning bolt
**Alan (2026-12-26):** "all we have to use is the yellow lightning bolt. I think that signifies a boost." The bolt alone, on the button and at the bar, looking like the ones that hang in the room (`assets/models/toys/speed-bolt`): flying through one gives speed and fills Boost. Not a flame: no booster of ours has one.

## Why the first match comes first
The numbers are on the [playtest page](../playtests/2026-12-24-paid-testers-second-campaign.md#when-do-new-players-leave-alans-question-2026-12-26): almost half of the new players who quit during their first match do it in the few seconds after going down.

On the [roadmap](../plan/BETA-ROADMAP.md) as row 36. How teaching works today: [tutorial](../systems/tutorial.md). Before this: [the first 60 seconds](2026-12-23-the-first-sixty-seconds.md). Back to [decisions](README.md)
