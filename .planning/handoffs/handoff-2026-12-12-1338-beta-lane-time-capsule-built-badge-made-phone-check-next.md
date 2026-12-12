# HANDOFF — 2026-12-12 — Time capsule built end to end and the badge made on Roblox; the phone check of all of it is next, then the small things one by one

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/DeskHangar.luau, src/client/HangarCustomize.luau, src/client/BetaWelcome.luau, src/server/ProfileRuntime.luau, src/server/HangarService.luau, config/economy.json, docs/plan, docs/decisions
**Time:** 2026-12-12 13:38 -05:00

★ START HERE: The goal is a finished beta: the time capsule works on every screen, then the small agreed things get done one at a time. Open with the phone check Alan asked for: everything that came with the time capsule (the beta welcome, the goal note on the menu, the hangar's Secret page with its goals sheet and the "???" card's count, the box at the desk) at phone sizes, fixed where it does not fit or read. Done when Alan has seen each on a phone size and says it is right.

> Read on demand: AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md` section 1b (the list, now current) and `docs/decisions/2026-12-12-before-the-beta-rulings.md`. Skills before any screen: `design-theory`. Memories: whats-next-list, written-on-the-paper, text-fits-its-box, mute-studio-tests, play-runs-to-check-are-authorized, ask-alan-for-his-one-click, alan-does-play-checks.

## STATE (verify before acting)
- HEAD `b3ef9b3d7` on main plus this handoff's commit; every commit pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 945 of 945 passed in Play after the badge code went in (`eb41040db`). Not re-run after two later code changes: the badge id in `config/economy.json` (one number, regenerated with `python tools/generate_config.py`) and the "???" card's count (`19255f0d8`; Alan saw it: "it works"). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Edit mode, `DevMute` cleared, nothing of mine in the place. Its Studio id changes when it is reopened (list the studios). **No place save, no publish this session.**
- Rojo serve was dead after Alan reopened Studio; this session started it again (port 34872) and Alan connected. It may die with this session: check `curl http://127.0.0.1:34872/api/rojo` and that the newest edit is in the Edit copy before any Play check; start it as `"C:/Users/gutie/AppData/Local/Rojo/bin/rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872`, then Alan clicks Connect.
- The badge exists on Roblox: "First Fold Beta Tester", id 3689029982141738, enabled, free, his picked icon. Its icon's moderation was not checked.
- Cost this session: no agents; one Codex picture job (three badge concepts, about 38,000 Codex tokens on Alan's plan); about seven muted Play runs. Primary's context at handoff: about 45%.

## NEXT ACTION + PLAN
1. **The phone check of the time capsule** (above). The known weak spot: the goals sheet on the Secret page is the welcome's sheet shrunk to the stats paper's place, so on a phone its writing is small. The welcome was built with a phone layout (fills the width, scrolls to the button); the box, the note and the card's line were never looked at on a phone size.
2. **Then the small things, one by one, in the roadmap's order** (section 1b, items 7 to 13): sound muffled while folded; one short opening sound on every reward screen; greyed buttons say why; pop-ups pop in; the plane shown changing after a mid-match Hangar change; the kill feed marks your own rows; a crash after a hit always credits the hitter. Each needs his look before the next.
3. **Known bugs:** the Shark's fin through walls; the shake (see decisions).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish (players get the badge only after one), any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **The badge is a beta tester's badge, given only with the capsule** (Alan: "you should only get the badge if you did everything to receive the skin"). Its picture is his pick of three Codex concepts: the sealed box with a BETA TESTER banner. The circle crop cut the banner, so the same artwork was shrunk onto more of its own blue paper (`fit_badge.py`), not redrawn.
- **The box at the desk is made on the player's own screen** (Claude's call, told to him): only the owner sees it and nothing can hit it. Its spot and turn are Claude's numbers (24 studs right, 17 ahead, turned 195 degrees); he has not commented on them.
- **The goals sheet takes the stats paper's place while the "???" card is picked** (Claude's call), and the tape under the cards reads "Comes in your beta time capsule." in place of the stand-in line.
- **The "???" card shows the count** ("3 of 8 goals done", "Earned! Opens at release"): Alan pressed "All goals done", saw no change on the Skins page, and that was the cause.
- **His rulings on what is left** (decision note): respawn stays 4 s; balance waits for the beta's numbers (then bots tuned to the average player); the content is enough; the Mythicals' guns, the four Legendaries and the Missions redo are finished; the day-7 chest and the FIRST FOLD! stamp come off the list.
- **The shake is not a Toilet Roll bug:** it happens with any slow plane, sometimes when his PC is under load; his guess is the camera moving too fast for a slow plane. Never found.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player; bots never wear a Secret. Design pass on enlarged crops before he sees any screen. Alan does his own Play looks when he is at the PC.

## CARRY NOTES / GOTCHAS
- Unanswered by Alan: his look at the rebuilt welcome and at the box from the desk camera (he said "we just finished the time capsule", not a word on either); top half of the whole scoreboard (as built) or of your own team.
- The badge's giving cannot be tried before a publish (Studio skips it). After the publish: earn or dev-earn the capsule on the live game and look for the badge.
- A menu click sent right after closing the daily gift page is lost: wait about 4 s, or click twice.
- Open Cloud from Studio's tool needs the scope switched on in Assistant Settings; the `.env` key now has badge access. `.env` lines are `NAME = value` with spaces.
- Still owed from before, unchanged: his own look at the Noob Blade in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's picture of the trail since the swirl change.
- STATE.md is at its 60-line limit.

## WHAT SHIPPED / OTHER QUEUED
- `b322ab342` Time capsule: the earned box with the sword stands in your desk's hangar
- `cfd6e2883` Time capsule: the goals list on the hangar's Secret page
- `eb41040db` Time capsule: the badge is given once it exists (off until its id is set); its icon picture
- `1cb18a8a5` Badge: three beta-tester concept pictures for Alan's pick
- `207cda8b5` Badge: Alan's pick, the sealed box with a BETA TESTER banner, fitted to the circle crop
- `30a3f708a` Badge: Roblox refused the create (the key has no badge permission); nothing made
- `58016a371` Badge: First Fold Beta Tester is made on Roblox; its id is in the config
- `19255f0d8` Secret card shows the time capsule's count before it is picked
- `e2b0d3a07` Roadmap: the time capsule is built; the daily gift already opens by itself
- `6a1229471` Before the beta: Alan's rulings; the what's-next list brought up to date
- `b3ef9b3d7` STATE: the time capsule is built; the phone check is next
- Queued, needs his go: a place save and a publish (nothing of the capsule is in the published game); later, at the beta's end: the week's warning, the key, the click-to-open.

## KNOWLEDGE UPDATED
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: the box, the Secret page, the badge (made, id, how) under "The time capsule in the game".
- `docs/plan/BETA-ROADMAP.md` section 1b: brought up to date against the code and history; the small things renumbered 7 to 13.
- `docs/decisions/2026-12-12-time-capsule.md` (the badge's rule and picture) and new `docs/decisions/2026-12-12-before-the-beta-rulings.md`.
- `docs/systems/desks-and-service.md`: `DeskHangar` row (the box). `state/STATE.md`: the time capsule line.
- `docs/workshop/lessons.md`: badges through the API; progress shown on the resting page; Rojo after a Studio restart.
- Memory `whats-next-list`: check each open item against git log and code before answering.
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Rules and numbers: `src/shared/Capsule.luau`, `config/economy.json` `time_capsule`.
- Screens: `src/client/BetaWelcome.luau` (`capsuleSheet` is shared), `src/client/HangarCustomize.luau` (`capsuleSheet`, the card's status line), `src/client/DeskHangar.luau` (`showBox`, `BOX`), `src/client/RewardNotice.luau`. Dev rows: Dev > Time capsule.
- Badge: `src/server/ProfileRuntime.luau` `update`; pictures and prompt in `.planning/secret-skins/capsule/` (`badge-icon-512.png`, `badge-concepts/`, `prompt-badge.txt`, `fit_badge.py`).
- Phone sizes: the device simulator can be switched from the Client side during Play (`StudioDeviceSimulatorService`); stop it afterwards.
