# HANDOFF (checkpoint) — 2026-12-17 — Alan's phone notes are built: the backpack unzips, the aim guide takes skill, the React menu behaves

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/shared, config, tests, docs, state
**Time:** 2026-12-17 00:55 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: ask Alan whether he saved, published and tried the aim guide on his phone, and change its numbers if he says so. Done when he is happy with the aim guide, the frame rate with 12 planes is measured again, and the five page pictures are made from the real game.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file. The aim guide: [decision](../../docs/decisions/2026-12-17-aim-guide-needs-skill.md). His notes: [playtest](../../docs/playtests/2026-12-17-phone-aim-guide-no-skill-and-react-menu.md).
> Memories: context-hook-means-hand-off, mute-studio-tests, whats-next-list, look-at-textures-before-upload.

## STATE (verify before acting: state drifts between sessions)
- main at `8115471a1` plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -4`.
- Tests: 1,027 passed, 0 failed, in a muted Play on this exact code. How: [testing](../../docs/workshop/testing.md).
- **First Fold (place 132768925825316):** Edit, PC size, scripts match the repo exactly (six folders fingerprinted), **not saved by me**. DevMute off, no test objects. Rojo is stopped; start it before changing code.
- Published: he may have published the ghost and brown-flash fixes; he has not said. Nothing of the four items below was live when he tested.
- Cost since the last handoff: no money, no Codex, no helper agents, about six short muted Plays; context about 640,000 tokens.

## NEXT ACTION + PLAN
1. **His:** save First Fold, publish, restart the servers; then on his phone: the zipper and Open, the aim guide, a fold with the React menu up, Settings > Screen > React menu. With a second player: voice, reactions, paper balls, a mute through a room move.
2. **Aim guide, if he wants a change:** too easy = the firmer numbers in the decision note (config only); too weak = raise `touch_guide_follow` first.
3. **Mine:** frame rate with 12 planes (not measured since the shine of 2026-12-14; the way it was measured: [performance](../../docs/systems/performance.md)). If it dropped, that comes before the pictures.
4. **Mine:** the five page pictures from the real game, like the drawn ones he approved ([store page plan](../../docs/plan/STORE-PAGE-PLAN.md)); he sees them before any upload.
5. **His:** Roblox's rating questionnaire ([answers](../../docs/plan/CONTENT-RATING-ANSWERS.md)), then making the game public; Street Race goes up as the page's video after that.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: the fold feed goes away while the React menu is there** (phones), and **a setting turns the menu off**; reactions still arrive. The feed has one owner now (`FlightHUD` `showFeed`); two scripts setting it was the flash.
- **Alan: the four aim guide rules** (a still thumb gets no help; starts within 10 degrees, lets go past 15; follows 70% and pulls half as hard; no jumping). Built with my pick, not the firmer set.
- **Alan: an Open button on the backpack.** Mine: it took the place of the small Skip, which did the same thing; he has been told.
- **Alan wants a goal before a handoff's message** ("i dont want to start the handoff without a goal").

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen.

## CARRY NOTES / GOTCHAS
- The aim guide tests are simulated thumbs and a scripted one in Studio; only his thumb decides.
- Testers who already learned the old "rest your thumb" tip won't see the new words (`tipThumb1` to `3` are saved).
- Open, told to him, no answer yet: on a phone nobody can mute during the winners' scene and the report card (about 27 s).
- Not tried since the loading screen change: a room move while it is up, a brand-new player's first lesson, a real phone.
- The simulated iPhone takes taps 59 points to the left: add 59 to x, nothing to y.

## WHAT SHIPPED / OTHER QUEUED
- `0a7b7f1e8` Roadmap: players meeting each other is built; the live test is left
- `d3dfc58ad` Phones: the kill feed goes away while the React menu is up; the React menu setting; his notes
- `8115471a1` The backpack unzips on phones and has Open; the phone aim guide takes skill
- Queued small things: the aim hook that stays on one plane (off), the abacus beads' boxes (H11), repair and refuel animations (B14), muting on phones. After the beta: Update 1 and 2 on the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- New: a playtest note and a decision note of 2026-12-17. Changed: menus-and-hud (aim guide, settings), modes-and-scoring (reactions), tutorial (the tip), UNLOCK-PLAN (Open), lessons (touch positions, settings forced by hand), roadmap, STATE. Checker: docs OK.

## POINTERS
- Code: `AimHelp.guide`, `FlightController` (the guide), `UnlockMoment` (`screenPoint`, `pullTo`, `open`), `Reactions` (`popUp`), `FlightHUD` (`showFeed`).
