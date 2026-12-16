# Ranks

## Update 1 vault

[Album goals and Titles](../playtests/2026-12-15-album-scroll.md) share a continuous scrolling layout. The Pilot Album picker is unchanged.

[Titles and bonus rewards](../playtests/2026-12-15-title-rewards.md) use the [lifetime achievement catalogue](../../future/update-one/ACHIEVEMENTS.md#bonus-rewards). Locked discovery names are visible in both places. Only the requirement stays behind a hint.

The [pilot journal](../decisions/2026-12-15-profile-journal.md) shows the next rank beside the equipped ID. The [pilot album](../decisions/2026-12-13-pilot-album.md) puts the earned rank on a custom card in the combined local FlightTests. The [whole mini profile](../decisions/2026-12-15-whole-profile.md) uses the equipped theme from the pin through the stats, with [Play checks](../playtests/2026-12-15-whole-profile.md). Changing the design leaves progression alone. For every new card follow the [full-height artwork checklist](../../future/update-one/album/CARD-CHECKLIST.md). See the [Studio checks](../playtests/2026-12-15-card-sheets.md) for account isolation.

## What the player sees
A small cut-paper badge before every pilot's name, wherever a name shows (Alan 2026-11-30: "the ranks need to be
everywhere there is a name"): over the planes, the kill feed, the report card rows and its "Top of the class" note,
the round-winner banner, the winners' name plates, the "Folded by X's" card and your eraser's lock strip. Ten ranks, one per five levels: Creased (levels 1-4), Folded, Dart, Glider, Swift, Hawk,
Falcon, Eagle, Thunderbird, Phoenix (45-50). Each prestige adds a gold star along the badge's foot. Your own badge
sits after "Level 12" on the main menu's stats card and the report card; the report card's last line says
"Next rank: Glider in 3 levels". Every fifth level the level-up note says "RANK UP!" with the new badge. Bots wear a
rank from their skill. Roblox's chat can't show pictures, so a chat line starts with the rank as a coloured word:
"[Dart] itsfinn: gg", the word in its badge's main colour.

## Where it stands (2026-12-01)
Built and checked in a muted Studio Play at PC size (822 tests pass): name tags, kill feed (badges, prestige stars,
"you" lines), report card rows, its note and next-rank line, winners' plates, the stats card. Alan's playtest
2026-12-01, everything incl. the Folded-by card and the lock strip: "all of that is fine. it looks good". Not yet
seen: phone sizes. All ten badges uploaded (Swift and Hawk with a 7-point
star). Rank words in Roblox's chat built 2026-11-30; Alan saw them in Play: "looks like its good". Roblox will make
its platform-integrated chat compulsory in May 2027, and that drops custom chat prefixes, so the chat words stop
then (the badges elsewhere are unaffected). Alan's first look (2026-11-30, [playtest](../playtests/2026-11-30-ranks-first-look.md)): the "RANK UP!" note drew see-through in a match; fixed (a plain frame, no grey shade); Alan 2026-12-01: "both are good now". **Dev: rank up** (F8, Studio) shows each rank's note without saving anything. The ruling, the badge look and why:
[ranks decision](../decisions/2026-11-30-ranks-by-level.md).

## Rules
- Rank = level // 5 + 1, capped at 10. Prestige never changes the rank, only the stars (up to 10, squeezed closer
  past three).
- Bots (Alan 2026-11-30, "spread, like real players"): rookies levels 1-14, veterans 10-34, aces 30-50, and one ace in
  four has 1-2 prestige stars. Seeded by the bot's identity, so a bot keeps its rank all match.
- A player's rank is read live from their Level and Prestige attributes (ProfileRuntime); the report card and kill
  feed use the flight record's rank, taken when the round starts.
- Your own kill-feed lines say "you" with no badge.

## Code
| File | What it does |
|---|---|
| `src/shared/Ranks.luau` | Names, rank from level, next rank, bot levels, the badge picture with prestige stars |
| `src/first/UIAssets.luau` (`ranks`) | The ten badge pictures in order (sources and upload records in `assets/ui/ranks/`) |
| `src/server/FlightService.luau` | Bots' levels at `add` (`Ranks.pilot` reads any pilot's), the badge in the `PilotName` billboard |
| `src/server/RoundRuntime.luau` | Refreshes the name-tag badge each life; adds `level`/`prestige` to the roster and results rows |
| `src/server/CombatService.luau` | Death events carry both pilots' ranks for the kill feed |
| `src/client/Bootstrap.client.luau` | Rank words in Roblox's chat (`TextChatService.OnIncomingMessage`); colours are `Ranks.COLOURS` |
| `src/client/NameLine.luau` | Draws a line that names pilots as words and badges (measured, shrinks to fit) |
| `src/client/CombatEffects.luau` | Kill-feed lines through NameLine (slips 530 wide in `FlightHUD`) |
| `src/client/FlightHUD.luau`, `src/client/FoldOffer.luau` | The lock strip's target and the "Folded by X's" card (the server sends `LockLevel`) |
| `src/client/RoundEnd.luau`, `src/client/LevelBar.luau` | Report card rows, its note and the winner banner; your badge after "Level N"; the next-rank line |
| `src/client/WinnersCutscene.luau` | The badge before each winner's name on the plates |
| `src/client/UnlockMoment.luau` | "RANK UP!" level-up note |
| `tests/unit/Ranks.spec.luau` | Rank per level, next rank, bot spans, stars |
| `future/update-one/PilotCollection.luau` | Starter, achievement and pass ownership, source rectangles, trial selection validation and page boundaries. |
| `future/update-one/ProfileView.luau` | The [FlightTest flight log](../../future/update-one/README.md#flight-log) compares Season and Lifetime alongside the pilot card. |
| `future/update-one/PassTitles.luau` | Permanent title lookup and title art for the pass, cards and aircraft. Serve the album folder locally and open the [sheet builder](../../future/update-one/album/Milestones.html) to pack the five PNGs in its titles folder into [trial art](../../future/update-one/album/Milestones.png). Refresh Studio with album_cache.ps1. |
| `future/update-one/PilotCard.luau` | Compose rank, name, optional title, backing and stamp. The [integrated ID](../../future/update-one/README.md#pilot-album) and public card sample different regions of the same sheet. |
| `future/update-one/PilotAlbum.luau` | Profile entry, browsing, preview, remove and equip for cards, stamps and titles on the temporary account. |
| `future/update-one/FlightProgress.luau` and `future/update-one/FlightEconomy.luau` | Supply the actual owned titles and check requests before the existing server equip operation. |
| `future/update-one/PilotScenes.luau` | Render the selected aircraft and the player avatar in the two interactive WorldModels. |
| `future/update-one/flight_album.py` and `future/update-one/album_cache.ps1` | Validate the catalogue and both views from the [sheet packer](../../future/update-one/album/CardSheets.html) before local place integration or texture installation. |
| `future/update-one/AlbumRoutes.luau` | Server flight path checks for the pond, vent discoveries and hanging planets in the two local maps. |
| `future/update-one/AlbumChecks.luau` | Server checks on disposable memory records, excluded from the export. |

## Tuning numbers
Bot level spans and the ace star share are in `Ranks.luau` (`BOT_LEVELS`, `botLevel`).

## Related
[Economy and shop](economy-and-shop.md) (levels and prestige) · [Bots](bots.md) · [Menus and HUD](menus-and-hud.md)
