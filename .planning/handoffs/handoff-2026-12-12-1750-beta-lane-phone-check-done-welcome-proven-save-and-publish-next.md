# HANDOFF — 2026-12-12 — Phone check of the time capsule done and fixed; the welcome's first-visit pop-up proven; a place save and publish wait on Alan

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/BetaWelcome.luau, src/client/HangarCustomize.luau, src/client/Hangar.luau, src/client/RewardNotice.luau, src/client/DeskHangar.luau, src/client/MenuController.luau, docs/plan, docs/decisions, docs/workshop
**Time:** 2026-12-12 17:50 -05:00

★ START HERE: The goal is a finished beta. The time capsule now reads right on phones (Alan: "ok looks done"). Open by asking Alan for his go on a place save and a publish, because nothing of the time capsule is in the published game and he is testing on his real phone; done when he has said yes or no. With or without it, go on to the small things in `docs/plan/BETA-ROADMAP.md` section 1b, items 7 to 13, one at a time, each done when he has looked at it.

> Read on demand: AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md` section 1b. Skills before any screen: `design-theory`. Memories: pop-ups-fit-the-screen-no-scroll, text-fits-its-box, written-on-the-paper, mute-studio-tests, play-runs-to-check-are-authorized, whats-next-list.

## STATE (verify before acting)
- HEAD `0b4f9d9bc` on main plus this handoff's commit; pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 945 of 945 passed in Play at `0b4f9d9bc`. Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Edit mode, `DevMute` cleared, device simulator on default, nothing of mine in the place. Its Studio id changes when reopened (list the studios). The place closed itself once mid-session (so did the other cloud place; a dropped connection is the likely cause, not confirmed) and Alan reopened it.
- Rojo serve answered on port 34872 and was connected at the end. After a reopen it must be connected again: the Connect and Accept buttons of the Rojo widget can be clicked through the Studio tool (see lessons).
- **No place save, no publish this session.**
- Cost: no agents, no Codex; about seven muted Play runs. Primary's context at handoff: about 41%.

## NEXT ACTION + PLAN
1. **Ask Alan: place save and publish?** After a publish, his own account (it never read the welcome) should get the welcome once at the main menu on his phone, and earning the capsule on the live game should give the badge. That is the only full proof of both.
2. **The small things, in the roadmap's order** (section 1b, items 7 to 13): sound muffled while folded; one short opening sound on every reward screen; greyed buttons say why; pop-ups pop in; the plane shown changing after a mid-match Hangar change; the kill feed marks your own rows; a crash after a hit always credits the hitter. Each needs his look before the next.
3. **Known bugs:** the Shark's fin through walls; the shake with slow planes.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **The welcome never scrolls, on any screen** (Alan, angry: "needs to fit on the entire screen. There should be no scrolling"). Both sheets show whole; "Got it" is taped on the letter's empty last lines. Its writing is 13 px on an iPhone-size screen, one under the skin names (14 px) he gave as the yardstick; bigger would need one sheet at a time. He saw it and said it looks done.
- **A phone's Secret page shows a short goals list** (title, eight goals with ticks and counts on every second ruled line, "3 of 8 done."), as big as the screen has room for, with Save loadout moved under it (his own suggestion). The intro lines, the "stays locked" lines and the photo are left off on phones only; the PC sheet is whole. Claude's call, shown to him.
- **A phone's earned card line reads "Earned!"** (the long line shrank to 7 px). Claude's call, told to him.
- **The goal note is 1.4 times as big on a phone; the desk's box stands 16 studs right of the plane on a phone** (at 24 the Repair button covered its padlock). Claude's numbers.
- **The welcome shows only at the main menu** (new guard in `MenuController`): never over a match or a lesson a player was sent straight into. The check runs when a save arrives, so such a player gets it the next time a save arrives while they are at the menu, at the latest on their next visit. A fresh player always lands on the menu first, so this guard does not touch a first visit. The guard itself was read, not played.
- **Studio keeps the welcome on the Dev button** (Dev > Time capsule > Beta welcome): a Studio save keeps nothing, so it would show on every Play. Alan pressed Play, saw no welcome, was told why and offered the switch; he did not ask for it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player. Design pass on enlarged crops before he sees a screen; phone writing measured against the skin names.

## CARRY NOTES / GOTCHAS
- Alan's last question, answered in chat: yes, a new player reliably gets the welcome (a new save has the `lessons` field, a fresh join lands on the main menu with no move to another server, the server's save is marked real, and "Got it" saves from any room). Not provable before a publish.
- The device simulator remembers its phone from one Play to the next: if a Play opens phone-sized, run `StopSimulationAsync()` from the Client. Its scaling mode was put back to ScaleToPhysicalSize.
- A stray click of mine picked Loadout 5 in one Studio Play; a Studio save keeps nothing, so nothing to undo.
- Unanswered from before: his look at the box from the desk camera on PC (he saw the phone picture only); top half of the whole scoreboard or of your own team.
- Still owed from before, unchanged: his own look at the Noob Blade in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's picture of the trail since the swirl change.
- STATE.md is at its 60-line limit.

## WHAT SHIPPED / OTHER QUEUED
- `2e77f2869` Phone check of the time capsule: the welcome fits the screen with no scrolling; a readable goals list, note and box on phones
- `0b4f9d9bc` Beta welcome: shows only at the main menu; its first-visit pop-up proven in Play
- Queued, needs his go: the place save and the publish; later, at the beta's end: the week's warning, the key, the click-to-open.

## KNOWLEDGE UPDATED
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: "The phone check" and "The welcome on a first visit, proven" under "The time capsule in the game".
- `docs/decisions/2026-12-12-time-capsule.md`: his phone rulings and "ok looks done".
- `docs/workshop/lessons.md`: phone checks in Play (click first, then switch; real-size captures; `DevPhone`; Rojo through the tool); pop-ups never scroll and the phone's smallest writing.
- `state/STATE.md`: the time capsule line (phone check done, save and publish next).
- Memory `pop-ups-fit-the-screen-no-scroll` (new).
- Two faults fixed on the way: the goals paper was drawn inside the binder's shrunk area (on PC too); the open hangar did not redraw when a goal was ticked (`Hangar.luau` update key).
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Screens: `src/client/BetaWelcome.luau` (`capsuleSheet(profile, foot, short)`, `show`), `src/client/HangarCustomize.luau` (`capsuleSheet(ctx, stacked)` returns Save loadout's place), `src/client/RewardNotice.luau` (`show`), `src/client/DeskHangar.luau` (`BOX.phoneRight`), `src/client/MenuController.luau` (the welcome's rule, in the `ProfileView` handler).
- Pictures: `.planning/phone-check/` (`phone-check-before-after.jpg` and each screen before and after).
- How the first-visit proof was made: plan page, "The welcome on a first visit, proven".
