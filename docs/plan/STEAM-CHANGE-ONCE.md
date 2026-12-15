# Change once: which files both games share

Part of the [Steam plan](STEAM-PLAN.md#8-one-update-every-version). Checked 2026-12-15 by running the files outside Roblox,
not by reading them.

**Since then (same day):** the port runs the whole game from the same files, screens included
([decision](../decisions/2026-12-15-steam-port-the-whole-game.md)). The small stand-in described below is gone: all 957 checks now run
in the built game itself, with the real place. The lists below still say which files depend on Roblox the least.

## What was tested
A new folder, `D:\FlyFightSteam`, runs this project's real files with the official Luau program and a small stand-in for
Roblox's positions, objects and services. It only reads this project. The same run was then repeated inside Unity.

| Where it ran | Checks that pass | Time |
|---|---|---|
| The Luau program alone | 820 | 8 seconds |
| Unity's editor | 820 | 12 seconds |
| A built Windows game | 820 | 11 seconds |

| Result | Count |
|---|---|
| Rule and server files that open outside Roblox | 67 of 67 |
| Checks that pass | 820, in about 8 seconds |
| Checks that give a wrong answer | 0 |
| Checks that can't run yet | 20 single checks, plus all of two test files (Trails, SkinFit) |

Studio's own count was 931 on 2026-12-09, so this covers most of the checks, not all.

**What the rest wait for**

| Waiting for | Which |
|---|---|
| Collision ("is something in the way?"), which Unity will answer | 7 checks: bot routes, two weapon checks, crashes, three hit-shape checks |
| Our 3D models | 5 checks and SkinFit: hits on the real plane, guns not touching, two boosters, a rebuilt plane |
| A screen or an effect, built new for Steam | 4 checks and Trails |
| A Roblox service, replaced on Steam | 4 checks: Roblox's save store, avatar clothes (2), moving between servers |

## The list
### Change once: the same file runs in both
41 files, about 8,900 lines, plus everything in `config/` (the numbers, names and prices).

| From | Files |
|---|---|
| `src/shared/` (36) | AimHelp, AirMapRules, Airstream, BoostClock, BoosterSpin, BotBuilds, BotRosterRules, BotTactics, BuilderModel, Capsule, Catalog, CombatRules, CommerceRules, DevClock, DuctRules, EconomyRules, EmoteRules, KeyBinds, LaunchThrowMoves, Lines, LooksRules, MatchRules, MathUtil, Missions, MonorailRules, PilotRating, PlaytimeRules, ProfileSchema, ServiceRules, SkinFit, SkinMotion, SpeedMatch, TouchLayout, TouchWords, TrainingCourse, WeaponLoadouts |
| `src/server/` (5) | DeskService, HangarService, MatchService, ProfileService, RewardQueue |

### Change once, after Unity answers for the world
8 files, about 4,300 lines. The thinking is ours and runs today; the files also ask Roblox what is in the way or move real planes.
Unity has to answer those questions. How much of each file survives unchanged is not known until that is tried.

| From | Files |
|---|---|
| `src/shared/` | AirRoutes, FlightRules, Aircraft |
| `src/server/` | BotService, CombatService, FlightService, RoundRuntime, PropsService |

### Half and half
Ranks and TallyMarks: the facts are shared, the drawing is built for each.

### Built for each version
| What | Files |
|---|---|
| Screens, camera, controls, sounds, effects | All of `src/client/` (118 files, about 35,600 lines) and `src/first/` |
| Roblox-only helpers | AvatarLook, NativeAssets, RobuxPrices, UIAssets in `src/shared/` |
| Roblox's services | In `src/server/`: AvatarService, ComebackNotes, CommerceService, CosmeticOwners, DirectorRelay, LoadLog, Matchmaking, MatchmakingAdapter, ProfileRuntime, Telemetry, and Bootstrap, which starts them |
| Things standing in the world | HitShapes, RangeStage, VoteRings in `src/server/` |

## Speed
The steering rule runs about 68,000 times a second on Alan's PC. Twelve planes at 60 times a second need 720, so about 1%.
That is the Luau program alone. The whole test run takes a third to a half longer inside Unity, so expect 1 to 2%. A full match
has to be measured when there is one.

## Not proven yet
- Our code asking Unity something mid-task ("is something in the way?"). The add-on, NuLua 0.2.0, has a fault there: a Unity function
  given to Luau the normal way fails when a waiting task calls it. The test run goes around it with NuLua's lower-level calls
  (`D:\FlyFightSteam\README.md`), and that works for the two functions it needs so far.
- Mac, Linux and the faster final build (IL2CPP) are not tried.
- The stand-in's random numbers match Luau's own. Whether Roblox's are exactly the same is not checked. It only matters if both
  games must roll the same "random" result from the same starting number.
- Looking exactly straight up or down with no sky direction given: Roblox's pick there is not written down, so the stand-in guesses.
