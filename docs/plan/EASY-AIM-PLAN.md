# Easy aim: help that gets you onto a plane and keeps you there

**Status:** agreed 2026-12-23 ([decision](../decisions/2026-12-23-easier-aim-that-eases-off.md)), [roadmap](BETA-ROADMAP.md) item 37. **Built 2026-12-23, not published** ([how it works](../systems/menus-and-hud.md)).
**Where it came from:** players' comments: "Hard to aim and needed a great aim. Just add a aim assist" and "controlling the plane, somewhat irritating, but it was good". Alan: "this isn't even the only one that said that."
**What he asked for:** on phones, "make the aim assist easier and like super intuitive ... almost doing it for them". On PC "a slight aim assist, something that just helps them get onto target, that helps them stay on target"; the
3-degree bend of the shots "is enough". Why: "to Roblox players, easy is fun." Nothing we have is taken out.

## What new players do today (first matches ever, version 2414 on, counted 2026-12-23)
| | Phone (81) | Tablet (57) | PC (28) |
|---|---:|---:|---:|
| Shots that hit, the middle player | 2.4% | 3.2% | 4.7% |
| Never hit anything | 28 | 28 | 3 |
| Never fired a shot | 11 | 8 | 0 |
| Took a plane down | 18 | 11 | 8 |

So 56 of the 138 on a touch screen never hit a plane once, **with the aim help we already have switched on.**

## What we have, and why it doesn't reach them
- **Phones:** shots bend up to 6 degrees onto the ring; the aim slows near it; a guide turns the nose with a plane (70% of its movement) and pulls it on; auto-fire shoots by itself on target ([how it works](../systems/menus-and-hud.md)).
- **It has to be earned.** Since [2026-12-17](../decisions/2026-12-17-aim-guide-needs-skill.md) the guide only starts within 10 degrees of the ring, and only while the thumb is pushing the right way. That was tuned on Alan's own thumb, which is a
  good one. Before that day it started 25 degrees away, followed fully and pulled twice as hard, even with a still thumb: "a little overpowered".
- **PC:** the bend of 3 degrees and nothing else (7 until [2026-10-19](../decisions/2026-10-19-less-aim-assist.md): "magnetised").
- **You must aim at the ring, not at the plane.** Leading a target is the least obvious thing in the game, and everything we have measures from the ring.

## The proposal
1. **Point at the plane; the game works out the lead.** Help starts from the plane or its ring, whichever the aim is nearer, and brings the nose onto the ring. A new player never has to know what the ring is for.
2. **Phones and tablets: the strong guide back, for new players.** It starts 25 degrees away, follows the plane fully and works with a resting thumb. With auto-fire that is: point roughly at somebody, and your plane stays on them and shoots.
3. **It stays on one plane** until that plane is down, gets away, or you push hard away. The strong guide's old fault was that "it jumps from person to person". The fix was built and switched off the same night because leaving a plane was hard; the likely
   reason is [written down](../decisions/2026-12-15-aim-guide-hooks-one-plane.md) and must be solved first.
4. **PC: a light version of the same guide.** It helps you stay on a plane you are already near and moving toward, and never moves the aim while the mouse is still. Mouse players dislike help they can feel
   ([Marathon's test players](https://www.pcgamer.com/games/fps/marathon-alpha-players-surprised-by-heavy-aim-assist-on-mouse-and-keyboard-and-shroud-really-hates-it-pc-players-would-rather-improve-their-mechanics-than-have-an-assist)), so a switch in Settings.
5. **It eases off with a player's own takedowns,** as the beginner bots do, down to today's strength, little by little so nobody notices a step. Without that a good thumb with the strong guide has its shots on target 86% of the time in our chase
   test, a mouse 21%.
   **Agreed** (Alan: "Yes, ease off"). *(Replaced 2026-12-23: by skill, see the [decision](../decisions/2026-12-23-easier-aim-that-eases-off.md#moved-a-little-between-matches-never-under-half).)* *Claude's numbers:* full strength for the first 15 takedowns, then evenly down to today's by 50. Not from 5, where the
   beginner bots step up ([table](BEGINNER-WINS-PLAN.md#the-plan)): the bots and the aim must not both get harder at once. What eases is the strength, the reach and the resting thumb; points 1 and 3 stay for everybody.

**Phones and PCs apart:** already begun. Rooms prefer the same kind of device since [2026-12-20](../decisions/2026-12-20-matchmaking-mix.md) (weight 5 of about 75, so friends, level and lag come first); it can be raised once there are enough players.

## What a wider bend would do (simulated, rough)
A first-timer in the starter plane among beginner bots, set to hit about as often as real ones (5%):

| Bend | Shots that hit | Takedowns a match | Matches with none |
|---|---:|---:|---:|
| 3 degrees, PC today | 5% | 0.5 | 60% |
| 6, phones today | 7% | 0.8 | 43% |
| 10 | 11% | 1.6 | 12% |
| 15 | 18% | 3.5 | 2% |

Alan wants the bend left alone, so this is only the fallback if the guide isn't enough. The simulation has no guide in it.

## What others do
- Nothing public says how strong the help is in Wings Fight, Tiny Skies or Plane Duels (searched 2026-10-23, 2026-12-14 and 2026-12-23). Alan's own feel is the best record: "theirs is probably way more than 3 degrees".
- Roblox put an [aim assist](https://devforum.roblox.com/t/get-aim-assist-in-studio-templates-or-add-it-to-your-experience/4082644) in its own shooter templates. It turns the camera, so it doesn't fit our flying ([why](PHONE-AIM-GUIDE-PLAN.md)).
- Studies of shooters: help that players barely notice is welcomed, help that grabs the aim isn't ([our research](../research/TOUCH-AIM-RESEARCH-2026-10-23.md)).

**The phone half was too strong and was halved the same day** ([what and why](../decisions/2026-12-23-easier-aim-that-eases-off.md)); points 2 and the table below are the first version's.

## What it does in Studio Play (2026-12-23, scripted hands, one plane weaving 220 studs ahead)
| | Time the nose is within 3 degrees of the ring |
|---|---|
| Phone, thumb only resting, new player | 69% |
| The same at 33 takedowns | 43% |
| The same, experienced (as before) | 0% |
| PC, a slow hand, new player | 35 to 39% |
| The same hand, no help | 0 to 29% |

## Still to settle with Alan
How strong the PC version may feel: by hand, in FFP Test.

## How we'd know
First matches ever: the share who hit nothing (59 of 166 now), the middle player's hits, a first takedown (37 of 166), and who is still there at 3 minutes. Phone against PC takedowns in mixed rooms, so neither runs away with it.

## Did it work? (first matches ever with at least 30 s of flying, counted 2026-12-26)
| | Before (to 2440) | Now (2509) |
|---|---:|---:|
| Phone: took a plane down | 10% of 92 | 41% of 304 |
| Tablet | 13% of 54 | 39% of 208 |
| PC | 35% of 31 | 51% of 45 |
| Phone: never hit anything | 23% | 35% |
| Tablet | 39% | 32% |
| PC | 6% | 18% |

- **Whoever gets shots away does far better; a third of the touch players still never hit anything.** Easier bots and 3-minute matches came in between too, so not all of the rise is the aim's.
- **Those who never hit shoot less than half as much as the rest.** Touch players at 30 frames a second or more, from 2503 on: the 108 who never hit fired 82 shots a minute, the 293 who did 209; under 60 a minute: 43 of 108 against 21 of 293. They were away from any fight twice as much of the time
  (30% against 15%) and bounced off walls twice as often (4.7 a minute against 2.2). So the trouble starts before aiming: steering with one thumb and holding FIRE with the other. They also flew less (80 s against 128), which is part of it.
- **Under 20 frames a second** 58% of touch players never hit anything and the middle one lands 0.5% of the shots: for them it is the lag.
- **Auto-fire for the first 3 matches only: refused by Alan (2026-12-26),** since it would stop shooting without the player knowing why. His version is below.
- **Not known:** why 13 of 48 paid testers on PC tapped "controls". PC players hit well.

## Auto-fire on for everybody (2026-12-26)
Alan's idea, his words: "it kind of locks onto it and kind of holds you to it, but you can break it away and move it to the other target to choose", it "stays a little bit out of it. You have to move it in there", and "we keep auto fire on always and then tell them they can turn it off." He adds that it makes the game easier and may not
end the complaints about controls. Not built.

| | Today | To change |
|---|---|---|
| Holds one plane | Yes, from the moment you steer at it (`AimHelp.pick`, `hold`) | Nothing; feel it again with Auto-fire on |
| Stops just outside, you do the last bit | Yes: 3.5 degrees off for a new player, 6 for a good one; shots land inside 3 | Nothing |
| Break away to another plane | A hard push away held a quarter second | Teach it |
| Auto-fire | Off; shoots only the FIRE weapon | On unless switched off; a note says where the switch is |
| Two weapons | Tapping 2 moves the lock to its blue diamond, but Auto-fire goes on shooting only FIRE's | Each weapon shoots when its own shots land; the lock moves when you steer it to the other mark ([Alan's rule](../decisions/2026-12-26-auto-fire-always-on-shoots-what-lands.md)) |
| Crash Course on touch screens | One target, one weapon at a time in the air | Breaking away to a second plane, and 2 |

- **Two weapons is rare at first:** 849 of 877 planes in first matches since 2026-12-25 carried one kind.
- **The switch forgets a "no":** off is saved as nothing, so whoever tried Auto-fire and turned it off gets it again once.

Back to [HOME](../HOME.md)
