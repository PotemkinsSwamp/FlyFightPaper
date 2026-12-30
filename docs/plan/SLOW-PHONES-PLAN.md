# Slow phones: 45 frames a second (agreed 2026-12-30, nothing built)

**Goal:** the slow phones and tablets (about a third of their matches; the middle one takes 24.9 ms a frame, about 35 to 40 frames a second) hold 45, 50 where they can.
The slowest tenth (14 a second) can't get there; about 25 is hoped for. All numbers and how they were measured: [what slows the slow phones](../playtests/2026-12-30-what-slows-the-slow-phones.md).

**Alan's order (2026-12-30): "We're into the optimization stuff first before everything else."** So this comes before the Crash Course in Fan Circle, beginner rooms of 6 and the slow heal, in that order after it.

## The five steps
Only low mode changes, except step 3 and 4, which look the same for everybody.

| | What | What he said |
|---|---|---|
| 1 | **The invisible town.** Low mode shows a simple copy and hides the real pieces, but they still cost about 13% of a frame (PC). Take out what nobody can crash into (about a third); swap the solid ones for fewer, simple invisible blocks of the same shape | "we can't make any of the buildings invisible. It's part of the look": the simple copy stays whole |
| 2 | **Kids** plainer when far away, nearer by than today's 600 studs. A fifth of all triangles. Pictures first | "yes" |
| 3 | **Our scripts:** trails, shots, aim marks, falling planes, tips; far things take turns | "we could trim the scripts" |
| 4 | **Big jobs split over frames:** a big trail at take-off, dressing planes, the small map | "we can do that" |
| 5 | **The record's script clock** counts all our scripts (today only the bound ones, `Report.luau`), so real phones show what helped | "we should do that" |

## Rules for step 1
- **A plane crashes exactly where it sees a wall.** Checked against the real town before it ships; shots, bots and the server keep the real pieces.
- **No new stutter.** The pieces go in small slices while the player joins or sits at the desk, not in flight if it can be helped. The longest frame of the switch is measured before and after; a part that stutters more than today stays out.
- **The winners' scene keeps the simple town in low mode (Alan, 2026-12-30: "it's not really necessary that the real town comes back").** The winners themselves stay whole, avatars and emotes: "They shouldn't see a low version of the players". It comes back today because the scene fades single buildings out of the shot (the copy is merged) and slides two desks in. The winners always stand on the same three desks: find once which buildings are in the way, and keep those desks real. A side-by-side picture for Alan before it ships.

## How we know it worked
Step 5 goes out with the first of the others. Then the same speed of device, before and after, in the match records (`light.cpu` 1.75 to 3.2): share at 45 or more is 30% on versions 2515 and 2516, 14% at 50.

Not in the plan: physics (runs beside the frame, most likely), outlines, screen effects and the flight screen (nothing measurable on the PC; a weak graphics chip may differ).

On the [roadmap](BETA-ROADMAP.md) as row 45. Back to [performance](../systems/performance.md)
