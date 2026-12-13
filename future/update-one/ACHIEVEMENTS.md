# Pilot achievements

## Where it stands

Find Achievements under My profile in the [combined FlightTest](README.md). Starter titles covers the first twelve goals. Career goals adds another twelve under Desk, Hangar, Trails and Skins. The counter shows all earned titles. Green tabs have new rewards. Opening the board jumps to the first unseen group.

Earn a title automatically, then choose Wear title. It appears under the pilot name on the plane. A new choice replaces the previous one. Remove title clears the display only. No combat, Paper or XP bonus. All titles and counts survive a Prestige. Stopping Play clears the temporary profile. Everything mode is for equipment previews. Use the level account here.

## Trial rules

- Flying counts successful transitions into flight and completed landings in a match. Repeated taps, Range practice and unfreezing at results do not count as launches.
- Matches counts finished matches, wins and folds in settled stats. Test match payout grants currency and XP only.
- Collecting counts opened chests, including duplicates, and claimed map stops. Receiving chest stock alone does not count.
- Milestones counts actual daily gifts, claimed missions and completed Prestige resets. Opening a screen, changing a mission or watching the ceremony preview does not qualify.

## Career goals

The banner on each [career card](board/CareerSkins.png) names its future reward and destination. The pilot earns the title now. The server derives a reservation for the associated cosmetic from that earned achievement ID. Changing the equipped title never changes ownership. No unbuilt item is added to the shop, inventory or chest pool.

- Three desk pieces, one rooftop piece and two interior pieces give four public displays out of six. See [display planning](HANGAR-PLAN.md).
- Ink Eclipse pairs folding totals with high-scoring matches. Royal Riot pairs total wins with free-for-all wins. Supernova pairs match completions with a run of folds in one life. Each qualifying match can advance both counts. A completed requirement turns green and says Done while the other count stays visible. An eight-fold streak also counts toward the five-fold goal. Each mark counts at most once per match.
- Set progress runs in parallel from the start. Each skin's higher requirements include its matching trail. Wearing a title or trail is never a prerequisite.
- Only completed matches with another participant count toward career match goals. Normal bots can count. Studio forced finishes, solo rounds, withdrawals, practice XP and repeated transactions do not qualify. Landings and mission claims use their own confirmed events. This solo copy has bots off. Use PerkChecks.luau to test late thresholds on separate records.
- Before adding art, check the saved achievement IDs against the reward mapping on login and on unlock. Grant each approved item once by its stable key. Keep previously earned IDs if thresholds change. Approve names, models, ownership migration and the actual equip flows separately.

## Code

Run NavigationChecks.luau through the Studio client connection on a fresh combined main menu. It uses Roblox virtual input to press the buttons and verify their destinations. Start desktop tests in the default window. Leave fixed-resolution simulation off when returning the game to Alan.

Achievements.luau owns the 24 IDs, cosmetic keys, targets, names and counters. AwardBoard.luau draws one group at a time. flight_awards.py wires the combined export to the server's flight events and validated profile operations. FlightEconomy.luau exposes a copy for display. FlightProgress.luau accepts equipped IDs and the server checks them again inside the profile operation. PerkChecks.luau exercises the rules against fresh records.

## Next decisions

Review names and thresholds with Alan. Compare hours to unlock across skill bands with the beta data, especially free-for-all availability and long streaks. FlightTest has no permanent grants. For production, separate lifetime counters, permanent earned IDs and the single displayed ID. Backfill only trusted history. Verify visibility with multiple pilots and desk changes. A retired title needs a safe fallback. Keep the earned ID if an item becomes temporarily unavailable.

Social goals need a real party. Exploration goals need map-specific triggers and a rotation policy. Decide how to hint at secret goals before adding them. Distance flown and daily streaks are candidates for another set of displays. Check [release gates](INTEGRATION.md) before transferring anything.
