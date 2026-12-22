# Permanent Prestige unlocks | December 22, 2026

## Scope

[Rules and entry points](../../future/update-one/PRESTIGE-PLAN.md#permanent-unlock-tokens). Only the existing local ThreeMaps place. Inventory and test currency were disposable. First Fold and live receipts were left alone.

## Play checks

- On a level 9 trial, bought Swept Wings, Split Tail and Balloon Booster with test Paper. The early Prestige hold awarded one Part token. The ceremony linked to Tokens. Cancel left the balance alone. The server rejected an unpurchased item, a category mismatch, a malformed ID and a stale request. Spent one token on Swept Wings without changing the Paper balance. The fifth loadout accepted those wings at level 1 and kept them equipped after another Prestige.
- [Checks](../../future/update-one/Checks.luau) ran in Edit and on Play startup. [PerkChecks](../../future/update-one/PerkChecks.luau) passed in the Studio server on separate records while the level pilot was at the menu. Covered all ranks, the single Gear limit, purchased boosts, a recorded paid weapon, retry safety, no sixth slot, unchanged Range, recovery of a saved build and an explicit replacement. Replaced the pass record, copied the test profile and attached to another mock service. No live server handoff or permanent writes.
- All 62 [navigation checks](../../future/update-one/NavigationChecks.luau), 420 album combinations and weather reward checks passed. The first layout had seams across item names. The final layout uses separate cards and the existing unlock viewer. Checked parts, weapons, second page and confirmation in desktop Play. Checked the two categories and confirmation on a phone-sized sheet. Restored desktop scale. No physical phone or controller check.
- The review pilot used the temporary extra Paper test account, eleven simulated purchases and seven trial Prestiges. Both token balances were available for Alan at handoff. Stopping Play discards the account.

## Release limits

Verify migration with authoritative purchase history and persistent cross-server retries. The pre-beta comparison still needs the separate refresh described in the [journal review](2026-12-22-pilot-journal.md). The saved script comparison against the pre-token ThreeMaps file changed exactly the nine intended modules. Registered asset check passed without new uploads.

## Full token respec

The second pass moved Gear to rank 5 and the last Part token to rank 7. Checks and PerkChecks passed, including the exact price, insufficient balance by one thousandth of a Paper, an empty selection, a pending refold, retries, an item bought during this climb, a paid weapon from a previous climb and old build recovery.

In the saved, muted ThreeMaps trial, the temporary account bought eleven items with test Paper. The fifth reset had two Part tokens and one Gear token. At rank 7 the pilot protected Delta Wings, Compact Nose, Twin Bottle Rockets and Pencil Launcher. Loadout 5 used Delta Wings at level 1. The review listed the four items and slot 5. Checked desktop and simulated phone, then restored the desktop scale. Cancel left the amount and revision unchanged. Confirm took 30,430 Paper to 20,430, returned three Part tokens and one Gear token and parked the original loadout behind a starter build. A stale repeat did not charge again. No live currency or persistent account.

## Token wallet

Checked the saved local ThreeMaps build in Play. PerkChecks passed including a JSON round trip of the token record, a new profile service, saved build recovery, repeat operations and spending order. The client passed 76 journal interactions in NavigationChecks. The first wallet run also passed the album and weather checks.

- At rank 0 the four coins showed their future ranks. At rank 7 the eleven-purchase pilot spent tokens in the hangar and journal, including a direct confirmation from a locked Delta Wings preview. Canceling a gear choice left the balance and revision alone. The full reset returned four tokens for 10,000 test Paper.
- The full catalog test counted 29 eligible purchases across eight filters. The final disposable pilot bought all 29, reached Prestige 7, confirmed Delta Wings from the Wings card and reviewed the protected item by tapping its coin. In Customize it read Owned at level 1. Confirming reset in the hangar restored the level lock. Paper went from 37,330 to 27,330. All four tokens were available again.
- Reviewed desktop and a sheet scaled to a simulated 844 by 390 phone, including the five body names. Checked greyscale wallet contrast. Restored the desktop size. No physical phone test or live storage. Studio Play discards this account on stop.

## Empty balances and coin fit

In muted local ThreeMaps Play a fresh pilot had no Tokens button in Prestige, Body or Gear. With all 29 purchases and four grants, using Gear hid the button on weapons while Wings still offered it. After spending the last Part token the shortcut disappeared and the full title returned. Prestige showed My unlocks for the reset. Reset returned all four, took 37,330 to 27,330 test Paper and restored Tokens in Customize. Verified the smaller centered artwork on desktop and a simulated phone. PerkChecks passed including the public balance against the wallet.
