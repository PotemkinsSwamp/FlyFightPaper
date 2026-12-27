# Testing

Two kinds of checks, and passing one says nothing about the other.

## Rule tests (automatic)
Rules logic (damage, economy, rewards, build legality, saving) has unit tests in `tests/`. Rojo syncs them to
`ServerStorage.FlyFightPaperTests`. To run: start Play in Studio, then on the server run

```luau
require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()
```

Run in Play, not Edit (Edit can reuse stale cached modules and report false failures). Last count: 816 passing, 0 failing, 55 suites (2026-11-30, Claude's muted Play). 2026-12-01: 836 passing, 0 failing, 57 suites (Claude's muted Play, Alan's go). 2026-12-09: 931 passing, 0 failing, 64 suites, shop live (the practice-buy tests run only while the shop is off). 2026-12-17: 1,026 passing, 0 failing, 67 suites. 2026-12-22: 1,167 passing, 0 failing, 78 suites. In Edit, SkinFit stalls and ProfileRuntime, RewardQueue, RoundRuntime, ProfilePersistence and ShopSave need Play.

| Folder | What it covers |
|---|---|
| `tests/unit/` | 22 test files plus the runner: routes, boosts, bot builds and roster, builder, catalog, combat rules, shop, economy, flight rules and service, hangar, match, matchmaking, assets, saving, rewards, rounds, desk service, ballistics |
| `tests/integration/` | Saving round-trip (ProfilePersistence) |
| `tests/fixtures/` | Fake clock, fake save store with forced failures, assertion helper |

### Quick check without Studio
`python D:\FlyFightSteam\tools\run_tests.py` runs the same test files in the Steam version (built game needed), with the real
place loaded, in about 14 seconds: all 957 pass (2026-12-15). Add a word, such as `Economy`, for one file. It only reads this
project. **It tests the last commit**; for work not committed yet set `FFP_GAME=D:/FlyFightPaper`. Delete `build/tests.log` first: when the engine fails to start, the runner reads the old log and says everything passed (2026-12-19). A line marked FAILED is a real problem, in our code or in the port. The full Studio run still decides.
What it covers: [the change-once list](../plan/STEAM-CHANGE-ONCE.md).

## Playing it (by eye)
Flight feel, combat, visuals and frame rate are checked by playing in Studio:
- Every change to feel or visuals is checked in real Play at 1280x720 or larger, with screenshots.
- **8 fixed viewpoints** (Shift+F8 photo mode in `src/client/DevTools.luau`; F8 alone shows or hides the dev menu): spawn desk, city overview, low avenue,
  through a fly-through hole, window side, chalkboard wall, chase cam in a dogfight, hangar. The latest set is in the
  git-ignored `captures/` folder. Compare against the reference picture and the previous set.
- F9 shows the performance overlay; see [Performance](../systems/performance.md).
- **A brand-new player (2026-12-23):** Dev > Account > "Brand-new player (test)", at the main menu, in Studio and FFP Test: a fresh copy of an empty save each
  time, nothing kept; the red TEST button brings the own account back. For a Play that starts that way, set workspace `DevNewPlayer` = true in Edit
  (the first visit's steps on the usual Studio account).
- **A slow phone:** set workspace `DevSlow` = true in Edit, then Play: the game starts in light mode as on a slow phone (Studio only). `DevAim` holds the aim every frame, so the lessons' pipe can't steer against it: use `DevStick` or let go.
- **The Studio account** owns everything (every part, skin and trail, Alan 2026-11-18) at level 50 with 100,000 Paper (nothing is saved in Studio). To see what a
  new player sees (buy buttons, locked parts), press the dev switch at the bottom right in Play (Studio only, Alan
  2026-11-12): it flips between everything unlocked and a level account (workspace `DevAccountLevel`, default 12;
  `DevAccountPaper`, default 3,000), which comes back as you left it. Setting `DevAccountLevel` in Edit starts Play on
  the level account. Since 2026-12-19 the level account also has no "2x forever" passes and no boosts (Alan's Roblox account owns both passes, as the maker: no boost could be seen waiting). The Hangar's Studio "own everything" mode follows the switch (`ProfileRuntime.luau` `devAccount`,
  `HangarService.luau` `devAll`, `DevTools.luau`, `Hangar.luau`).
- **Report card checks** (Studio only, `RoundEnd.luau`): workspace `DevMatchPaper` fakes your Paper this match (XP to
  match) so the Double button and the Paper jar piece show without earning it; set the client's `PaperJar` attribute
  after a round starts to fake what went into the jar; workspace `DevCardTime` holds the card's animations at that many
  seconds after it came up (frame-by-frame videos: Studio captures about one frame a second). The results phase is
  27 s (`results_seconds` in `config/gameplay.json`), too short for frame-by-frame filming: raise it for the shoot only.
  The card only shows in the last 10 s of results; hiding one winners' desk on your screen skips the winners' scene so
  the card stays up all along. `tools/film_report_card.py` does the whole shoot.
- **A backpack to unzip, live too** (Alan 2026-12-17): Dev > Rewards > **Backpack to unzip**, everything up to level 6; nothing is given or saved.
- **Solo friend gifts:** workspace `DevGiftSelf = true` in Studio with mock profiles lets `giftCheck` and `buyGift` use your own user ID, skipping friendship; check the normal message, grant and `GiftInbox` path, then `giftSeen` (see [server contract](../systems/economy-and-shop.md#friend-gifts)); it also puts you first in the shop's friend list. The **"Dev: send me a gift"** button (bottom right in Studio, above the dev account switch) plays the arrival moment with two pretend gifts, sound and all, on the main menu. Workspace `DevGiftMoment` = product keys with commas between (e.g. `xp_boost_60m,paper_pack_5000`) plays the arrival moment with pretend friends, one gift per key; `DevGiftTime` holds it at that many seconds and does the Open and Thanks taps by itself (set it before `DevGiftMoment`), for frame-by-frame filming: `tools/film_gift.py` does the whole shoot.
- **Timed bot matches** (bots only) measure bot changes: deaths by cause, kills, shots, hits.
  `python tools/run_bot_matches.py 1 75` is the one-minute check; `python tools/run_bot_matches.py` three full matches
  (run it in the background; almost no tokens, where the `match-runner-haiku` helper cost ~120k a run).
- Alan's playtest is the final sign-off. Nothing is called fun or balanced without him.

## Driving Studio through its tools (2026-12-16)
- **Connect Rojo without Alan:** start `rojo serve`, set the Rojo widget's `Enabled` in `PluginGuiService` (Edit), read its buttons' places there, and click Connect with the mouse tool and the widget's `plugin_gui_id`. An old "couldn't connect" message needs Okay first.
- **A Studio window that was reopened** (2026-12-19) has a new `studio_id` and Rojo is off: list the studios again, Connect, then Accept on Rojo's list of changes. Read what the place holds before trusting the last handoff: `MarketplaceService:GetProductInfo(game.PlaceId).Updated` says when the cloud place last changed, `game.PlaceVersion` which version is open.
- **Mouse places** are a GUI's `AbsolutePosition`, not the screenshot's pixels (58 points higher on a PC). In the phone simulator a tap lands 59 points left of where you ask (iPhone 16): give x and y yourself, AbsolutePosition + 59 across, 0 down. `instance_path` is not corrected, so it misses there.
- **A computer size in Play (2026-12-19):** `SetDeviceAsync("average_windows")` (1366 x 768) or `"hd_1080"` in Edit, then Play: captures come back at the screen's shape. A click on a screen button still wants its `AbsolutePosition` (58 points above the picture's place): asked by the picture, the Gift Calendar's X was missed. Run `ScreenCheck` on each screen, then look: it finds misfits, not words on a painted tack.
- **Is my change in Studio?** Search the open place for words only the new version has: a sentence both versions share said "loaded" when it wasn't (2026-12-19).
- **The outside test runner stops when the Steam lane is mid-edit on its pack tool** (`make_pack.py` refuses a rule that finds no line; 2026-12-19): don't touch their file; run the same loop from `run_tests.py` in the Server datamodel of a Studio Play (it gave the player a stray "chest waiting" note there, Studio only).
- **Phone size:** in Edit, `SetDeviceAsync` first, then `SetOrientationAsync`; before a device is on, the second one fails and Play runs at PC size. `StopSimulationAsync` when done.
- **End of a round:** a save's first report card brings the Tally marks note, which holds every notice until "Got it". Fire `lessonDone`, `tipTally` before ending the round.
- **New pictures before their upload:** copy them into the open Studio's own `content/<folder>/` and name them `rbxasset://<folder>/x.png` in `UIAssets`. A changed picture needs a new folder name. Only this PC shows them, so the upload comes before any publish.
- A notice with made-up names or scores: fire `CombatEvents` from the server side.
- **A lesson's landing:** never move the plane by script (the server folds it). Set the player's `DevAim` to a direction ten times a second: out to 330 studs in front of the plane's `PracticeRing`, then at the ring once it is within 20 studs of the centre line. Close a lesson's end card with its own button before starting another through `DevLesson`, or the plane stays held.
- A repair or refill at the desk: `RoundAction:FireServer("service", "repair")` (or `"refill"`), as the buttons do. `FlightAction` takes neither and says nothing (2026-12-17: it made a working animation look broken).

## Requirement reviews
Full reviews against the vision: [QA review 2026-10-07](../research/QA-2026-10-07.md). Stage 11 repeats this.

## Related
- [Studio and Rojo](studio-and-rojo.md) · [Playtests](../playtests/README.md) · [Lessons learned](lessons.md)

Back to [HOME](../HOME.md)

## The click check
(Alan, 2026-12-20: "click every button like a player would".) `python .planning/clicks/clicks.py pc level=12 menu settings` (or `"iPhone 16"`; pages in its `pages.py`; `BUDGET=590` seconds for a long list, in the background)
plays muted and, for every button of a page: presses it for real near a corner and says what changed (`NOTHING`), maps which of 35 spots on its art take the tap (`MAP`), and flags a press that goes through a paper lying on it (`THROUGH`),
reaches what is behind the page (`BEHIND`), or lies under Roblox's own buttons (`ROBLOX`). `spots-Emotes` presses one button at 21 spots at human speed. It never presses a Robux button. `stop.py` ends a Play it left behind.
Run it on every new screen. False alarms: the tab or card already picked, a slider at its end, pieces that only move.

## Screens without Studio (2026-12-16)
**Works again since 2026-12-16, 23:50** (1,026 passed). From about 15:17 that day Windows' Smart App Control refused the PC version's engine file (`luau.dll`, unsigned), and neither the hidden
version nor `run_tests.py` started ("DllNotFoundException: luau"). If that comes back: Alan's decision, never worked around; run the tests in a Studio Play, on the server side.
When another session has the Studio window, the PC version runs the same client and server code on a hidden desktop: `python tests/play/live.py start NAME --exe fog --window 1280x720 --option studio=yes,seed=3`
in `D:\FlyFightSteam`, then `go NAME` with steps (`tap`, `see`, `pic`, `client:`, `server:`; its `README.md` lists them), then `stop NAME`.
- **The plain recipe runs Update 1's own copies of our scripts** (since 2026-12-16), so a change made today is not in it and looks broken. For today's Roblox game
  set `FFP_PACK=build/pack-today` for `start`, `go` and `stop`.
- It packs the **last commit**. For work not committed yet, set `FFP_GAME=D:/FlyFightPaper` for `start` and for `run_tests.py`, or the old code runs and looks like a broken edit.
- **Use the newest build folder for `--exe`** (`ls -t build/*/FlyFight.exe`; `open` on 2026-12-18). An older one (`fog` that day) loops on "engine/boot: attempt to call a nil value" and never reaches the menu.
- **A phone-sized screen can't be rehearsed there** (2026-12-18): the window won't go under 960 x 540 (not a phone to `ScreenFit`), and with no window (`--size`) it crashed on the first picture. Phone layouts wait for Studio's device emulator.
- When the Steam lane is mid-edit on its pack maker (`make_pack.py` in the Steam repo), a pack rule can refuse today's scripts (`AssertionError: File.luau: ...`): read the rule; it names the exact wording it expects.
- A model uploaded today is not in its pack: the launch's re-cut doors "could not fetch" there (2026-12-18) and the hangar hides instead. Check new meshes in Studio's editor.
- **"SettingsScreen: attempt to call a nil value" stops the menu there** (2026-12-26, exe `next`): in a `client:` step give `require(C.SettingsScreen).new` a stand-in that returns `{frame=, update=}`, then
  `task.spawn(require(C.MenuController).start)`. Its Shop is the Steam game's own, not ours. The Hangar's page turns with `Hangar.tour.state` and `Hangar.tour.render()`.
- Dev menu taps by place go astray once a sub-menu is open (the list changes): `see` first, then click.
- A `client:` step can't wait. Put anything with a wait in `task.spawn`, and poll for the result.
- "End match now" during a countdown ends the next round the moment it starts. Use it in the break only.
- Roblox says no to paid trading there, so bounties need `BountyOk` set on the player by a `server:` step. New pictures and Roblox's own animations don't show. It is a rehearsal: Studio is still the check.
- It misses what only Roblox does: on 2026-12-16 the gloat's avatar was there, and in Studio it was gone (a giant avatar's copy must be `ScaleTo(1)` before any move plays, and its box read from the original).
- Its `ViewportSize` can be wrong: set `workspace.CurrentCamera.ViewportSize` yourself in a `client:` step before checking a layout.
- **A test pilot steers with the player attribute `DevAim`, a direction of length 1, not a place** (2026-12-24: a place sent the plane into the ceiling and looked like a fault in the game). `DevFire` and `DevFire2` hold the guns.
