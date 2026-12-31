# Ranks

## What the player sees
A small cut-paper badge before every pilot's name, wherever a name shows (Alan 2026-11-30: "the ranks need to be
everywhere there is a name"): over the planes, the kill feed, the report card rows and its "Top of the class" note,
the round-winner banner, the winners' name plates, the "Folded by X's" card and your eraser's lock strip. Ten ranks by [Rank Points](duels.md#rank-points), 100 points each: Creased, Folded, Dart, Glider, Swift, Hawk,
Falcon, Eagle, Thunderbird, Phoenix. Each prestige adds a gold star along the badge's foot. Your own badge
sits after "Level 12" on the main menu's stats card and the report card; the report card's last line says
"40 points to Glider". Bots wear a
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
- The badge shows the best rank of the season (`Rank`, set by ProfileRuntime); by level until 2026-12-31. Prestige never changes the rank, only the stars (up to 10, squeezed closer
  past three).
- The best rank a player ever reached over all seasons is saved ([Rank Points](duels.md#rank-points)); nothing shows it yet.
- A bot's rank by its skill: rookie 1-2, regular 2-4, veteran 4-6, ace 6-8 (`Ranks.botRank`). Their levels (Alan 2026-11-30, "spread, like real players"): rookies levels 1-14, veterans 10-34, aces 30-50, and one ace in
  four has 1-2 prestige stars. Seeded by the bot's identity, so a bot keeps its rank all match.
- A player's rank is read live from their Rank and Prestige attributes (ProfileRuntime); the report card and kill
  feed use the flight record's rank, taken when the round starts.
- Your own kill-feed lines say "you" with no badge.

## Code
| File | What it does |
|---|---|
| `src/shared/Ranks.luau` | Names, bot ranks and levels, the badge picture with prestige stars |
| `src/first/UIAssets.luau` (`ranks`) | The ten badge pictures in order (sources and upload records in `assets/ui/ranks/`) |
| `src/server/FlightService.luau` | Bots' levels at `add` (`Ranks.pilot` reads any pilot's), the badge in the `PilotName` billboard |
| `src/server/RoundRuntime.luau` | Refreshes the name-tag badge each life; adds `level`/`prestige` to the roster and results rows |
| `src/server/CombatService.luau` | Death events carry both pilots' ranks for the kill feed |
| `src/client/Bootstrap.client.luau` | Rank words in Roblox's chat (`TextChatService.OnIncomingMessage`); colours are `Ranks.COLOURS` |
| `src/client/NameLine.luau` | Draws a line that names pilots as words and badges (measured, shrinks to fit) |
| `src/client/CombatEffects.luau` | Kill-feed lines through NameLine (slips 530 wide in `FlightHUD`) |
| `src/client/FlightHUD.luau` | The lock strip's target (the server sends `LockRank`) |
| `src/client/RoundEnd.luau`, `src/client/LevelBar.luau` | Report card rows, its note and the winner banner; your badge after "Level N"; the next-rank line |
| `src/client/WinnersCutscene.luau` | The badge before each winner's name on the plates |
| `src/client/UnlockMoment.luau` | The level-up note |
| `tests/unit/Ranks.spec.luau` | Names, bot spans, stars |

## Tuning numbers
Bot level spans and the ace star share are in `Ranks.luau` (`BOT_LEVELS`, `botLevel`).

## Related
[Economy and shop](economy-and-shop.md) (levels and prestige) · [Bots](bots.md) · [Menus and HUD](menus-and-hud.md)
