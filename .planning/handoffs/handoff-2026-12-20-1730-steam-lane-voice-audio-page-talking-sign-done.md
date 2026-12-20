# HANDOFF — 2026-12-20 — Steam: voice has its Audio page, a headset choice and the talking sign; Alan is trying squads online

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/game/Assets/Scripts/Show/Talk.cs, steam/Voice.luau, steam/SquadMarks.luau, tools, tests/play, looks/voice
**Time:** 2026-12-20 17:30 -05:00

★ START HERE: **ask Alan what he found in the online test** (Dev > Match > Online test with Max: squad, slips, the green outline). Then step 6b of the
[online plan](../../docs/plan/STEAM-ONLINE-PLAN.md), the Friends page, on his yes to [its picture](../steam-squad/friends-page.jpg); voice's step 6 is built.
Done when Alan has tried it and said what to change. The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: [the talking sign decision](../../docs/decisions/2026-12-20-steam-talking-sign-squad-marks-by-side.md), `D:/FlyFightSteam/README.md` "Voice", `D:/FlyFightSteam/docs/CHECKED.md` "Voice, step 6".

A checkpoint at the 40% mark (Alan's rule): the same session carries on.

## STATE (verify before acting)
- FlyFightSteam `main` at `46fe434`, this PC only, clean. `build/next` = build 352 plus the pack; Alan's copy (`play/`) has all of it (`tools\play.ps1` ran after the last change).
- Checked today: rule tests 1,083 passed; the whole older set (`build\h\all.ps1`, every part good); voice with three copies in a team match and in Free for All
  (`tests\play\squad.ps1 -Case voice`, `$env:VMODE`); squad marks in Free for All and with a mate on the other team (`-Case marks`, "MARK alone: good"); the talking sign
  (`-Case sign`: pictures and a film); the Audio page and the question pressed by the mouse; voice output on Alan's real headset at volume 0 (33 blocks a second).
- Not yet: two real voices by ear (needs two people); squad voice at home before a room.
- Cost: no money, nothing downloaded; Astra drew 8 pictures (the first microphone and wave, its twin, three styles, the wave again, the picked one's twin), on his ChatGPT plan.

## NEXT ACTION + PLAN
1. Alan's notes on the online test; fix what he names (memory: fix the annoyance only).
2. The Friends page (6b), on his yes to the picture. Squad voice at home goes with Steam's own networking later.
3. Each on its own go: 7 the crowd of robots; 8 cheating before release.

HOLDS, his go each: Windows' protections, money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look. Not now (his words): controller, practice mode, newer beta work into Steam.

## DECISIONS & WHY (this stretch)
- **Voice output moves only voices** (our own winmm player, `Talk.cs` Voices): Unity's docs confirm Unity can't pick an output device; Vivox does the same.
- **A copy started with `mute` can never open a microphone.** Three of my tests opened Alan's real microphone for seconds today (nothing recorded or sent); told him, closed in code.
- **The talking question waits for the desk:** in the air it blocked the screen and the plane crashed.
- **Squad marks by side:** `SquadMarks.squad(id)` = green outline in any round; `SquadMarks.mate(id, team)` = everything else, only on one's own side (Alan).
- **The talking sign's look:** hand-drawn like the reaction faces (`looks/voice/style-reactions.jpg`); he picked the voice-chat microphone. The fill is two pictures, the mic and its
  uncoloured twin (an Astra edit of it), the coloured one clipped from the bottom by loudness.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden tests; tests never open a microphone (`mute`, or a tone).

## CARRY NOTES / GOTCHAS
- `python tools\quiet.py SECONDS PROGRAM` needs a full path for PowerShell: `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -File tools\online.ps1 -Test`.
- PowerShell `\"` inside a double-quoted replacement cuts the text: write such edits with the Write/Edit tool.
- New own pictures: `looks/...` -> `build/export/raw/90NN.png` (`tools/make_outside.py`), then Unity `-executeMethod Bake.Pictures`; delete an old `.tex` to bake it again.
- A test camera that follows another plane: `tests/play/watch.luau` (BindToRenderStep at 99999, after the game's camera).
- Next script in `build/h`: 570. Next build log: 353. Next own picture: 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `4d67e89` Audio page, push to talk, question, headset · `579b5a1` CHECKED · `86dd2c9` muted copies never open a mic · `480b8ad` talking sign, squad marks by side,
  question at the desk · `4c112e5` picture order · `46fe434` the picked voice-chat mic and wave.
- FlyFightPaper: `203ce4563` plan, voice built · talking sign decision and README line · its look (Alan's pick) · this checkpoint.

## KNOWLEDGE UPDATED
- New decision note (talking sign, squad marks by side) with its README line; the online plan's Voice "built so far"; Steam README "Voice"; Steam CHECKED "Voice, step 6". Checker: docs OK.

## POINTERS
- `Show/Talk.cs` (voice, Voices output, Adpcm), `steam/Voice.luau` (push to talk, question, Audio page, talking sign), `steam/SquadMarks.luau`, `tests/play/squad.ps1` (`voice`, `sign`, `marks`).
