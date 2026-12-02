# HANDOFF — 2026-12-02 — Daily gift page, save note, map button and wheel approved; tally marks get Alan's new spots

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client/{DailyGiftScreen,TreasureMap,PickOneLayout}.luau, src/first/UIAssets.luau, .planning/playtime/{wheel_face,pack_pick}.py, .planning/daily-gift, docs/decisions, docs/plan/TALLY-MARKS-PLAN.md, docs/systems/economy-and-shop.md
**Time:** 2026-12-02 00:20 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (hours of play, back every day). Alan approved the daily gift page (`DailyGiftScreen`), its "save your streak?" note, the map's "Daily gift" button and the redrawn wheel (uploaded). First: wire the page in. The map's button opens it and its X goes back. On join, when missed days wait, the page opens with the note; Save/No thanks reach the server; the report card shows "Day N gift: +X". Done when it runs in Studio (Edit compile check, then Alan's Play look) and tests still pass.

> Read on demand: AGENTS.md → this file; [daily gift plan](../../docs/plan/DAILY-GIFT-PLAN.md), [tally plan](../../docs/plan/TALLY-MARKS-PLAN.md), [decision](../../docs/decisions/2026-12-01-aim-for-the-charts-loop.md) (eighth round). Approved pictures: `.planning/daily-gift/1-6`. Memories: plan-before-building-features, load-first-reuse-art, visual-qa-before-showing, text-fits-its-box, alan-does-play-checks, mute-studio-tests.

## STATE (verify before acting)
- HEAD `222ad5add` + this handoff's commit on `main`; the commit hook copies to GitHub (`git push` alone says main has no upstream: expected). Confirm: `git rev-parse --short HEAD`.
- Tests: 836/836 last run 2026-12-01 in Play; this session changed client screens only. Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Play server (Alan's go for Play).
- Studio "FlyFightPaper(First Fold)" (id changes per launch) in Edit; Rojo plugin still NOT connected; every changed file pushed with `tools/studio_push.py` (Studio matches HEAD). Preview leftovers removed (StarterGui empty, no clone in ServerStorage). Place NOT saved (Alan's go). Never touch his Chum-a-Chum Studio.
- Wheel face uploaded: `rbxassetid://103666941718225` (Roblox showed "Reviewing" at upload); `UIAssets.playtime.pick.wheel` and `PickOneLayout` slices swapped together.
- Chart tracker: saves `.planning/charts/YYYY-MM-DD.json` daily until 2026-12-15.
- Cost this session: one Opus reviewer (153k tokens, 3 min: found real faults, all fixed); one free upload; no Codex, no web, no Play runs; ~30 Edit-mode previews. Primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. **Wire the gift page** (above). `MenuController`: create `DailyGiftScreen`, give `TreasureMap` an `api.gift` (its button shows only then), `show({gift, today, prestige, now})` from the profile and server time (refresh the clock each second while it shows). Save/drop → the server's existing gift answer (the Shop's claim button answers "save"/"drop"; check `HangarService`/`ProfileService` for the exact action). A save needing Robux answers `robux_needed` until Alan makes the 7 products. Remove the old gift row from the Shop (the plan moves it out).
2. **Tally pictures for Alan's OK** (design-theory first; reviewer pass before showing): (a) the report card's top-right box (now "Your place" / team score) becomes the tally box: all 20 marks drawn faint, the earned ones filled in, the new one filling in at the card, "+7% Paper" beside them; your place stays readable in the table. Team rounds use that box for the team score today: decide and say. (b) Marks etched on the FRONT of the player's hangar at their desk, for other players to see. Drawn strokes, not font bars (Edit test 2026-12-02: thin rounded frames, slight tilt, fifth stroke across at about 62°, read as real tallies). Then build both.
3. Read-only review of the saving changes before go-live (one pass on `403b7bdda..055045b47` server/shared: save version 20, `seen`/`tally`/`dailyGift` operations, the join-time map decision).
4. Alan's playtest once 1-2 are in.
5. Then: the first three minutes; plane mastery; weekly and surprise events; come-back reminders; the launch plan after 2026-12-15.
- **Stop rule for reviews:** one reviewer pass per new picture; when what's left are trade-offs, not faults, show Alan with that list.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (Alan's words in the decision note, eighth round)
- **Tally marks take the report card's "Your place" box:** the place is readable in the table already. All 20 shown faint and filling in, so players see there's something to fill.
- **Desk marks on the hangar's front:** they only matter for others to see.
- **Gift page clock stays "New gift in 7:12:05"** (Alan chose it over minutes; the minutes-only rule is for prize and map lengths).
- **Map footer "A new map every day." removed:** no longer true. Its spot holds a quiet cream "Daily gift" button (the reviewer judged yellow too loud next to Collect all). Hidden until wired.
- **Wheel:** the Sticker chest slice keeps its words (threshold 25°). The two thinnest slices' pictures stack (Blue Ribbon moved in from the rim) so each sits on its own slice. The 0.5% slice is a hairline by design.
- **Map label sizing:** a line may be as wide as 3x its letter height, so "32 min"/"64 min" (the concept had "1 h"/"2 h") aren't tiny; every other label unchanged.
- **Day cards use the cut-paper picture 9-sliced:** stretched tall, its edges smeared into grey bands.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `design-theory` before any screen, `player-psychology` for reward changes; memories above.

## CARRY NOTES / GOTCHAS
- Previewing screens in Edit: method in [lessons](../../docs/workshop/lessons.md) ("A whole menu screen, no Play").
- Uploads on this PC: Norton re-signs HTTPS. Use the `REQUESTS_CA_BUNDLE` bundle (lessons line ~72). That lesson appears twice (also ~1359): merge them at the next docs pass.
- Phone sizes of the gift page not checked yet (sheet scales to about a third on phones): check in the wiring step.
- Rojo plugin disconnected: `python tools/studio_push.py <id> <file> 'game.<path>'`; it can't create scripts (make an empty ModuleScript with execute_luau first, as done for DailyGiftScreen).
- `.planning/playtime/pack_pick.py`'s preview words are hard-coded: update them if the wheel's prizes change again.
- STATE.md is still far over 60 lines: trim at the next full rewrite.

## WHAT SHIPPED / OTHER QUEUED
- `222ad5add` Daily gift page and save note (approved pictures), wheel redrawn to the real chances and uploaded, map labels fit "32 min"/"64 min"
- This handoff's commit (docs check-up, STATE, LATEST).
- Queued (from before): phone sizes of ranks; time the first minutes on a phone; an invite to a brand-new account; skins' phone check after a publish; Alan's 7 saved-day products in the Creator Dashboard.

## KNOWLEDGE UPDATED
- decisions/2026-12-01-aim-for-the-charts-loop.md: eighth round. plan/TALLY-MARKS-PLAN.md: report card box, hangar front. systems/economy-and-shop.md: dated line + DailyGiftScreen in the Code table. workshop/lessons.md: whole-screen Edit previews. state/STATE.md: top bullet. Checker: OK.

## POINTERS
- Previous: `handoff-2026-12-01-beta-lane-rewards-server-built.md`.
- Code: `src/client/DailyGiftScreen.luau` (`show`, `saveNote`), `TreasureMap.luau` (gift button, label sizing), `.planning/playtime/wheel_face.py`, `CommerceRules.gift*`.
