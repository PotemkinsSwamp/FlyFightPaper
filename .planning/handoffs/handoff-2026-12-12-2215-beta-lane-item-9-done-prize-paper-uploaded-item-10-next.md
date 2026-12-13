# HANDOFF — 2026-12-12 — Item 9 done, the chest prize has its paper again; item 10 (pop-ups pop in) is next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/TouchControls.luau, src/client/FlightHUD.luau, src/client/PickOne.luau, src/client/TreasureMap.luau, src/client/DailyGiftScreen.luau, src/client/SettingsScreen.luau, src/client/Hangar.luau, src/client/MenuController.luau, src/client/DevTools.luau, src/server/HangarService.luau, src/first/UIAssets.luau, docs/systems, docs/plan, docs/workshop
**Time:** 2026-12-12 22:15 -05:00

★ START HERE: The goal is a finished beta: the small agreed things on `docs/plan/BETA-ROADMAP.md` section 1b done one at a time, then saved and published on Alan's go. Item 9 is done ("ok lets move on"). Open with item 10, "pop-ups pop in" (G4): done when Alan has looked at it. Then items 11 to 14.

> Read on demand: AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md` section 1b and, for item 10, the pop-ups' own code (start from `PaperUI.POP` and `src/client/RewardNotice.luau`). Skill before any screen: `design-theory`. Memories: transition-sounds-on-every-ui, pop-ups-fit-the-screen-no-scroll, overlays-catch-taps, stand-in-pictures-need-upload, mute-studio-tests, play-runs-to-check-are-authorized, whats-next-list.

## STATE (verify before acting)
- HEAD `572db2689` on main plus this handoff's commit; pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 946 of 946 passed in Play at `9ca64b42a` (the commit after it is docs only). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in Edit at the last check, Device Simulator off, `DevMute` and `DevTouch` cleared, nothing of mine in the place. Rojo serve was syncing all session.
- **The published game has the time capsule only.** Everything since (items 7 to 9, bots fight back, this session's fixes) is in Studio, not saved, not published. In the published game the chest prize still has no paper and the welcome chest no banner.
- The two uploads (`rbxassetid://119956883376895` prize paper, `rbxassetid://94614935610293` welcome banner) came back "Reviewing"; both drew in Studio. Roblox's answers: `.planning/prize-card/upload-paper.json`, `.planning/welcome-chest/upload-banner.json`.
- Cost: no agents; about ten short muted Plays with clicks sent inside Studio's game view; two free uploads. Primary's context at handoff: about 45%.

## NEXT ACTION + PLAN
1. **Item 10: pop-ups pop in (G4).** Proof: seen in a Play, then Alan's look. His rule from item 8 applies: what opens gets its sound by material, an animated close too.
2. **Items 11 to 13** in the roadmap's order (the plane shown changing after a mid-match Hangar change; the kill feed marks your own rows; a crash right after a hit always credits the hitter), then **item 14** (the Prestige warning on Robux part purchases, its brief is on the roadmap). Each needs his look before the next.
3. **Known bugs:** the Shark's fin through walls; the shake with slow planes.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC. The three shop-tied buttons from the audit ("Get Paper" doing nothing, Emotes with a price and no Buy, the fold card's "Buy now") wait on his go for the shop.

## DECISIONS & WHY (this session)
- **The reason replaces the phone button's own word** (FIRE → "Too hot", 2 → "Reloading", BOOST → "Empty"). On the weapon-name line under the word it was about 1.5 mm tall on a phone. "Reloading" shows only after 0.6 s of waiting, or a fast gun's button flickers.
- **`MenuAnswer` on the server** (`HangarService:message`: a count, then the words). The same sentence twice in a row is no change to `MenuMessage`, so a screen waiting for its answer never got the second one (a repeat chest refusal took 6 s to show). A first try, a space on the end of the sentence, broke 15 tests that check the exact words and was taken out.
- **A refused "Pick one!" goes back to the map**, whose "Next stop" line says the sentence: the pick screen has no paper for words, and "already taken" should not leave you in it.
- **Save & fly waits up to 1.5 s for the server's word** and closes only on "Saved..."; a refusal keeps the Hangar open, where the sentence already shows under the cards.
- **Dev > Account > Refuse next** (Studio only) exists because nobody could otherwise see a refusal. It covers a loadout or settings save, the Gift Calendar's Claim and the map's prizes; not a chest opened from the Chests page (Alan tried that first).
- **On a touch screen Match tips is one On/Off tab** and Launch throw sits beside it. Alan: "you need to fix that". The phone sheet has no free spot: every other place ran into Back or off the paper. Claude's call, shown to him in a picture, not objected to.
- **The chest prize's paper was never uploaded.** It and the welcome banner were stand-in files in Studio's own folder; a Studio update wiped them. Alan: "there needs to be a background paper"; upload go given the same hour.
- **One pop-up at a time:** a main-menu note waits while a chest prize is up (the time capsule's note showed under the prize in his screenshot).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player. Design pass on enlarged crops before he sees a new screen piece.

## CARRY NOTES / GOTCHAS
- **Alan did not say he flew with the phone layout.** He saw the pictures and tried Refuse next ("it works"). The words were proven with the game's real HUD code on a stand-in plane, not in a real flight.
- Small on a phone, as large as they fit: "Reloading" on the 2 button (about 2.5 mm); the refusal sentence on the map's "Next stop" line (the same size as the existing "Open the treasure to start a new map.").
- Dev-only: the welcome chest started from the Dev menu at the main menu can have a "You have a chest waiting!" note behind it. Real players get the welcome chest at a match's end, so it was left.
- On an iPad-shaped touch screen the Settings sheet is 1920 wide and "Phone buttons" starts at x 1775 with a 185-wide tab: not looked at.
- **Unanswered:** did the welcome show once on his phone after the publish? The join log (`LoadTimes`, see lessons) can show whether his phone got the new version.
- Not given an opening sound: the Range, the "waiting for a desk" note. Not audited for greyed buttons: the Range board, the Training board.
- Still owed from before, unchanged: his look at the box from the desk camera on PC; top half of the whole scoreboard or of your own team; the Noob Blade in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's picture of the trail since the swirl change.
- While Alan's own Play runs, the tool cannot reach Edit and a Play of mine would end his: say what was not run and ask him to stop it.
- STATE.md is at its 60-line limit.

## WHAT SHIPPED / OTHER QUEUED
- `0e4c1f4a9` Item 9: the phone's FIRE and BOOST say why, and the rare refusals show the server's words
- `9ca64b42a` Chest prize has its paper again and the welcome chest its banner (both uploaded); Settings on a phone: Launch throw no longer covers Phone buttons; a menu note waits for the chest prize
- `572db2689` Item 9 done: Alan's ok on the phone buttons' words and the refusals
- Queued, needs his go: a place save and a publish of everything since the time capsule; the shop-tied buttons.

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md` "Rules": item 9's second half (the phone words, the refusals, `MenuAnswer`, Refuse next), the Settings fix, one pop-up at a time.
- `docs/systems/economy-and-shop.md`: the prize paper and the banner are uploaded; why they went missing.
- `docs/plan/BETA-ROADMAP.md` section 1b: item 9 struck with his words.
- `docs/workshop/lessons.md`: stand-in pictures in Studio's folder do not last; clicking a phone-size screen from the tool; proving the phone HUD at the main menu; do not change a server sentence to make it new.
- `state/STATE.md`: item 9 done, the paper, the Settings fix; the upload ask removed from "Yours".
- Memories: `stand-in-pictures-need-upload` (new); `check-other-lanes-before-uploading` (the Norton certificate is the old PC only).
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Item 9: `src/client/TouchControls.luau` (`Touch.gauge`'s `why`), `src/client/FlightHUD.luau` (the trigger rows), `src/client/PickOne.luau` (`claim`), `src/client/TreasureMap.luau` and `src/client/DailyGiftScreen.luau` (`say`), `src/client/SettingsScreen.luau` (`NotSaved`, `MatchTipsOne`), `src/client/Hangar.luau` (`save`), `src/server/HangarService.luau` (`message`, `REFUSALS`, `devRefuse`).
- Pop-ups, for item 10: `src/client/RewardNotice.luau`, `src/client/ChestOpening.luau`, `src/client/MenuController.luau` (line with `RewardNotice.offer`), `src/client/PaperUI.luau` (`POP`).
- Pictures from this session: `.planning/item9-*.png` and `.jpg`, `.planning/chest-prize-paper-back-phone.jpg`, `.planning/settings-phone-launch-throw-fixed.jpg`.
