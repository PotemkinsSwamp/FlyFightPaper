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

- **The processor sets the pace on the slow ones:** drawing work, physics and our scripts together come to the whole frame, within 3 ms for half of the 826 matches between 1.5 and 5. A fit, not proof that they run strictly one after the other.
- **The graphics chip alone is too slow for 45 on 26% of the devices between 2 and 3.2,** and for 50 on 37%. Those need less drawn as well.
- **"Consistent" is a second problem:** in the slowest 5% of moments a frame takes 49 to 53 ms on the 2 to 3.2 groups (about 20 a second). 35 to 38 of it is the processor's drawing work.
- Not in the records: what inside the drawing work costs most, and phone models. In Studio on the PC the other planes are a third of our work and the town a fifth.

## What it would take
| Devices | 45 | 50 |
|---|---|---|
| 2 to 3.2 (29% of matches) | about 3 ms less, an eighth of the frame | about 5 ms less, a fifth |
| over 5 (10%) | 36 of 58 ms less | 38 less: a different, much emptier game |

## Claude's proposal, not agreed
1. Find the expensive thing on real phones: in the live game each slow phone rests one thing for a match (other planes' guns, the kids, part of the town, the flight screen's marks), and the records compare. Or one slow Android on Alan's desk with Roblox's MicroProfiler.
2. Physics: 240 steps a second on every device; 5 ms on slow phones.
3. The long frames: big jobs split over several frames (dressing planes, furnishing, the small map).
4. Less drawn in low mode for the devices whose graphics chip is the limit.

Back to [playtests](README.md)
