# HANDOFF — 2026-12-14 — Phone aim guide broke on Alan's phone; the sticky plane pick is taken out, his retest is next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/FlightController.luau, src/client/TouchControls.luau, src/client/FlightHUD.luau, src/shared/AimHelp.luau, src/server/FlightService.luau, config/gameplay.json, tests/unit/AimHelp.spec.luau, docs
**Time:** 2026-12-14 21:26 -05:00

★ START HERE: Goal: the phone aim guide works on Alan's phone again, with one weapon type and with two. Opening
action: ask Alan whether he published the build with the sticky pick taken out (`97cf03c20`) and what his phone shows.
Done when his phone says one weapon type works like the "good enough" build, then two types (thumbtack + pellets) hold
the orange ring. If it still breaks: build the Dev-only readout (below), with his go first.

> Read on demand: AGENTS.md → this file; the [playtest](../../docs/playtests/2026-12-14-phone-aim-guide-good-and-mobile-gaps.md),
> the [aim guide decision](../../docs/decisions/2026-12-14-phone-aim-guide-approved.md), the [phone gaps decision](../../docs/decisions/2026-12-14-phone-gaps-order-standings-paper.md),
> "Phone aim guide" on [menus and HUD](../../docs/systems/menus-and-hud.md). Memories: studio-play-is-shared, mute-studio-tests, ask-what-his-problem-is.

## STATE (verify before acting)
- HEAD `97cf03c20` on main (this handoff's commit follows); the commit hook pushes to GitHub ("github: pushed").
- Tests 955 pass (Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`); one test left with the old 2-degree marker rule.
- Main place (Studio id `94de2c4e-cb1c-4ef6-bc59-059c2320ff65`) Edit copy holds my files, same text as the repo:
  FlightController, TouchControls, FlightHUD (back to before today), AimHelp, Generated.Gameplay, AimHelp.spec,
  FlightService. **Not saved.** Alan said he publishes himself. Marketing lane's files are in there too.
- Rojo plugin disconnected: `python tools/studio_push.py STUDIO_ID FILE "luau path"`. Marketing lane said the place is
  free and it will message before using Play; still tell it before any Play or file load.
- Cost this session: no agents; ~25 min of Play (scripted pilots, round-end repro, phone screenshots); local Python sim.

## NEXT ACTION + PLAN
1. Alan's retest of the aim guide (above). If broken with one weapon type: something other than the sticky pick (the
   marketing lane's CombatEffects/Director changes are in the same build; compare with `0809d72f3`). If only two types
   break: suspect his real loadout order (`Mounts`), holding 2, or auto-fire; the readout settles it.
   **Readout (needs his OK; he did not answer it):** a small line only Dev accounts see on the phone: marker (1/2),
   gap to it, strength, trying, break-off timer, target name. He flies, screenshots where it breaks.
2. Standings hint on phones (his pick "Both"): a one-time match tip "Tap the score at the top to see the standings."
   with its arrow at the score strip (`MatchTips` TIPS + `pointAt`; add `tipStandings` to `ProfileSchema.TIPS`), and a
   small always-on paper "Tap for standings" under the score on phones. Show him the paper before shipping.
3. Hangar Paper count: spot A (top-right corner of Customize, across from the title), reusing the main menu profile
   card's Paper tile (`ProfileCard.luau` stat "paper"). PC too. Design-theory checklist on a phone screenshot.
4. The guide jumping between planes in a group: still open; needs a new design for his OK (the ring is drawn only on
   the chased plane, so any switch rule must work from what the pilot can see).
5. Stuck plane "frozen all break": watch for the warning `Winners' hold ... failed for` in live error reports.
- HOLDS, Alan's explicit go each: uploads, place saves, publish, the shop, taking the screen while he is at the PC,
  new mechanics or numbers (how-it-works note first), the readout.

## DECISIONS & WHY (this session)
- Two weapon types: with a slow main gun (thumbtack) the faster gun's blue diamond sits between plane and orange ring;
  the old "2 degrees nearer" switch grabbed it on the way (sim: hard thumb on orange 93% one marker → ~50% two).
  Alan's pick: orange always, blue only while 2 is held (`Touch.second`, Studio `DevSecond`).
- Sticky group pick built (his "phones only" OK) and taken out the same evening: it broke the guide even with one weapon
  type on his phone. Only the chased plane has a ring, so switching needed aiming at an undrawn ring.
- PC: no aim guiding of any kind (Alan); the October 3-degree shot bend stays (his pick).
- Stuck plane: not reproduced (dev round end while flying: held, freed at the vote lap, still flying next round). Guard:
  `FlightService:hold` frees each plane in its own pcall and warns with the plane id. Not a confirmed cause.
- No Standings button: the score-strip tap already opens standings on phones (Alan found it).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories: studio-play-is-shared, mute-studio-tests (workspace `DevMute`), play-runs-to-check-are-authorized,
  plan-before-building-features, ask-what-his-problem-is. The marketing lane shares the main place.

## CARRY NOTES / GOTCHAS
- Scripted Play checks can't see this fault: the old build scored ~24% on orange in the same scripted test as the fixed
  one; trust his phone and the readout over scripted numbers (lessons.md, last two entries).
- `_G.runPilot(seconds, "LeadPipper"|"LeadPipper2", rotate)` was defined in the Client VM; gone after Play stops.
  Template: scratchpad only (not kept). Loadouts: `FlightAction` "loadout" "thumbtack" = thumbtack (group 1) + pellet.
- `DevAutopilot` "loop" crashes into the town within seconds in this room; relaunch with refold → launch.
- Device Simulator: `StudioDeviceSimulatorService:SetDeviceAsync("iphone_14")` from Client; captures come back ~605 px wide.
- Still owed from before: confirm his skill score reads 1000; STATE's owed items (12-plane frame rate, files at join, the 1.6 s freeze).

## WHAT SHIPPED / OTHER QUEUED
- `ac9fdee35` Phone aim guide: orange ring always, blue diamond only while 2 is held; in a group the chased plane keeps the ring (Alan)
- `23cc6f327` Winners' hold frees each plane on its own, so one failure can't keep the rest frozen all break; failures are logged
- `97cf03c20` Take out the phone sticky plane pick: it broke the aim guide on Alan's phone; record standings hint and hangar Paper picks
- (Marketing lane, same evening: `c2aa5e4ad`, `7c8dbd817`.)
- Queued: readout (his go), standings tip + paper, hangar Paper tile, group pick redesign (his OK).

## KNOWLEDGE UPDATED
- menus-and-hud (marker rule, sticky pick taken out, PC no guiding); decisions: aim guide note (marker pick, group pick
  and its removal, PC), phone gaps note (standings hint "Both", Paper spot A, phones-vs-PC gap list); playtest note
  (what changed, Play numbers, stuck plane); lessons (scripted pilot can't test pick changes; grep before designing);
  STATE beta line and the aim guide "my calls" line. Checker OK (418).

## POINTERS
- `src/client/FlightController.luau` (guide block), `src/client/FlightHUD.luau` (target pick ~line 498, score strip
  `Standings` button ~line 218), `src/client/MatchTips.luau`, `src/shared/ProfileSchema.luau` (TIPS),
  `src/server/FlightService.luau` (`hold`, `freeze`), `.planning/hangar-paper/paper-count-spots.jpg`,
  `.planning/phone-standings/`.
