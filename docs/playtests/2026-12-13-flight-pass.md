# Flight Pass in the isolated Room 14 copy

[Later prize and album checks](2026-12-13-pilot-album.md) cover the seven swaps and bonus title. Earlier screenshots below show the first pass draft.

## Feedback
Alan asked to try both rows and the [Golden Star change at Stage 48](../decisions/2026-12-13-flight-pass.md). [How to use the pass](../../future/update-one/README.md).

## What was checked

### Notebook margins

- Moved both track labels and arrows past the red notebook margin. The scroll window previously exposed 90 extra design pixels. Checked six complete columns at all 45 positions, with less than one pixel of layout rounding. Verified [the edge transition mid-drag](../../future/update-one/board/ToyboxScroll.jpg) and release between stages.
- PassNavigation passed with the new clearance and alignment checks, including both ends, the wheel, drag, arrows and reopening from the final chest. Verified Stages 45 to 50 stayed aligned after changing the pass frame to 1280 x 720 and 844 x 390 in Play. These were frame checks, with real touchscreen gestures still open.
- Saved the isolated local test, compared PassBoard and PassTrack to the staged build and reopened on the first six stages.

### Toybox Takeover

- In local Play at 2177 x 812, checked the [opening screen](../../future/update-one/board/ToyboxStart.jpg) and [completed tracks](../../future/update-one/board/ToyboxEnd.jpg). Sampled 11 moving elements and confirmed they all stopped when leaving the pass. The default menu plane stayed in its own layer. The train passes behind the purchase strips.
- Fit checks used a 1280 x 720 and an 844 x 390 pass frame inside the real Play client. The smaller screens give less space to the side toys. Physical touch and the device's reduced-motion toggle are still untested.
- PassChecks and PassNavigation passed again, including late Premium, the Stage 48 chest, and the renamed finale. Equipped Toybox Boss in My prizes. Verified the five saved modules against the staged local build. Restarted on a fresh pilot.

### Earlier player view

- The [original board](../../future/update-one/board/FlightPassReady.png) reused the main menu. The [new pass](../../future/update-one/board/DuskPass.png) uses a dusk town, crayon title, spiral notebook, two taped rows and the game's outlined lettering. The shared canvas keeps both rewards with their marker as the pilot scrolls. No test shortcuts appear on this screen.
- Verified in desktop Play with virtual input on the local client. PassNavigation moved the wheel, dragged across the cards, pressed the arrow and canceled a purchase. Five confirmed skips reached Stage 50 with Premium still locked. Buying Premium then filled both rows and put one Golden Star in stock. Verified a separate purchase after Stage 10 held the same stage and only added missing rewards. See [full progress](../../future/update-one/board/PassAtEnd.png).
- Server checks covered both purchase orders, all starting stages, mixed prices, partial progress, replay and the cap. Rechecked the original perk suite after saving and compared saved scripts with the export. A Roblox built-in chat startup error recurred. No pass script errors. Phone swipes and multiplayer remain unverified.

### Original prototype before the player view
- The normal Studio desktop viewport was 2177 by 812. Pressed the main Flight Pass button, How to earn, progress controls and both track cards. Checked all ten pages and the bounds of all 100 reward targets. Inspected desktop crops at Stage 1 and [Stage 48](../../future/update-one/board/FlightPassReady.png). The in-match clipboard opened the same page and rejected test progression.
- Two test matches paid 600 then 200 pass XP. Stage 48 at 75,200 XP paid both free Blue Ribbon chests and zero Golden Stars. Activated free Premium at that point and verified [the two rows](../../future/update-one/board/PremiumAt48.png). Opened the Golden Star from its card at the normal chest shelf. Its stock went from one to zero without spending Paper.
- A first Stealth prize had no model preview. The local room drops unbaked surfaces. Updated only this export to use the authored diffuse picture when that surface is missing. Verified the Stealth preview path and saw the next random draw, Shark Jet, fitted in 3D. Full material effects may differ.
- Used a banked boost and wore After-School Ace. Finished [Stage 50](../../future/update-one/board/PassFinale.png) and confirmed a Prestige reset preserved pass XP, Premium, title, unspent boost time and the spent chest. Tested the confirmed week off at day 43.
- On independent records, PassChecks tested early, Stage 48 and post-finale activation, stale requests, retries, 23 distinct cosmetic keys, both boost clocks, inventory and UTC day changes. Submitted eligible and ineligible match results through the profile writer and checked mission rewards, including two generated mission completion events. Also reran PerkChecks. Verified the worksheet and PDF, saved the combined local place, compared its scripts with the export, and reran both suites in fresh Play.

## Toybox titles and chest split, 13 December

- The [title picker](../../future/update-one/board/ToyboxTitles.jpg) showed all five designs. In the lab, opened the locked finale, jumped to its stage, advanced the Free track five times and used the picker to wear each title, remove one and purchase the simulated Premium track late. The regular reward and bonus art share one stage. In Classroom City verified that a locked request failed and Master Collector appeared both on the album card and on the server's aircraft label at the desk.
- Measured chest changes from the starting stock in Classroom City. The pilot started with a separate Paper chest. Free added one Paper, two Sticker and one Blue Ribbon. Premium then added the same plus Golden Star. The 50-stage tests passed before and after upgrades, including replays, the two boost balances, a Golden Star opening and the end of the season. Album and perk checks passed in both files.
- Checked [twelve title placements](../../future/update-one/board/ToyboxTitleNames.jpg) and a scaled 390-pixel-high notebook on desktop. A long name now takes less of the illustration. Extremely wide names remain small. Keep the [redesign review](../../future/update-one/BACKLOG.md) open.
- Both local combined saves matched their staged scripts, 228 in the lab and 226 in the classroom. The source maps and beta were untouched.

## Still open
The pilot and its pass start fresh each Play. The clock starts on the server's first UTC day. No real payment, long-term save or second season is installed. The titles and album rewards work in the trial. The other seasonal cosmetic items are reservations. The match tests used simulated results rather than playing a full competitive round. Phone and multiplayer checks remain before release. See the [release gates](../../future/update-one/INTEGRATION.md).
