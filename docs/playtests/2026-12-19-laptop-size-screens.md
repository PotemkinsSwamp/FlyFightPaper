# Every desk and match screen at a small laptop's size (1366 x 768)

**When:** 2026-12-19, afternoon. **Where:** First Fold, Studio's device simulator ("Average Windows"), five muted Plays
of Claude's. **What:** Alan's ask ("use the shorter end line, then do the 1366 x 768 screens").
[Every screen](../../.planning/laptop-size/every-screen.jpg), before and after:
[first five](../../.planning/laptop-size/fixed-1.jpg), [the rest](../../.planning/laptop-size/fixed-2.jpg).

The Hangar Tour's shorter end line is loaded and sits at full size on two lines, clear of Close.

## Real faults, at any size (fixed, seen fixed in Play)
1. **Customize broke when opened a second time** (Customize, Back, Customize), since the 3D showroom. Back threw the
   plane's picture away and the next visit stopped halfway: old cards under new ones, no stats, no Save. The picture is
   now put aside (`Hangar.luau`, `putAway`).
2. **The fold cam could stay for minutes.** React hides once used, the game still counted the mouse as on it, and kept
   holding the desk: the cards lay over the winners, the report card, the vote and the next match. "Tap to refold" always
   worked. A hidden button no longer counts, and the round's end closes the fold cam unless a buy or a menu is open
   (Alan's no-limit ruling of 2026-12-13 for buys is untouched).
3. **The zone strip of Airspace Control stayed up** behind the report card and the vote.
4. **The red count on Menu showed no number** (drawn under its own circle) and its top was cut off.
5. **The "Next round" banner covered the countdown**; its longest title crossed the paper's red line.
6. **A match tip lay under a Challenge or Bounty notice.** Tips wait while a notice is up (in the code; not seen again).

## What didn't fit (fixed, seen fixed)
- The Hangar's Back sat under Roblox's own top-left buttons, which never shrink: it drops on small screens only.
- Kill feed lines were 10 pixels: the slips grow into the room beside the match strip (less in Airspace, whose strip is wider).
- The level-up note's small line was 9 pixels: the note has a least size now.
- The vote cards' words lay on the painted tacks: wider cards, words under the tack.
- Pit stop's guns ran to the sheet's edge; Stay hung on the Leave note's edge; the map's "64 min" filled its label; the
  planner's long goals touched Swap; the desk's first line left one word alone ("Your plane is folded and waiting." now).

## Checks
1,049 rule tests pass (run before the banner title's last change, which is three lines of layout; that look was tried
live). The fit checker finds nothing on the flying screen, the planner or the pause menu.

## Not looked at at this size
The first visit, "What next?", "Pick one!", gifts, the gloat and voice notices, a missile lock, a plane with a booster, the
Range's own menu. Roblox's real top-left buttons don't show in Studio's pictures: placed from the size Roblox reports.

## Seen and left alone
- Pause in the Range still says "Your plane keeps flying and can be hit", which isn't so there.
- Long names are small on the team report cards (two cards share the screen).

Back to [playtests](README.md)
