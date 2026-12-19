# HANDOFF — 2026-12-18 — Beta lane: the doors re-cut, Claim all, the mechanic's light and the new daily gift rule are built; none of it seen in Play yet

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=tools/art/hangar_doors.py, src/client/LaunchThrow.luau, src/client/MissionsScreen.luau, src/client/FirstVisit.luau, src/client/DailyGiftScreen.luau, src/client/MenuController.luau, src/client/TreasureMap.luau, src/shared/CommerceRules.luau, src/shared/ProfileSchema.luau, src/server/ProfileService.luau, src/server/HangarService.luau, docs/decisions, docs/playtests
**Time:** 2026-12-18 23:07 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: **check tonight's four pieces in Play, PC
and a phone in Studio's device list** (a launch with two whole doors; Claim all; the mechanic's yellow light in the
first visit; the Gift Calendar: X, the "!", a skipped day, one Claim). Done when each is seen working or its fault is
fixed, and Alan has had his own look. Then the phone sheen, the first visit's new order, the four tips.

> Read on demand: AGENTS.md → this file → [tonight's notes](../../docs/playtests/2026-12-18-late-look-mechanic-square-and-gift-calendar.md)
> → [the gift decision](../../docs/decisions/2026-12-18-daily-gift-showing-up-counts.md). The sheen, first visit and tips:
> [hangar decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md), the bullet "The tutorial and tips plan is agreed".
> Memories: commit-by-exact-path (new), codex-only-when-alan-asks (new), alan-does-play-checks, plan-before-building-features,
> built-work-goes-in-his-game, mute-studio-tests, count-everything-in-beta.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `50d8c06fa`; every commit is pushed by the hook. `git log --oneline -5`.
- Tests: **1,042 passed, 0 failed** at `50d8c06fa`, without Studio:
  `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`. Syntax: `D:/FlyFightSteam/tools/luau/bin/luau-compile.exe --null <file>`.
- Studio First Fold: Edit, **unsaved**, Rojo connected and carrying today's code; the editor preview cleaned out. Only in
  the editor as before: the 12 hangars 95 long, `Assets.HangarBoards`, `ServerStorage.ClaudePreview` (**remove before any save**).
- The save format is 23 (the gift's waiting list): a publish needs the servers restarted.
- The other Studio window (ThreeMaps-FlightTest) is Codex's. The Steam lane commits to this folder too: add files by exact path.
- Cost: one Codex job (about 25 minutes, Alan's ChatGPT plan), one upload (the two doors as one model), six starts of the
  hidden PC version, no Play of mine, no helper agents. Primary context about 45%.

## NEXT ACTION + PLAN
1. **Plays to check tonight's work** (Alan: run them once the calendar was settled; he is often at the PC, so say when one
   starts, DevMute on). On a PC window and a phone: (a) LAUNCH: two whole doors swing with Astra's tapes and tabs;
   (b) Dev > Missions > Finish missions, Missions: Claim all takes the Paper goals, the three chest goals keep Claim!;
   (c) Dev > first visit at the desk: the mechanic glows yellow in his own shape, the note and arrow point at him, also
   on a phone; (d) the Gift Calendar: X, red "!" on Rewards, Rewards > Treasure Map > Daily gift with its "!",
   Dev > Rewards > Next day (daily gift), one Claim scribbles every waiting day off; a missed day's save note.
2. **The phone sheen** (agreed: a gliding sheen over each tappable thing in the hangar about every 10 s). He has not
   answered whether the chest's hop is enough: build the sheen as agreed unless he says otherwise.
3. **The first visit's new order** (fly first; back at the desk after the first fight everything dims but the mechanic,
   "Click me to see your plane", then Presets, Fighter, Fly this, with a Skip) and the **four tips** in the first three
   matches (parked 12 s without launching; three taps on empty hangar in 10 s; folded twice in the same plane; hurt and
   parked 8 s). New saved tip names go in the save format: one more version number.
4. Play every Training lesson and fix what is stale; the desk and match screens at 1366 x 768; the four small shared
   hangars; two players; frame rate; a place save (his go).
- **Stop rule:** no design rounds on the calendar, Claim all or the doors unless he raises one after his look.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the
screen while he is at the PC beyond the Plays above, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session; his words are in the playtest note and the decision)
- **Daily gift: showing up counts, gifts wait, one Claim takes all, earned gifts survive a miss, reaching the menu is
  enough** (his yes to six points and three calls). Before, pressing X made the day "missed" and the game asked for a
  streak save the next day.
- **My calls in it, his to reverse:** while the "You missed N days" question is open, a visited day is not one more
  missed day and earns no gift until answered; a Claim is one save step per gift (the boost path pays one at a time),
  at most 60 a press; the waiting pile stops growing at 400.
- **Claim all skips every chest goal,** which today includes the 15-goal prize (a Blue Ribbon chest asks Skin or Trail);
  the earlier handoff said it would take that prize. Told to him; no answer needed.
- **Weekly reward words now come from the config:** two goals promised 2,000 Paper and paid 1,000 since 2026-12-05. I
  fixed the words, not the pay. If he wants 2,000 paid, that is a number change for him.
- **The mechanic's pointer is a Roblox Highlight** (his "form-fitting"), yellow and breathing, not a drawn frame.
- **The doors were uploaded as one model holding both pieces,** the shell kept from the first upload.
- **Codex:** he does not want code jobs pushed to it by default; pictures and big visual projects stay. Not a written
  rule (he took that back): see the memory.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; finished work goes straight into First Fold; pictures for him come from his real game; plan before new
  mechanics; Alan does the Play checks; add files to a commit by exact path.

## CARRY NOTES / GOTCHAS
- **My mistake:** `git add -u docs` put seven lines of the Steam lane's `docs/plan/STEAM-PLAN.md` into `5d0988306`. Told to Alan.
- Not seen anywhere: the "!" on the map's Daily gift button; the save note with the new missed-day count; the calendar
  with a waiting day later than today's (after a drop); the mechanic's light in any Play; a Highlight on a phone at low graphics.
- The hidden PC version cannot fetch the two new door meshes (its pack is older): the Steam lane needs them.
- `claimDailyGift` now takes "arrive", "claim", "save", "drop"; the client sends "arrive" once per new day
  (`MenuController`), again after 30 s if the day is still not counted.
- Codex's report named one old fault it left alone: a delayed Robux receipt can save a different number of missed days
  than was bought (the receipt stays pending when nothing waits). Not checked by me.
- The friends tag above the bars while flying: Alan has not seen it.
- `HangarWalls.luau` is about 1,320 lines; `state/STATE.md` is over its 60-line rule.

## WHAT SHIPPED / OTHER QUEUED
- `0ec21cf0b` the two doors re-cut and uploaded (model 89195129073694) · `5d0988306` Claim all, weekly rewards from the config
- `8f708e895` STATE · `9492f680f` the mechanic's light, the note aimed from the camera
- `50d8c06fa` the daily gift rule (save format 23), the calendar, the two "!" marks · this handoff's commit: playtest note, docs, STATE, LATEST
- (`a2ca445cf`, `1674462ec`, `a0a8fc1a8` are the Steam lane's.)
- Queued: the plan above, then `docs/plan/BETA-ROADMAP.md`.

## KNOWLEDGE UPDATED
- Systems: economy and shop (the gift's new rule; the Missions count), menus and HUD (Claim all), tutorial (the
  first visit's row). Workshop: launch-throw (the re-cut), lessons (cut a mesh by splitting triangles), tools
  (`hangar_doors.py`), testing (two notes on the hidden PC version).
- Decisions: daily gift (new, indexed); the hangar page (both rulings built); missions (the 1,000 Paper note); the plan page points at the new rule.
- Playtest: `2026-12-18-late-look-mechanic-square-and-gift-calendar.md` (new, indexed). STATE: the top bullet.
- Memory: commit-by-exact-path, codex-only-when-alan-asks (both new).
- Checker: docs OK (474 pages).

## POINTERS
- Code: `LaunchThrow.HANGAR_PIECES`; `MissionsScreen` (Claim all, `rewardWords`), `Missions.payNow`, `HangarService` (`missionClaimAll`, `claimGifts`);
  `FirstVisit` (`MechanicCall`), `DeskHangar` (`mechanicBox`), `HangarWalls` (`glow`'s `call`); `CommerceRules` (`giftAfter`,
  `giftMissedOnVisit`, `giftWaiting`), `DailyGiftScreen.redraw`, `TreasureMap.notify`.
- Pictures (my rehearsal only, never for Alan): `D:\FlyFightSteam\build\t\gf-sheet.jpg`, `ca-all-ready.jpg`, `aw-sheet-*.jpg`.

## AAR
- Planned: the doors, Claim all, his look, his answer on the daily gift, then the sheen, first visit, tips, windows, a save.
  Actual: the doors, Claim all, his look (all fine), the mechanic's light, and the daily gift rebuilt on a new rule; the
  sheen, first visit, tips and the save are not started.
- Why: his answer on the gift turned into a rule change with a save-format step; I also stopped before the desk work
  because I could not Play.
- Same next time: numbers check before an upload, the red-and-blue picture after; one rule in shared code for client and
  server. Differently: add files by exact path; write a remark of his into the project rules only when he says it is a rule.
- Cost check: fair. The Codex job matched the order and passed review, but he would rather I do such code myself.
