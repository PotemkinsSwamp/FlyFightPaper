# HANDOFF — 2026-12-17 — Ghost pictures fixed at the root; the last check was cut short

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/first, src/server, src/shared, tests, tools, docs
**Time:** 2026-12-17 00:03 -05:00

★ START HERE: Goal: everything from this session proven and ready for Alan to save and publish. Opening action: run the unit tests in a muted Studio Play (not run since the scoreboard and ghost changes), then finish the short check below. Done when the tests pass, no picture that is meant to be unseen shows, and Alan has been told he can save and publish.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file. The ghosts: [lessons](../../docs/workshop/lessons.md), "Ghost pictures on the screen".
> Memories: context-hook-means-hand-off, mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting: state drifts between sessions)
- main holds this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -5`.
- Tests: 1,026 passed on `1fa44f8ff`. **Not run since**; `ScoreRows.spec` gained two checks in this commit. How: [testing](../../docs/workshop/testing.md).
- **The published game is the reactions version, and it shows the ghost** (the reactions' folding sheet, faint, at the top left as a first match starts).
- **First Fold (place 132768925825316):** Edit, PC size, holds all of this through Rojo, **not saved**, DevMute off. Rojo is stopped; start it before changing code.
- Crowd picture 127839112872931: uploaded, was "Reviewing" when last read.
- Cost since the last handoff: no money, one Codex picture job, about twelve muted Plays. This chat reached about 812,000 tokens.

## NEXT ACTION + PLAN
1. Tests, then the rest of the cut-short check:
   - Seen working: muting between matches on an iPhone 7 (opens from "Tap for standings", mutes, stays open into the countdown, shuts as the round starts); the vote papers on an iPhone 16 Pro Max;
     the winners' scene in the dark with 100 pictures kept ready and no ghost in the capture.
   - Not looked at: the scoreboard between matches with Tab on a PC and on an iPad; the loading screen, chests, skins page, treasure map and fold cam after the ghost change (they must show their pictures at once, as before).
   - The scan for leftovers named `JarRow.Scrap1` to `Scrap6` on the report card (0.98 to 0.998) and Roblox's own chat pictures. Probably the jar's paper scraps caught mid-fade; not checked.
2. **His:** save First Fold, publish, restart the servers. Then live: a reaction and a paper ball between two real players, mutes through a real room move, voice with two age-checked accounts, and a real phone (are pictures still sharp at once? Studio can't show that).

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: tap a winner to throw, Throw back for the winners.** Built.
- **Alan: the report card only shows who did what;** a tapped name shows the profile, "no more than that".
- **Alan: the scoreboard opens between matches** for Mute and Mute all.
- **Alan: ghosts must never happen again.** Cause: a picture must be drawn to stay loaded, and ours were drawn at 1%. Now 0.9999 see-through in `src/first/Unseen.luau`: measured 0 change on the screen, still loaded.
  The old hiding in the fold cam and the winners' scene is removed on purpose: don't put it back.
- **Mine:** a person who wins is always hit once by a bot, so they get to throw back.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen.

## CARRY NOTES / GOTCHAS
- **The context hook: at its last call, stop and hand off at once.** Alan, 2026-12-17: "you are ignoring the context hook again".
- Open: on a phone nobody can mute during the winners' scene and the report card (about 27 s); "Tap for standings" comes back with the vote. He has not been told this.
- On the smallest iPhones the match strip moves right of the Menu strip now, instead of starting under it.
- To test the winners' scene: Dev > Match > "End match: you watch the winners" or "you win it".
- The sounds of reactions, claps and paper balls are not yet heard by him.

## WHAT SHIPPED / OTHER QUEUED
- `2354edb51` Handoff (checkpoint): clap and paper balls OK'd and being built
- `663e10e77` The winners' scene: clap, throw paper balls at a winner, and winners throw one back
- `1fa44f8ff` Clap and paper balls checked on a phone and an iPad; the slip reads on small screens
- `3a2b553d9` The report card only shows who did what
- This handoff's commit: the ghost fix, muting between matches, the crowd picture's id, the vote papers and the match strip on phones.
- Queued: the aim hook, page pictures, page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20; backlog B14.

## KNOWLEDGE UPDATED
- modes-and-scoring, menus-and-hud, lessons (ghosts), the player interaction plan, the 2026-12-15 decision note, STATE. `tools/check_docs.py` now also stops a commit that draws a picture nearly see-through any other way. Checker: docs OK.

## POINTERS
- Code: `src/first/Unseen.luau`, `WinnersCrowd`, `Scoreboard` (`OPEN`), `ScoreRows.actions` (`over`), `RoundRuntime` (`openCrowd`, `crowdAct`).
