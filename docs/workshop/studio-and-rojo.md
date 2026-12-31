# Studio and Rojo

How the game gets from the files in this repo into Roblox Studio. Moved from the old README (written 2026-10-07).

## The pieces
- **Code** lives only in `src/` in this repo. **Rojo** (a tool that copies files from a folder into Studio) live-syncs
  it into Studio through `serve.project.json` (code only: the full town is too big for a live sync and hangs Studio).
- **One place file:** `D:\FlyFightPaper\FlyFightPaper-WORKING.rbxlx`. Never make numbered copies.
- **Art** reaches the place file through `tools/save_place.py`, which builds `default.project.json` and merges it
  into the working place while keeping the saved art and exact collision shapes.
- **Tuning numbers** live in `config/*.json`; run `python tools/generate_config.py` after editing them.
- Rojo maps: `src/shared` and `src/generated` go to ReplicatedStorage, `src/server` to ServerScriptService,
  `src/client` to StarterPlayerScripts, `tests/` to ServerStorage.

## Open and play
1. Open `D:\FlyFightPaper\FlyFightPaper-WORKING.rbxlx` in Roblox Studio.
2. Start Rojo from the repo folder:

   ```powershell
   & "$env:LOCALAPPDATA\Rojo\bin\rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872
   ```

3. In Studio's Rojo plugin, connect to localhost on port 34872 and accept the sync.
4. Press Play. Wait for the classroom loading screen, then choose Play or Tutorial.

Mouse movement steers; forward movement is automatic and takeoff is automatic. Left click and right click fire your
two weapon types. Shift uses an equipped booster. Fly toward a desk's approach ring to land. Tab opens the game's
menu; Escape also opens Roblox's menu. The plane stays vulnerable while menus are open.

Studio progress lasts one Play session. The development shop simulates products without Robux.

## Rebuilding the place
After model changes, save the place in Studio first (Ctrl+S, Alan), then:

```powershell
cd D:\FlyFightPaper; python tools/save_place.py
```

Then stop Play, reopen the place and reconnect Rojo. Do not install scripts by hand. See
[Lessons learned](lessons.md#studio-and-the-place-file) for what a rebuild can throw away.

## The private test game (FFP Test)
Made 2026-12-22 ([why](../decisions/2026-12-22-private-test-game.md)): game (universe) 10793011117, place 134748327517583,
[its page](https://www.roblox.com/games/134748327517583). Private: Alan and people he invites. The public game is universe
10771424231, place 132768925825316; read the id in `list_roblox_studios` before touching either window.
- **How it was made:** File > Download a Copy in the public game's window, that file opened in an empty Studio, File >
  Publish (a file that was never published can only make a new game). Done with computer use at Alan's ask; Studio's File
  menu takes a real mouse only. Our `ROBLOX_API` key can't download a place (no `legacy-asset:manage`).
- **Settings copied from the public game:** 12 players, voice, camera, HTTP, Studio access to API services, Mesh / Image
  APIs (off in a new game; the moving skins need it). Sharing its data for Roblox's AI training is off.
- **The Dev menu there** (Alan 2026-12-22: Studio's bots fly on his own PC, so online play is only tested here): the owner
  gets Dev > Match, Marks and Bots as in Studio (`ServiceRules.testing`: this game's id, never the public one's), and Account >
  **Unlock everything (test)** and **Try a code again (test)** at the main menu. The rows that need Studio's pretend saves stay
  Studio only.
- **Code goes in** with `tools/studio_push.py` and that window's Studio id, then File > Publish to Roblox in that window.
- **Different there:** its own saves (everybody starts new), no Robux products, no ads, no `balance` or `testers` config.
- **Into the public game: copy into its own Studio window, never "Publish As" over it** (that would wipe `ServerScriptService.EarnaldoTracker`, which only the public place holds). Both windows in Edit:
  1. New scripts first as empty ModuleScripts, then `tools/studio_push.py <public id>` with every file in `src/`; delete scripts we no longer have; compare all of them.
  2. Everything that isn't a script: compare both places object by object (size, place, mesh, pictures, attributes). Answers over 100,000 characters are cut off without an error, so compare in parts
     and check the last line. Swap changed meshes with `CreateMeshPartAsync` + `ApplyMesh`, then run `tools/hit_shapes.lua`.
  3. A muted Play there as a new player through a whole match, then Alan's go, File > Publish, and Creator Dashboard > Configurations > Server management > "Restart only servers with outdated versions".
  Last done 2026-12-30: 289 scripts the same as FFP Test (line endings aside), the 16 desk hangars switched to solid, every other object already the same; **copied, not published.**
  Before a Play there, look whether the window is minimised: Studio then draws the screens but not the world (black).

## Going back if a publish goes wrong
Alan, 2026-12-22: "we do need something to revert it back to the way it was yesterday". Three ways, smallest first:
1. **Only the ramming:** Creator Hub > Configs, entry `screenRams` = false. No publish; the old rule is back from each room's next
   match ([damage and deaths](../systems/damage-and-deaths.md)).
2. **The whole public game:** Creator Dashboard > the game > Configurations > Places > the place > Version History > **Restore** beside
   the good version, then open the place in Studio, File > Publish, then restart the servers. A restore alone does not reach players
   ([Roblox's steps](https://create.roblox.com/docs/projects/version-history), read 2026-12-22). **The good version from before the
   ramming, the bots' eyes and the forgiving walls is 2414.** The save format is the same in both, so nobody loses anything.
   Never go back past the save's number 26 ([saving](../systems/saving.md)). **The part upgrades raise it to 27: once they are public, version 2509 and older can't open the saves
   of anyone who has played since. After that a fault is fixed forward, not by going back.**
3. **The code:** the tag `live-2414` on GitHub is the code of that version.

## Claude's test copy
Claude tests in a copy of the place (`FlightTest.rbxlx` in its session scratchpad) so it doesn't interrupt Alan's
Play. Build it with `save_place.py` with `PLACE` pointed at the copy, set HttpEnabled, then push changed `src/`
files in from a localhost file server with one Edit-mode `execute_luau` loop (stop Play first; a push during Play
silently tests old code). Drive the game through player attributes read by `src/client/DevTools.luau`
(`DevView`, `DevCamera`, `DevAutopilot`, `DevAim`, `DevPerf`). Start a match: client RoundAction "mapReady" then
"join"; launch with FlightAction "launch"; FlightAction "mixedBots" for every bot skill. Stop its Play when done.
Open the copy with `explorer.exe <file>` (Studio started from Claude's shell can't reach Roblox and quits). The copy is
unpublished, so `LoadLog`'s start-up `GetDataStore` errors and the round never starts: wrap that line in a `pcall` in the
copy only. For a clean trail or skin look, clone a plane into `workspace.Planes` on the client, set `State` FLYING and
move it in a straight line with your own camera bound after the game's (2026-12-09).
**When Alan flies something himself** (a clean test room): never the practice/tutorial path (it runs Flight School by
itself). In the copy only, in Edit, add `if workspace:GetAttribute("DevNoBots") then return end` as the first line of
`BotService`'s `fill`, set workspace `DevNoBots` and `DevMute`, start Play, then fire RoundAction "mapReady" and
"join": a normal match with only his plane. Look at his screen before telling him it is ready (2026-12-09).
`execute_luau` shows only the first of several returned values: return one string.

- **The public place holds one script that is not in this repo:** `ServerScriptService.EarnaldoTracker` ([why, and why it stays out of git](../decisions/2026-12-24-earnaldo-tracker-testers-only.md)). Leave it there; never copy it into `src/` or the place file.

## Related
- [Tools](tools.md) · [Testing](testing.md) · [Lessons learned](lessons.md)

Back to [HOME](../HOME.md)
