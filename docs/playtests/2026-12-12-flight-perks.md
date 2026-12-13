# Connected Prestige rewards in the Update 1 FlightTest

## Feedback
Alan approved the ceremony and asked for the [gameplay perks](../decisions/2026-12-12-prestige-economy.md) in the isolated combined test. [Run it from the local file](../../future/update-one/README.md).

## What was checked
- In Studio at 1920 by 1079, My profile and the game used level 9 and 3,080 Paper. The first 80 came from eight level rewards. Switching to Everything and back restored that balance and reward history. A short hold canceled. Early Prestige kept the 3,080 and added no skipped gifts. A stale request did nothing. The next full climb paid 1,730 plus both chests. The server refused test progression during a Room 14 match.
- Ran earned resets through rank 10. Tried selecting every newly earned slot and the next locked one. Compared [three unlocked](../../future/update-one/board/ShelfZero.png) and [all six](../../future/update-one/board/EarnedSlots.png). Checked the desk with four open. The Range retains its five independent spaces.
- Used the regular [earned chest](../../future/update-one/board/FirstChest.png) flow. An initial Graffiti prize was granted but its plane failed to render. The lab omits unbaked looks. The combined test now uses the existing print on the UV mesh when the look is missing. Retested Jungle Camo in the reveal and verified Graffiti on twelve pieces. This fallback lacks the full surface effects.
- Three free daily swaps at 7, then [150 Paper](../../future/update-one/board/FreeSwaps.png). Confirmed the calendar labels at 9. At 10, ten active seconds added eleven seconds to the map.
- Run the function returned by PerkChecks.luau on the combined Play server. It passed with separate in-memory records for 0 through 10. Covered base contribution and finish bonuses with boosts, replay protection, level crossings, timed and chest gifts, 100 and 125 Paper becoming 110 and 138, streak protection, map speed and idle rules, duplicate payout and balance, saved builds and swaps. A fresh Play passed again after saving. Saved script sources matched the export. Studio logged an unrelated built-in chat initialization error. No perk script errors appeared.

## Still open
No production saving, paid skip, new art, multiplayer balance test or complete eight-minute match in this check. Stop Play to clear the pilot. Review [the Treasure Map timing risk](../../future/update-one/PRESTIGE-PLAN.md) before tuning.
