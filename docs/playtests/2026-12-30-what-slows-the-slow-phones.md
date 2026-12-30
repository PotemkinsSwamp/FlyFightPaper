# What slows the slow phones, from the phones themselves (2026-12-30)

Alan: "we have to optimize ... what's slowing it down on these slower phones? ... Is it possible to get our game to at least 50 frames on these extremely slow phones? ... Maybe even a consistent 45." From the match records of versions 2515 and 2516 (`row.ms`, the first ones that keep Roblox's own clocks): 1,644 matches of 1,034 people on phones and tablets. This replaces "no phone has ever been recorded" on the [performance page](../systems/performance.md).

## Where a frame goes
Groups by `light.cpu`, how long the device takes over one small sum. The middle match of each group, in ms; 45 frames a second allow 22.2, 50 allow 20.

| Device's sum | Share of matches | Frames a second | At 45 or more | Whole frame | Processor's drawing work | Physics | Our drawing scripts | Graphics chip (works beside the rest) |
|---|---|---|---|---|---|---|---|---|
| under 1 ms | 18% | 60 | 98% | 16.7 | 13.3 | 1.4 | 0.4 | 12.3 |
| 1 to 1.5 | 20% | 54 | 82% | 17.1 | 13.4 | 2.8 | 0.9 | 14.4 |
| 1.5 to 2 | 15% | 46 | 57% | 19.3 | 15.1 | 3.8 | 1.3 | 15.8 |
| 2 to 2.6 | 21% | 36 | 10% | 25.1 | 18.6 | 4.8 | 1.7 | 16.8 |
| 2.6 to 3.2 | 8% | 33 | 8% | 25.4 | 18.7 | 5.0 | 1.9 | 16.2 |
| 3.2 to 5 | 4% | 26 | 2% | 32.5 | 21.2 | 5.9 | 2.5 | 16.7 |
| over 5 | 10% | 14 | 0% | 58.3 | 34.6 | 8.8 | 6.7 | not readable on most |

- **Corrected the same day: "our drawing scripts" is only a part of them.** The clock (`Report.luau`, ClockFirst to ClockLast) times the steps bound with `BindToRenderStep`; everything connected to `RenderStepped` or `PreRender` runs after its last mark (order checked in Studio). In the recordings of 2026-12-20 those were three to eight times the timed part. See "Second look".
- **The graphics chip alone is too slow for 45 on 26% of the devices between 2 and 3.2,** and for 50 on 37%. Those need less drawn as well.
- **"Consistent" is a second problem:** in the slowest 5% of moments a frame takes 49 to 53 ms on the 2 to 3.2 groups (about 20 a second). 35 to 38 of it is the processor's drawing work.
- Not in the records: what inside the drawing work costs most, and phone models. In Studio on the PC the other planes are a third of our work and the town a fifth.

## What it would take
| Devices | 45 | 50 |
|---|---|---|
| 2 to 3.2 (29% of matches) | about 3 ms less, an eighth of the frame | about 5 ms less, a fifth |
| over 5 (10%) | 36 of 58 ms less | 38 less: a different, much emptier game |

## Second look, the same day: what can be cut
Alan: "we're not actually building, we're just looking for what we can do ... what we can cut, what we can split, what we can draw less". Phones and tablets with a sum of 1.75 to 3.2 (557 matches), unless said.
- **Our scripts are about a quarter of a slow phone's frame, not a fourteenth.** In four PC recordings the frame is the drawing clock plus our scripts before drawing, within 0.4 ms; physics runs beside it on another core. On phones off the 60 cap, frame less drawing: 5.9 ms of 25.5 (sum 2 to 2.6), 8.2 of 25.8 (2.6 to 3.2), 12.1 of 33 (3.2 to 5), 21.8 of 58.3 (over 5). It follows the timed scripts (4.1 times them, a fit with r2 0.48); physics adds nothing to that fit. Strong, not proven: no phone has been recorded.
- **So physics is probably not worth cutting:** it likely runs beside the frame. The first page's guess is withdrawn.
- **The drawing clock holds waiting for the graphics chip** (Roblox's Present step is inside it). Of 348 matches under 45 with a readable chip clock, the chip is as slow as the processor or slower in 192 (55%).
- **Low mode's town is nearly done:** 17,840 of 19,092 pieces hidden, 607 real ones left beside the copy. The copy is about 100,000 of the 310,000 triangles in a view (2026-12-26): the other two thirds are planes, kids, desks and hangars.
- **Skins of the other planes:** no clear cost (rooms are too alike: nearly all have 5 to 9).
- **The last speed round worked.** Same speed of device, versions 2500 to 2509 against 2515 and 2516, frames a second: sum 2 to 2.6, 29 to 36; 2.6 to 3.2, 25 to 33; over 5, 12 to 14.

What if (sums on the recorded frames, not a forecast):

| Change | Middle frame | At 45 or more | At 50 or more |
|---|---|---|---|
| Now | 24.9 ms | 30% | 14% |
| Our scripts halved | 21.6 | 53% | 36% |
| A fifth less drawing | 20.9 | 61% | 40% |
| Both | 18.0 | 81% | 68% |

Sum over 5: both together give 39 ms, about 26 a second.

## The recording in low mode (same day, with Alan's yes)
FFP Test's saved place in Studio on his PC, muted, low mode on, beginner bots (common skins). PC times: a slow phone's are several times longer, so read shares. Nothing built or saved.

**Resting one thing at a time** (it is taken out of the world and put back, 14 times, still camera over town, 8 to 11 planes flying; frame 5.8 ms, 300 draw calls, 339,000 triangles):

| Rested | Frame shorter by | Times it was shorter | Also |
|---|---|---|---|
| Nothing (the control) | -0.1 ms | 6 of 14 | |
| **The real town low mode has already made invisible** | **0.8 ms, 13%** | 13 of 14 | nearly all of it in the drawing work; about 9,000 triangles (the desks) really were seen |
| **The 12 seated kids** | 0.4 ms, 6% | 13 of 14 | a fifth of the triangles (71,000), about a third of the physics |

- So invisible pieces are not free. This goes against 2026-12-23 ("hiding saves as much as taking out", three rounds); today's has a control and more rounds. The pieces planes crash into must stay in some form: about 4,400 of the 14,700 hidden pieces counted can't be crashed into, the rest can. Fewer, larger crash shapes, or none beyond some distance, are untested ideas.
- Shots, trails, outlines, screen marks, vents, decoration, screen effects: nothing sure above the measurement's own wobble (about 0.6 ms either way). Decoration is 60 draw calls and about 40,000 triangles.
- A run that went on past the end of the match was thrown away.

**Our scripts, 15 s of flying** (1.2 ms of a 6.4 ms frame; what the record's clock covers is 0.24 of it, the rest 0.83 plus 0.11):

| Script | ms | Script | ms |
|---|---|---|---|
| Trails (`PlaneTrails` and dye) | 0.17 | Low mode's own step (`LightMode`) | 0.06 |
| Shots (`CombatEffects`), most of it one move call | 0.15 | Own flying (`FlightController`) | 0.06 |
| Aim marks and flight screen (`FlightHUD`) | 0.13 | Moving gun parts (`WeaponMotion`) | 0.04 |
| Falling planes (`PlaneDeaths`) | 0.08 | Other planes' places (`PlaneGlide`) | 0.04 |
| Tips (`MatchTips`), with none to show | 0.07 | Camera | 0.04 |

The kids' script is down to 0.02: no longer worth touching. The rest are some 25 small ones.

**Candidates, not agreed:**
1. The hidden town: take out of the world what nobody can crash into, then find a cheaper crash town.
2. The kids plainer in low mode, nearer by than 600 studs (pictures first).
3. Scripts: trails, shots, aim marks, falling planes and tips; far things take turns. All scripts halved is a stretch, a third more likely (a guess).
4. Split over frames: a big trail built at take-off (13 to 27 ms on the PC, 2026-12-23), dressing planes, the small map.
5. Mend the record's script clock so phones report all of our scripts.

Back to [playtests](README.md)
