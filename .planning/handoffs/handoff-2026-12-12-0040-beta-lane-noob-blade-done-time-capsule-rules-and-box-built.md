# HANDOFF — 2026-12-12 — Noob Blade finished to Alan's OK; time capsule rules decided, the box built as a model, nothing of the capsule in the game yet

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client, config/trails.json, config/looks.json, assets/models/capsule, docs/plan, docs/decisions, .planning/secret-skins
**Time:** 2026-12-12 00:40 -05:00

★ START HERE: The goal is the beta testers' reward: a time capsule earned in the beta that opens at release and gives the Noob Blade and its trail. Open by showing Alan the box with the real old sword from his desk camera in Play (he has only seen it from Studio's edit view) and getting his yes on three small things (below). Then build the capsule in the game. Done when a beta player sees the welcome on first join, the goals tick from real play, progress shows on the hangar's Secret page, and the sealed box with the sword stands in the desk's hangar once every goal is done, all watched by Alan in Studio.

> Read on demand: AGENTS.md → this file; then `docs/decisions/2026-12-12-time-capsule.md` and `docs/plan/BETA-TESTER-REWARD-PLAN.md` (sections "The goals", "The beta welcome, draft 2"). Skills before building: `player-psychology` (rewards), `design-theory` (any screen). Memories: plan-before-building-features, real-roblox-models-for-old-roblox, watch-in-studio-not-films, studio-not-drawing, mute-studio-tests, text-fits-its-box, load-first-reuse-art, overlays-catch-taps.

## STATE (verify before acting)
- HEAD `f61afce2c` on main plus this handoff's commit; every commit was pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 937 of 937 passed at `4dc508e64` (the sword sound). Later commits are docs, pictures and the box's model file only. Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (id `89444281-9943-4274-8072-5a666c1a07f7`): Edit mode, `DevMute` cleared, nothing of mine left in the place. Rojo serve (127.0.0.1:34872) was running and connected. **No place save, no publish, no upload this session.**
- Other lanes committed skin concept pictures on main in between (`11e9e17e6`, `fd83bb57c`, `e32ba5876`): not this lane's.
- Cost this session: no agents; one Codex picture job (three box concepts, 35,097 Codex tokens, Alan's ChatGPT plan); about fourteen muted Play runs; eight Studio videos. Primary's context at handoff: about 45%.

## NEXT ACTION + PLAN
1. **Alan's three yeses (ask at once, one message):** (a) the box with the real sword, seen from the desk camera beside his plane (size, spot, lean); (b) the eighth goal "save your own plane build in the hangar" (Claude's call by his test, his to overrule); (c) the welcome's reset wording in draft 2 ("We want you to keep your progress ... Your time capsule is yours either way", which is a promise).
2. **Write the how-it-works note for the build and get his OK** (his standing rule for new mechanics and numbers): where each goal is counted, what is saved, what the welcome and the hangar page look like (text mock-ups), the number to watch.
3. **Build, in this order, each watched by him in Studio through a Dev button:** the goals and their save with unit tests and the telemetry count (share of 3-match players who earn it: not counted today, so it is the first step); the welcome (two papers, one button, first visit only); the goals on the hangar's Secret page; the box and sword in the desk's hangar once all goals are done; the badge.
4. **Checks owed when the goals are built (Alan's limit):** every goal reachable in a week at the average playtime; a new player owns three weapons early enough; what "top 4" means in the two team modes.
5. **Not now, written down for the beta's end:** a week's warning, a key for everyone who earned it at version 1, click the box in the hangar to open it with a full animation (`docs/decisions/2026-12-12-time-capsule.md`).
- **HOLDS, Alan's explicit go each:** uploads (the badge's icon is one), place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC. He gave his go to create the badge itself; check Roblox's current badge rules and cost before making it.

## DECISIONS & WHY (this session)
- **Trail:** the tickets and old Roblox things ride along behind the sword and circle the trail (his notes: "everything comes out too fast you cant tell what it is", then "they should swirl like they are stuck in a vortex"; his OK: "i think its good"). The pink sparkles still stay where dropped; he did not ask for more.
- **The trail is owned with the skin** (a Secret, never sold, hidden from the Trails page until owned): Claude's call because a test requires every trail to be a look; told to Alan, not overruled. "Tix Sparkles" is still a stand-in name. The ticket is the free brown TIX plate, not the concept's yellow ticket; he raised nothing about it.
- **Sword sound:** the slash then the lunge replace the explosion for the Noob Blade's pilot ("that explosion should be replaced with the sword sound", "a double hit"); his "sounds good".
- **The opening at release is NOT built now.** He first said "build it now", then set the end-of-beta plan and said "We don't need to do all that now".
- **The sword on the box is the real Linked Sword, never the craft** ("you cannot put the freaking plane model as the sword"). Since it only hints at the secret, it stands whenever the box does.
- **Goals:** his test is "do we need a mission to test this, or are they going to do it in the process of doing the other missions?"; that test dropped level 5, assists, 3 missions and the two mode goals.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; memories named in the read line. One set of rules for every player; prices and timers real. Bots never wear a Secret.

## CARRY NOTES / GOTCHAS
- The box model (`assets/models/capsule/time-capsule.rbxmx`, 39 parts, written by `.planning/secret-skins/capsule/build_box.py`) is in no Rojo project file yet: add it to `default.project.json` and `serve.project.json` when the code that places it is written. Tried placing: scale 2.26, 24 studs right of the desk plane, 17 ahead, turned 195 degrees so the padlock faces the desk camera (Claude's numbers).
- Not seen on screen: the hangar's picture of the trail since the riding and swirl change (unit tests cover it); the Dev > Looks row "Noob Blade + its trail" pressed; the Dev > Sound row "Hear Noob sword" pressed by me (Alan heard the sound).
- A ticket fading near the camera can show its far face through itself. Minor, unfixed.
- Alan's Play may be running: check Studio's state before any Play of mine, never stop his. The keep-awake script was refused once by the permission check; if pictures time out, check idle time and the front window first.
- STATE.md is at its 60-line limit.
- Still owed from before, unchanged: his own look at the skin in flight (size, pommel light, noob at chase distance, the shot-at trigger in a real match); the cheeky line's wording; nine guns not fired in a real flight.

## WHAT SHIPPED / OTHER QUEUED
- `38cc893da` Noob Blade: the noob breaks apart when it is folded, and its trail
- `319c65fee` State: trail and break-apart ready for Alan to watch
- `cc5f6546f` Trail: tickets and old Roblox things ride along behind the sword
- `02f308658` Trail: they circle the trail like a vortex
- `9f28760a7` Trail's movement OK'd; break-apart next to watch
- `4dc508e64` Folding someone plays the sword's two hits in place of the explosion
- `3a95ecf37` Sword's two hits OK'd; the time capsule is next
- `8ba492226` Time capsule: Alan's rules written down
- `ccc17d9bb` Time capsule box built from plain Roblox parts
- `0fc095ae3` The real old Roblox sword leans flat on the box's side
- `4e7f4fd1e` How the beta ends and the box opens; welcome draft; goal candidates
- `f61afce2c` The goal list, the First Fold name, welcome draft 2
- Queued, needs his go: a place save (nothing of this session is in the published game); the badge and its icon.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-12-time-capsule.md` (new) and its line in the decisions README: every capsule ruling in his words.
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: trail, break-apart and sword sound OK'd; the goals; welcome draft 2; the box; Open list.
- `docs/systems/planes-and-hangar.md`: the trail's riding and swirl, the sword sound. `docs/systems/damage-and-deaths.md`: the break-apart (earlier commit).
- `docs/workshop/lessons.md`: riding trail pieces; filming from Studio; heredoc patches; small props as plain parts.
- `state/STATE.md`: the time capsule line under "Waiting on Alan".
- Memories: `real-roblox-models-for-old-roblox` (a named old Roblox prop is the real thing), `watch-in-studio-not-films` (he asks for videos when away).
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Box: `.planning/secret-skins/capsule/` (`box-3-old-gift.png` his pick, `box-with-real-sword.jpg`, `box-in-hangar-desk-view.jpg` with the wrong sword, `build_box.py`, `prompt-capsule.txt`).
- Films he judged from: `.planning/secret-skins/trail/tix-sparkles-flight.mp4`, `.planning/secret-skins/break-apart/noob-breaks-apart.mp4`.
- Live trail tools: `.planning/skins/trails/mythical-review/live/README.md`.
- First-join flows already in the game to build on: `src/client/FirstVisit.luau`, `WelcomeChest.luau`, `InviteWelcome.luau`; the Secret card: `src/client/HangarCustomize.luau`; the desk's hangar view: `src/client/DeskHangar.luau`.
