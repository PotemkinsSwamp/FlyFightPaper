# HANDOFF — 2026-12-02 — Daily gift opens on joining, tally box on the report card, dev buttons; the gift page needs a new look

**Labels:** kind=ui+product · lane=beta · branch=main · issues=none · areas=src/client/{DailyGiftScreen,MenuController,RoundEnd,DevTools,ShopScreen}.luau, src/shared/{TallyMarks,DevClock}.luau, src/server/{HangarService,RoundRuntime,MatchService,ProfileService,ProfileRuntime}.luau, tests/unit, docs/plan, docs/decisions, .planning/tally-marks
**Time:** 2026-12-02 01:05 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (hours of play, back every day). Alan tried the wired gift page and rejected its look ("just a piece of notebook paper", hidden under the map) and moved the gift to joining (built). Next: **2-3 concepts for a themed daily gift page** built from our own art the way the Treasure Map was: all 28 days visible, day 28's Golden Star chest shown big, plain words on what playing every day leads to, and a claim moment with movement. Done when Alan picks one; then build it.

> Read on demand: AGENTS.md → this file; [daily gift plan](../../docs/plan/DAILY-GIFT-PLAN.md), [tally plan](../../docs/plan/TALLY-MARKS-PLAN.md), [decision](../../docs/decisions/2026-12-01-aim-for-the-charts-loop.md) (ninth round). Skills: design-theory, player-psychology. Memories: offer-pieces-catch-the-eye, plan-before-building-features, visual-qa-before-showing, load-first-reuse-art, codex-for-pictures-and-blender, alan-does-play-checks, mute-studio-tests.

## STATE (verify before acting)
- HEAD `e46ec7c0b` + this handoff's commit on `main`, pushed (the commit hook copies to GitHub; "no upstream" from `git push` is expected). Confirm: `git rev-parse --short HEAD`.
- Tests: **836/836 pass** (2026-12-02, in Play, after all changes). Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Play server (DevMute on first, off after; Alan's go for Play).
- Studio "FlyFightPaper(First Fold)" in Edit, matches HEAD (every file pushed with `tools/studio_push.py`; Rojo plugin still not connected). Preview leftovers removed; DevMute cleared. Place NOT saved (Alan's go). Never touch his Chum-a-Chum Studio.
- Cost this session: one Opus reviewer (124k tokens, 78 s; found 4 faults, 3 real, fixed); one Play run (tests); ~25 Edit previews; no uploads, no Codex, no web. Primary context ~46% at handoff.

## NEXT ACTION + PLAN
1. **Gift page concepts** (above). design-theory + player-psychology first; reuse loaded art (load-first-reuse-art); Codex may draw concept pictures (it can draw, not save files: copy them in by hand). One reviewer pass per picture, then show Alan. The page pops up on joining already (`MenuController`), Claim / Save / No thanks already reach the server: only the look changes.
2. **How the game explains tally marks:** Alan turned down both a sticky note on the report card and a match tip ("it can't be either of these"). Bring 2-3 new ideas in words (explain-plans-in-text) for his pick; must also carry "leave for 15 minutes and they rub out".
3. **Desk carving:** picture of the marks scratched in rough (each bundle at its own angle, uneven spacing, not a neat row), on the pilot's left of the runway looking out of the hangar, only the marks held. Then build: the server draws it on the player's desk from `p.home` (`FlightService`, seat's desk) with `TallyMarks` + `carved` colours; it updates with the `TallyMarks` attribute; nothing for bots. Preview recipe: part on the desk top, `SurfaceGui` Top face, see lessons (Top-face canvas turns).
4. Alan's Play look at what's built: gift pops up on joining (F8 "Dev: next day" shows it again), the tally box (F8 tally buttons; the in-match red "end" buttons count as a full match), team-round note score.
5. Then: a read-only review of the saving changes before go-live (`403b7bdda..HEAD` server/shared, now including `devTally`'s rub-out op and `claim`); the first three minutes; plane mastery; weekly and surprise events; come-back reminders; the launch plan after 2026-12-15.
- **Stop rule:** one reviewer pass per new picture; trade-offs, not faults, go to Alan as a list.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (Alan's words in the decision note, ninth round)
- **Gift opens on joining, Claim button, no match needed:** "every other Roblox game does"; joining counts as a day played for Roblox's ranking; playtime is the map's and tally marks' job. The report card's "Day N gift" line went with the old rule.
- **Desk marks on the desk, not the hangar:** the hangar is a curved paper arch, so a taped tag was the only way on it; Alan then chose the desk top. Only held marks there; the report card keeps all 20 faint ("the silhouette").
- **Team rounds:** your card's box shows your marks; your team's score moved into your card's teacher's note ("Blue team wins! 1240 to 980"); the other card keeps its score box (my lean, unchallenged).
- **Studio dev end counts as a full match** for the presser (`devFull`): Alan won't play 8-minute matches to test.
- **`DevClock`:** one day clock for server and client so "next day" moves the gift, missions and timers together (Studio only).
- **Tally rub-out op allows only minus all 20** (dev button; leaving 15 minutes does it at join).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `design-theory` before any screen, `player-psychology` for reward changes; memories above.

## CARRY NOTES / GOTCHAS
- The reviewer measured report-card words from a shrunken Edit preview: real size is 680 x 900 at 1080p (lessons).
- Python edits on Windows: read/write with `newline=''` or the CRLF/LF mix makes `assert old in s` fail.
- `TallyMarks` returns `set, pieces`; `RoundEnd` fills new marks once the card is on screen (waits up to 40 s for it).
- The gift page's phone sizes are still unchecked (moot if the redesign replaces it).
- STATE.md is still far over 60 lines: trim at the next full rewrite. Lessons' Norton upload note appears twice: merge.
- Queued from before: phone sizes of ranks; first minutes on a phone; an invite to a brand-new account; skins' phone check after a publish; Alan's 7 saved-day products in the Creator Dashboard.

## WHAT SHIPPED / OTHER QUEUED
- `8dbde8d8e` Daily gift page opens from the map and on join for missed days; Save/No thanks reach the server; report card shows the day's gift; Shop's old gift row removed
- `646466397` Tally marks drawing and pictures for Alan's OK (report card box, carved into the desk)
- `e46ec7c0b` Daily gift pops up on joining and Claim opens it; tally marks on the report card; Studio dev buttons for tally marks and the next day, end buttons count as a full match
- This handoff's commit (STATE, lessons, LATEST).

## KNOWLEDGE UPDATED
- decisions/2026-12-01-aim-for-the-charts-loop.md: ninth round. plan/DAILY-GIFT-PLAN.md: opens on joining. plan/TALLY-MARKS-PLAN.md: desk spot, report card built. systems/economy-and-shop.md: dated lines, dev buttons, `TallyMarks` + `DevClock` rows. workshop/lessons.md: Top-face SurfaceGui turn; Edit preview scale. state/STATE.md: top bullet. Checker: OK.

## POINTERS
- Previous: `handoff-2026-12-02-beta-lane-reward-screens-approved.md`.
- Code: `src/client/DailyGiftScreen.luau`, `MenuController.luau` (pop-up), `RoundEnd.luau` (`heading`: tally box), `src/shared/TallyMarks.luau`, `src/shared/DevClock.luau`, `HangarService` (`claimDailyGift`, `devTally`, `devNextDay`), `RoundRuntime` (`endMatch` devFull).
- Pictures: `.planning/tally-marks/` (report card box, desk carving: too neat), `.planning/daily-gift/` (the rejected page).
