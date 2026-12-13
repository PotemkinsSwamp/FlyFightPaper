# HANDOFF — 2026-12-12 — The capsule is published; small things 7 and 8 done, bots fight back, item 9 half done

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/Audio.luau, src/client/MenuController.luau, src/client/EmoteShop.luau, src/client/TreasureMap.luau, src/client/DailyGiftScreen.luau, src/client/MissionsScreen.luau, src/client/HangarChests.luau, src/client/MenuBoard.luau, src/server/BotService.luau, src/shared/BotTactics.luau, config/gameplay.json, docs/systems, docs/decisions, docs/plan
**Time:** 2026-12-12 21:07 -05:00

★ START HERE: The goal is a finished beta. Alan saved and published the time capsule himself. Since then the small things on `docs/plan/BETA-ROADMAP.md` section 1b went one by one: items 7 and 8 are done, the bots fight back (his ask), and item 9 is half done. Open by finishing item 9: words on the phone's FIRE and BOOST buttons, and the rare refusals whose server words never show. Done when Alan has looked at them. Then items 10 to 13.

> Read on demand: AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md` section 1b and `docs/systems/menus-and-hud.md` "Rules" (the item 9 list). Skills before any screen: `design-theory`. Memories: transition-sounds-on-every-ui, text-fits-its-box, mute-studio-tests, play-runs-to-check-are-authorized, alan-does-play-checks, whats-next-list.

## STATE (verify before acting)
- HEAD `16ab466b4` on main plus this handoff's commit; pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 946 of 946 passed in Play at `ec13a489a`. Later commits (`bc9221ad8`, `7aecdb6e0`, `beaa71c5c`) changed client screens only; `7aecdb6e0` booted clean in Play, **`beaa71c5c` (item 9's six buttons) was never run in a Play of mine**: Alan tapped through it in his own Play and said "looks good to me". Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Alan's own Play was running at the last check; `DevMute` is cleared; nothing of mine in the place. Rojo serve answers on port 34872 and was syncing all session.
- **The published game has the time capsule only.** Everything in WHAT SHIPPED below is in Studio, not saved, not published.
- Cost: one read-only search agent (Explore, about 296,000 tokens, the greyed-buttons audit); one bots-only match in the background; about fourteen short muted Plays. Primary's context at handoff: about 42%.

## NEXT ACTION + PLAN
1. **Finish item 9.** (a) The phone's FIRE and BOOST buttons say "Reloading", "Too hot", "Empty" (Alan approved the words; they need a phone-size picture checked before he sees them). (b) The rare refusals show the server's own sentence: "Pick one!" Take or Spin, the Gift Calendar's Claim, Settings not saved, Save & fly (the Hangar closes before the reply shows). Proof: each seen in Play, then his look.
2. **Items 10 to 13** in the roadmap's order: pop-ups pop in; the plane shown changing after a mid-match Hangar change; the kill feed marks your own rows; a crash right after a hit always credits the hitter. Each needs his look before the next.
3. **Known bugs:** the Shark's fin through walls; the shake with slow planes.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC. The three shop-tied buttons found by the audit ("Get Paper" doing nothing, Emotes with a price and no Buy, the fold card's "Buy now") wait on his go for the shop.

## DECISIONS & WHY (this session)
- **Folded muffle (item 7), third try accepted** ("the muffle's good now"): every sound, the music too, loses all its high and most of its middle while you are folded, and fades back over one second. First try was too weak ("just kind of fades out"); second faded the music to nothing ("it didn't muffle"). Numbers in `Audio.luau` (`MUFFLE`).
- **Bots fight back** (Alan: "if you attack them, they just run away ... no difference between the ace and the rookie"). Shot at, a bot rolls to make its attacker its target (Ace 90%, Veteran 75%, Regular 40%, Rookie 15%); it runs only under 40% health. It learns where from the shots, like a player's red marker. He flew against them: "they're where they're supposed to be". [Decision](../../docs/decisions/2026-12-12-bots-fight-back.md).
- **Item 8 grew into a rule** (Alan): everything that opens gets a transition sound by what it is made of (paper, board, the Emotes cart); an animated close gets one too. The Emotes page opens in one go: half a second of cart, then the TV clicks on with Toy Pilot. Chests on the board sound and Settings on the paper sound are Claude's calls, told to him.
- **Item 9's reasons reuse words and paper each screen already has** (the map's "Next stop" line, the Gift Calendar's bottom plate, the chest page's status line), so no new paper was drawn.
- **The street behind the menu** (Gift Calendar opened from the Treasure Map) was an old fault: the main menu was hidden and never shown again. It now stays behind both.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player. Design pass on enlarged crops before he sees a new screen piece.

## CARRY NOTES / GOTCHAS
- **Unanswered:** did the welcome show once on his phone after the publish? Asked twice, no answer. The join log (`LoadTimes`, see lessons) can show whether his phone got the new version.
- Item 9's used-up Swap ("No swaps left today") is the one state he may not have reached; "Unlocks at level N" on the small preset tapes shrinks to fit and was not measured.
- Not given an opening sound: the Range, the "waiting for a desk" note. Not audited for greyed buttons: the Range board, the Training board.
- A chat-script error (`BubbleChat`, line 759) showed in the bots-only match's log; not looked into, not in our code.
- While Alan's own Play runs, the tool cannot reach Edit and a Play of mine would end his: say what was not run (lessons, new section).
- Commit `3c53a8be4` (the Prestige disclosure flag) came from another lane during this session.
- Still owed from before, unchanged: his look at the box from the desk camera on PC; top half of the whole scoreboard or of your own team; the Noob Blade in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's picture of the trail since the swirl change.
- STATE.md is at its 60-line limit.

## WHAT SHIPPED / OTHER QUEUED
- `69a9822dd` Sound is muffled while you are folded, until you are back at your desk
- `64170303a` Folded: the music fades right out and the rest is truly muffled; Dev rows to set it by ear
- `be892c1d6` Folded: the music stays and is muffled with the rest; the muffle fades off over a second
- `6dbd64dfb` The folded muffle is settled: its Dev rows come out, item 7 done
- `1da658ce1` Bots fight back when shot at; they run only when hurt
- `7ca1663c1` Bots fight back: Alan flew against them, they are where they should be
- `202dfb6ce` Reward pages open with one short paper sound; three to pick from by ear
- `5b7c1e031` Opening sounds by what a page is made of; the main menu stays behind the Gift Calendar opened from the map
- `ec13a489a` Opening sounds on the last silent pop-ups and on the invite note turning back; the rule for every screen
- `bc9221ad8` Emotes opens with cart sound 3, cut to half a second
- `7aecdb6e0` Emotes opens in one go: the cart rolls in, then the TV clicks on with Toy Pilot
- `f8ba7a4fe` Item 8 done: opening sounds
- `beaa71c5c` Buttons that can't be used say why (six of them)
- `16ab466b4` Item 9: Alan's look at the six say-why buttons
- Queued, needs his go: a place save and a publish of all of the above; the shop-tied buttons.

## KNOWLEDGE UPDATED
- `docs/systems/sound-and-effects.md`: the folded muffle; opening sounds by material and the rule for every future screen.
- `docs/systems/bots.md` and `docs/decisions/2026-12-12-bots-fight-back.md` (new, listed in the README): fight back, run only when hurt.
- `docs/systems/menus-and-hud.md` "Rules": buttons that can't be used say why; what is built, what is left, what is on hold.
- `docs/plan/BETA-ROADMAP.md` section 1b: items 7 and 8 struck, item 9's state.
- `docs/workshop/lessons.md`: checking screens and sounds without Alan's mouse; the search agent's cost.
- `state/STATE.md`: the time capsule line (published; the small things since).
- Memory `transition-sounds-on-every-ui` (new).
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Sounds: `src/client/Audio.luau` (`MUFFLE`, `Audio.opened`, `pageOpen`, `boardOpen`, `cartOpen`); pages' sounds in `src/client/MenuController.luau` (`OPENS`, `Menu.show`).
- Bots: `src/server/BotService.luau` (`b.avenge`, the shot-at block), `src/shared/BotTactics.luau` (`onShot`), `config/gameplay.json` (`fight_back`, `run_below_health`).
- Item 9: `TreasureMap.luau` and `DailyGiftScreen.luau` (`say`), `MissionsScreen.luau` (the greyed Swap), `HangarChests.luau` (the status line), `MenuBoard.luau` (`waiting`). For the phone buttons: `src/client/TouchControls.luau`, `src/client/FlightHUD.luau`.
