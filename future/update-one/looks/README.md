# Looks in ThreeMaps

Run [the button checks](NavigationChecks.luau) in a fresh ThreeMaps client from the main menu at desktop size and in the iPhone 16 landscape simulator. Exit to the showroom between visits. Directly opening the Looks page misses the old preview lifetime bug. Check against real screenshots as well. The camera background, photo frame, preview and price button use explicit drawing order because a tab can reuse a different set of widgets on every visit.

Open Hangar > Customize > Looks. The right page holds three independent collections. Drag the left plane on Skins and Trails. Fold Effects plays the selected effect on your equipped skin. Replay is local, including on a locked preview. Equipping a fold applies it when you fold another plane or crash on your own.

[Book.luau](Book.luau) checks for a locked Secret before consulting the [Looks card art](#card-art). Other skins and trails still use ChestOpening. See the [design plan](../../../docs/decisions/2026-12-18-looks.md).

[install.py](install.py) runs after the fold factories in the [FlightTest builder](../flight_test.py). [FoldPreview.luau](FoldPreview.luau) shares those factories inside one local viewport. It skips arena collisions, sound, shake and live slots. Only the selected fold starts. Replay clears the pose. Closing releases its props. Classic uses the same paper cubes with a short binder tumble. The Mint preview uses the [same local assets](../fold-effects/README.md#mint-condition) as the actual effect.

[WearFold.luau](WearFold.luau) accepts a choice from the menu or a grounded desk only on the offline mock account. The server validates ownership and rechecks desk state on queued writes. [FlightPass.luau](../FlightPass.luau) maps effects to permanent skin IDs. The binder, saved choice and match use the same check. Only the selected effect needs a saved ID. Run [SignatureChecks](SignatureChecks.luau) on disposable records after a bundle change. Keep this out of First Fold. [Studio checks](../../../docs/playtests/2026-12-18-looks.md).

## Left photograph

The three collections share the [Flight Lab window](../FlightLabWindow.jpg) with [the pass](../PassPreview.luau). Keep it behind the viewport and keep the trail version named TrailPaper for cloak refraction. The registered crop is 1023 by 409. A changed asset needs new refraction bounds. Hangar widgets reuse the picture across redraws.

For skins, [the installer](install.py) fits each visible part after the replacement model loads. Each corner turns in a circle. Fit the outermost projected edges of those circles to the lens and balance the required height above and below the center. Recompute when the player tips the plane. A simple spin keeps its lens distance.

## Card art

The [Event Horizon sheet](../event-horizon/README.md#looks-prints) supplies the wing close-up, the four Gravity Well worlds and the Singularity implosion. The three live previews stay on the left.

The [Checkmate sheet](../checkmate/README.md#looks-prints) supplies Checkmate, Captured Pieces and Royal Stamp. Use close details of the skin's material and emblems for skin prints. Fold prints are illustrated action scenes. The animated model belongs on the left page.

[Seventeen skin illustrations](SkinPrints.png) replace the old texture crops in Looks only. The [first sheet](art/shark-to-dragon.png), [second sheet](art/bee-to-ufo.png) and [third sheet](art/crystal-to-plush.png) are the editable inputs. The approved Cursed Plush cell is the bottom right on the third sheet. The heart variant is excluded from the Roblox file. [Art decision](../../../docs/decisions/2026-12-18-looks.md#december-20-skin-prints) and [phone and desktop results](../../../docs/playtests/2026-12-18-looks-prints.md#december-20-skin-prints).

Keep the cell order in [prints.json](prints.json). SkinPrints uses three columns and six rows at 340 by 170 spacing, starting at (2, 3). Each print is 336 by 168. Older sheets retain their own spacing. The [installer](install.py) uses the new cells in both fresh builds and saved ThreeMaps. Keep the approved original LookPrints sheet intact for other cards. The mystery check runs before the lookup.

The [Shredder sheet](../paper-shredder/README.md#looks-images) adds a skin, a trail and a twelfth fold scene. The original Roblox sheets contain [11 fold scenes](FoldPrints.png) and [eight skin and trail prints](LookPrints.png). The latter originally covered Playmat, Wind-Up Rex, Cursed Plush and Noob Blade with their matching trails. SkinPrints supersedes the last three skin cells in Looks. Names and ownership are live. The art changes the right page in ThreeMaps only. No ownership, reward, shop or chest changes.

- [Prints](prints.json) gives the ordered cells and source rectangles. Skins use actual paint, including a quarter turn of Noob Blade. [Pack](pack.cjs) applies the catalog's original wide fibre and crease layers. Each 336 by 168 print sits two pixels inside a 340 by 172 cell.
- [Foregrounds](foregrounds.cjs) composes the existing star-marked plane, jester hat, nose, actual stamp and steel links over the [package and portal sheet](art/backgrounds.png) and [empty toy, crystals and beam](art/flight-layers.png). Jack's plane, hat and nose move together over the end of the coil. Crystallized uses only the blank purple grain from the original background. Place the [crystal cutouts](art/crystals.png) behind the dart and over its creases, with translucent facets on the near wing. Clip the burst to its own page before packing. MooFO places the dart between the beam rings. The other source sheets are [toys](art/paper-toys.png), [bursts](art/bursts.png) and [trails](art/trails.png). [Prompts](art/prompts.txt) are retained for provenance. Unused panels are drafts.
- Use the [Playmat Node dependencies](../playmat/README.md). From the repository root set NODE_PATH to the absolute path of ../Vault/PlaymatTools/node_modules and run `node future/update-one/looks/pack.cjs`. Rebuilding twice should give the same files. For a changed draft only, while ThreeMaps is open run [cache.ps1](cache.ps1). Recompose ThreeMaps after a sheet edit. A changed sheet uses a local path with its new fingerprint until approved.
- On approval, register the sheets through the [vault workflow](../assets/README.md), then rebuild. [Install](install.py) picks the approved ID when the sheet matches the registry. Repeat the [binder checks](../../../docs/playtests/2026-12-18-looks-prints.md) in a clean client. Do not release local paths.
