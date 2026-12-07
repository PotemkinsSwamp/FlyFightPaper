# HANDOFF — 2026-12-07 — Booster pictures on Roblox, beta plans decided (two paths, before-beta list, cheaters shelved); next the welcome chest's moving build

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=tools/make_products.py, assets/ui/parts, assets/ui/products, .planning/products, .planning/welcome-chest, docs/plan, docs/decisions, docs/research, state
**Time:** 2026-12-07 17:34 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts **and go well**, since it may become the full game
(Alan's [two paths](../../docs/decisions/2026-12-07-beta-two-paths.md)). Next: **build the starting Paper chest's
welcome moment** (Alan OK'd the stills: "looks fine to me as long as there is animations and sounds and overall
liveliness"): after the first visit's first match, in the Gift Calendar's place, a paper plane carries the Paper chest
in on a string, drops it with a bounce, the crayon banner "Welcome, pilot!" unrolls, "Open your gift!" plays the
normal chest opening. Done when Alan has seen it **filmed** (MP4) and OK'd it; the banner's upload needs his go.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [progress plan](../../docs/plan/PROGRESS-EVERY-DAY-PLAN.md)
> item 1 (the full spec) and `src/client/GiftMoment.luau` (the friend gift: plane, drop, bounce, Open it! — build on it).
> Memories: offer-pieces-catch-the-eye, assembled-preview-before-upload, send-videos-not-gifs, mute-studio-tests,
> play-runs-to-check-are-authorized, whats-left-includes-deferred-lists (new).

## STATE (verify before acting)
- HEAD = this handoff's commit on top of `8101d543b`, main, pushed by the commit hook (the skins lane commits to main too). Confirm: `git log --oneline -4`, `git status -sb`.
- Tests 918/918 seen with the (since removed) aim-watch spec; the shipped code is back to 915. Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper, id changes: `list_roblox_studios`; "Chum-a-Chum" is Alan's other project): in Edit, DevMute clear, scripts match HEAD (CombatService 39674 bytes, CombatController 4254; AimWatch removed). Not saved since version 1553; nothing this session needs a save.
- Roblox: all 27 booster products (3 parts + 24 skips) carry the new pictures (read back: new `iconImageAssetId` each, all off sale, old names).
- Cost this session: 1 Opus visual-QA agent (~118k tokens), 1 web-fetch agent (~47k), 2 Codex picture jobs (Alan's ChatGPT plan), 2 web searches + 2 more, 4 muted Plays, 27 product-picture uploads (Alan's go). Primary context at handoff about 45%.

## NEXT ACTION + PLAN
1. **Welcome chest, moving build:** server: new saves start owed one Paper skin chest, given at the first visit's first match end; client: the moment in `MenuController`'s first-visit hand-off (where the held Gift Calendar shows today), the calendar counting day 1 and showing from the next visit; "opened the welcome chest" added to the first-visit steps (telemetry). Sounds from the game's own (whoosh, thump, the chest opening's). Check: muted Play film for Alan, then upload `banner.png` on his go.
2. Then, each with a how-it-works note for Alan's OK first: **come-back reminders** (Roblox notifications), **combo chain with rising hit pitch** (B1, H3; 4 s, 5% a step, up to 25% decided earlier), **bots at the players' skill** (I4), **room liveliness** (H8, biggest: start its plan early). Then the store page pass with the Roblox Events listing, pictures, descriptions and videos (last). Before the beta: a second try at the shelved aim-cheat recording.
3. Alan's own list (STATE.md): his Play checks, publishing, "live" for the shop + one real test buy, the maturity questionnaire, the analytics key.
- HOLDS (Alan's go each): any new mechanic or number (how-it-works note first); uploads (preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted; never stop a Play that isn't mine).
- Stop rule: one visual-QA pass per new picture; a trade-off list goes to Alan, not a second round.

## DECISIONS & WHY (this session)
- **Booster product pictures:** the three rebuilt models rendered in Blender, drawn in crayon by Codex, framed by `product_icons.py`; reviewer "yes" on all three; Alan OK'd and gave the go; sent with the new `make_products.py --picture`.
- **Beta two paths** (Alan): "Beta" in the name; traction → it becomes the full game; none → private and a new game. The data-deletion template waits ("cross that bridge"); a request before then is done by hand.
- **Cheaters** (Alan): no kicks, bans or ban button in the beta; measure only, consistent flags per account. The first build couldn't tell a perfect aim (3.3°) from the bots (3.2-4.7°); **shelved** on his word, removed from repo and Studio; what to try next is in the [decision](../../docs/decisions/2026-12-07-cheaters-measure-first.md).
- **Before the beta** (Alan, [decision](../../docs/decisions/2026-12-07-before-the-beta-engagement.md)): combo chain + rising pitch, room liveliness ("needs to already be established"), starting Paper chest, come-back reminders, bots at players' skill. Fold cam already covers the kill moment and "what beat you".
- **Welcome chest:** option A of three (plane carries it in); a reward for the first match in the Gift Calendar's slot that visit; not a yellow note ("so boring"); the subtitle line dropped (its plate covered the chest); Codex's twine piece thrown out (its loop looked like a noose).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; player-psychology and design-theory skills before any reward screen; no-flat-paper-edges (the banner is crayon-drawn, not torn paper: say so if Alan asks); white-lettering-on-paper; text-fits-its-box.

## CARRY NOTES / GOTCHAS
- The Roblox booster products still carry the old names (Elastic, Spool, Twin Elastic) until the sale (Alan's go).
- `make_products.py` needs `REQUESTS_CA_BUNDLE` = certifi + Norton's `wscert.pem` (lessons.md).
- MCP `execute_luau` has its own require cache: read live module state through a Studio-only BindableFunction (lessons.md).
- Roadmap "Telemetry" row still says steps 2-4 next while STATE says all four done: check and correct.
- Welcome chest preview stills: `.planning/welcome-chest/storyboard.jpg` (script `storyboard.py`, backdrop from a muted Play).

## WHAT SHIPPED / OTHER QUEUED
- f47fc11a4 Rebuilt boosters' product pictures drawn from the new models; make_products.py --picture
- bb860cac8 Rebuilt boosters' new pictures on all 27 booster products (Alan's OK and go; still off sale)
- 77c58656f Roblox's rules on a second copy of the game and its data-deletion steps looked up
- ae8e40d03 Alan's two paths for the beta
- 66b5678a7 Cheaters (Alan): measure in the beta, no kicks or bans
- bb6c1fafa Aim-cheat recording shelved after its first test
- 94611fb08 Before the beta (Alan): combo chain, room liveliness, starting chest, reminders, bots at players' skill
- 71e29e51f Starting Paper chest (Alan): flies in on a paper plane with a crayon banner
- 8101d543b Welcome chest stills OK'd by Alan
- (skins lane commits in between are not this lane's: 72c885615, bdeb07504, 6392b3819, 56b87b128, 82d129e25, 15a62479a, 311b56949, d1a544c70, 193011a50, 8ff91b36a, 60f6db6ea, 2ecba2934.)
- Queued, needs Alan's go: banner upload; product renames with the sale; place save; publishing.

## KNOWLEDGE UPDATED
- New: [research: second game and erasure](../../docs/research/BETA-SECOND-GAME-AND-ERASURE-2026-12-07.md) (linked from HOME); decisions: beta two paths, cheaters measure-first (shelved), before-the-beta engagement (all in the decisions README).
- Changed: BETA-ROADMAP (two paths; "goes well" bar; Update 1 list trimmed; going-public row), RELEASE-BACKLOG (J1, I2), SHOP-LIVE-PLAN (booster pictures done), PROGRESS-EVERY-DAY-PLAN (welcome chest spec), tools.md (`--picture`), lessons.md (Codex picture pieces, product picture swap, MCP require cache), STATE.md lines.
- Memory: whats-left-includes-deferred-lists. Checker: OK (355 pages).

## POINTERS
- `src/client/GiftMoment.luau`, `src/client/MenuController.luau` (CardRead hand-off ~line 248), `src/client/ChestOpening.luau`, `src/shared/ProfileSchema.luau` (chests.stock defaults), `src/client/RewardNotice.luau`.
- `.planning/welcome-chest/` (banner.png, storyboard), `assets/ui/mainmenu/ready/plane.png`, `assets/ui/hangarshelf/chests/classroom-chests.png`.
