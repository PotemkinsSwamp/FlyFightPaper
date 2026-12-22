# HANDOFF — 2026-12-22 — Steam: Alan's notes from his first play with Update 1 are mended and in his copy

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools/make_pack.py, tools/make_place.py, engine/boot.luau, game/Assets/Scripts/Show/Sparks.cs, game/Assets/Scripts/Show/Town.cs, game/Assets/Shaders, tests/play
**Time:** 2026-12-22 01:35 -05:00

★ START HERE: **ask Alan how these four feel in his copy: the boost, the shots (Crystal Jet first), the music, and a change of rooms.** Done when he has said yes or named what is still off; what he names comes first.
After that: a speed reading on a quiet PC (still owed). Goal behind it: a full working copy of the game in Unity, minus Roblox-only things.

> Read on demand: [his notes and what each one was](../../docs/playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md), [the Steam plan](../../docs/plan/STEAM-PLAN.md), [what differs from Roblox](../../docs/plan/STEAM-ROBLOX-GAPS.md).
> Memory: context-hook-means-hand-off, test-windows-stay-hidden, alan-opens-the-steam-game-himself.

## STATE (verify before acting)
- FlyFightSteam `main` at `4e041f4` (local git only). Untracked on purpose: `art/props/codex-log.txt`, `art/props/work/`. Build 383 in `build/next`.
- **Alan's copy (`play/`) holds exactly this version**; his saves are unchanged (backup `build/saves-backup/2026-12-22-before-383`). Same files started hidden on a copy of his progress: menu, hangar, a match and a launch worked, no error lines.
- Checks: rules 1,109 passed, 0 failed (`python -X utf8 tools\run_tests.py`); every saving and online test good; shop, evening, nasty, keys, opening good. Two single cases (the starter pack in the shop, one lesson) failed in the full run at 100% processor load and passed alone.
  After the long runs only the clearing of the boost's warp changed, checked by itself.
- Speed: not proven on a quiet PC. With the processor at 85 to 100% from other projects: 46 to 60 frames a second at 1080p, menu 13 seconds after the click.
- Joined with the beta's `0675254b1`. The beta lane ruled on six guns tonight and builds them next: that is not on Steam yet.
- Nothing of ours is running.
- Cost: no money, no helper agents, no Codex jobs. This session's context: over 40%.

## NEXT ACTION + PLAN
1. His answer on the four points above.
2. A match at 1920 by 1080 on a quiet PC must hold 60 frames a second, the menu 10 to 12 seconds after the click. Done when both are written down or the slowdown is found.
3. When the beta's six guns are live: take the newer beta over (`tools/take_update1.py`, then `tools/make_pack.py`).
- HOLDS, his go each: money, accounts, publishing, other downloads, the Roblox game and place, a window on his screen, Windows' protections, any change to the fog's look.

## DECISIONS & WHY
- The aim stays as it is: "the aim's fine right now" (Alan).
- The boost's warp is not tied to the Motion blur setting (he has that off and asked for the warp anyway); Reduced shake makes it a third as strong. It is off whenever another camera has the picture (winners, room film).
- Shots, streaks and short sparks are drawn after the upscaling, not through Unity's own mask for quick things: the mask was tried in two builds and was not enough.
- The film between rooms waits until the new room stands. On an overloaded PC it lasts some seconds longer instead of freezing.
- Test switches in a place file (names starting with Dev) are dropped when the place is made. That switch, not the sound code, had muted his music.

## CONSTRAINTS / PRINCIPLES
- As in [the 23:55 handoff](handoff-2026-12-21-2355-steam-lane-update-1-played-through-in-alans-copy.md).

## CARRY NOTES / GOTCHAS
- The drawing side only sees Lighting attributes that `engine/boot.luau` passes on by name (Winter, Trip). A new one needs a line there.
- `tests/play/live.py start` rebuilds the pack each time: never start one while a test track runs.
- New test helpers: `tests/play/stream.luau` (every skin's shots from the parked plane), `boost.luau`, `fit.luau`, `gaps.luau` (long pauses with the round's phase).
- The log now says "a whole map put up: N things in S s (what)" whenever the picture is held; after joining there should be none.
- On Roblox streaks start 25 to 40 studs from the gun the same way (`CombatEffects`, `shot.origin`): for the beta lane, if Alan wants it.
- Old, not looked into: about once in many runs the log has "taking up what trial1 did: NullReferenceException".
- Next build 384, next script in `build/h` 585, next own picture 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `4e041f4` a boost is felt at once, every shot can be seen, music back, no freeze between rooms.
- FlyFightPaper: this handoff's commit (docs).
- Queued: a native speaker's check before release; achievements wait for Update 1's on Roblox; on hold by Alan's word: controller, practice mode, lag, a third weapon, full yaw, pitch and roll.
- In Alan's hands: the Steam account, Easy Anti-Cheat, a rented machine at launch, the privacy note and a look at the characters by the lawyer, his ears on the sounds, Nvidia and AMD licence texts, a weak PC or Steam Deck, the Flight Pass price.

## KNOWLEDGE UPDATED
- `docs/playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md` (new, and its index) · `docs/plan/STEAM-PLAN.md` (after his first play with Update 1) · `docs/plan/STEAM-ROBLOX-GAPS.md` (different on purpose) · `docs/workshop/lessons.md` (test switches in a place file; quick things under upscaling). Checker: docs OK.

## POINTERS
- In the Steam project: `tools/make_pack.py` (`UPDATE1`: ChaseCamera, FlightController, FireShot, CombatEffects, RoomCurtain, MapRotation), `game/Assets/Scripts/Show/Sparks.cs` (class Pass), `game/Assets/Scripts/Show/Town.cs` (Sync), `build/h/track.ps1`.
