# HANDOFF — 2026-12-20 — Steam: squad mates are marked in a match; voice is agreed; the Friends page goes to Alan in words

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/steam, tools, tests/play, game/Assets/Scripts/Show, docs/plan, docs/decisions
**Time:** 2026-12-20 04:45 -05:00

★ START HERE: **build step 6 of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md#voice), voice with its Audio page: Alan has said yes to how it works**
([decision](../../docs/decisions/2026-12-20-steam-voice-agreed-audio-page-friends-page.md)). Done when the right copies on this PC hear the right sound file and nobody else does, and a player can
pick a microphone, test it and choose push to talk or open. The Friends page is its own piece: words, his yes, a picture on a real screenshot, his yes, then build.
The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: the decision above, the online plan (Squads, Voice, steps), `D:/FlyFightSteam/README.md`, `D:/FlyFightSteam/docs/CHECKED.md`.

This is a checkpoint: the same session carries on after it.

## STATE (verify before acting)
- FlyFightSteam `main`, this PC only: `git -C D:/FlyFightSteam log -4 --oneline`; `build/next` = build 343. Alan's copy (`play/`) was refreshed from it at 04:42.
- Before build 343, with the squad marks in: rules 1,071 passed, `build/h/all.ps1` all good (17 minutes), `squad.ps1 -Case marks` at two screen sizes, `-Case late`. Build 343 adds only the dev button; that button was
  pressed in a hidden copy (the game shuts, the test script starts). Not rerun since the squad marks: `build/h/rest.ps1`, squad `gone`, `grown`, `train`.
- FlyFightPaper `main`: pushed with every commit. Other lanes have uncommitted files there: not ours.
- Cost: no money, nothing downloaded, one small helper that read two Steam pages. Pictures by Astra on his ChatGPT plan: two concepts of the squad strip, the star and the slips.

## NEXT ACTION + PLAN
1. Step 6, voice and the Audio page (above).
2. The Friends page, on his yes to the words, then to the picture.
3. Each on its own go: 7 the crowd of robots; 8 cheating, before release (its first part, test commands out and code locked, any time; the rest needs the Steam and Epic accounts).
4. His call, open: the $2.49 jar price, the achievements list (I draft, he picks), his ears on the sounds, a hangar overhaul.

**Not now, his words:** controller; practice mode; newer beta work into Steam; a third weapon and full yaw, pitch and roll are backlog.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this stretch)
- [Squad mates are green, with a star, an arrow and a slip](../../docs/decisions/2026-12-20-steam-squad-mates-are-green.md); none of it in Free for All, or four friends could gang up.
- [Voice agreed, Audio page, Friends page](../../docs/decisions/2026-12-20-steam-voice-agreed-audio-page-friends-page.md).
- **The online test starts with a team match** (`tests/play/sides.luau`): the first try landed in Free for All, where nothing is marked, and it would have looked broken.
- **The online test is in the dev menu** (Dev > Match > Online test with Max): the game shuts and opens again with our servers and Max beside it. The desktop button does the same.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change; idea in words, then the concept on a real screenshot, before any new screen; no figure like a LEGO one.

## CARRY NOTES / GOTCHAS
- **At the 40% context hook: write a checkpoint like this one, then carry on.** Alan asked for it on 2026-12-20, after the last compaction had none.
- **Unity can't choose the headset** (it plays where Windows plays); `Microphone.devices` and `Microphone.Start(name, ...)` choose the microphone. The headset needs a native Windows part.
- Steam: "always-on is never recommended" above four players (its voice page); with twelve in a Free for All room that matters. `SetInGameVoiceSpeaking` mutes Steam's own chat while one talks in the game.
- `online.ps1`: the teller must not get a `-do` list; a list that runs out ends the program.
- In the Roblox game too, not touched, his go each: the reaction faces lie over the scoreboard; a brand-new player back within 15 minutes gets no play time counted on that visit.
- Known gaps: who a player is, is believed until Steam's ticket; friends are the people one has flown with until there is a list; bank, teller and rooms listen to this PC only, the line is not encrypted;
  practice payments give Stamps for nothing until Steam's real ones.
- Never make_pack or build while tests run on `build/next`; three games at once is the limit; changes to the game's own scripts for online play go in `tools/online_edits.py`.
- Next script number in `build/h`: 547. Next build log: 344. Next picture: 9093.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `edf4d74` the empty photos' first outline without its stud · `bf37f99` squad mates in a match · `16f854b` the online test begins with a team match · `fe54a65` the online test in the dev menu.
- FlyFightPaper: `32745326a` the outline note · `59da1e4ef` two pictures for the squad strip · `019da3d7d` the slips · this handoff's commit.

## KNOWLEDGE UPDATED
- Online plan (Squads item 7, Voice rewritten to what he agreed, steps), two decision notes and their lines, FlyFightSteam README and CHECKED. Docs checker: OK.

## POINTERS
- `steam/SquadMarks.luau`, `steam/Squad.luau`, `engine/squads.luau`, `tools/online_edits.py`, `tools/online.ps1`, `tests/play/squad.ps1`, `tests/play/marks.luau`.
- The voice rules written for Roblox: [players meeting each other, piece 1](../../docs/plan/PLAYER-INTERACTION-PLAN.md#1-voice-who-hears-whom).
