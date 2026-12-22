# What Roblox gave us for free, and Steam doesn't

Alan, 2026-12-16: "the thing that's bothering me is things that don't translate ... these are the kind of problems I was
telling you about that we need to locate." This page says how each one stands in the Steam game today. What each could
become, with costs and rules, is in the [Steam plan](STEAM-PLAN.md). Found by going through every Roblox service and
call in the game's code (Update 1 included) on 2026-12-16.

## Needs a design from Alan

| On Roblox | In the Steam game today | What has to be decided |
|---|---|---|
| **You.** Your own avatar sits at your desk, throws the plane, reacts, stands on the winners' stand, is in your photo | One block body that the player dresses (skin, face, hair, hat, top, bottom, shoes, extras, colours) on a dressing screen behind the photo on the main menu. It breathes, fidgets, draws, cheers and slumps as on Roblox; each bot wears its own mix | Decided 2026-12-16: [one block body, dressed by the player](../decisions/2026-12-16-steam-block-characters.md). In the game since 2026-12-17. Left: a lawyer's look before Steam |
| **Other people.** Players fill the room, friends join, invites pay a chest, a friend gives +10% Paper | You and eleven bots. Rooms online, squads (with the +10%), a Friends page and bots only in empty seats are built, and tried on one PC only ([the steps](STEAM-ONLINE-PLAN.md#the-steps)) | The Steam and Epic accounts, and a rented machine at launch |
| **Talking.** Roblox's chat, and voice chat since 2026-12-16 | Voice is built (2026-12-20, [how](STEAM-ONLINE-PLAN.md#voice)); no text chat | Text last, if at all |
| **Things for Robux.** 14 emotes, looks, the pass's Premium row, doubling a match, saving a streak | "Not out yet" | What is sold for real money, and at what price |
| **Noob Blade**, its ten guns and trail, its Oof! fold effect, the time capsule | Left out: they are made of Roblox's own old toys | Leave the gap, or a Steam skin in its place |
| **Music and library sounds** | Our own stand-ins | Alan's ears on the sounds; real songs |
| **Reasons to come back.** Phone notes, the group chest, badges | None of the three. Update 1's own awards work | Steam achievements; a reward for following the game |

## Needs building, no design

| On Roblox | In the Steam game today |
|---|---|
| Your name, and everyone's | Always "Pilot"; the bots have their names. The Steam name comes with Steam's own kit |
| Saving on Roblox's servers | At home a file on this PC, which can be changed by hand. Our own bank for saves is [built](STEAM-ONLINE-PLAN.md#saving) and waits for the rented machine |
| Names checked for bad words | Not checked: harmless alone, needed with other players |
| Roblox's own menu: report, mute, block | Mute and [report](../decisions/2026-12-20-steam-report-a-player.md) are built (2026-12-20); no block |
| Who may not buy random chests, by age and country | Everyone counts as allowed: must be right before anything costs money |
| Rooms for your level, moving between servers | One match on your own PC |
| Roblox's numbers: who plays, for how long, what sells | Counted in our own bank since 2026-12-20 ([Steam plan](STEAM-PLAN.md)); a privacy note is needed before release |
| The list of the best pilots on the chalkboard | Our own bank keeps it (2026-12-21): the hundred best of all who play with their saves in the bank, faces included. Without the bank the board shows only your own row |
| The Feedback page | Written words go to our own bank, one a minute and ten a day as on Roblox (2026-12-21). Without the bank it says it couldn't send |
| "Play one beginner match first?", asked of a new player who joins a friend | Never asked: our rooms and squads put beginners together in another way |
| Numbers changed from afar without a new version (Roblox's Configs) | None: the numbers in the game are the numbers |
| Players' languages | Spanish, Portuguese (Brazil), Simplified Chinese and Russian ([Steam plan](STEAM-PLAN.md), Languages row) |
| Controllers | Planned ([controller plan](STEAM-CONTROLLER.md)), not built |
| Roblox's frame limit (up to 240) | Done 2026-12-17: Settings, Screen: 30, 60 or as many as the screen shows. Beside it: full screen, three graphics levels; the window can be dragged to any size |

## Already put right
Roblox's tricks in the maps: painted fog sheets, snow that changed in one step, dark lines round blocks, lamps and
shadows painted on ([ruling](../decisions/2026-12-15-steam-maps-and-models-before-menus.md)).

## Different on purpose
- **The hangar's clipboard** only shows the plane's stats; on Roblox it also opens the Pit stop sheet (Alan, 2026-12-22).
- **The boost** (2026-12-22): the wider view in a tenth of a second instead of over half a second, and a warp at the picture's edges that
  fades. Roblox has neither.
- **Streaks behind shots** grow from the gun, and the skins with shots of their own have one in their colours; on Roblox they start where the
  shot is first drawn, and those skins have only sparks.
- **The nose follows the cursor closer** ([ruling](../decisions/2026-12-19-steam-nose-follows-closer.md); "the aim's fine right now", 2026-12-22).

## Related
- [Steam plan](STEAM-PLAN.md): the player at the desk is its section 5.
- [Room liveliness](../decisions/2026-12-08-room-liveliness.md): what the seated kids do.
