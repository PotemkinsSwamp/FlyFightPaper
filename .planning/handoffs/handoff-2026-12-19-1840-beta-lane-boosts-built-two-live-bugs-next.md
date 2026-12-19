# HANDOFF — 2026-12-19 — Beta lane: boosts and the shop are whole in First Fold; next, two bugs Alan met in the live game

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/BoostsScreen.luau, src/client/MenuController.luau, src/server/ProfileService.luau, src/shared/ProfileSchema.luau, config/gameplay.json, config/commerce.json, assets/ui/shopdeals, docs
**Time:** 2026-12-19 18:40 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: the two bugs Alan met playing the published game, in his words on
[the playtest note](../../docs/playtests/2026-12-19-live-game-first-look-after-the-shop.md): **(1)** the Hangar open when a match ends: the camera flickers, the vote
comes up over it, he can't vote or leave until the next match; **(2)** he joined with the Toilet Roll and could not launch, with no "Click or flick your plane to fly".
Done when each is seen happening, its cause named, fixed, and played through in Studio (PC and phone) without it.

> Read on demand: AGENTS.md → this file → the playtest note above. Memories: look-before-explaining, alan-test-room-no-tutorial, mute-studio-tests, fix-reviewer-findings-before-showing.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `0f653647f` (the Steam lane's); the hook pushes. `git log --oneline -3`.
- Tests: **1,062 passed, 0 failed** (outside Studio, 2026-12-19 about 18:28). [How](../../docs/workshop/testing.md): it tests the last commit; `FFP_GAME=D:/FlyFightPaper` for uncommitted work.
- **Live is version 2248, published 18:03, not by a Claude session, in the middle of my build.** It holds the shop without its pictures and kept boosts without the page to
  start them. `python tools/place_versions.py`. **First Fold is whole again since 18:30; I told Alan he can publish now** and then restart the servers; not done at 18:37.
- **Never roll the live game back:** saves opened on 2248 carry number 25, which older code refuses.
- First Fold is open in Edit, Rojo connected; `DevMute` and the device simulator are off.
- Cost: no helpers, no Codex; about an hour; one disk-wide search stopped. Context near 63%.

## NEXT ACTION + PLAN
1. **The two live bugs** (START HERE).
   - Clue for 1, from the code, not yet seen: `HangarStage` (`step`, `aim`) and `WinnersCutscene` both set the camera every frame, and nothing puts the Hangar away when the
     results begin (`RoundEnd.update`, `MenuController` render). The vote needs flying through a ring or 1, 2, 3 (`RoundEnd`), which the open Hangar seems to block. Check the other full
     screens the same way (shop, Boosts, Missions, map, calendar, Settings, the Menu's clipboard): they can be open at a match's end too.
   - For 2: the words are `DeskHangar`'s plate; find what hid them while the mechanic still worked. Try joining at each point of a round (results and vote too) with a
     ready-made plane picked before. It may belong to 2248's half-built code: say so if so.
2. Alan's publish if not done, servers restarted, then both bugs tried in the real game.
3. **The seven deal products:** made, **off sale**. To switch the deals on: `python tools/make_products.py --sync --live --only deal_`, then `enabled` for each `deal_...` in
   `config/commerce.json`, `python tools/generate_config.py`. The app's safety check stopped the on-sale step this session; it needs Alan's word for exactly that.
4. Roadmap 27: the new-player run and his four looks. 28: preview folders out (`ServerStorage.ClaudePreview`, `ClaudeShowroomPreview`), his publish, the live test. Frame rate with 12 planes: another day.

**Holds, his explicit go each:** putting products on sale, uploads, publish, place saves by hand, the live testers' list, shop prices and any new product, taking the screen
beyond check Plays, new mechanics or numbers he hasn't asked for. **Never press a Robux button, practice buys included.** Codex only for pictures and big visual work unless he asks.

## DECISIONS & WHY
- **Boosts** (his yes to the note with all three suggestions): kept until used, bought ones too; time that was running goes back as a kept boost; buying 2x Forever turns kept ones
  into Paper at 2,000 an hour. [Decision](../../docs/decisions/2026-12-19-boosts-wait-until-you-use-them.md).
- **The note never shows over a match** and waits for a prize's own show to end; the in-match Menu's count tells it there.
- **Boosts sits under Rewards**, not beside it: the spot beside is the Free chest's. Its count is green (ready to use); red marks are things to collect.
- **Bots** (his words: "a little annoying"): one challenge in about one round in three (was every round); a drawing after 10% of folds (25%), answers 25% (50%). My numbers, his look owed.
- **One "Weekly deal" picture for all seven products** (his idea).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; words and papers fit, checked on screenshots; commits by exact path (the Steam lane commits here too).

## CARRY NOTES / GOTCHAS
- **Rojo puts every edit in First Fold at once**, so a publish in the middle of a build ships half of it. Tell Alan at the start of work on the save or the server, and again when it is whole.
- **Alan's own account owns both 2x Forever passes**: boosts turn into Paper on it. Dev switch to the level account (no passes since today), then Dev > Rewards > Get two boosts.
- The outside test runner can report an old log as a pass when its engine fails to start: delete `D:/FlyFightSteam/build/tests.log` first.
- Not tested: points doubling in a flown match (the tests cover it), a real buy, a real phone, a match with the calmer bots, "Use all now" with more than a few.

## WHAT SHIPPED / OTHER QUEUED
- `c394f4dae` Boosts wait until you use them: kept in the save, a Boosts page with Use, and a "Use now or Keep" note
- `eba6f2bb3` The live version since 18:03 holds half-built work: what is in it and how to fix it
- `07282dcc1` Shop pictures uploaded, seven Weekly deal products made (off sale), bots challenge and react less; Alan's notes from the live game
- this handoff's commit: his details on the two bugs, LATEST. Queued: the plan above.

## KNOWLEDGE UPDATED
- Systems: economy and shop (boosts, the shop's state), menus and HUD, saving (schema 25). Decision: boosts. Playtest: the live game. Lessons: half-done work in First Fold.
  Testing page: the runner, the level account. Telemetry plan, roadmap 31, STATE. Checker: docs OK.

## POINTERS
- Pictures: `.planning/boosts/`. Code: `BoostsScreen.luau`, `MenuController.luau` (`offerBoosts`, render), `HangarStage.luau`, `RoundEnd.luau`, `WinnersCutscene.luau`, `DeskHangar.luau` (the plate, about line 812).

## AAR
- Planned: the note, his yes, build, play, show. Actual: that, plus the uploads, the products, calmer bots and his live notes.
- Went wrong: the first test run on my code read an old log and looked like a pass (caught the same minute, and the real run then found a real bug). I did not warn him that
  First Fold was half built while I worked, and a publish landed then.
- Cost check: fair; about a dozen short Plays for a page with two sizes.
