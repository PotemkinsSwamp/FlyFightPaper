# HANDOFF — 2026-12-09 — Skins: Rocket Smoke v1 flown and turned down; v2 (thin vapor rings, vapor cone) approved, build it

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/trails, docs/decisions, docs/workshop/studio-and-rojo.md
**Time:** 2026-12-09 05:00 -05:00

★ START HERE: Goal: Rocket Smoke looks special and plays fair, all 3D. Next: build the approved v2 (five beats in
`docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, last bullet before "## Why") in Claude's test copy, then put
Alan in a clean match room where the trail is on **his plane** and on a **dummy plane flying a square** he can chase.
Done = Alan has flown both views and said yes or named fixes.

> Read on demand: AGENTS.md → this file → that decision bullet. Memories: alan-test-room-no-tutorial,
> effect-beats-before-building, effects-are-3d-shown-in-3d, creator-store-first, mute-studio-tests, studio-play-is-shared.

## STATE (verify before acting)
- HEAD `215a7c370` + this handoff (main; the commit hook copies to GitHub). Confirm `git rev-parse --short HEAD`.
  Codex keeps committing trail work to main in parallel (Bumblebee, Pirate, Cherry, Graffiti since 307479120): commit
  by exact path.
- Tests: not re-run this session; last known 915 pass / 4 fail, all `Looks.spec` (see previous handoff). Re-run in
  muted Play: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Nothing of Rocket Smoke is in `src/` or `config/` yet. The v1 prototype lives only in the test copy's Play and in
  `.planning/skins/trails/rocket-smoke-prototype-v1.luau` (client script: trail on your own plane + the square-flying
  dummy + the see-through rule; paste into Client `execute_luau`).
- Test copy `FlightTest.rbxlx` (second Studio, unsaved edits): BotService `fill` patched with `DevNoBots` (copy only,
  method in `docs/workshop/studio-and-rojo.md`), workspace `DevNoBots` + `DevMute` set; Play was left running with
  Alan in a match. Stop Play before editing.
- Cost: no agents, no Codex jobs, no uploads; Claude's own session only (~40% context at handoff).

## NEXT ACTION + PLAN
1. Rocket Smoke v2, approved beats (his words "Yes, build this"): fire longer and brighter (white-hot middle, orange
   edge, glow round the nozzle); thin wispy see-through smoke, no thick plume; three stages each bigger, each a thin
   see-through vapor ring with a faint rainbow edge, popping behind the plane, drifting back, fading, on a loop; on the
   third boom a see-through vapor cone flashes round the plane; in your own view rings and cone are faint and never
   cover your plane. Keep the fair-play rule (smoke between your camera and another plane goes see-through) and check
   the fire flows into the smoke with no gap from both seats. Ring and cone: free Creator Store shape first, else
   simple Blender pieces. Show Alan from his seat and a chaser's seat; then move it into `src/client/PlaneTrails.luau`
   once Codex isn't mid-edit there.
2. Then the other ten trails one at a time (ask Alan which ones Codex owns: Codex is already redoing Legendary trails).
3. Phantom lantern hooks (corrected Codex prompt, Alan runs it). 4. Mythical trails how-it-works note.
- **HOLDS (Alan's go, each):** any upload (ring/cone pieces); new Robux products for the seven sold trails (asked, not
  answered); a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note)
- Rings always on a loop (small, bigger, biggest, fade, pause), not tied to boost or speed.
- Fair play is a rule for trails: a trail must not hide the plane from a chaser. v1's cotton plume showed 7% of the
  plane to a chaser 50 studs back; with the see-through rule, 100%. Keeping young smoke solid near the tail (to close
  the fire-to-smoke gap) dropped it to about 20% (volume measure) — v2's thin smoke should remove that conflict; measure
  again (rays from a pretend chaser behind the dummy, `P.chaser` in the prototype).
- v1 verdict: "not very special... kind of just looks eh", and it blocked the wearer's own view.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; design-theory before showing screens; beats agreed before any build.

## CARRY NOTES / GOTCHAS
- Never use RoundAction "practice" for Alan's free flights: it starts Flight School (cost him a test this session).
- Background `execute_luau` loops that set `P.paused` freeze the trail while Alan flies: don't measure while he plays.
- `execute_luau` returns only the first value; MCP HttpService is blocked ("Assistant HTTP permissions"), so scripts are
  pasted whole (~10 KB each); keep tunables in a `_G` params table to avoid re-pastes.
- Alan's reference photos (vapor rings, shuttle vapor cone, rainbow sheen) were pasted in chat only, not saved.

## WHAT SHIPPED / OTHER QUEUED
- Claude: 8c4266800 Rocket Smoke live check sheet (+ this handoff with the decision, workshop note and v1 prototype).
- Codex in the same window: 1095d54c4 c44ca2ee2 217aa9224 6f56da094 5ec8bf41b 5355c9976 a9a42c95e 215a7c370.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: Rocket Smoke after flying v1; fair play; v2 approved.
- `docs/workshop/studio-and-rojo.md`: clean test room for Alan (DevNoBots in the copy, join a match); execute_luau
  returns one value. Memory: alan-test-room-no-tutorial. Checker: docs OK.

## POINTERS
- Concept `.planning/skins/trails/concepts/rocket_smoke-v3.png`; v1 sheet `.planning/skins/trails/rocket-smoke-live-check.jpg`.
- Trail drawing `src/client/PlaneTrails.luau`; previous handoff `handoff-2026-12-09-0420-skins-lane-rocket-smoke-rings-approved.md`.
