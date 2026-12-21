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

Changed (built, not published; **his try the same night: it still slips**, next section):
- **A fence** (`MouseFence`): in a match or a lesson a free pointer about to leave is held at the edge until it comes back in; one that is
  out already is pulled to the middle. Free at the main menu, while Roblox's own menu (Esc) is open, and after Alt+Tab.
- **In flight** a slip is tried again however often it happens. (Also built and taken out again: a hold renewed every 1.5 s. In Studio
  the pointer then sat loose for 0.7 to 1.4 s after many renewals, long enough to leave.)
- Seen in Play with the game's test pointer and in `mouse_watch.ps1` (behind another window the game never touches the mouse); the
  real mouse needs him. Studio's Output says `[Mouse] ...` at every slip until he says it stays; then those two prints go.

## 03:44 to 03:56: ours in Studio, Wings Fight, ours live, with the pointer recorded
Alan: "It still didn't work [...] maybe we should look at how Wingspy does it [Wings Fight] [...] We shouldn't be allowing the blue circle to
travel as far as it does. So maybe we should just [...] lock the cursor movement in a dome, at least it can't reach the edge." Then, after our
live game: "it definitely still happens, even not in Studio. So I think we might need to make ours more like" theirs; he doubts that
never freeing the mouse is their secret. The recording (`tools/mouse_watch.ps1`; he was told only after it started, so next time ask
first) is `.planning/mouse/2026-12-21-0342-three-games.csv`, on this PC only. Measured:

| | Ours live (2370, first fix) | Wings Fight |
|---|---|---|
| Windows' hold lost in the middle of a flight | once in 171 s of holding, for 7.7 s | three times in 40 s of holding, for 13.8, 12.5 and 8.9 s |
| Hand speed while loose | about 1,010 pixels a second | 130 to 310 |
| Where the loose pointer went | every edge, the taskbar, the second screen | stayed inside the window |
| After a fold | free: on the second screen 0.7 s later, twice | free too; Space flies again |

- **Wings Fight loses the hold as well, more than we do.** Its pilot never notices: the pointer, hidden, wanders a little near the middle
  and the plane goes on steering. So their way of holding the mouse is not the answer.
- **The difference measured is how far the hand moves.** In ours a loose pointer crosses the screen in two or three seconds. That fits
  Alan's idea: less mouse travel for the same turn, and an aim that cannot run far. One slip in ours, so a strong hint, not proof (he was
  also looking for the edge by then).
- **No other window came to the front and no button was pressed** when our hold went. What makes Windows drop it is not known.
- **Our slip check never fired** in the 7.7 s: the game does not see a loose pointer in flight (`FlightRules.slipped` compares
  `GetMouseLocation`, which seems to go on saying "the middle").
- Two of the three escapes in our live game were after a fold, where the mouse is free: the fence (built, not published) is for those.
- How theirs aims: crosshair always in the middle, the camera looks where the mouse points, the plane catches up. Ours: 0.12 degrees a
  pixel (`flight.aim_degrees_per_pixel`), the camera follows the aim a moment later (`ChaseCamera` `ROTATION_RESPONSE` 16), so the
  blue circle runs out from the middle on a quick move. It is drawn by the game; it is not the pointer.

## 04:15 to 04:30: the slip reproduced on purpose, and what stops it (built, not published; Alan has not flown it yet)
With Alan's yes Claude drove his real mouse in Studio Play for a few minutes and made Windows let go on purpose (`ClipCursor(NULL)`
from another program; `mouse_event` for the hand). It behaves exactly as in the 03:52 recording:
- **The plane goes on steering, and Roblox reports the middle everywhere** (`GetMouseLocation`, `Mouse.X`, `InputObject.Position`).
  So the game cannot see a slip; a loose pointer does harm only when it is outside the window at a click.
- **The hold comes back whenever `MouseBehavior` changes** (about 0.03 s), never by setting the same value again. One frame of
  `LockCurrentPosition` does it with no gap; one frame of `Default` (what was tried before) left 16 ms free.
- **Each change costs two frames of hand movement** that Roblox reports as zero: four a renewal, always the same ones (1, 2, 5, 6).

Built: the hold is renewed when the hand has travelled a quarter of the screen's shorter side since the last time, or rests
(`FlightRules.renewsHold`), and the four blind frames are filled in from the hand's speed (`blindFrame`). With Windows made to let go every
0.2 to 0.3 s in flight, the pointer got at most 146 to 189 pixels from the middle at 400 to 1,000 pixels a second, 388 at 2,500 (the
edge is 508 down, 1,091 left); a 180-degree sweep came out at 183. The old check (`slipped`) never fired and is gone. Why Windows lets go is still unknown.
The aim changed the same night: [decision](../decisions/2026-12-21-the-mouse-aim-turns-the-camera.md).

Back to [playtests](README.md)
