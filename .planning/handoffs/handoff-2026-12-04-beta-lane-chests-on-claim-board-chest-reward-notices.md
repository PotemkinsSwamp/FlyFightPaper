# HANDOFF — 2026-12-04 — Mission chests open on Claim, rewards never lost (notes), chests moved to a hopping main-menu chest

**Labels:** kind=ui · lane=beta-lane · branch=main · issues= · areas=src/client/MissionsScreen.luau, src/client/RewardNotice.luau, src/client/ChestsScreen.luau, src/client/MenuBoard.luau, src/client/MenuController.luau, src/client/HangarCustomize.luau, src/server/ProfileService.luau, src/server/RoundRuntime.luau, src/server/HangarService.luau, src/first/UIAssets.luau, tests/unit/ProfileService.spec.luau, assets/ui/mainmenu, .planning/board-chest
**Time:** 2026-12-04 22:32 -05:00

★ START HERE: everything this session built is in Studio but has only been seen in Edit pictures. First get Alan's Play check (PC, then phone) of the list in `state/STATE.md` "Waiting on Alan" → "Chests and missions"; fix what he names. Done when he has claimed a chest mission (Skin and Trail), opened a chest from the main-menu chest, and seen the notes, on PC and phone.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/decisions/2026-12-04-missions-redo-and-overlays.md` (all of today's chest/mission rulings). Memories: alan-does-play-checks, studio-play-is-shared, plan-before-building-features, assembled-preview-before-upload, visual-qa-before-showing, no-flat-paper-edges, text-fits-its-box, powershell-commands-for-alan.

## STATE (verify before acting)
- HEAD `516094ead` + this handoff (main), pushed ("github: pushed"). `git rev-parse --short HEAD`.
- Tests: ProfileService spec 49/49 in Edit (cloned server folder + spec, path rewritten; lessons.md "Building a menu from cut pieces"). **Full suite not run** since the server changes (`ProfileService`, `RoundRuntime`, `HangarService`): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server in Play — needs Alan's go while he works.
- Studio `952c9d46-d7fb-41de-af3a-5ee58ac92374` has every file of this session (pushed with `tools/studio_push.py`; `MissionsDropdown` deleted). Place NOT saved since v1433 (his go).
- Upload: `rbxassetid://99983879246500` board chest (shut | lid bumped, 512 x 479 each), "Reviewing" at upload; Alan ran the command (my shell's upload fails on SSL).
- Cost this session: 1 Codex picture (~33k tokens, Alan's ChatGPT plan); 1 Sonnet reviewer (~115k); 0 Play runs of mine (Edit renders only); primary context ~42% at handoff.

## NEXT ACTION + PLAN
1. Alan's Play check above (he drives Play; give him the list, fix what he names). Watch the board chest's hop on a phone (size, tap area) and the chest shelf over the menu (its own dimming is full-screen).
2. If he wants to see "We kept it for you" without waiting for 7 pm Eastern: a Studio dev button that runs a day change (his rule: an on-screen dev button, not a workspace switch).
3. Then the older morning list: phone taps on the Menu scrap and Missions X; first fold gift + end-of-first-match screens; Paper + Robux buttons in the Hangar (options first).
- HOLDS (his explicit go each): uploads (preview first); place saves; publish (his); any new mechanic or number; any change to an approved look; Studio Play while he works; no screen control; going public.
- Stop rule for pictures: one reviewer pass before showing him; fix only words-fit, paper-fit, jitter or what he named.

## DECISIONS & WHY (all in the decision note)
- Chest mission Claim! → note "Skin chest or Trail chest?", **no Later** (Alan: forced to open there). Note dims nothing (a sheet-sized dimmer showed as a dark box). Paper = the planner's torn mission-row at its own shape, prize yellow (`MissionsScreen.note`), never stretched.
- Rewards never lost: unclaimed finished missions were already paid at the day/week change; now the server stages them (`staged[seed]` → `s.kept` only after the save succeeds) and sends them once in the profile view (`kept`); `RewardNotice` shows them at the main menu, then once a visit "chests waiting". The notice itself isn't saved (Alan OK'd that gap).
- Chests left the Hangar: one fused chest (all four) on the main menu, yellow "Chests" strip (Alan: keep yellow), count badge, hops twice + thud with lid bump, **no sound** (Alan); every 3 s with chests waiting / 10 s with none = my call (Decisions to review). Tap → `ChestsScreen` (HangarChests over the menu, skin first). Skins/Trails cards start at 222 (where the button was).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above. Pushes fail while Studio is in Play ("Edit datamodel is not available") — ask Alan to stop Play.

## CARRY NOTES / GOTCHAS
- "Open it under Chests" still in HangarService messages (daily gift / playtime chest lines): still roughly right (the board strip says Chests); reword if Alan asks.
- `RewardNotice.playerGui` and `MissionsScreen` `self.askChest` are Studio-render hooks.
- STATE.md is 61 lines (cap 60): trim on the next rewrite.
- Codex picture jobs: `codex exec --skip-git-repo-check -s workspace-write - -i ref.png < brief.txt`; picture in `~/.codex/generated_images/<session id>/` (its shell still can't save).

## WHAT SHIPPED / OTHER QUEUED
- Shipped: 63d1bf8b1 Claim! asks Skin or Trail · 75deca125 no Later · e54735f5e no dark box, Hangar button "Chests" · e4b8994c5 rewards kept notes (server + client + tests) · ea929fb1a Chests button under Save loadout (superseded) · 516094ead chests to the main menu board · this handoff.
- Queued: day-change dev button (if asked); bottom-timer move in the planner (offered earlier); plane easter egg; gifts under the strips; prestige + profile page (Update 1).

## KNOWLEDGE UPDATED
- docs/decisions/2026-12-04-missions-redo-and-overlays.md: no Later, no dark box, rewards kept, chests to the board. docs/systems/menus-and-hud.md: planner chest note, RewardNotice, board chest, Code table (ChestsScreen, RewardNotice). docs/workshop/lessons.md: sheet-sized dimmer, "paper" key clash, what Edit can draw. state/STATE.md: Since/Waiting/Decisions. Checker: OK.

## POINTERS
- `.planning/board-chest/` (brief, preview.py, preview video, Studio picture); `.planning/missions/planner/*-edit.jpg` (chest note, notes); `src/client/RewardNotice.luau`; `src/client/ChestsScreen.luau`; `src/server/ProfileService.luau` (`_keep`, `takeKept`).
