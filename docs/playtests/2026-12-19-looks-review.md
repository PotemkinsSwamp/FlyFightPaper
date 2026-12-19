# Looks and menu navigation | December 19, 2026

## Reproduction

In the existing muted ThreeMaps trial, click Hangar, Customize and Looks. Return to the showroom, open Customize again and switch from a part to Looks. The old viewport was destroyed along with its binder while the page still referenced it. The next attempt to reuse it interrupted the redraw, leaving parts, currency and Looks together. Opening directly on a fresh skin page did not catch it.

## Checks

- Desktop at 2177 by 871 and Studio's landscape iPhone 16 simulator. Used the actual buttons from the main menu, repeated the showroom trip and opened the hangar from pause. The check in the Update 1 vault at future/update-one/looks/NavigationChecks.luau asserts one loaded viewport on each tab, no stale body cards, correct preview layers, and working exits from the pass and profile.
- Checked Skins, Trails, Fold Effects, Replay, the empty owned filter, alternate part tabs, Gear and the showroom. The photo, outline, classroom background, live model and price now have an explicit order. Skin and trail text refers to the selected plane.
- Reviewed the pass and Bear Hug preview, profile, album, titles, stamps, level rewards, Prestige, achievements and album goals. On phone, Back on both the pass and profile originally hit Roblox's own controls. Both worked after moving them.
- Checked the shop, emotes, missions, reward map, chest shelf, settings, training board, desk, standings and flight displays. Keep Studio controls off the invitation, hangar and Fire buttons. Snow Day's outdoor camera particles should stay out of the enclosed showroom.

## Limits

The phone check uses Studio's touch simulation. No real purchase, account change, social invitation or cloud publish. This is coverage of the main screens and return paths, not every item, error message or device.
