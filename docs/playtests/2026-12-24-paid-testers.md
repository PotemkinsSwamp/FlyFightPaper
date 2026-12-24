# What 130 paid testers wrote (Earnaldo, read 2026-12-24, 05:40 and 15:00)

**Who:** everyone who finished a paid 25-minute session from 2026-12-22 on (131 people, 130 answers; the campaign is finished). 88 of the answers came after the first reading, on version 2478. No names or exact words here (players' own words stay off GitHub); they are on Alan's Earnaldo page, Feedback.
**How far to trust it:** they are paid to play and paid to answer, many write in translation, and most didn't answer the question they got. Praise counts for little; the same complaint from many people counts. Counts are Claude's sorting, and one person can be in two groups.

## What they say

| What they wrote about | First 42 | Next 88 | All 130 | Where it stands |
|---|---:|---:|---:|---|
| **Steering, aiming or how the plane flies is hard or feels wrong** | 10 | 20 | **30** | The easier aim was live for the last 88 and the share stayed the same (24%, then 23%). Dragging on the right half aims too: built, not published |
| **More of something:** planes 8, maps 8, weapons 4, the rest one or two each | 10 | 20 | **30** | **10 of the 30 asked for something the game has:** boost, upgrades, homing shots, skins, designing your own plane, emotes, trails |
| Teach me how to play | 3 | 4 | 7 | [Crash Course](../plan/FLIGHT-SCHOOL-AND-COMFORT-PLAN.md): built, not published |
| Lag | 2 | 3 | 5 | Causes not known; which device isn't said |
| Boring | 2 | 3 | 5 | |
| Bots look odd, or nobody real to play with | 1 | 3 | 4 | [Beginners together](../plan/BEGINNER-WINS-PLAN.md): agreed, not built |
| Dizzy or sick from the camera | 2 | 1 | 3 | Calm camera: built, not published |
| Stuck in a building, in the air or under the map | 2 | 1 | 3 | Fixed, not published |
| Menus or building a plane confusing | 0 | 3 | 3 | The new Customize board: built, not published |
| Paper comes too slowly | 0 | 2 | 2 | |
| Hard to see: the plane against the buildings, or in general | 0 | 2 | 2 | |

- **Walls: 1 person of 130** named crashing into buildings (and wants more room), although it is how new players mostly go down ([numbers](../research/GROWING-THE-GAME-2026-12-22.md)).
- **New fault, once:** at the start the plane was black with only its small pieces showing; joining again mended it. Not looked into yet.

## What was wrong with the steering: four answers
Asked 2026-12-24, 05:43, on Alan's yes: what did you expect the plane to do when you moved the stick, and what did it do instead? Six asked, four answered.
- **Two on phones, one on a tablet, all three the same way: too sudden.** It turned too fast to aim; it wobbled where they expected a smooth turn; it swung round quickly on the spot and shot upwards.
- **PC:** it did what was expected.
- An earlier answer from a phone (first reading): moving the stick doesn't feel like flying.

**In the code (read 2026-12-24):** the stick turns the aim at up to 110 degrees a second (`touch_stick_deg_per_s`), reaches that after 44 to 80 pixels of thumb travel, and starts at once: nothing eases it in. A light push is already softened (`touch_stick_curve` 1.5).
That fits "too sudden", but four people are few, and the aim help pulling at the same time could be the wobble. Not tested.

## What they tapped
| | First 42 | All 130 |
|---|---:|---:|
| Average | 4.1 | 4.0 |
| Top mark / one of the two lowest | 60% / 12% | 49% / 14% |
| Would play again: yes / maybe / no | 52 / 38 / 10% | 53 / 38 / 9% |
| Bad: nothing | 24% | 25% |
| Bad: controls | 5% | **11%, now the most named** |
| Bad: confusing / boring / bugs / lag / too hard | 12 / 10 / 10 / 5 / 7% | 10 / 9 / 6 / 6 / 5% |
| Bad: pay to win | 0 | 1 person |

- Best part: playing 46%, winning 28%, looks 15%, sounds 14%, other players 11%.
- **None of the 131 came back on another day,** but most only finished today, so this can't be judged before 2026-12-26.
- 14 left early and said why: wanted another game 7, boring 3, didn't load 3, an error 1. Of 214 sent, 156 joined.

## What it points to (Claude's view)
1. **Publish what is built.** It answers about 15 of these people (two are in two groups): the tutorial 7, the calm camera 3, stuck planes 3, the Customize board 3, dragging on the right 1.
2. **A smoother stick on phones and tablets.** The largest complaint, and the easier aim didn't shrink it: aiming got help, but the turn itself is still sudden. A trial is agreed that changes only the small pushes ([decision](../decisions/2026-12-24-smoother-stick-same-flying.md)).
3. **Show what is there before adding more.** A third of those who want more ask for what we have.

Earnaldo's checker refuses the word "phone" in questions; "mobile" passes. Back to [playtests](README.md)
