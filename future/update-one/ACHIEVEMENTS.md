# Pilot achievements

## Where it stands

First playable pass in the [combined FlightTest](README.md). Find Achievements under My profile on the main menu or the in-match clipboard. The four tabs have three goals each. The counter shows earned titles. Green tabs have new rewards. Open the board to jump to the first unseen group.

Earn a title automatically, then choose Wear title. It appears under the pilot name on the plane. A new choice replaces the previous one. Remove title clears the display only. No combat, Paper or XP bonus. All titles and counts survive a Prestige. Stopping Play clears the temporary profile. Everything mode is for equipment previews. Use the level account here.

## Trial rules

- Flying counts successful transitions into flight and completed landings in a match. Repeated taps, Range practice and unfreezing at results do not count as launches.
- Matches counts finished matches, wins and folds in settled stats. Test match payout grants currency and XP only.
- Collecting counts opened chests, including duplicates, and claimed map stops. Receiving chest stock alone does not count.
- Milestones counts actual daily gifts, claimed missions and completed Prestige resets. Opening a screen, changing a mission or watching the ceremony preview does not qualify.

## Code

Run NavigationChecks.luau through the Studio client connection on a fresh combined main menu. It uses Roblox virtual input to press the buttons and verify their destinations. Start desktop tests in the default window. Leave fixed-resolution simulation off when returning the game to Alan.

Achievements.luau owns the twelve IDs, targets, names and counters. AwardBoard.luau draws one group at a time. flight_awards.py wires the combined export to the server's flight events and validated profile operations. FlightEconomy.luau exposes a copy for display. FlightProgress.luau accepts equipped IDs and the server checks them again inside the profile operation. PerkChecks.luau exercises the rules against fresh records.

## Next decisions

Review names and thresholds with Alan before expanding the list. FlightTest has no permanent grants. For production, separate lifetime counters, permanent earned IDs and the single displayed ID. Backfill only trusted history. Verify visibility with multiple pilots and desk changes. A retired title needs a safe fallback. Keep the earned ID if an item becomes temporarily unavailable.

Social goals need a real party. Exploration goals need map-specific triggers and a rotation policy. Decide how to hint at secret goals before adding them. Longer pursuits such as distance flown, fold totals, wins and streaks belong with the [future physical hangar plan](HANGAR-PLAN.md). Check [release gates](INTEGRATION.md) before transferring anything.
