# HANDOFF — 2026-12-20 — Steam: voice carries sound between players (first part); the Audio page is next

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/game/Assets/Scripts, engine, steam, tools, tests/play
**Time:** 2026-12-20 15:52 -05:00

★ START HERE: **go on with step 6 of the [online plan](../../docs/plan/STEAM-ONLINE-PLAN.md#voice): the Audio page in Settings and the first-time question.** The sound already goes
from player to player by the game's own rules. Done when a player can pick a microphone, test it with a moving level bar and hear themselves, choose push to talk (and its key) or
open microphone with a sensitivity, set how loud the others are; and the game asks how to talk the first time. Then the headset choice (Unity can't: a small Windows part of our own).
The goal behind it: a full working copy of the game in Unity, minus the Roblox-only things, that people can play together.

> Read on demand: `D:/FlyFightSteam/game/Assets/Scripts/Show/Talk.cs` (how the sound goes), the [voice decision](../../docs/decisions/2026-12-20-steam-voice-agreed-audio-page-friends-page.md).

A checkpoint at the 40% mark (Alan's rule since today): the same session carries on.

## STATE (verify before acting)
- FlyFightSteam `main` at `1b9baa7`, this PC only. `build/next` = build 347 plus a later pack (`python -X utf8 tools\make_pack.py`); Alan's copy (`play/`) is still from before voice.
- Checked: rule tests 1,083 passed (`$env:EXE='next'; python tools\run_tests.py`); `tests\play\squad.ps1 -Case voice` in a team match and in Free for All (`$env:VMODE`): all heard whom they should;
  the rules alone in a hidden server, nine cases good (`server: @tests/play/voicerules.luau`).
- Not yet seen: two players on different teams in one real match, last words and the open microphone after a real fold, a real microphone, the sound itself by ear.
- Cost: no money, nothing downloaded; Astra drew the two Friends pictures and fixed one photo (his ChatGPT plan).

## NEXT ACTION + PLAN
1. The Audio page and the first-time question (above). The microphone stays shut until the player has chosen.
2. Push to talk on the Keys page ("talk", V by default; the Reset button must move down to make room).
3. The headset choice; then a speaking sign (who is talking) on the slips and the scoreboard.
4. Squad voice at home in the menu (through the teller); today it works in a room, the menu of a room too.
5. The Friends page, on Alan's yes to [the picture](../steam-squad/friends-page.jpg) ([its button](../steam-squad/friends-button.jpg)).
6. Each on its own go: 7 the crowd of robots; 8 cheating before release.

HOLDS, his go each: Windows' protections, money, accounts, the Roblox game and place beyond what he asks, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look. Not now (his words): controller, practice mode, newer beta work into Steam.

## DECISIONS & WHY (this stretch)
- **The engine carries the sound; the game's own VoiceService decides who hears whom**, as Roblox did. Steam edits only add the squad rule (a squad hears each other everywhere in a room,
  the menu too) and hand the list to our line (`SteamAllow`).
- **Squeezed to a quarter with IMA ADPCM** (about 9 KB a second per speaker), written by hand: a better squeezer (Opus) would be a download; Steam's own voice squeezes further at release.
- **Last words are kept by the room, in memory, 5 seconds**, and go to whoever folded you in a team round if you said enemies may hear you. Not in Free for All, where they heard you live.
- **After a fold in a team round, the microphone of each who said yes opens by itself for 5 seconds** (the server sets `FoldTalk`; `steam/Voice.luau`).

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows (tests speak a tone: `SteamVoice("set","tone","440")`); never open Alan's real microphone in a test.

## CARRY NOTES / GOTCHAS
- **A server process has no drawing thread:** an engine call that waits for it (`There`) freezes a room. `host.voice` goes straight through when serving (`Host.cs`, VoiceNow).
- **Loop names in the game's own scripts:** VoiceService's loop already uses `ears`; my list of the same name hid it. Read the whole loop before adding a name.
- PowerShell 5.1 strips double quotes from arguments to Python: `raw.py` patterns without quote marks.
- Tests: the copies sometimes don't reach the room on a busy PC; run again before blaming the change.
- Next script number in `build/h`: 551. Next build log: 348. Next picture: 9093.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `d475df0` README, the online test button · `1b9baa7` voice, the first part.
- FlyFightPaper: `7e0eddeb0` voice agreed, the 04:45 checkpoint · this commit (the Friends pictures, the plan's Voice line, this checkpoint).

## KNOWLEDGE UPDATED
- Online plan, Voice: what is built. Docs checker: run with this commit.

## POINTERS
- `Show/Talk.cs`, `Show/Wire.cs` (Throw, 'V' and 'v' parcels), `Engine/Host.cs` (voice), `engine/services.luau` (VoiceChatService), `tools/online_edits.py` (VoiceService, RoundRuntime), `steam/Voice.luau`.
