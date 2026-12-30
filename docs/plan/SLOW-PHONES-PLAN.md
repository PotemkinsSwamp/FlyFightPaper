# Slow phones: 45 frames a second (agreed 2026-12-30)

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

## Where it stands (2026-12-30, evening; built, not published)
- **Step 1, built and tried in Play on the PC.** The hidden town's 14,092 pieces move to a hidden world (`Rooms.hidden`, a WorldModel outside the workspace): never drawn, but it answers rays and touches
  with the very same pieces, so no simpler crash blocks were needed. The frame went from 5.5 to 4.4 ms (14 of 14 paired looks; the nothing row 0.3). **4,000 rays and 4,000 plane-sized boxes: not one answer differs from the server's
  untouched town**; a real flight into the bookshelf folded, and the server agreed.
- **The switch:** a few pieces a frame, only in the menu or at the desk; 14 s on the PC, longer on a phone; what is left when the plane flies off goes at the next desk. No longer frame than before (33 ms, among loading's own).
  All at once would freeze the PC 0.3 s; lifting the town's "always loaded" setting would make it quick, but Roblox says a player's screen may not change it.
- **The winners' scene, built:** real desks, kids, scoreboard and winners, the plain town fades as one. [Side by side](../../.planning/winners-scene-low-mode.jpg). Players who set Roblox's own graphics to 1 to 6 by hand get the same.
- **Step 2, built:** kids more than 300 studs away wear body, hair and one hat ([side by side](../../.planning/kids-low-mode.jpg)); saves 3 to 7% of all triangles. What stands still is looked at four times a second, not every frame.
- **Step 3, built:** our drawing scripts take 0.51 ms of a frame in flight, 0.94 before (low mode, PC). Shots behind you move 10 times a second, far ones in low mode 20; hits and near misses are still checked every frame.
- **Step 4, built for trails:** every big trail is built in 3 ms bites (`Breathe.luau`), one trail at a time. Longest frame while one is built: Tie-Dye 44 to 9 ms, volcano 26 to 11, paint 22 to 10, sea 21 to 12, spirits 23 to 8.
  Shard Dust was changed again after its measurement (15 to 28 ms) and is not re-measured. Dressing planes showed no spike in flight, so nothing changed. The small map comes with the Crash Course.
- **Found on the way and fixed: the match start froze about 2 seconds.** Every kid put, moved or seated inside the room's one huge model stopped the server about 120 ms, five times a kid; the same happened in play when somebody took or left a desk.
  The kids stand beside the room now (`workspace.DeskKids`, `Rooms.kids()`). Pressing Play: 12 to 17 frames of 110 to 190 ms before, none over 66 now, with all 12 kids seated.
- **Step 5, built:** the match record's `ms.all` is every drawing script; `ms.ours` stays as it was, so old records still compare.

## Rules for step 1
- **A plane crashes exactly where it sees a wall.** Checked against the real town before it ships; shots, bots and the server keep the real pieces.
- **No new stutter.** The pieces go in small slices while the player joins or sits at the desk, not in flight if it can be helped. The longest frame of the switch is measured before and after; a part that stutters more than today stays out.
- **The winners' scene keeps the simple town in low mode (Alan, 2026-12-30: "it's not really necessary that the real town comes back").** The winners themselves stay whole, avatars and emotes: "They shouldn't see a low version of the players". It comes back today because the scene fades single buildings out of the shot (the copy is merged) and slides two desks in. The winners always stand on the same three desks: find once which buildings are in the way, and keep those desks real. A side-by-side picture for Alan before it ships.

## How we know it worked
Step 5 goes out with the first of the others. Then the same speed of device, before and after, in the match records (`light.cpu` 1.75 to 3.2): share at 45 or more is 30% on versions 2515 and 2516, 14% at 50.

Not in the plan: physics (runs beside the frame, most likely), outlines, screen effects and the flight screen (nothing measurable on the PC; a weak graphics chip may differ).

On the [roadmap](BETA-ROADMAP.md) as row 45. Back to [performance](../systems/performance.md)
