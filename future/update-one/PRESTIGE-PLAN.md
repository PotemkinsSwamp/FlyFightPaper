# Prestige and the achievement board | Update 1 vault

**Alan's direction, 12 December 2026.** Start here when the project resumes. Keep this work out of the current beta. [How to play the local prototype](README.md) · [Saved plane capacity](HANGAR-PLAN.md) · [Skin inventory](COSMETICS.md). The timing, contents and economy still need a pilot review. None of these rewards is on sale.

## What the player should understand

[ThreeMaps journal](ACHIEVEMENTS.md#where-it-stands) gives Prestige its own tab and keeps the rank previews, perk totals and final review on the same paper.

"I can see what I will earn, what I will keep and what I will have to earn again." Show the first interesting reward before the reset rules. The player who first opens My Profile should be able to look all the way to the Secret at Prestige 10. The harder rewards should get noticed by other pilots, both on the desk and in flight.

From My Profile, **Prestige** opens a dedicated school achievement board. A horizontal track alternates rewards above and below. Tap a numbered reward card or its unnumbered frame to inspect a locked reward. Keep the next goal visible, mark completed ranks, give 5 and 10 extra space and make the return to My Profile obvious. Tapping a preview never spends anything. A separate review step shows the current player's actual gains, retained items and resets before a two-second hold. At Prestige 10 the player finishes the last climb to level 50, with no eleventh reset.

## Permanent unlock tokens

[Alan's December 21 direction](../../docs/decisions/2026-12-21-prestige-tokens.md) supersedes the saved-slot proposal below. The [ThreeMaps playtest](../../docs/playtests/2026-12-22-prestige-tokens.md) uses these rules on the level account.

Open **My profile > Prestige > Tokens** or follow View tokens from the ceremony. The wallet shows only the four grants, each with a Prestige rank and either Locked, Ready or the protected item. Blue plane coins are for Parts and orange crossed weapons are for Gear. The oldest available grant of that kind is spent first. Spend order lives alongside the protected item IDs in the trial account so names stay under the same coins.

Use **Hangar > Customize > Prestige** outside a match. The shortcut appears only when the current section has an unspent token. The Prestige board hides Tokens at zero. If there are protected items, **My unlocks** still leads to the reset review. Trying on an eligible item goes straight to its confirmation. Otherwise the picker opens to that section. From the wallet choose a token type, then a part section or Light, Medium or Heavy. Tap the picture or Keep to review, then Use token or Cancel. Looking at a card never equips or buys it. The Range and all-unlocked preview cannot spend tokens.

- [Mint protection](../../docs/decisions/2026-12-31-mint-prestige.md) is available at Prestige 1, 3 and 7. Finish all nine upgrades on a body, nose, wing set or tail first. Keep its Stronger and Steadier choices through Prestige and ordinary Unfold. Boosters have no Mint upgrades. The single Prestige 5 Gear token protects a purchased weapon, subject to normal mount and capacity rules.
- Keep unused protection tokens. On Prestige, clear unprotected upgrades, level-earned upgrade tokens and Unfold count. Restore the purchased upgrade allowance, including previously used credits. Keep no refundable cost on carried parts, so paid tokens cannot be recovered a second time. The server checks eligibility and remaining balance again at confirmation.
- A locked build uses a temporary starter plane. Its original recipe returns when all its parts are usable, unless the pilot has saved a replacement. The five beta slots remain available. A sixth build from an earlier local trial is archived in the trial ledger. The separate Range stays unchanged.
- Production still needs trusted prior ownership and a durable transaction record. Do not infer purchase history from a high level, a preview or a Range build. Verify real server changes before release.
### Reset tokens

Open Tokens (or My unlocks) > Reset tokens to review a full respec. It costs 10,000 Paper once for all spent tokens. Return every selection together and keep the pilot's rank, level, purchase history and unused tokens. A protected item skips its level and purchase requirements after every Prestige until the pilot resets the tokens.

A part upgraded on this climb stays Mint after a reset until the next Unfold or Prestige. A part carried across Prestige returns to Crumpled immediately. The review lists each selection and what will happen to it. Equipment bought during this climb stays usable for this climb. An older paid skip returns free at its required level. Earlier Paper purchases need a new purchase or a token to become usable again. Affected builds temporarily use starter planes and recover under the same rules as Prestige. Block empty resets, pending refolds, stale requests, insufficient funds, the all-unlocked account and in-match changes. The server handles the debit and token return in one profile operation.

[Prestige Vault decision](../../docs/decisions/2026-12-21-prestige-tokens.md#prestige-vault-deferred)

## Reward ladder

The token rewards below are usable. Review the [Flight Academy concepts](COSMETICS.md#flight-academy-concepts) before any modeling. See the [scope review](TOYBOX-PROPOSAL.md). Do not commission desk or hangar models for Update 1.

Each row adds to earlier rows. FlightTest shows labeled placeholders for the unfinished art. No cosmetic design, production entitlement or uploaded model is implied. Ranks 4 and 5 form a set. Hangar and launch designs stay in Update 2.

| Prestige | Prize to make later | New lasting benefit at this step |
|---|---|---|
| 1 | Rare skin A | One Mint protection token. A missed, unsaved gift goes back 21 days. |
| 2 | Trail A matching the Rare skin | Missed gift goes back 14 days. Duplicate refund rises to 8%. |
| 3 | Exclusive winner emote | One Mint protection token. One more free daily mission swap, two total. Missed gift goes back seven days. |
| 4 | Legendary skin B | Duplicate refund rises to 11%. |
| 5 | Matching trail B | One permanent gear token. Playtime progress runs 5% faster. Free streak save every ten days. |
| 6 | Exclusive fold effect visible to the folded pilot | Duplicate refund rises to 14%. |
| 7 | Permanent part token | One more part or booster. One more free daily mission swap, three total. |
| 8 | Mythical skin and matching trail as a single bundle | Duplicate refund rises to 17%. |
| 9 | [Hall of Fame pilot card](../../docs/decisions/2026-12-23-hall-of-fame.md) | Add 10% to the Paper in daily gifts, rounded to the nearest whole Paper with halves up. |
| 10 | Secret skin bundle | Duplicate refund reaches 20%. Playtime progress runs 10% faster. Free streak save every seven days. |

### What advances every time

- Trial values are +1.5 percentage points of match Paper and +2 percentage points of match XP per rank. A player at 5 gets +7.5% and +10%. At 10 the caps are +15% and +20%. Add the steps linearly. Exclude bought Paper, mission rewards, chests, calendar, Treasure Map and level rewards. Check interaction with 2x passes and temporary boosts before connecting any real settlement.
- Start from the beta's 5% duplicate refund. Add three percentage points on each even rank. The existing calendar starts with a free save every 14 days and a missed streak reset to day 1. Never drop below day 1. When previewing a perk distinguish the new benefit from its cumulative value.
- Keep the current level badge alone at zero. After the first Prestige, use the [construction paper frames](board/PrestigeFrames.png). The number belongs on the reward card. Keep all numbers off the emblem, even at feed size.
- Do not increase damage, health, handling or flight speed. No extra emote slots. All trails already move. Matching trails are part of their skin set, not a separate "animated" tier.

## Frame concepts

### Raised cutouts in FlightTest

Alan chose the raised cutout for a [ten-rank preview](../../future/update-one/frames/AllRanks.png). [Compare each rank with its original](../../future/update-one/frames/RankPairs.png) and [check all 100 combinations at small size](../../future/update-one/frames/SmallRanks.png). In the [interactive study](../../future/update-one/frames/ShapeStudy.html) select a Prestige, then click any rank for the layers. Check Falcon and Eagle in particular at feed size. The [FlightTest gallery](board/BadgeShelf.png) now uses these ten designs.

The pointed backing left cream triangles against the rim. [Compare the two alternatives](../../future/update-one/frames/Backings.png) and [see Phoenix up close](../../future/update-one/frames/PhoenixFit.png). Option 2 fills the circle to the rim with colored paper and uses a raised cutout following the rank silhouette. See [its layers](../../future/update-one/frames/RaisedBadge.png) and [ten Prestige steps](../../future/update-one/frames/RaisedRanks.png).

Earlier studies for reference include [the flat and pointed versions](../../future/update-one/frames/Layered.png), [the starburst layers](../../future/update-one/frames/PhoenixLayers.png) and [their progression](../../future/update-one/frames/LayeredProgression.png).

[Compare the shapes](../../future/update-one/frames/ShapeStudy.html) on Dart, Hawk and Phoenix. A [follows the original white edge](../../future/update-one/frames/Contour.png). B [fits the motifs to round paper](../../future/update-one/frames/Circles.png). Both try three steps per color in bronze, silver and gold. Reserve rainbow and the fourth star for Prestige 10, with two large stars in the middle flanked by two smaller stars. This removes platinum and decouples the halfway reward from the start of gold. The trial uses this sequence.

### Current Studio preview

| Prestige | Frame | Stars in order |
|---|---|---|
| 1, 2, 3 | Bronze | 1, 2, 3 |
| 4, 5, 6 | Silver | 1, 2, 3 |
| 7, 8, 9 | Gold | 1, 2, 3 |
| 10 | Rainbow | 4 |

The rainbow is static. Before release check the fold feed, winners and results and try a gentle holographic shimmer with reduced motion support.

## Prestige review and ownership

Use the existing menu-only level-50 rule. No action while a refold payout is pending. Show the affected item count and names, the fallback for unavailable saved builds and the next rank's gains. Return to level 1 with zero XP. Preserve Paper, purchased entitlements, looks, boosts, passes, trophy history and lifetime statistics. Paper equipment must be bought again unless protected. Preserve template names and all five slots. Make the level skip separate from the purchase of a part.

The Robux price buys permanent ownership. Unless protected by a token, after a disclosed reset the item is locked until its normal level, then becomes usable for free. A repeat early unlock can charge only for the skip. No second charge for ownership. Preview the new rule beside the buy action before Roblox's dialog, even on a direct fold offer. Claude's beta task is BETA-ROADMAP section 1b item 14 on main. The earlier "skip levels" wording did not promise a future re-lock. Keep the earlier exception in the trial until receipt history, warning coverage and the transition date are checked with Alan. Never take an item away to fix missing history.

## Economy trial and beta review

[Target and duplicate refund decision](../../docs/decisions/2026-12-12-prestige-economy.md). Open RewardPlan.html beside StartHere.html for the interactive forecast and optional price calculation. The game has no shared level prize pot.

The curve needs 153,928 XP. At the project's assumed 1,190 XP per match it takes 130 full matches without other earnings. The daily model uses the existing pacing tool, flat bonuses on base match earnings, average free boosts, daily missions, a fresh Treasure Map and immediate resets. It estimates day 13 for the first reset, day 62 for the fifth, day 119 for the tenth and day 130 for the last level 50 at one hour daily. Thirty minutes daily takes about 263 days to Prestige 10, two hours takes 62. These are average rates with no paid skips. Time spent at the cap, missed days and rounding at the final match can lengthen a climb.

- **Main balance risk.** Treasure takes 64m at zero, 60m 58s at five, and 58m 11s at ten. For 60 active minutes and choosing Paper, the last step opens one more 2,000 Paper payout. The total increase from zero to ten is about 2,363 Paper per visit. About 347 comes from the match perk and 17 from calendar gifts averaged across the 28 days. Keep the speed boost in FlightTest until data shows the share of visits in the 58 to 64 minute range. Also check time away, idle exclusions, treasure choice and re-entry.
- **After beta.** Compare earned XP per active hour, sessions per week, actual visit lengths, completion, level 12/28/40/50 arrival, and cash earned versus spent on parts and refolds. Split paid boosts and mission XP out. Compare median and lower and upper quartiles. Do not extrapolate the fastest testers to the whole game. Refit the worksheet before adjusting the curve. Measure duplicate frequency and refunds by rarity, including accounts that own most items. Check refund farming and late-level chest supply before approving the two repeat chests.
- **Early Prestige.** The test hold below 50 resets immediately after confirmation. No playable intermediate level, free skipped gifts, receipt, charge or purchase. The separate worksheet scales a proposed first-level price by remaining XP, rounding up to one whole Robux or more before 50. Product and pricing decisions stay open. A real implementation must also account for partial progress, a pending purchase across a level-up, repeat receipts and reconciliation on reconnect.

## Ceremony

[First reset](board/EarnedFirst.png), [halfway](board/EarnedFive.png) and [final](board/EarnedTen.png). The old level icon flips into the newly framed Creased badge. The badge slams into place with [a radial blast and two arcing showers](board/CeremonyBurst.png). Paper tumbles and fades over the center to reveal the bonuses. At five and ten, extra sheets and paper planes mark the milestones. Honor reduced motion. The audio cues are wired to the existing game audio and respect the effects setting. The combined test is unmuted. A reward preview never resets or grants anything. The real sample ceremony follows server confirmation only. The Secret and hangar transformations are still placeholders.

## What needs a decision later

- **Level rewards in practice.** Give 10 Paper at levels 2 to 9, then 20, 30, 40 and 50 per level in each decade. Give 250 at level 50. Also credit a Sticker chest at 35 and a Blue Ribbon at 45. This totals 1,730 per climb. The combined FlightTest puts these chests into the pilot's normal chest shelf. The separate profile study tracks credits only. These amounts and repeats are proposals.
- **Treasure Map and daily gifts.** Trial the speed benefit against time played per visit. Extra map stops or an improved reward at existing stops are options. The worksheet includes the Prestige 9 calendar bonus. Check total supply against actual play after beta. Mission rerolls must not erase a completed mission or roll the same task twice in a row.
- **Chest luck** is a research item. Compare earned chest rarity distributions, duplicate value, inflation, spending and player understanding before approving any change. Keep the present odds in the meantime. A mission payout multiplier is another alternative, not in the base totals.
- **Paid Prestige design** follows the [direct Prestige decision](../../docs/decisions/2026-12-12-direct-prestige.md). No price, product, checkout or sale is authorized. Keep paid and earned completion records distinguishable. Decide final pricing and which later achievements require earned progress.
- **Seasonal goals** could later count Prestiges within a season. No core reward depends on a season. First resolve what someone already at rank 10 could earn. Do not reset permanent progress as a shortcut.
- Other Update 1 ideas remain in the [roadmap](../../docs/plan/BETA-ROADMAP.md). Keep the separate Science Lab map and weather plan independent.

## Return checklist

1. Show someone the board without narration. Ask them to find the next reward, the Secret and what happens to a paid part. Record what they misunderstand.
2. Review all ten ranks on a phone and desktop. Try the full reset and return to level 5. Check the cap, account transitions, a late payout, an accidental tap and a canceled hold.
3. Pick each earned reward and review repeat payouts with beta data. Test the prestige math and paid ownership migration in a disposable save. Get the reward art and models approved individually.
4. Verify display distance and performance with other pilots. Ship only after explicit integration approval.
