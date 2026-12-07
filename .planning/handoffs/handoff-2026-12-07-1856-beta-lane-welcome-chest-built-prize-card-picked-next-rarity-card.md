# HANDOFF — 2026-12-07 — Welcome chest built to Alan's notes; prize card picked (Hangar rarity card); next build that card

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/client/WelcomeChest.luau, src/client/ChestOpening.luau, src/client/MenuController.luau, src/server/ProfileService.luau, src/server/RoundRuntime.luau, src/server/HangarService.luau, config/economy.json, docs/systems/economy-and-shop.md, docs/decisions
**Time:** 2026-12-07 18:56 -05:00

★ START HERE: Goal: a public beta that can reach the charts and go well. Next: **replace the chest opening's prize card** (the taped notebook sheet, `hangarShelf.statsWide` in `ChestOpening.luau` ~line 94) with **the Hangar's big rarity card** Alan already approved (tier colour, sharp printed picture of the skin/trail, name and rarity on its small plates, Wear / Done under it; reuse the existing pieces, nothing new drawn or uploaded) — it is shared by every chest (shop, binder, Hangar chests, welcome chest). Done when Alan has watched it in Studio (Dev > Rewards > Welcome chest runs straight to the prize) and OK'd it.

> Read on demand: CLAUDE.md → AGENTS.md → this file; the [decision](../../docs/decisions/2026-12-07-prize-card-hangar-rarity-card.md); where the rarity card is built today (Hangar / fold cam: grep `rarity` card code in `src/client/`); `design-theory` skill before building. Memories: watch-in-studio-not-films (new), skin-trail-cards-from-the-game, load-first-reuse-art, text-fits-its-box, alan-does-play-checks, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD = this handoff's commit on top of `6625ef641` (main; the commit hook pushes to GitHub). The skins lane commits to main too. Confirm: `git log --oneline -4`.
- Tests 916/916 in Play. Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper; "Chum-a-Chum" is Alan's other project): Edit, DevMute clear, scripts match HEAD **pushed with `tools/studio_push.py`** — Rojo's Studio plugin is NOT connected (a `rojo serve` runs in the background from this session; it needs Alan's Connect click). Not saved to Roblox since version 1553.
- Banner picture is a **Studio-only local file**: copied to `%LOCALAPPDATA%\Roblox\Versions\version-8d7a1009c17e4ff8\content\textures\welcome\banner.png`, `UIAssets.ingame.welcomeBanner = rbxasset://textures/welcome/banner.png`. Publishing before its upload shows a blank banner.
- Cost this session: 1 Sonnet visual reviewer (~128k tokens); ~14 short muted Play runs of mine; one Open Cloud try (403). Primary context at handoff ~42%.

## NEXT ACTION + PLAN
1. **Prize card → Hangar rarity card** (above). Check on a screenshot first (design-theory checklist: words inside their plates, nothing overlapping), then Alan watches it himself.
2. Alan's look at the welcome chest as it is now (steady plane, banner opening over 1.4 s from touchdown, shine at 1/3). His notes → fix → his look again. Then the banner upload on his go (preview = what he sees in Studio).
3. Then, each with a how-it-works note for his OK first: come-back reminders, combo chain with rising hit sounds, bots at the players' skill, room liveliness; the store page last. Before the beta: a second try at the shelved aim-cheat recording.
- HOLDS (Alan's go each): any new mechanic or number; uploads; place saves; switching sales live / renaming products; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted; never stop a Play that isn't mine) — but while he's at the PC he does the watching (memory alan-does-play-checks).
- Stop rule: one reviewer pass per new screen; then it goes to Alan.

## DECISIONS & WHY (this session)
- **Welcome chest rule:** given once at the end of a save's first match ever (`ProfileService welcomeChest`, lesson flag `welcomeChest`; `statistics.matches<=1` because stats may save before or after); saves already past their first match are only marked. Shows over the game after the report card, before "What next?" (the Gift Calendar's old first-visit slot; calendar waits for the next visit). Alan asked "doesn't it happen in the menu?" — answered, and offered the switch; he didn't ask for it.
- **Onboarding funnel step 8 "Opened the welcome chest"** (any earned chest opened between first and second match); appended, never renumbered (the rule on the economy page).
- **Alan's notes, all done:** bigger (~1.5x); plane at one steady speed (arc-length path, release computed at x=720); banner opens over 1.4 s from first touchdown; shine at 1/3 (this moment only).
- **No films for moments** (Alan): build it, one dev button through to the payoff; dev button gives a real chest every press (`again=true`, Studio-only HangarService path). Film tool deleted.
- **Prize card:** Hangar rarity card everywhere (of three options; [decision](../../docs/decisions/2026-12-07-prize-card-hangar-rarity-card.md)).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory before any screen; white-lettering-on-paper; text-fits-its-box; load-first-reuse-art; plan-before-building-features; watch-in-studio-not-films.

## CARRY NOTES / GOTCHAS
- `studio_push.py` target for a dotted name: `'game.ServerStorage.FlyFightPaperTests.unit["RoundRuntime.spec"]'` (lessons.md).
- Screenshots over the menu board can look undimmed when they are (measure pixels before chasing it).
- MCP `execute_luau` returns only its first value.
- The chest opening's skin preview showed tiny planes in one run ("Loading preview" state) — look at it while rebuilding the card.
- Roadmap "Telemetry" row may still say steps 2-4 next (carried from last handoff, unchecked).

## WHAT SHIPPED / OTHER QUEUED
- 9167fa7c4 Welcome chest: the plane carries a Paper chest in after a new player's first match, drops it, banner and Open your gift!
- 4ba8733f4 Welcome chest after its review: thicker string, plane kept in view, banner fades with its words, bigger words
- 3068aa69e Welcome chest bigger on screen; dev button gives a chest every press and plays it through to the prize; film tool removed
- a57122842 Welcome chest to Alan's notes: steady plane, slow banner, shine at a third
- 6625ef641 Prize card (Alan): the Hangar's rarity card replaces the notebook sheet after every chest opening
- (skins lane commits in between are not this lane's: dfa7c62dc, f4e8c8d3f, 023cf62da, af4b6d3ad, f4b01b836.)
- Queued, needs Alan's go: banner upload; place save; product renames with the sale; publishing.

## KNOWLEDGE UPDATED
- economy-and-shop (welcome chest "Where it stands", funnel step 8, Code row), tutorial (first match ends with the welcome chest), PROGRESS-EVERY-DAY-PLAN item 1 status, tools.md (film tool added then removed), lessons.md (studio_push dotted names; Alan watches moments in Studio), decisions: prize card (+ README line). STATE.md beta line. Memory: watch-in-studio-not-films. Checker: OK (356 pages).

## POINTERS
- `src/client/WelcomeChest.luau`, `src/client/ChestOpening.luau` (prize card ~94-130, `Opening.busy`), `src/client/MenuController.luau` (`Menu.welcome`, ProfileView's ChestOpening.show ~240), `src/client/DevTools.luau` (Rewards > Welcome chest).
- `.planning/welcome-chest/` (banner.png, storyboard).
