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

## Tuned all the time, by everything a player does
The first try at that (a formula of pilot rating, folds per time folded and streak) lasted an hour. Alan: "this doesn't feel sensitive enough ... what we're trying to do is bring everyone around kind of the same skill level ... it needs to be constantly tuning it ... this is basically just a KD ratio ...
even the best player should still be the best, even with this thing trying to keep everyone kind of around the same level."
Every player has a hidden aim skill, 950 to 1400, on the pilot rating's scale; all the help at the bottom, none at the top (`AimTuner`, `combat.aim_tuning`). It moves with:

| What happens | Which way |
|---|---|
| Folding a plane | up, more the better that plane is |
| Folds in a row | each counts a tenth more, up to half more |
| Being folded | down, more the weaker the plane that did it |
| Crashing | down a little |
| Assist | up a little |
| Every 20 shots | up or down by how many landed, against what a plane of that skill lands (6% for a rookie bot, 23% regular, 32% experienced, 35% ace: our match records) |
| 30 s in the air without a hit | down a little |
| The end of a match | up for each plane they finish above, down for each below |

- **The best stay the best** because the help follows how well a player does, help included: two who do equally well get equal help, so the better one pulls ahead again.
- **Small steps:** hundreds of nudges a match, the biggest 1.6 points of 100.
- **In the simulated test** (eight players from very weak to very good, 40 matches): the best folded 6.4 times as many as the weakest without it, 4.4 times with it, in the same order. Aim help can't do more: flying and dodging are still the player's own.
- **Kept 45 days** in a MemoryStore, not in the save (servers of the older version can't read a new field). Without a kept number it starts from the save's folds, times folded and pilot rating.
- One number for a player on every device. The numbers are Claude's; not yet felt. Dev > Match shows "Aim help now"; the match record keeps it (`help`).

## Why
56 of 138 first-timers on a touch screen never hit a plane, with today's help on. Alan: "to Roblox players, easy is fun." Kept at full strength for good,
a skilled thumb would be on target far more than a mouse (86% against 21% in the chase test).

## Claude's call inside it (Alan can reverse)
The PC help eases off by the same number, to nothing; most players on a PC now keep some of it.

## What it changes
The rules of [2026-12-17](2026-12-17-aim-guide-needs-skill.md) hold for new players too, with softer numbers that ease down to everybody's.

Back to [decisions](README.md)
