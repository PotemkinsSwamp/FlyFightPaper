# HANDOFF — 2026-12-14 — Menu sounds and bot skill fixed (saved v1952); phone aim guide redesigned by Alan, numbers next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/Audio.luau, src/shared/ProfileSchema.luau, src/shared/PilotRating.luau, tests/unit, docs/decisions, docs/playtests, docs/systems
**Time:** 2026-12-14 15:49 -05:00

★ START HERE: Goal: the phone aim guide lifts players new to the phone without lifting a phone expert past their skill.
Alan's design (decided, [decision](../../docs/decisions/2026-12-14-phone-aim-guide-approved.md)): it pulls the NOSE (and
so the aim) firmly toward the lead ring, only while the thumb pushes toward it or holds on it (stronger the better the
push points at it), and stops at a close zone about the plane's size on screen, inside which it fades to nothing.
Opening action: a short how-it-works note with the numbers (pull strength, close-zone size, what counts as "trying")
for his OK (he said "Yes, write the numbers"). Done when built and checked in Play with three scripted pilots: a clumsy
thumb gains a lot, a skilled thumb a few points, and the skilled thumb with the guide stays below a mouse pilot; then
Alan's phone test.

> Read on demand: AGENTS.md → this file; the decision above; the [playtest](../../docs/playtests/2026-12-14-aim-guide-real-thumb-and-strong-bots.md)
> (measurements); test kit in `docs/workshop/lessons.md` (last two entries). Memories: plan-before-building-features,
> play-runs-to-check-are-authorized, mute-studio-tests, studio-not-drawing.

## STATE (verify before acting)
- HEAD `07aac1fbc` + this handoff's commit on main; the commit hook pushes to GitHub. `git log --oneline -3`.
- Tests 954 pass (Play, Server): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Place saved to Roblox as **version 1952** (Alan's go): menu sounds + bot skill fix. **Not published: Alan's click.**
- **Rojo's Studio plugin is disconnected** (Studio reopened; Alan away, can't click Connect). Rojo server runs. Until
  he reconnects, copy changed files with `python tools/studio_push.py STUDIO_ID FILE "luau path"` and check with an
  exact fingerprint (Luau FNV must use `bit32.lshift(h,24)+h*403`, floats overflow). At save time only my 4 files differed.
- Studio "First Fold" now has id `94de2c4e-…` (list_roblox_studios); in Edit, DevMute cleared; ws `DevAccountLevel`,
  `DevAccountPaper`, `ClaudeRugPack` were there before me (left).
- Marketing lane shares the main place: wait for it to be idle before Play runs or saves (Alan's rule).
- Cost: no agents; ~16 Play runs; screen keep-awake used 3 times while Alan was away; primary context ~70%.

## NEXT ACTION + PLAN
1. Aim guide numbers note → Alan's OK → build (FlightController guide block; the nose follows `steer`/aim via
   `Rules.autopilot`) → three-pilot Play check → tell him plainly → his phone test (needs a save + his publish).
   Stop rule: build once he OKs the numbers; one check pass, no review loops.
2. After publish: confirm on his account the skill score reads 1000 (read-only GetAsync of `Player_52064999` in
   `PPD_ProfileStore_DEV_v1` from a Server `execute_luau`; the Open Cloud key lacks data-store scope).
3. STATE's owed items: 12-plane frame rate, files at join, the 1.6 s freeze; backlog H11 (abacus beads boxed).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **"Doesn't work at all" was real:** the guide moved only the aim circle; shots go along the nose, which trails it.
  Five chase runs, shots landing guide/bare: 34/9, 2/16, 21/14, 25/30 (steering 1.8). The hard-push release was NOT
  the cause (0–2% of frames). Alan: "your aim is tied to your nose… it should have been pulling the nose from the
  beginning" (my build missed his plan).
- **Rejected: a separate skill score per device** (Alan: real players will fill rooms, so it rarely matters).
- **Bots:** his account's rating was 1600 from the old-save seed (44 folds, 11 deaths, rated 0, qualification 5).
  His pick: every account starts at 1000; ratings no match moved go back (schema 22, `07aac1fbc`).
- **Menu sounds:** a nested `Match` SoundGroup (positional sounds, shot flight, boosters) at 0 while not InMatch and
  no own plane; start/finish jingles only in a match. Measured: 174 shot sounds at the menu in 10 s, all silent.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; mute my Plays; never stop Alan's Play; the other lane's session must be idle before I use the place.

## CARRY NOTES / GOTCHAS
- Planes are named by user id; launch with `Root.FlightAction:FireServer("launch")` from the Client; a scripted pilot
  crashes every few seconds (relaunch in the loop); 60-s guide on/off samples are noisy: use longer or controlled runs.
- Alan away → the screen sleeps → 0 fps: `tools/keep_screen_awake.ps1` in the background (stops after 8 min).
- Old v21 servers can't load v22 saves until they shut down after the publish (normal for a schema bump).

## WHAT SHIPPED / OTHER QUEUED
- `4ece8ff1c` No match sounds at the main menu; aim guide measured on a moving thumb · `61778542d` Decision: aim guide
  steers the nose · `66082d6a4` Decision: pilot rating starts at 1000 · `50228d867` Decision: guide design; backlog
  abacus beads · `07aac1fbc` Pilot rating: every account starts at 1000 (schema 22).
- Place version 1952 saved (not published).

## KNOWLEDGE UPDATED
- Playtest note (aim guide + strong bots); decisions: aim guide (nose, design), bots (start 1000); systems:
  sound-and-effects (menu), bots (start 1000), menus-and-hud (guide to be rebuilt); lessons (test kit); backlog H11;
  STATE top line. Checker OK (413).

## POINTERS
- `src/client/FlightController.luau` (guide block ~line 139; `steer` ~185), `src/shared/AimHelp.luau`,
  `tests/unit/AimHelp.spec.luau` (chase sim), scratch test pilots were throwaway (rewrite from the lessons entry).
