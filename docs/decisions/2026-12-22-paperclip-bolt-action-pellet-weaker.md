# Six guns rebalanced, by behaviour first: what each does now

**Decided:** 2026-12-22 (Alan, after the first [balance test](2026-12-21-balance-by-simulation-then-bot-matches.md))
**Status:** the six guns are live (Alan published version 2403 at 02:43). His changes after three live matches (below, 03:00) are in First Fold, not published. Goal: every plane wins about 50 to 60% of its fights, 60% at the highest.

## Decision
| Gun | Today | Ruled |
|---|---|---|
| Precision Paperclip | 12 close, 36 at 1,000 studs; reload 1.75 s; aim help 3 degrees | Damage climbs smoothly from 12 close to 120 at 1,000 studs, then stays 120 (60 at 600). Reload 3.75 s. Aim help 1.5 degrees, this gun only |
| Paper Pellet Gun | weight 1, damage 2, reach 750 | "Paper balls don't fly far": weight 2, damage 2, leaves as fast as today, then slows and drops, falling away at about 340 studs. No fade in damage. Fire rate and reload as they are. "Done" |
| Point Popper | one pop of 7 leads a second | "Double pop": one click, two pops 0.2 s apart, then 1.6 s of reload. 5 a lead as today |
| Spitball Straw | sticks and weighs down | "Wet paper tears": each stuck one makes every hit on that plane 5% harder, whoever fires. Nothing else changes |
| Rubber Band Repeater | 40 shots, damage 1.6 | 80 shots before the reload, damage 1.8. The spread stays: strong close, poor far away |
| Staple Burst Gun | flies straight | Recoil: each staple of a burst kicks the aim up, enough that holding it down is a skill. A pilot who pulls down stays on target; one who doesn't loses the second and third staple |

- **After his first flight (2026-12-22, about 01:40):** the Staple's kick was "just too much" while also flying: halved, from 1.5 to **0.75 degrees a
  staple**. The Pellet "shouldn't just like hit a wall and then drop vertically down": it keeps its reach (about 340 studs), damage and
  weight, but now curves down in an arc (`drag` 2.5, `drop` 500, `lifetime` 0.336). The old numbers let no ball pass 385 studs, whatever its speed.
- **After [three live matches](../playtests/2026-12-22-three-live-matches-with-the-new-guns.md) (2026-12-22, about 03:00):**
  - **Popper:** "it needs a little bit of a buff": reach 100 to **140 studs**, faster leads (500 to 660), and **14 leads of 2.5** instead of 7 of 5, so a pop
    does the same 35. In the simulation the extra leads alone changed nothing; the reach did (at 150 studs two Poppers win 64%, too many).
  - **Popper again (about 04:10):** the reload is "a little too much, especially when you miss a lot": 1.6 to **1.4 s** from click to click.
  - **Paperclip:** 1.5 degrees of aim help was "impossible to hit" with: **2.5** (everyone's is 3). The 3.75 s reload stays: "the timing was enough".
    Checked: two of them do take turns (27 clicks, 27 shots), and shots on the ring from past 600 studs hit about 4 in 10; the rest miss because the target turned.
  - **Staples in bots' hands** "need a nerf": in the live matches bots hit with 35% of them, people with 27%. Holding the kick half as well did nothing
    (59% wins, 31% hits in two bot matches), so a bot's kick is now 2.5 times a person's: 26% hits and 50% wins in the simulation.
- **Bots and the kick:** the kick lowers their aim, not their nose. Each holds down a share by skill (rookies 20%, regulars 33%, veterans 43%, aces
  49%; half of what they first had) and the rest makes their second and third staple fly high.
- **Bodies, the Pencil and everything else:** untouched until these are in and measured again.
- **Never:** a slower fire rate or a longer reload for the Pellet, and nothing about breath ("it's on a paper plane. Who's using breath?").

## Numbers behind it (simulated people, level 16; `tools/balance_sim.py`)
- Pellet, as first ruled: `drag` 4, `drop` 160, `lifetime` 0.6, `damage` 2, `capacity` 2 (the arc of the same day plays the same: 55 to 60% each way). The free plane with three wins 57% (67% today with four); a match of
  beginners has 54 folds (68 today).
- Staple: a climb of 1.5 degrees a staple that nobody corrects brings three Staples from 69 to 58%, 2 degrees to 56%. Fully corrected it is
  today's gun (69%), so good hands are paid well; the size is one number, for Alan to feel in the air.
- Rubber Band: three on a Classic Fold 52 to 58%. Popper: two on a Classic Fold 48 to 56%.
- With everything in, the best planes win 61 to 68% (78% before), most of them with Spitballs (the slowing and sinking, not the tearing) or a
  Pencil. Alan: leave those two alone for now.
- The simulation can't see shots past 900 studs, the town, or a clever player who hangs back.

## What the bot matches say (2026-12-22, 02:40; two muted matches of veterans, all on the Classic Fold, +- 6 points)
| Plane | Won |
|---|---:|
| 1 Paperclip + 2 Pellets | 61% |
| 3 Pellets | 55% |
| 3 Staples (kick 0.75) | 53% |
| 2 Rubber Bands + 2 Spitballs | 48% |
| 2 Poppers | 23% (35% the night before, on a tougher plane, with the old single pop) |

- No plane is far over 60%. The Popper is weak in bots' hands; the simulated people do better with it (about half). Nothing changed for it: Alan's call.
- **The matches found a fault:** bots aimed up by their shot's fall over their own reaction time as well as its flight, so the new Pellet flew over
  everyone (2% hits). Fixed in `BotService:leadWith`; players' ring never had it. The two matches before that fix don't count.

Later the same night, the new Popper (reload still 1.6 s) in three matches: Poppers 39 and 40%, 3 Staples 59% before the bots' bigger kick and 52% after
it (one match), **3 Pellets 61 and 68%**, Paperclip + 2 Pellets 53 and 42%, Rubber Bands + Spitballs 32 and 33%. Alan stopped the matches there ("we're not going
to redo the bot matches"). The three-Pellet plane is the one to watch in the live records; the simulation has it at 52 to 59%.

## Why
The Paperclip had no downside: the shot is almost instant, and with 3 degrees of aim help a far plane is easier to hit than a near one. A plane
with two of them won 67% in the bot matches, the most of five. The Pellet is the first gun a player gets and beat most others. Alan wants a
gun's weakness to come from what the thing is, not from numbers alone.

Back to [decisions](README.md)
