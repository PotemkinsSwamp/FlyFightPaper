# HANDOFF — 2026-12-15 — First Fold is checked and safe to publish; the one-plane aim hook is off (it wouldn't let go); player interaction is being planned

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/shared/AimHelp.luau, src/client/FlightHUD.luau, src/client/FlightController.luau, src/client/MatchTips.luau, docs/plan/PLAYER-INTERACTION-PLAN.md, docs/plan/MARKETING-PLAN.md
**Time:** 2026-12-15 23:39 -05:00

★ START HERE: Goal: players who meet each other in ways worth sharing, and a phone aim guide that stays on one plane without trapping you.
Opening action: ask Alan the question still open with him: should Claude write up exactly how **giant hands** would work (at your desk you
grab a plane flying past), for his OK, then build a rough version for him to try? Done when he has said yes, no or changed it, and it is in
the [interaction plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md).

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file. Then only what the step touches: the [interaction plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md),
> [his rulings on it](../../docs/decisions/2026-12-15-players-interact-and-the-break.md), [the aim hook note](../../docs/decisions/2026-12-15-aim-guide-hooks-one-plane.md).
> Memories: plan-before-building-features, effect-beats-before-building, no-surprise-desktop-control, prove-with-the-real-thing.

## STATE (verify before acting: state drifts between sessions)
- Code HEAD `802235464` on main, pushed (this handoff's commit follows). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 977 passed, 0 failed, in First Fold's Play on that code. Re-run in a Play, Server side: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- **First Fold (place 132768925825316): in Edit, free, all 284 scripts match `802235464`**, DevMute off, no test pieces left. It is a Team Create place: edits save
  themselves to the cloud draft. **Safe for Alan to publish; he had been told to wait, and the message that says so is the last one of this chat.** The marketing session
  has been told it's free and may ask for it again (Alan refused that clip's joins, `760c21fe9`).
- Outside Studio the aim tests run in about 5 s with the Luau program at `C:\Users\gutie\AppData\Local\Luau\luau.exe` (needs a small bundle with stand-ins for Vector2 and Random).
- Cost: one small web reader (30k tokens); no Codex; no money. This chat reached about 64% of its window.

## NEXT ACTION + PLAN
1. **Giant hands: yes or no** (START HERE). On a yes: a how-it-works note in plain words first (how close, how often, how to slip away, bots), his OK, then a rough version in a test copy.
2. **The rest of the interaction plan, his picks still open:** hearing whoever is close (voices come from the planes), Most Wanted, paper balls in the winners' circle (he thought it meant
   avatars fighting; explained, no answer yet), what a challenge's winner gets, and the order: what goes in before the beta.
3. **His publish, then his playtest notes** into `docs/playtests/`: the thumb tip, LAUNCH after joining, the aim switch, Swift Fold's Lift, the standings strip, the Paper count, the chance bar, the Robux buttons, the test account.
4. **The aim hook's release.** Likely fix in the note: judge "pushing away" from the aim circle, not the nose. Proven when a scripted thumb in Play holds one plane for 30 s among four
   **and** gets to another one 8 degrees away on purpose nearly every time. Then `touch_hook_on` true, then his phone.
5. Final page pictures from the real game; two page videos (the clips session); [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 (abacus boxes), 20 (frame rate with 12 planes).

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session; his words are in the notes)
- **No Roblox event for the beta.** An event needs an end date and the beta has none. The first is the release / Update 1 one, once his numbers are in (backlog E4).
- **Ads:** about $100 on Roblox first; after 2 weeks, creators if the numbers are short; about $2,000 at most in all. No agency (Claude's advice: no trustworthy prices or reviews found).
- **Interaction, yes:** typed notes, doodles drawn on the other player's screen away from their aim, rivals, challenges by clicking a name, open mics in free-for-all with easy mute and mute all. **No:** class photo, crayon pranks, recess tag.
- **Update 1 ends the flying break** (everyone stays in their hangar). **Update 2 backlog:** Tag, a Mario Kart inspired mode, sticky hand, support weapons (J4b, J4c).
- **The hook is off on Claude's call:** it held its plane 45 s, but a full push to another plane worked 2 times in 10.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (one writer per file, push after every commit, look at the game) and the global rules (plain words, safe downloads, play-test after every change).
- New mechanic: how-it-works note and his OK before code.

## CARRY NOTES / GOTCHAS
- **Roblox's rules found today** (in the plan): a mic can't be recorded; typed messages only through TextChatService; ready-made phrases no trash talk, and by May 2027 only Quick Words.
- **A test outside Studio was too kind twice:** it said switching took 1.8 s; in Play it mostly failed. Its rings are smooth; real ones jitter.
- A scripted pilot in Play must remember the target's **direction**, not its old spot on the screen: the camera turns, and the spot goes stale.
- Server commands through Studio's link sometimes fail for the first half minute of a Play ("Target is not reachable"): wait and try again.
- Not looked at: the chest prize list at phone size (on a PC 0.0016667% takes 91 of 151 pixels).
- The context reminder now starts over after a compaction (`~/.claude/hooks/context-reminder.mjs`, its own check passes).
- Told Alan the guide puts the nose "right on the ring" with a still thumb; in Play it was 2.3 degrees off while planes weaved hard. Corrected in the last message.

## WHAT SHIPPED / OTHER QUEUED
- `09dad1e47` no event for the beta · `9a21fca8e` his phone notes · `7aa9fbe5e` the hook and the tip · `7f928b53c` First Fold pinned · `4f78c4407` ad money · `082b6d4a8`, `81571f148`, `9341aa55b` the
  interaction plan, his rulings, Update 2 backlog · `802235464` the hook switched off, tip and chest digits checked.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New: PLAYER-INTERACTION-PLAN, decisions 2026-12-15-players-interact-and-the-break and 2026-12-15-aim-guide-hooks-one-plane, playtest 2026-12-15-aim-guide-groups-and-tip.
  Updated: store page plan, roadmap, backlog, marketing plan and budget, menus and HUD, tutorial, HOME, STATE, lessons. Checker: docs OK.

## POINTERS
- `AimHelp.pick` (which plane the marker is on), `tests/unit/AimHelp.spec.luau` (the four-plane chase), `config/gameplay.json` `touch_hook_*`.
- [Marketing plan](../../docs/plan/MARKETING-PLAN.md) · [release backlog](../../docs/plan/RELEASE-BACKLOG.md).
