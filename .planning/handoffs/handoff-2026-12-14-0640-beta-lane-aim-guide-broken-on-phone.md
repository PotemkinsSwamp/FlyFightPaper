# HANDOFF — 2026-12-14 — Streak fix and stronger aim guide published; Alan: aim guide "doesn't work at all" on his phone, strong bots in his solo game

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/FlightController.luau, src/client/CombatEffects.luau, src/shared/AimHelp.luau, config/gameplay.json, tests/unit/AimHelp.spec.luau
**Time:** 2026-12-14 06:40 -05:00

★ START HERE: Goal: the phone aim guide must work for a real, moving thumb (Alan, live game, after publishing version
1932: "the aim assist doesn't work now like at all"). Opening action: reproduce with a MOVING test thumb in Play
(`DevStick` changing every frame like a real chase: big corrections, overshoots), measuring how often the guide is on
(`guideOffUntil` release) and the aim's time on the plane, guide on vs off. Done when a moving-thumb chase shows the
guide clearly helping, checked in Play, Alan told plainly, then his phone test.

> Read on demand: AGENTS.md → this file; the aim guide paragraph in `docs/systems/menus-and-hud.md`;
> `docs/decisions/2026-12-14-phone-aim-guide-approved.md`. Previous: `handoff-2026-12-14-0520-beta-lane-boost-plate-aim-guide-tracers-done.md`.
> Memories: plan-before-building-features, play-runs-to-check-are-authorized, mute-studio-tests, bots-are-the-balance-test.

## STATE (verify before acting)
- HEAD `78b682ee9` + this handoff's commit on main (the commit hook pushes to GitHub; never `git push origin main`).
- Tests 954 pass (Play, Server): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Place saved to Roblox as version 1932 (Alan's go); Alan then published it (his click). Studio "First Fold" in Edit,
  Rojo connected, DevMute/DevTouch/DevStick cleared, Device Simulator on iPhone 17 Pro.
- `src/client/Director.luau`, `tools/cut_clip.py` modified: the marketing lane's; leave them.
- Cost: no agents; ~40 Play runs; primary context ~90% at handoff.

## NEXT ACTION + PLAN
1. **Aim guide on a real thumb (above).** Leading suspect, not proven: the hard-push release
   (`touch_guide_release_push` 0.75 → off for 0.5 s) fires on every big correction a chasing thumb makes, so the guide is
   nearly always off. My Studio checks used a STILL thumb (DevStick zero) and never hit it; the unit-test sim's pilot
   rarely pushes past 75%. Any change of rule or numbers: how-it-works note and Alan's OK first.
2. **High-level bots in Alan's solo live game on a low-level account** (his report). Bots follow the saved pilot rating
   of the room's real players ([decision](../../docs/decisions/2026-12-08-bots-at-players-skill.md)): check his
   account's rating and the room's bot mix in the live game before guessing.
3. Then: no game sounds at the main menu; STATE's owed items (12-plane frame rate, files at join, 1.6 s freeze).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session, after the 0520 handoff)
- **Pellet lines behind the guns, the real cause** (Alan: every shot, lines a plane-length behind, "draw in the back
  first"): a reused shot streak showed its last 24-stud length behind the gun for a frame or two. His own test proved
  it (streak hidden: 0 of 24 frames; shown: 5 of 24). Fix `244565432`: the streak turns on only once it has grown.
  After: 0 of 32 frames, forward streaks unchanged. (The earlier converge fix stays: it covered a target on top of you.)
- **Aim guide stronger, Alan's OK:** follow 0.9 (top 80°/s), pull top 35°/s, starts within 15°, full within 7°.
  Sim: thumb 20%, + guide 41%, mouse 33%. Play, still thumb: 85–100% on the plane over 4 s. No cap at the mouse
  ("it needs to help more"). Gentle pushes no longer break free; a hard push does.
- I wrongly told Alan his phone had none of today's work; he had published. Ask, don't assume, about what he ran.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md holds; mute my Plays; never stop Alan's Play; Alan tests on his phone in the live game.

## CARRY NOTES / GOTCHAS
- Test kit (lessons.md, last entries): launch with a Return key press, then one long `execute_luau` once FLYING; a server
  loop refilling `Health` keeps bots off the test plane; Root `DevTouch` = phone mode, `DevStick` (Vector2) = a thumb on
  the stick; aim gap = AimCircle vs LeadPipper on screen (FlightHUD).
- Frame-by-frame look at shots: `video_capture`, then ffmpeg at 20–60 fps cropped around the guns.

## WHAT SHIPPED / OTHER QUEUED
- `02449b224` Handoff (0520) · `244565432` Shot streaks no longer flash behind the guns on every shot ·
  `78b682ee9` Phone aim guide: stronger, on Alan's numbers.
- Place version 1932 saved and published (aim guide stronger + streak fix).

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md` aim guide numbers and results; decision note (stronger numbers, his words);
  `docs/playtests/2026-12-14-pellet-lines-clip.md` (the real cause); `state/STATE.md` decisions line. Checker OK (408).
- Not yet written: a playtest note for Alan's "doesn't work at all" + strong bots report (next session, with findings).

## POINTERS
- `src/client/FlightController.luau` (guide block after the stick; `guideOffUntil`), `src/shared/AimHelp.luau`,
  `tests/unit/AimHelp.spec.luau` (chase sim: its pilot never models big corrections), `src/client/CombatEffects.luau`.
