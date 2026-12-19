# HANDOFF — 2026-12-18 — Beta lane: the hangar's treasure chest, the green blink, the weekly slip and the invite paper are in the game; next the launch doors re-cut and uploaded, then Claim all

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarWalls.luau, src/client/DeskHangar.luau, src/client/FriendsTag.luau, src/client/MatchTips.luau, src/server/Telemetry.luau, tools/art/hangar_doors.py, docs/systems, docs/decisions, docs/playtests, .planning/hangar-chest
**Time:** 2026-12-18 22:13 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: **re-cut the launch's two door pieces so
the hangar's back splits down the middle, and upload them (Alan's go is given for these two uploads)**; done when a
launch in his Play shows two whole doors with Astra's seam, tapes and tabs on them. Then build **Claim all** on the
Missions screen (his ruling below) and get his look at tonight's unseen fixes.

> Read on demand: AGENTS.md → this file → [tonight's playtest note](../../docs/playtests/2026-12-18-desk-buttons-chest-and-doors.md)
> → [the decision page](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md) (last three bullets: his words on the
> chest, the "!", the blink, the invite paper, the five notes and the two rulings). The doors: [launch throw workshop page](../../docs/workshop/launch-throw.md)
> (how the hangar was cut), `tools/art/hangar_doors.py`. Astra: `.planning/hangar-look/ingame/ORDER-5-chest.md`, `.planning/hangar-chest/NOTES.md`.
> Memories: built-work-goes-in-his-game (new), astra-makes-the-models, alan-does-play-checks, look-at-textures-before-upload,
> check-other-lanes-before-uploading, plan-before-building-features, pop-ups-fit-the-screen-no-scroll, count-everything-in-beta.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `11272a6d0`; every commit is pushed by the hook. `git log --oneline -5`.
- Tests: **1,031 passed, 0 failed** at `befd4daf1` (code unchanged since), without Studio:
  `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`. Syntax: `D:/FlyFightSteam/tools/luau/bin/luau-compile.exe --null <file>`.
- Studio First Fold: Edit mode, **unsaved**, DevMute off, the editor preview cleaned out, Rojo connected (port 34872)
  and carrying today's code. Only in Studio's editor, as before: the 12 hangars 95 long, `Assets.HangarBoards`,
  `ServerStorage.ClaudePreview` (**remove before any save**; I added `weekly`, `dailiesDone`, `mark` options to it).
- The other Studio window (ThreeMaps-FlightTest) is Codex's. The Steam lane is mid-edit on `D:\FlyFightSteam\tools\make_pack.py`
  (uncommitted): its rule for `DeskHangar.luau` expects the invite check worded exactly as it is now; leave that line's wording.
- Cost: one Codex picture job (2 pictures) and one Astra 6.3 run (about 20 minutes), both on Alan's ChatGPT plan; one
  Sonnet reviewer (about 134,000 tokens); no Play of mine; about a dozen starts of the hidden PC version. Primary context about 57%.

## NEXT ACTION + PLAN
1. **The doors.** The two uploaded door pieces (`LaunchThrow.HANGAR_PIECES` left and right) are cut wrongly: closed, one
   owns a big triangle of the other's half ([proof](../hangar-chest/doors-cut-wrong.png): seen from inside, "right" blue,
   "left" red). Re-cut so each is exactly its half (join at hangar-local X = 0), upload both, put the new ids in
   `HANGAR_PIECES`. Check before asking for his Play: the same red-and-blue picture in the editor shows a clean vertical
   split, and both doors swung open carry Astra's `FlapLeft...` / `FlapRight...` pieces. His go covers these two uploads
   only; look at the texture sheet first (memory). Check is his Play of a launch.
2. **Claim all** (his ruling: "claim all skips the chests"): on the Missions screen by "This week", looking like the
   other Claim buttons; it claims every finished goal (today's, the week's, the week's 15-goal prize) and leaves a goal
   whose chest asks Skin or Trail its own Claim. Shown only when at least one such goal waits. Count it (seen, tapped).
   A short how-it-works line to him is enough before building: the rule is his.
3. **His look at what he has not seen** (he plays): green hover on the goals board with a finished goal; the friends tag
   just above the bars while flying, at an average window; the "!" over the chest moving (Dev > Rewards > "+7.5 min
   playtime"); the green blink and the weekly slip (Dev > Missions > "Finish missions"); the invite paper and the chest on
   a phone; the corner buttons hiding when the Pit stop sheet opens; X on a controller.
4. Then the rest of the earlier list, unchanged: a sheen on tappable things on a phone (the chest's hop may already do
   this job: ask), the agreed first-visit and tips plan and the tutorial's stale steps, every screen at an average
   window, the four small shared hangars, two players, frame rate, a place save (his go).
- **Stop rule:** no further design rounds on the chest, the "!" or the invite paper unless he raises one.

**Holds, his explicit go each:** uploads beyond the two door pieces, place saves, publish, the live testers' list, the
shop and prices, taking the screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for.
Never press a Robux button.

## DECISIONS & WHY (this session; his words are in the decision page and the playtest note)
- **No Rewards strip at the desk;** the Treasure Map's door is the toy chest at the near end of Today's goals (his idea).
- **The chest's "!" is Astra's own chunky yellow mark,** never the old red disc ("really ugly"). My pick: it swings wider
  than Astra's suggested bob, so it reads as alive; told to him, his to overrule.
- **No "!" on the goals board:** the board's highlight blinks green twice on arrival and every 10 s while a reward
  waits, and hovering it is green then too. A finished weekly goal (or the 15-goal prize) hangs a slip under the board.
- **Invite friends opens its own short paper** (chests earned, bonus, Invite, How it works), not Roblox's window at once.
- **The flying friends tag left the top bar** for just above the bars on a PC: my first fix (dropping under the Menu
  strip) never fired, because the match strip is in the `MatchInfo` gui, not `FlightHUD`.
- **Chest and "!" only move for the pilot parked there;** other players see the chest standing still and never the "!".
- **Hop times follow the Menu board's chest:** two hops every 10 s, every 3 s while a prize waits (said to him, accepted).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; finished work goes straight into First Fold and pictures for him come from his real game; Astra does what
  a player looks at, in the real game, from plain parts; plan before new mechanics; Alan does the Play checks.

## CARRY NOTES / GOTCHAS
- **Astra's conversation** (same id): `codex exec resume 01a28ba2-7a5f-7720-8516-d04730ad2bb2 --skip-git-repo-check -m gpt-6.3-astra -c model_reasoning_effort=high -o <last.txt> -i <picture> - < order.md`,
  in the background from `D:\FlyFightPaper`; it owns `HangarWalls.luau` while it runs; run the preview's clean after.
- **Codex picture jobs can't save into the folder on this PC** ("Windows blocked saving"): copy the pictures from
  `C:\Users\gutie\.codex\generated_images\<session>\`.
- `look.py` with an unknown first word builds the preview and saves a picture under that name (I made a file called `--help`).
- The hidden PC version: use the newest build (`--exe open` today), no phone size; it has no workshop, so it is only
  good for flat screens (the invite paper, Missions). Never show him its pictures.
- Not checked anywhere: the phone layout of the invite paper and the corner stack; the tag's new spot in flight.
- "desk rewards seen" is sent each time the desk shows, whether or not the chest is on screen.
- `HangarWalls.luau` is about 1,300 lines: split it when it next changes shape. `state/STATE.md` is over its 60-line rule.
- **The daily gift after its X** (his last note of the night: "there's no way to get back to the daily reward if you press X
  on it", and he does not want another menu button): a way back exists, Rewards > Treasure Map > the cream "Daily gift"
  button (`TreasureMap.luau` line 124), and at the desk through the chest. He was told; he had not found it, so it is too
  quiet. Open: his answer on making it findable (my offer: Rewards' red "!" also shows while today's gift is unopened).
- A stale match tip was fixed in passing ("...then LAUNCH"); the other tips and Training steps are still to be played.

## WHAT SHIPPED / OTHER QUEUED
- `59e3998d6` testing notes (PC build to rehearse on, no phone size, pack rules) · `c41d1e1f2` desk buttons, tag clear of the timer (first try), desk counts, desk tip
- `127b4bae4` docs · `669780454` Rewards strip removed, his rulings · `ca4bd5062` the invite paper
- `1a7e0ae7b` the chest (Astra's parts), hop, tap, "!", green blink, weekly slip · `befd4daf1` green hover, tag above the bars, door fault traced
- `11272a6d0` his two rulings · this handoff's commit: playtest note, lessons, STATE, LATEST.
- (`5f30bf672`, `b9063df28`, `2fb0687a9` are the Steam lane's.)
- Queued: the plan above, then `docs/plan/BETA-ROADMAP.md`.

## KNOWLEDGE UPDATED
- Systems: desks and service (`HangarWalls` row: the chest, the blink, the weekly slip; `DeskHangar` row: Invite friends,
  no Rewards strip), menus and HUD (the desk's corner, the invite paper), economy and shop (the friends tag's places, the `Desk` count).
- Decision: the hangar page, three new bullets (the chest and invite rulings; the build; his five notes and two rulings).
- Playtest: `2026-12-18-desk-buttons-chest-and-doors.md` (new, indexed). Workshop: testing.md (three notes), lessons.md (four points).
- STATE: the top paragraph. Memory: built-work-goes-in-his-game (new).
- Checker: see the commit (docs OK).

## POINTERS
- Pictures, `.planning/hangar-chest/`: `wired-desk.png`, `wired-left.png` (the real editor), `v5-*.png` (Astra's),
  `concept-a.jpg`, `concept-close.jpg`, `doors-cut-wrong.png`. The invite paper has no kept picture (rehearsal only).
- Code: `HangarWalls` (`chest`, `bang`, `glow` and its blink, `waitingMarks`, the `room.chest` loop), `DeskHangar` (`POP`,
  `openInvite`, the `pinned` right-edge pieces, ButtonX), `FriendsTag.start`, `LaunchThrow` (`HANGAR_PIECES`, `hangarPieces`,
  `doors[side].flaps`), `MissionsScreen` (`api.claim`, line 272's Claim button), `MenuController` (`missionClaim`).

## AAR
- Planned: his look at last night's changes, then the two desk buttons, the sheen, the tips plan, average windows, a save.
  Actual: the buttons (one refused and replaced by the chest), the chest with its "!", blink, weekly slip and invite
  paper, three fixes from his Play; the sheen, the tips plan, average windows and the save are not started.
- Why: his look turned into new asks, each built the same night; an hour went on work he could not see (a side copy
  and a hidden-version picture), and the door fault took a careful repro to trace.
- Same next time: concept on the real screenshot, then Astra in the real game, then my wiring; the red-and-blue test
  for cut pieces. Differently: into the real game at once; check which gui a HUD piece lives in before measuring against it.
- Cost check: fair for the chest (one picture job, one Astra run, accepted first time); the reviewer helper found one
  real fault in five for 134,000 tokens: a close crop and my own look would have done.
