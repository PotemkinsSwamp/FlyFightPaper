# Flight Pass in the isolated Room 14 copy

## Feedback
Alan asked to try both rows and the [Golden Star change at Stage 48](../decisions/2026-12-13-flight-pass.md). [How to use the pass](../../future/update-one/README.md).

## What was checked

### Player view

- The [original board](../../future/update-one/board/FlightPassReady.png) reused the main menu. The [new pass](../../future/update-one/board/DuskPass.png) uses a dusk town, crayon title, spiral notebook, two taped rows and the game's outlined lettering. The shared canvas keeps both rewards with their marker as the pilot scrolls. No test shortcuts appear on this screen.
- Verified in desktop Play with virtual input on the local client. PassNavigation moved the wheel, dragged across the cards, pressed the arrow and canceled a purchase. Five confirmed skips reached Stage 50 with Premium still locked. Buying Premium then filled both rows and put one Golden Star in stock. Verified a separate purchase after Stage 10 held the same stage and only added missing rewards. See [full progress](../../future/update-one/board/PassAtEnd.png).
- Server checks covered both purchase orders, all starting stages, mixed prices, partial progress, replay and the cap. Rechecked the original perk suite after saving and compared saved scripts with the export. A Roblox built-in chat startup error recurred. No pass script errors. Phone swipes and multiplayer remain unverified.

### Original prototype before the player view
- The normal Studio desktop viewport was 2177 by 812. Pressed the main Flight Pass button, How to earn, progress controls and both track cards. Checked all ten pages and the bounds of all 100 reward targets. Inspected desktop crops at Stage 1 and [Stage 48](../../future/update-one/board/FlightPassReady.png). The in-match clipboard opened the same page and rejected test progression.
- Two test matches paid 600 then 200 pass XP. Stage 48 at 75,200 XP paid both free Blue Ribbon chests and zero Golden Stars. Activated free Premium at that point and verified [the two rows](../../future/update-one/board/PremiumAt48.png). Opened the Golden Star from its card at the normal chest shelf. Its stock went from one to zero without spending Paper.
- A first Stealth prize had no model preview. The local room drops unbaked surfaces. Updated only this export to use the authored diffuse picture when that surface is missing. Verified the Stealth preview path and saw the next random draw, Shark Jet, fitted in 3D. Full material effects may differ.
- Used a banked boost and wore After-School Ace. Finished [Stage 50](../../future/update-one/board/PassFinale.png) and confirmed a Prestige reset preserved pass XP, Premium, title, unspent boost time and the spent chest. Tested the confirmed week off at day 43.
- On independent records, PassChecks tested early, Stage 48 and post-finale activation, stale requests, retries, 23 distinct cosmetic keys, both boost clocks, inventory and UTC day changes. Submitted eligible and ineligible match results through the profile writer and checked mission rewards, including two generated mission completion events. Also reran PerkChecks. Verified the worksheet and PDF, saved the combined local place, compared its scripts with the export, and reran both suites in fresh Play.

## Still open
The pilot and its pass start fresh each Play. The clock starts on the server's first UTC day. No real payment, long-term save, new cosmetic artwork or second season is installed. Other than the title, cosmetic items are reservations. The match tests used simulated results rather than playing a full competitive round. Phone and multiplayer checks remain before release. See the [release gates](../../future/update-one/INTEGRATION.md).
