# Weather discovery rewards

FlightTest artwork for the [map achievements](../../ACHIEVEMENTS.md#discoveries-in-threemaps). Each retains its wearable title. Only a new unlock awards chest stock. Previously earned titles give album ownership directly.

| Title | Album prize | Chest |
| --- | --- | --- |
| Gerbil Snack | Snack Time pilot card | Paper |
| Frostfire | Frozen Flame stamp | Sticker |
| Eruption Survivor | Extra Crispy stamp | Sticker |
| Thin Ice | Cold Blooded pilot card and Ice Pick stamp | Sticker |
| Slush Maker | Brain Freeze stamp | Paper |
| Meteor Breaker | Space Rock stamp | Paper |
| Storm Chaser | Fire & Ice pilot card | Blue Ribbon |

## Art

The originals and cleared background plates are under `sources`. [Layer assembly](layer.cjs) uses [the menu dart](../../../../assets/ui/mainmenu/ready/plane.png) with its original folds and stars. Every instance uses the unmodified white dart and blue crayon stars. Foreground pieces restore the bite, paws, goggles, burn, smoke and stabbing ice. Each SVG includes the source pictures and named groups. The renderer checks that the other three stamp regions match the approved pixels.

Use the [Playmat tools](../../playmat/README.md). Run `node future/update-one/album/weather/layer.cjs` in the Update 1 checkout. The review PNGs and standalone layered SVGs go to the sibling Vault/WeatherRewards directory. Optional first argument chooses another review folder.

Run [pack.cjs](pack.cjs) next using the same tools. It combines the white-plane illustrations with standalone full-height backgrounds and packs the five scalloped stamps into a shared sheet. The mini profile mockups only illustrate placement. The in-game art leaves names, medals, titles, stamps, stats and controls to the UI. Use the [card checklist](../CARD-CHECKLIST.md) for production. Keep these review sheets out of the game and loading queue.

Run `python -B future/update-one/album/weather/verify.py` from this checkout. The [registered art check](verify.py) compares the source files with the [registry](../../assets/registry.json) and checks the saved ThreeMaps album against the seven approved Roblox references. No local Studio files are needed.
