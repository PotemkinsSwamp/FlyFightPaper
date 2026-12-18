# Looks in ThreeMaps

Open Hangar > Customize > Looks. The right page holds three independent collections. Drag the left plane on Skins and Trails. Fold Effects plays the selected effect on your equipped skin. Replay is local, including on a locked preview. Equipping a fold applies it when you fold another plane or crash on your own.

[Book.luau](Book.luau) reads the same card cells as ChestOpening, with substitutes for the two empty Secret cells. Fold cards temporarily reuse the menu plane, Loose Threads, Cherry Petals, Beam Rings, Pixel Burst, Shard Dust and Dragon Embers prints, paper cutouts and Mint stamp. The [design plan](../../../docs/decisions/2026-12-18-looks.md) covers future art.

[install.py](install.py) runs after the fold factories in the [FlightTest builder](../flight_test.py). [FoldPreview.luau](FoldPreview.luau) shares those factories inside one local viewport. It skips arena collisions, sound, shake and live slots. Only the selected fold starts. Replay clears the pose. Closing releases its props. Classic uses the same paper cubes with a short binder tumble. The Mint preview uses the [same local assets](../fold-effects/README.md#mint-condition) as the actual effect.

[WearFold.luau](WearFold.luau) accepts a choice from the menu or a grounded desk only on the offline mock account. The server validates ownership and rechecks desk state on queued writes. Mint, Blossom Break, Pixel Panic, MooFO, Crystallized, Soul Snare, Oof! and Dragonfire are session choices for the unlocked developer account only. Keep this out of First Fold. [Studio checks](../../../docs/playtests/2026-12-18-looks.md).
