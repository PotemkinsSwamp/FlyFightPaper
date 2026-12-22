# Pilot achievements

## Where it stands

[Journal design](../../docs/decisions/2026-12-22-pilot-journal.md). AwardBoard and ProfileView use PrestigeBoard.Journal for the three tabs, album page, highlighter, chest ribbons, progress, controls and layered TornPaper mounts. The saved ThreeMaps binder reapplies the flight perks when rebuilding these pages. [Play checks](../../docs/playtests/2026-12-22-pilot-journal.md).

Open My profile > Achievements > Titles in the [combined FlightTest](README.md). Scroll or swipe through one list, move a row with Up and Down, or use the green shortcut to jump to the next section. Starter titles, Bonus rewards and Career goals share that list. Album goals stays separate. Opening the board goes to the first unseen title. The six blue discoveries show their names, a hint and numeric progress. Their exact rules remain hidden until earned, including in the Pilot Album.

Earn a title automatically, then choose Wear title. It appears under the pilot name on the plane. A new choice replaces the previous one. Remove title clears the display only. No combat, Paper or XP bonus. All titles and counts survive a Prestige. Stopping Play clears the temporary profile. [Everything unlocked](README.md#pilot-album) grants test ownership without manufacturing achievement counts.

## Discoveries in ThreeMaps

| Tab | Earned title | Server event |
| --- | --- | --- |
| Flying | Gerbil Snack | One fatal grab by the lab pet |
| Flying | Frostfire | Survive five complete Snow Day blizzards |
| Matches | Eruption Survivor | Survive five complete eruptions including the last falling rocks |
| Matches | Thin Ice | Five opposing pilots folded by falling ice you knocked loose |
| Collecting | Slush Maker | Shatter five incoming snowballs |
| Milestones | Meteor Breaker | Shatter ten meteors |

The trial uses one mark for the final break. Earlier hits, fragments, ordinary collisions and the Precision Paperclip do not earn it. Thin Ice excludes natural drops, a direct brush with fixed ice, nonfatal hits, teammates and self. It changes no match scoring. Survival requires continuous flight from the end of the warning through the last hazard tick. Starting a landing, folding or leaving ends eligibility for that event. Relaunching only qualifies for a later event. A shortened event earns nothing. Progress belongs to the lifetime record.

AwardNotice.luau gets newly earned keys only after the server updates a profile. The flight slip is brief. A second queue keeps full reveals for voting or leaving the match. On phone the larger card waits for the open ballot to close. Restoring a profile or changing to the preview account must not announce historical unlocks. The [weather album rewards](album/weather/README.md) use registered Roblox images in ThreeMaps. A new discovery grants its chest once. Each card and stamp checks the same permanent key as the title, even after changing the worn title. [Reward checks](WeatherRewardChecks.luau) cover both survival orders and transaction retries.

## Bonus rewards

These six permanent goals give the title and the listed bonus together, once per account. Both requirements are cumulative. Trial amounts await economy review.

| Title | Requirements | Extra reward |
| --- | --- | --- |
| Air Mail | 25 launches and 10 landings | 100 Paper |
| Field Trip | Fly low over the pond in three matches and find all five vent secrets | Sticker chest |
| In Orbit | Visit all five lab planets and collect 50 speed pickups | 150 Paper |
| Wingmate | 30 assists and 10 finished matches | 200 Paper |
| Clutch Pilot | Fold an opponent in the last minute of five matches and get a two-fold streak in three matches | Sticker chest |
| Storm Chaser | Earn Frostfire and Eruption Survivor | Blue Ribbon chest |

Credit uses the same server counters as the related titles and album goals. The bonus enters earned Paper or unopened chest stock during the same profile operation as the unlock. Equipping, replaying a transaction and switching to the all-unlocked preview do not issue rewards. No pass items or paid chest credits change.

## Album goals

The [Pilot album](README.md#pilot-album) also lists all wearable achievement titles beside the five Flight Pass titles. Album goals unlock cards or stamps only.

Open My profile > Achievements > Album goals to scroll through every card and stamp challenge in one list. The pinned headings stay with each row. Scroll, swipe or use Up and Down. To bottom takes you to the final row and Back to top returns to the first. Each goal names its group in Achievements.luau. Add a goal to any group and the list automatically creates another row after every three goals. Groups follow their first appearance in the catalogue. Each prize unlocks automatically. Its goal name describes the challenge. The existing wearable titles stay separate. The album also shows progress when trying a locked design. [Pass items](TOYBOX-PROPOSAL.md) have their own sources.

- The server checks the flight path about ten times a second in an active match. A crossing longer than 100 studs is discarded. Practice, the desk and the equipment preview do not generate discovery visits. An individual pond crossing counts once per match even after a new launch. Each planet and vent has a separate permanent mark.
- In Classroom City fly 1 to 85 studs above the floor over the duck pond. AlbumRoutes uses the printed water boundary in assets/rug/replan-v4.json. The Explorer row lists discoveries at the north flashlight, west spider cluster, southeast race car, south rubber duck and east wrench. Pass through the air within 52 studs on both horizontal axes of the particular toy inside the ceiling ducts. A similar toy elsewhere does not count.
- Fly within 40 studs of a hanging planet's surface. Space Cadet takes any three distinct planets. Astronomer takes the five in the Flight Lab. The two end planets move, so the server checks both the plane's and the planet's travel. The two local files have separate temporary accounts.
- Fold twice in the same life without a timer. A match counts once toward each qualifying goal. For Photo Finish the last fold must fall in the final 60 seconds of the actual match, including early score finishes. Assists, folds and score milestones require a qualifying match with opponents. Ordinary speed pickups, completed daily missions, the final Treasure Map stop and confirmed hidden targets each use their own event.
- Keep discoveries, partial counters, equipped choices and earned items outside the seasonal progress record. On rollout retain historical pass grants before replacing a season, including the bonus title. Stop Play still clears the entire test account.

## Trial rules

- Flying counts successful transitions into flight and completed landings in a match. Repeated taps, Range practice and unfreezing at results do not count as launches.
- Matches counts finished matches, wins and folds in settled stats. Test match payout grants currency and XP only.
- Collecting counts opened chests, including duplicates, and claimed map stops. Receiving chest stock alone does not count.
- Milestones counts actual daily gifts, claimed missions and completed Prestige resets. Opening a screen, changing a mission or watching the ceremony preview does not qualify.

## Career goals

Use My profile > Achievements > Titles > Skin sets. Tap Preview for the animated skin, matching trail or fold effect. Trails opens the earlier row of standalone trail awards. The player can inspect locked sets. Only one scene runs at a time. Back closes the scene and keeps the list position. Wear title stays separate. Flight honors and Class honors offer six titles. The cards show the goal, count or wear button. Keep the original achievement IDs and private reward mapping for Update 2. A title unlock adds no physical item in Update 1.

Paper Slicer now grants the [Paper Scraps trail](paper-shredder/README.md#paper-slicer-trail) at 2,500 career folds and 25 matches with at least 10 folds each. Master Shredder unlocks the Paper Shredder skin and [Cut to Pieces](fold-effects/README.md#cut-to-pieces) fold effect, including the earlier trail if needed, at 5,000 career folds and 75 matches with at least 15 folds each. Existing title earners receive their rewards on attach. Equipping is optional and specific to the loadout. Changing the equipped title never changes ownership. No unbuilt item is added to the shop, inventory or chest pool.

- Three desk pieces, one rooftop piece and two interior pieces give four public displays out of six. See [display planning](HANGAR-PLAN.md).
- Paper Shredder pairs folding totals with high-scoring matches. Grandmaster earns the [Checkmate skin](checkmate/README.md) at 300 career wins including 75 free-for-all wins. Crown Chaser earns [Captured Pieces](checkmate/README.md#captured-pieces) at 150 career wins including 25 free-for-all wins. Grandmaster includes Royal Stamp. Gravity Breaker grants [Event Horizon](event-horizon/README.md) for 1,000 qualifying matches including 150 with a streak of at least eight. Starbreaker earns [Gravity Well](event-horizon/README.md#gravity-well) at 500 matches with 50 five-fold streak matches. Gravity Breaker includes that trail and the separately selectable Singularity. Each qualifying match can advance both counts. A completed requirement turns green and says Done while the other count stays visible. An eight-fold streak also counts toward the five-fold goal. Each mark counts at most once per match.
- Set progress runs in parallel from the start. Each skin's higher requirements include its matching trail. Wearing a title or trail is never a prerequisite.
- Only completed matches with another participant count toward career match goals. Normal bots can count. Studio forced finishes, solo rounds, withdrawals, practice XP and repeated transactions do not qualify. Landings and mission claims use their own confirmed events. The combined test supports bots. Use PerkChecks.luau to test late thresholds on separate records.
- Before adding art, check the saved achievement IDs against the reward mapping on login and on unlock. Grant each approved item once by its stable key. Keep previously earned IDs if thresholds change. Approve names, models, ownership migration and the actual equip flows separately.

## Code

Run NavigationChecks.luau through the Studio client connection on a fresh combined main menu. It uses Roblox virtual input to press the buttons and verify their destinations. Start desktop tests in the default window. Leave fixed-resolution simulation off when returning the game to Alan.

Achievements.luau owns the 36 title IDs and 17 album goals, cosmetic keys, targets, names and counters. AwardBoard.luau draws both lists with the same scrolling controls. flight_awards.py wires the combined export to the server's flight events and validated profile operations. FlightEconomy.luau exposes a copy for display. FlightProgress.luau accepts equipped IDs and the server checks them again inside the profile operation. PerkChecks.luau exercises the rules against fresh records.

## Next decisions

Review names and thresholds with Alan. Compare hours to unlock across skill bands with the beta data, especially free-for-all availability and long streaks. FlightTest has no permanent grants. For production, separate lifetime counters, permanent earned IDs and the single displayed ID. Backfill only trusted history. Verify visibility with multiple pilots and desk changes. A retired title needs a safe fallback. Keep the earned ID if an item becomes temporarily unavailable.

Social goals need a real party. Keep the original classroom and lab available when planning map rotation. Distance flown and daily streaks are candidates for another set of displays. Check [release gates](INTEGRATION.md) before transferring anything.
