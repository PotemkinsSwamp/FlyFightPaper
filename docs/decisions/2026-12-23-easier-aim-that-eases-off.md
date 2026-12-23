# Easier aim for new players, strong on phones, easing off with their takedowns

**Decided:** 2026-12-23 (Alan)
**Status:** built 2026-12-23, not published. Made weaker the same day after Alan's phone match (below). The [plan](../plan/EASY-AIM-PLAN.md) has the numbers.

## Decision
- **Phones and tablets: strong help for new players,** "almost doing it for them".
- **PC: slight help** to get onto a plane and stay on it. The 3-degree bend of the shots stays as it is.
- **The strong help eases off** ("Yes, ease off"): first with a player's own takedowns, since later the same day with their skill (below).

## Changed the same day: about halfway, and it takes steering
Alan on a phone: "Right now, you're not even playing. You just fly around and then it aims for you and shoots for you ... there must be a balance between what we had before and what we have now."
- **A resting thumb gets no help,** new player or not. Steering toward a plane does.
- **Auto-fire is off** for everybody until they switch it on in Settings.
- **The new player's guide is about halfway** (`easy_guide_*`): from 18 degrees off (10 for everybody, 25 before), follows 85% (70, 100), pulls 12 times the gap a second, at most 80 degrees (8 and 60, 16 and 100).

| Chase test, shots that land | Everybody's | The strong one | Now |
|---|---:|---:|---:|
| Resting thumb | 7% | 99% | 7% |
| Clumsy thumb | 20% | 80% | 45% |
| Good thumb | 57% | 99% | 73% |

## Changed again the same evening: the game keeps up with the plane, the pilot aims
Alan, on the halfway one: "extremely hard ... harder than not having it assist", "you end up fighting with the aim assist ... it needs to help you stay on it", with "some level of input". It had helped only while the
thumb pointed the right way, so each overcorrection dropped the plane. Now `AimHelp.hold` ([how it works](../systems/menus-and-hud.md)), not yet felt by Alan. The last column above is the halfway one; auto-fire stays off.

| Chase test, shots that land | The strong one | Halfway | Now |
|---|---:|---:|---:|
| Never steers | 99% | 7% | 7% |
| Steers 5 s, then rests | 99% | 11% | 17% |
| A small touch every 1.5 s | 99% | 41% | 75% |
| Overcorrects | 89% | 51% | 61% |
| Clumsy | 80% | 45% | 64% |
| Good | 99% | 73% | 88% |

**Then, after his next try:** "guide your cursor ... just a little bit outside the target, so that you still kind of have to aim it inside to hit your shots". The pull now goes by itself to 3.5 degrees from the ring (shots land within 3) and
the last bit only with the thumb; it follows 95% of the plane's move. Chase test: never steers 7%, rests 17%, small touches 82%, overcorrects 65%, clumsy 68%, good 94%. **Approved by Alan the same morning: "The new aim is good."**

## PC, everybody: more degrees the closer the plane
Alan: "if you're far away, it's actually really easy to kill somebody. But if someone's close to you, it's actually quite difficult"; first 4 degrees within 300 studs, then: "the closer a plane is, the more degrees it gets", from about 500 studs, "reasonable",
never "like it's like a homing projectile". So without touch: 3 degrees from 500 studs out, evenly up to 6 at 100 and nearer (`gun_assist_near_*`; the Paperclip by the same share, 2.5 to 5). The numbers are Claude's; Alan in Studio: "that's pretty good". 6, because 7 at any distance felt like magnetised bullets to him on 2026-10-19.

| Studs away | Degrees | Room to each side |
|---:|---:|---:|
| 500 | 3 (as before) | 26 studs |
| 400 | 3.75 | 26 |
| 300 | 4.5 | 24 (was 16) |
| 200 | 5.25 | 18 (was 10) |
| 100 | 6 | 11 (was 5) |
| 50 | 6 | 5 (was 3) |

## It eases off by skill, not by folds
Alan on version 75: the aim "was worse than when I had played it a few versions ago". He had about 51 takedowns: the strong help was gone at 50, and there the game changed to another kind of guide, so shots that landed fell from 94% to 57% at once in the chase test.
Alan: "We need a smarter cutoff. It needs to be gentler, more gradual, and the threshold needs to be way higher", then: "the amount of folds is a really bad stat. It needs to be folds as well as fold to folded ratio ... Also, streaks ... your whole skill level. As your skill level goes up, the aim assist should ... very gradually go down."
- **One kind of guide all the way down,** so there is no step.

## Moved a little between matches, never under half
Alan, on a formula of rating and folds per time folded: "we're trying to ... bring everyone around kind of the same skill level ... this is basically just a KD ratio ... even the best player should still be the best."
On one that moved with every fold, weighed by how good the other plane was: "a little contrived", "it can't be like after every single kill ... so gradual that you don't really notice it until you're just like been on a high for a lot of matches ... then you start to do a little bit worse, and then it comes back up ... The player should never know what's happening ... it shouldn't go lower than 50%."
- **A match gives a score** from the player's own flying only (`AimTuner`, `combat.aim_tuning`): folds a minute 30%, shots landed 20%, finishing place 20%, times down a minute 15%, longest streak 15%.
- **Between matches the help moves a little toward what the score says:** at most 3 points of 100, never while they fly. A pilot who wins everything needs 29 matches from all of it to half. A bad spell brings it back the same way.
- **Never under 50%.** Everybody starts at 100%, old players too, so nobody feels a drop the day it comes out.
- **Nothing on the screen says so.** Only our Dev menu shows it (Dev > Match, "Aim help now"), and the match record keeps it (`help`).
- **The best stay the best** because the help follows how well a player does, help included: two who do equally well get equal help, so the better one pulls ahead again.
- **In the simulated test** (eight people from very weak to very good, 80 matches): help from 99% for the weakest to 55% for the best, each player's own going up and down by up to 19 points; the best folds 4.4 times as many as the weakest instead of 5.2, in the same order. Half the help is the most it can take away, so it can't do more.
- **Kept 45 days** in a MemoryStore, not in the save (servers of the older version can't read a new field). One number for a player on every device, a PC's light help too.
- The numbers are Claude's; the aim itself (version 79, at 99% help): "Okay, it's good." The slow drift takes many matches to feel.

## Why
56 of 138 first-timers on a touch screen never hit a plane, with today's help on. Alan: "to Roblox players, easy is fun." Kept at full strength for good,
a skilled thumb would be on target far more than a mouse (86% against 21% in the chase test).

## Claude's call inside it (Alan can reverse)
The PC's light help goes by the same number, so everybody on a PC now keeps at least half of it.

## What it changes
The rules of [2026-12-17](2026-12-17-aim-guide-needs-skill.md) hold for new players too, with softer numbers that ease down to everybody's.

Back to [decisions](README.md)
