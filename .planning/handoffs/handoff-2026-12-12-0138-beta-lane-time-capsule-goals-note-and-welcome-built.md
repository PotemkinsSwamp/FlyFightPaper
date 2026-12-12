# HANDOFF — 2026-12-12 — Time capsule: goals, their save, the menu note and the welcome are built; the hangar page, the box at the desk and the badge are not

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/shared/Capsule.luau, src/client/BetaWelcome.luau, src/client/RewardNotice.luau, src/server/ProfileService.luau, config/economy.json, docs/plan, docs/decisions, .claude/skills/design-theory
**Time:** 2026-12-12 01:38 -05:00

★ START HERE: The goal is the beta testers' time capsule: earned in the beta, it opens at release and gives the Noob Blade and its trail. Open by asking Alan for his second look at the rebuilt welcome (Dev > Time capsule > "Beta welcome"; picture `.planning/secret-skins/capsule/welcome-on-the-lines.jpg`). Then build the box with the sword standing in the desk's hangar once all eight goals are done (he pressed "All goals done" and expected it there), then the goals on the hangar's Secret page, then the badge. Done when Alan has watched each in Studio and says it is right.

> Read on demand: AGENTS.md → this file; then `docs/plan/BETA-TESTER-REWARD-PLAN.md` section "The time capsule in the game" and `docs/decisions/2026-12-12-time-capsule.md`. Skills before any screen: `design-theory` (its new house rules: written ON the paper; check on a full-size crop), `player-psychology` for reward wording. Memories: written-on-the-paper, plan-before-building-features, watch-in-studio-not-films, mute-studio-tests, play-runs-to-check-are-authorized, real-roblox-models-for-old-roblox, load-first-reuse-art.

## STATE (verify before acting)
- HEAD `3f83a0d8c` on main plus this handoff's commit; every commit was pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 945 of 945 passed at `94998b8e5` (937 old, 8 new in `tests/unit/Capsule.spec.luau`). The later commit changed only `BetaWelcome.luau` (a screen) and docs. Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (id `89444281-9943-4274-8072-5a666c1a07f7`): Edit mode, `DevMute` cleared, device simulator back to default, nothing of mine left in the place. Rojo serve was connected and picked up the project-file change. **No place save, no publish, no upload this session.**
- Cost this session: no Codex; one web-fetch agent (Roblox's badge page, about 20,000 tokens, 10 s); about ten muted Play runs. Primary's context at handoff: about 50%.

## NEXT ACTION + PLAN
1. **Alan's second look at the welcome.** His first look failed it (words over the notebook's red line, counts hugging the edge, box off-centre). It is rebuilt; he has not seen the rebuild in Studio, only the picture sent in chat.
2. **The box in the desk's hangar** when `Capsule.earned(profile.capsule)`: the model is `ReplicatedStorage.FlyFightPaper.Assets.TimeCapsule` (in both project files now). Last session's tried placing: scale 2.26, 24 studs right of the desk plane, 17 ahead, turned 195 degrees so the padlock faces the desk camera (Claude's numbers, never seen by Alan from the desk camera). Check: Dev > Time capsule > "All goals done", then the box stands beside his plane; "Start over" takes it away.
3. **The goals on the hangar's Secret page** (Customize > Skins > Secret, the crayon-drawing card): the list with counts in place of the stand-in line while the beta runs. Text mock-up he OK'd is in this session's how-it-works note, copied into the plan page's table. `Capsule.progress(profile.capsule)` gives the rows; the profile view already carries `capsule`.
4. **The badge:** free (5 a day per game, then 100 Robux; we need one). Roblox's page shows only the Creator Dashboard for making one, so Alan makes it; its icon is 512 x 512, cropped to a circle (an upload: his go). Then put its id in `config/economy.json` `time_capsule.badge` and award it when the capsule is earned and again on join if earned (an award can fail once). Whether a new game can read it is not stated on Roblox's badge page: confirm on the function's own page before relying on it.
5. **Not now:** the week's warning, the key and the click-to-open at the beta's end (decision page).
- **HOLDS, Alan's explicit go each:** uploads (the badge icon), place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **Top half, not top 4** (Alan: "it's just top half. Top half of the leaderboard"): a room holds 12 planes. Built as the top half of the whole end scoreboard in every mode, win or lose (`time_capsule.top_fraction` 0.5). He also said "top half of a team deathmatch, that's top 4", which does not match 12 planes: I told him how it is built and that "top half of your own team" is a small change if he meant that. Unanswered.
- **A day counts when a counted match is finished on it; no head start for earlier testers** ("there's not really any current testers"); **a goal ticking shows the yellow reward note on the menu** ("we can reuse the small note").
- **Goals count at the end of a match that counted** (the missions' rule: 2 minutes flown, 3 things done), from the match's own summary; leaving mid-match loses that match's progress. He OK'd this in the note.
- **The capsule is an optional field in the save** (missing = nothing started), so no save-version change. `earned` is stored once and never taken back.
- **`betaWelcome` is in the save's TIPS list**, not LESSONS, because only TIPS may be saved from the main menu.
- **The welcome is written on the notebook sheet** (his words: "it needs to look like it was written on that piece of paper"): hand-broken lines, each on one of the sheet's 20 measured ruled lines, right of the red line, short of the torn edge. Both sheets are the same notebook picture (the only loaded paper big enough): Claude's call, told to him, no answer yet.
- **The 8-of-8 note says "It's sealed in your hangar"** before the box exists: true once step 2 is built.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player; bots never wear a Secret. Design pass on enlarged crops before he sees any screen (memory written-on-the-paper).

## CARRY NOTES / GOTCHAS
- The goal note needs the main menu showing: with the daily gift page open, a goal ticked then is taken as already told. Tell him to close the gift page first, or fix it if it bothers him.
- A client change needs a fresh Play to show; check the running copy has the edit (an edit made in the same step as the Play start missed that Play).
- The MCP's own VM cannot hear the game's remote events, and `VirtualInputManager` is refused; `user_mouse_input` with an `instance_path` clicks inside the Play window.
- Studio's Play took 150 s to load once while the PC was busy, 10 to 30 s otherwise. Never print the whole console (hundreds of asset lines).
- The device simulator can be switched from the Client side during Play (`StudioDeviceSimulatorService`); stop it afterwards.
- STATE.md is at its 60-line limit.
- Still owed from before, unchanged: his own look at the skin in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's picture of the trail since the swirl change.

## WHAT SHIPPED / OTHER QUEUED
- `c34ea5b86` Time capsule: the eight goals are counted and saved (top half, not top 4)
- `6bbe935dd` Time capsule: a goal done shows the reward note on the menu; Dev buttons to tick goals
- `94998b8e5` Time capsule: the beta welcome (two papers, the box's photo, Got it) on a first visit
- `3f83a0d8c` Beta welcome: written on the notebook's lines, right of the red line; box centred in its photo
- Queued, needs his go: a place save (nothing of the capsule is in the published game); the badge and its icon.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-12-time-capsule.md`: top half; days; no head start; the reused note.
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: new section "The time capsule in the game" (where each goal counts, what is saved, the number to watch, what is built, his look at the welcome).
- `docs/systems/economy-and-shop.md` and `docs/systems/tutorial.md`: Code rows for `Capsule.luau` and `BetaWelcome.luau`.
- `docs/workshop/lessons.md`: words on printed paper; checking on a crop.
- `state/STATE.md`: the time capsule line.
- `.claude/skills/design-theory/SKILL.md`: two house rules (written on the paper; full-size crop). Memory: `written-on-the-paper`.
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Rules and numbers: `src/shared/Capsule.luau`, `config/economy.json` `time_capsule`. Save wiring: `ProfileService.luau` (statistics, openChest, preset, devCapsule). Count for the dashboard: `Telemetry.saved` (event `Capsule`).
- Screens: `src/client/BetaWelcome.luau`, `RewardNotice.luau` (`capsuleLines`), Dev rows in `DevTools.luau` ("Time capsule").
- Next pieces' homes: `src/client/DeskHangar.luau` and the desk's plane (box), `src/client/HangarCustomize.luau` (Secret card), `src/server/ProfileRuntime.luau` `process` (badge: it has the save before and after each change).
- Box: `.planning/secret-skins/capsule/` (`box-with-real-sword.jpg`, `build_box.py`, `welcome-on-the-lines.jpg`).
