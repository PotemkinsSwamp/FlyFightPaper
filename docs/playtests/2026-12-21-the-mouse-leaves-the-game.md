# 2026-12-21: "it does not lock your mouse to the game while you're flying"

Alan, two monitors, playing in a window: "if I lean too far to the left, my mouse will go off of the screen, and then I
won't be playing. Or if it's in window mode, if I move down, it'll hit the taskbar and it'll take me out of the game ...
that's a huge issue." The third report (2026-12-16, 2026-12-18). On the 16th Claude measured that our code never lets go and
blamed Studio or Roblox. **That was wrong:** it read the setting, not what Windows did.

## What was found (`tools/mouse_watch.ps1`: where the pointer is, whether Windows holds it, which program is in front)
- **When the lock is newly set in the front window it is airtight:** Windows keeps the pointer in a box one pixel wide.
- **When another window comes to the front, even for a moment, Windows lets go.** Back in the game our setting still said
  "locked", so Roblox did not take the mouse again: it stayed loose until the next takeoff (8 s in the test).
- **The mouse was free during the launch and takeoff, and from the moment of a fold**, while a pilot is still aiming and
  clicking. A click outside then takes the focus away, which starts the fault above.

## What was changed (live since version 2370, 2026-12-21, 02:03)
- Held from the press on LAUNCH until one second after a fold. Free at the desk, on the scoreboard, in menus and for the
  fold cam's cards.
- Taken anew a quarter second after the window comes back to the front, and whenever a held pointer moves
  (`FlightRules.slipped`; at most five times a flight).
- **Tried by Alan the same night, in Studio: "Looks good to me."** The watcher ran beside it: 53 seconds of flying with the
  mouse held, and it never left the window.
- Alt+Tab still leaves the game, as it should.

## Again the same night, 03:30, in Studio
"My mouse kept slipping off of the game again [...] Is there not a native Roblox setting that locks it?" The fix was in and
unchanged. Studio's own log of that match shows three clicks outside the game: one in another program (03:30:52, before a launch), two in
Studio's own panels (03:31:13 and 03:31:47; the second as Codex's Studio opened its place in front). Two gaps were left:
- **Free on purpose, with nothing round it:** the desk, the scoreboard, menus and the fold cam. Roblox has no setting that keeps a
  free pointer in the window; its three are free, held in the middle and held where it is (docs read 2026-12-21).
- **In flight Windows can drop the hold without a word to the game,** and after five slips the game stopped trying.

Changed (built, not published, waiting for his try):
- **A fence** (`MouseFence`): in a match or a lesson a free pointer about to leave is held at the edge until it comes back in; one that is
  out already is pulled to the middle. Free at the main menu, while Roblox's own menu (Esc) is open, and after Alt+Tab.
- **In flight** the hold is taken anew every 1.5 s, in a frame when the mouse is still, and a slip is caught however often it happens.
- Seen in Play with the game's test pointer and in `mouse_watch.ps1` (behind another window the game never touches the mouse); the
  real mouse needs him. Studio's Output says `[Mouse] ...` at every slip until he says it stays; then those two prints go.

Back to [playtests](README.md)
