# HANDOFF — 2026-12-02 — Gift Calendar built and approved in Play; the map's Spin is broken; tally help next

**Labels:** kind=ui+product · lane=beta · branch=main · issues=none · areas=src/client/{DailyGiftScreen,GiftCalendarLayout,PaperUI,TreasureMap,MenuController}.luau, src/first/UIAssets.luau, assets/ui/dailygift, .planning/daily-gift, docs/decisions, docs/systems/economy-and-shop.md, docs/workshop/lessons.md
**Time:** 2026-12-02 02:30 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (hours of play, back every day). Alan approved the Gift Calendar in Play. First fix two things he found on the Treasure Map's chest: **Spin! freezes and never spins** (it waits up to 6 s in `PickOne.luau` `claim("spin")`, ~line 300, for the server's `PlaytimePrize`; either no answer comes or its `wheelIndex` has no matching slice since the wheel's slices changed in the eighth round), and **"Pick one!" must sit behind the pencil** (title piece ~line 190). Done when a Spin turns the wheel and pays in Play (Alan's go for Play), and the pencil draws over the title.

> Read on demand: AGENTS.md → this file; [decision note](../../docs/decisions/2026-12-01-aim-for-the-charts-loop.md) (tenth round and after), [tally plan](../../docs/plan/TALLY-MARKS-PLAN.md). Skills: design-theory, player-psychology. Memories: no-flat-paper-edges, overlays-catch-taps, white-lettering-on-paper, match-the-approved-concept, concept-pieces-from-codex-sheets, alan-does-play-checks, mute-studio-tests.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main`, pushed (the hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: not re-run this session (no rule code changed; last 836/836, 2026-12-02 in Play). Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Play server (DevMute first; Alan's go for Play).
- Studio "FlyFightPaper(First Fold)" in Edit matches HEAD (all changed files pushed with `tools/studio_push.py`; Rojo plugin not connected). Preview leftovers and Studio's local `content\textures\dailygift` copies removed. Place NOT saved (Alan's go). Never touch his Chum-a-Chum Studio.
- Uploads (Alan's go each): Gift Calendar v1 (3), v2 (4), v3 (4) pictures; only v3 is used (`src/first/UIAssets.luau` `dailygift`; records `assets/ui/dailygift/uploads/*-v3.json`). Uploads need Norton's certificate joined to certifi for the one command (lessons, "Norton").
- Cost this session: ~20 Codex picture jobs (~600k Codex tokens, Alan's ChatGPT plan); two Opus reviewer passes (163k, 131k tokens); no Play runs of mine. Primary context ~90% at handoff.

## NEXT ACTION + PLAN
1. The Spin freeze and the title-behind-pencil fix (above). Find which side fails first (server answer vs `slices[result.wheelIndex]`), fix the cause, then Alan's Play look.
2. **Tally-mark help, Alan's design** (decision note): on a player's first game only, when the report card is up, dim everything else, hold the card, an arrow points at the tally box and explains what marks are, how they work (1 a match, 2 for the top half, +1% Paper each up to 20, away 15 minutes rubs them out). Every game after: a small "?" in the box's bottom-right corner; a click anywhere on the box pops a note in the middle of the screen. Picture first (design-theory), then build (`RoundEnd.luau` tally box; `PaperUI.pointArrow` exists).
3. Desk carving: picture of the marks scratched in rough on the pilot's left of the runway, then build (handoff of 2026-12-02 gift-on-join, step 3).
4. A read-only review of the saving changes before go-live (`403b7bdda..HEAD` server/shared).
- **Stop rule:** one reviewer pass per new picture; trade-offs go to Alan as a list.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (Alan's words in the decision note)
- **Gift Calendar** picked over a paper chain and a gift shelf (those were "too many assets"); no doors or wrapped presents (they hide the rewards). Claimed days scratched out in thick red crayon, drawn stroke by stroke after today's day pops and settles.
- **Moves like the Treasure Map** (today hops; the Golden Star chest's star bobs, rays pulse). The map's movement helpers moved into `PaperUI` (`mover`, `pop`, `pressable`, `sway`) so both screens share them.
- **Overlay** over the menu or map that opened it (`MenuController` keeps `paper[state.giftFrom or "home"]` under it); it catches every tap; only its X goes back. Tapping today's day claims too.
- **No flat paper edges, white lettering with a dark edge, layered soft shadows** (see memories). The old page's "next free save" and "back to Day N" lines left out (the save note says both).
- Pieces packed at 1.5x and sharpened; title and "Claim!" drawn as art by Codex.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `design-theory` before any screen; `match-the-approved-concept`; the memories above.

## CARRY NOTES / GOTCHAS
- The Gift Calendar's phone size is unchecked; its day labels are small on a phone (reviewer 2026-12-02).
- v1/v2 gift uploads are unused (left on the account).
- Codex still cannot save files: pictures from `%USERPROFILE%\.codex\generated_images\<session>\`.
- Edit previews: `require` caches UIAssets (clone + `gsub` ids); local textures keep the first version (copy each under a new name). Lessons.
- STATE.md is still far over 60 lines: trim at the next full rewrite.

## WHAT SHIPPED / OTHER QUEUED
- `90e3ac6ae` Daily gift page: three themed concepts for Alan's pick
- `182ed62da` Gift Calendar picked (no doors, days crossed off in crayon)
- `a55e57419` Thick red crayon cross-offs; claim animation, liveliness and tally-help design noted
- `376041e50` Daily gift becomes the Gift Calendar; Treasure Map's movement shared through PaperUI
- `63af4b372` Drop Codex run logs from the gift build folder
- `dd812785a` Reviewer's fixes
- `7c34f40df` Gift Calendar pictures uploaded (v1)
- `133cadae7` Layered with shadows, sharper, bigger drawn Claim
- `fa491b6ae` v2 pictures uploaded
- `e67522ca4` Notes: old lines left out, layered look; lessons
- `3340365de` Overlay, hand-torn plates, soft shadows, white lettering, tap today to claim
- `b74a11178` v3 pictures uploaded
- `bff3846cd` Decision note: overlay, tap to claim, no flat edges, white lettering
- `36af76978` Gift Calendar catches every tap
- `8bf72ee6e` Gift Calendar approved in Play; STATE updated
- This handoff's commit (docs check-up, lessons, LATEST).
- Queued from before: first three minutes; plane mastery; weekly and surprise events; come-back reminders; launch plan after 2026-12-15; phone sizes of ranks; Alan's 7 saved-day products in the Creator Dashboard.

## KNOWLEDGE UPDATED
- decisions/2026-12-01-aim-for-the-charts-loop.md: tenth round + second notes + approval. plan/DAILY-GIFT-PLAN.md: the Gift Calendar. systems/economy-and-shop.md: DailyGiftScreen and GiftCalendarLayout rows. systems/menus-and-hud.md: PaperUI's movement helpers. workshop/lessons.md: local previews, paper shadows, overlays catch taps, never stretch torn paper. state/STATE.md: top bullet. Memories: three new. Checker: OK.

## POINTERS
- Code: `src/client/DailyGiftScreen.luau`, `GiftCalendarLayout.luau` (made by `.planning/daily-gift/build/pack.py` after `cut.py`, `roughen.py`), `PickOne.luau` (the Spin), `MenuController.luau` (`render` under-screen).
- Pictures: concept `assets/ui/dailygift/concept/calendar.png`; built `.planning/daily-gift/build/studio-v3.jpg`; Codex briefs `.planning/daily-gift/build/sheet-*.txt`.
- Previous: `handoff-2026-12-02-beta-lane-gift-on-join-tally-box.md`.
