# Settings redo: a new concept built from the art we already have (2026-12-14)

## What Alan decided
After seeing the phone Settings "booklet" (three pages of the background's lined paper with tabs,
`.planning/phone-screens/3-settings-iphone.jpg`):
- **It fails the design check.** "An extended notebook paper. It's not even a note. It's not even a freaking book."
- **Redo the whole Settings screen** (not just the phone layout): a new concept picture first, then build it.
- **Only existing assets.** No new pictures made or uploaded: "we have enough assets to where we don't need to be creating
  and uploading new ones unless it's like something new, which will probably come in later updates." It just has to
  look new.
- **Not ready to move on yet:** the Settings redo comes before the phone aim guide and the two before-beta fixes.
- He saved the place himself with the four Creator Store models removed.

## His two questions, answered from the code
- **Graphics quality** (`Options.luau`): Low turns off the shadows, the glow and sun rays and the room's haze, and
  halves the paper bits from hits and shots (`CombatEffects`, `FireShot`); Medium keeps shadows, drops glow and sun
  rays; High has all. The match look (`RoomLook`) leaves those switches alone. It cannot move Roblox's own graphics
  slider. Not watched in Play this session.
- **Reduced shake** (`ChaseCamera`, `LaunchThrow`, `ChestOpening`, `PickOne`): turns off the camera shake from hits and
  near misses and the launch throw's shake, and quiets the chest and prize-wheel shakes.

## Why
The booklet was shown without the design-theory checklist or a reviewer; a screen named after an object must read as
that object. New uploads add loading time.

## Affects
[menus and HUD](../systems/menus-and-hud.md) (Settings), `src/client/SettingsScreen.luau`.

Back to [decisions](README.md)
