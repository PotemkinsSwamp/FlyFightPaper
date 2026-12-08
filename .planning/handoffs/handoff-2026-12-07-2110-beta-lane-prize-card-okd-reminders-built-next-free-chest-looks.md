# HANDOFF — 2026-12-07 — Chest prize OK'd; come-back reminders built (off until the string id); next the Free chest button's looks

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/client/ChestOpening.luau, src/client/FoldCam.luau, src/client/WelcomeChest.luau, src/client/Audio.luau, src/client/MenuController.luau, src/client/Report.luau, src/server/ComebackNotes.luau, src/server/ProfileRuntime.luau, src/server/RoundRuntime.luau, src/server/Telemetry.luau, src/server/Bootstrap.server.luau, src/shared/CommerceRules.luau, src/first/UIAssets.luau, config/economy.json, .claude/skills/design-theory, docs/plan/COMEBACK-REMINDERS-PLAN.md, docs/decisions
**Time:** 2026-12-07 21:10 -05:00

★ START HERE: Goal: a public beta that can reach the charts and go well. Next: the **Free chest** button on the main menu, under the Chests button (the chest picture and Chests move up a little): it catches the eye (its own look and movement), opens Roblox's join box for Alan's group with the reasons to join ("share ideas for the game, tell us what you think, hear about updates"), and once the server confirms the join it opens the Paper chest as a **trail** and goes away for good. First show Alan **two or three looks put together on the real menu** (his rule for new reward pieces) and build the one he picks; done when he has seen it working in Studio and OK'd it. The server side is already on (see STATE).

> Read on demand: CLAUDE.md → this file; then the [decision](../../docs/decisions/2026-12-07-reminders-box-timing-and-free-chest.md), the [plan](../../docs/plan/COMEBACK-REMINDERS-PLAN.md), `src/client/InviteFriends.luau` (joinGroup/hasGroup), the main menu board code (`src/client/MenuBoard.luau`), `design-theory` before any screen. Memories: offer-pieces-catch-the-eye, assembled-preview-before-upload, load-first-reuse-art, familiar-roblox-layouts, no-flat-paper-edges, white-lettering-on-paper, text-fits-its-box, alan-does-play-checks.

## STATE (verify before acting)
- HEAD `9dd0e1923`+ this handoff's commit on main, pushed (the hook pushes). The skins lane commits to main too. Confirm: `git log --oneline -3`.
- Tests 917/917 in Play (one new: the come-back rule). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper, id from `list_roblox_studios`): Edit, DevMute clear, scripts match HEAD, pushed with `tools/studio_push.py` (Rojo's plugin not connected). New scripts need a ModuleScript made in Studio first (`ServerScriptService.FlyFightPaper.ComebackNotes` was). Not saved to Roblox since version 1553.
- **Two Studio-only local pictures** (in `%LOCALAPPDATA%\Roblox\Versions\version-8d7a1009c17e4ff8\content\textures\`): `welcome/banner.png` and `prize/paper.png` (`UIAssets.ingame.welcomeBanner`, `.prizePaper`). Publishing before their upload shows blanks. A Studio update to a new version folder loses them: copy again.
- Come-back notes: built, **off** until `config/economy.json comeback.message_id` holds the Creator Dashboard string id (Alan's step). Group reward **on**: `friends.group_id` 241387658 ("CatNap Games, LLC", Alan's, open to join), `group_chest` "paper"; a player already in the group gets it into their chest stock on join (server `checkGroup`).
- Cost this session: agents 1 general-purpose (~141k tokens, the free-reward rules), 4 web-fetch (~26-30k each); 4 short muted Play runs of mine (Alan's go for one; tests); primary context ~40% at handoff.

## NEXT ACTION + PLAN
1. Free chest button: 2-3 looks on the real menu → Alan picks → build → design pass on a screenshot after each piece → Alan sees it in Studio. On join: open `trail_paper` with source "earned" (as `Menu.welcome` opens "paper"), after the profile shows `friends.group` true.
2. When Alan sends the `DailyGift` string id: put it in `comeback.message_id`, regenerate config, push. Live sending needs 100 visits and a live server; it can't be seen in Studio.
3. Then, each with a how-it-works note for his OK first: the combo chain with rising hit sounds, bots at the players' skill, room liveliness; the store page last. Before the beta: a second try at the shelved aim-cheat recording.
- HOLDS (Alan's go each): any new mechanic or number; uploads (preview first: the banner and the cream sheet wait); place saves; switching sales live / renaming products; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play); while he is at the PC he does the watching except tests.
- Stop rule: one design pass per screen on a real screenshot, then it goes to Alan.

## DECISIONS & WHY (this session)
- **Chest prize** (OK'd): one cream torn sheet holds everything (nothing floats over the dim), printed card on tier-coloured cardboard with an even border (same turn for both; borders measured from the picture files' alpha), the two plates stacked as one label, owners and award on a plate. Sheet = shop item square widened from its own torn ends (`.planning/prize-card/make_paper.py`), not stretched.
- **Chest sound:** the chime (1169806635 "ding"+"purchase") replaced by Alan's pick, newspaper flutter 9117079088 (`chestPaper`, from 0.33 s, volume 1.2: measured; it was a fifth as loud).
- **Banner** stays 1.4 s (Alan tried 1.8, "it was fine before").
- **Notification box:** no reward (Roblox never says yes or no; Alan: "we shouldn't reward people just for getting the box"). Shown after a match's report card when the player has 3+ finished matches and this match was top 3 (server `GoodMatch` attribute), or at the 5th; once a visit. `NotifyBox` telemetry records Roblox's check after it closes, to learn whether a yes can be told apart (undocumented).
- **Free chest = joining the group**, a Paper chest opened as a trail; the group is the game's place for players' ideas instead of a Discord (Alan won't run one). Invite a friend stays on "Bring a friend". [Decision](../../docs/decisions/2026-12-07-reminders-box-timing-and-free-chest.md).
- **Uploads not given:** "looks good, let's move on" was read as the prize OK, not the upload go.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory's checklist after EVERY UI piece (updated this session: nothing floats, even borders, grouped labels); player-psychology for reward pieces; memories named above.

## CARRY NOTES / GOTCHAS
- Sounds don't play in Edit: measure loudness in Play with a muted SoundGroup (lessons.md).
- A chest-opening test in Play: `require(PlayerScripts...ChestOpening).show(2e9, Looks.chest("paper"), item, 0)` from the Client; the Gift Calendar and the loading screen can cover it (wait for `LoadingClassroom` to go).
- `studio_push.py` cannot create scripts; dotted names need brackets (lessons.md).
- Roadmap "Telemetry" row may still say steps 2-4 next (carried, unchecked).

## WHAT SHIPPED / OTHER QUEUED
- ce50ef5d2 Chest prize: printed rarity card replaces the notebook sheet; cream paper behind the plane
- 4d8e44ccd Chest prize on one cream sheet; banner 1.8 s; design pass rules
- 142d81752 Paper flutter replaces the chime; sheet clear of the screen top and the chest; bigger plane
- b5a3c37f9 Welcome banner back to 1.4 s
- f305cefe3 Docs: chest prize and welcome chest OK'd
- 6f5f60c92 Come-back reminders note brought up to date
- 26e881815 / f8668fa70 Reminders plan: free rewards panel; no reward for the box
- 5ec151916 Decision: box after a good match; Free chest for joining the group
- 9dd0e1923 Come-back notes (off until the string id); box after a good match; group reward on
- (skins lane commits in between are not this lane's: b2666f57a, 685888771, a36f386f8, 7bcafde19, b230128b8, a649dc5d4, 32177b56e, 288560009, d657149c7, af312b724, aa6092187, 1fb713513, 908f17bfc, 1239f0865.)
- Queued, Alan's go: the two picture uploads; the `DailyGift` string id; place save; publishing.

## KNOWLEDGE UPDATED
- economy-and-shop (chest prize paragraph, welcome chest OK'd, ComebackNotes Code row); decisions: prize card status, new reminders-box-timing-and-free-chest (+ README); plan COMEBACK-REMINDERS (OK'd, panel, box timing); lessons.md (notifications and free rewards); design-theory skill (three new house checks, run after every piece); STATE beta line. Checker: OK (357 pages).

## POINTERS
- `src/server/ComebackNotes.luau`, `src/shared/CommerceRules.luau` (`comebackNote`, `giftWords`), `src/client/MenuController.luau` (notification box, `Menu.welcome`), `src/client/InviteFriends.luau`, `src/client/ChestOpening.luau`, `.planning/prize-card/`.
