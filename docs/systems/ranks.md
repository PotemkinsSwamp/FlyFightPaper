# Ranks

## What the player sees
A small cut-paper badge before every pilot's name: over the planes, in the kill feed, on the report card rows and on
the winners' name plates. Ten ranks, one per five levels: Creased (levels 1-4), Folded, Dart, Glider, Swift, Hawk,
Falcon, Eagle, Thunderbird, Phoenix (45-50). Each prestige adds a gold star along the badge's foot. Your own badge
sits after "Level 12" on the main menu's stats card and the report card; the report card's last line says
"Next rank: Glider in 3 levels". Every fifth level the level-up note says "RANK UP!" with the new badge. Bots wear a
rank from their skill.

## Where it stands (2026-11-30)
Built, not yet played: Swift and Hawk redrawn with a 7-point star and all ten badges uploaded; the code below is in,
waiting on a Play check (PC and phone) and Alan's look. The ruling, the badge look and why:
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
| `src/server/FlightService.luau` | Bots' levels at `add`, `rank(p)`, the badge in the `PilotName` billboard |
| `src/server/RoundRuntime.luau` | Refreshes the name-tag badge each life; adds `level`/`prestige` to the roster and results rows |
| `src/server/CombatService.luau` | Death events carry both pilots' ranks for the kill feed |
| `src/client/CombatEffects.luau` | Kill-feed lines as words and badges in a row (slips 530 wide in `FlightHUD`) |
| `src/client/RoundEnd.luau`, `src/client/LevelBar.luau` | Report card rows; your badge after "Level N"; the next-rank line |
| `src/client/WinnersCutscene.luau` | The badge before each winner's name on the plates |
| `src/client/UnlockMoment.luau` | "RANK UP!" level-up note |
| `tests/unit/Ranks.spec.luau` | Rank per level, next rank, bot spans, stars |

## Tuning numbers
Bot level spans and the ace star share are in `Ranks.luau` (`BOT_LEVELS`, `botLevel`).

## Related
[Economy and shop](economy-and-shop.md) (levels and prestige) · [Bots](bots.md) · [Menus and HUD](menus-and-hud.md)
