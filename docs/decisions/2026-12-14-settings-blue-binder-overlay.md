# Settings: the blue binder, as an overlay (2026-12-14)

## What Alan decided
- Of three concepts built only from existing art (A ring planner, B blue binder, C cork board;
  `.planning/settings-redo/`), he picked **B, the blue binder**.
- "It needs to be an overlay, like the reward menu is, like the mission menu is": what shows behind Settings is the
  screen it was opened from, dimmed, not a background picture of its own. "If you click the settings while you're in
  the Hangar, you'll see the Hangar."

- After his own Play run of the build: "this new setting menu works great" (approved). He saw one fault: on a PC
  the Boost key's plate showed "Boost", not Shift, until he clicked it and pressed Shift. Found and fixed the same day:
  on a touch screen every text gets phone words ("Shift" becomes "BOOST"), and nothing turned them back when the mouse
  took over again (Studio's Device Simulator was on a phone); now they turn back ([menus and HUD](../systems/menus-and-hud.md)).

## Why
The binder reads as a real object at a glance and looks nothing like the lined-paper booklet he rejected; an overlay
keeps the player where they were.

## Calls I made (to review)
- In a match, Settings shows over the live game; the pause clipboard steps aside while it is open, and X goes back to
  the clipboard (and to the Hangar under it, when the pause menu was opened over the Hangar).
- Four sections, one at a time on every screen (PC too), so every setting fits a phone at a readable size.
- The "blue" sticker still gives the light-blue crosshair the game has always drawn; the preview shows it as it is.

## Affects
[menus and HUD](../systems/menus-and-hud.md) (Settings), `src/client/SettingsScreen.luau`, `src/client/MenuController.luau`.

Back to [decisions](README.md)
