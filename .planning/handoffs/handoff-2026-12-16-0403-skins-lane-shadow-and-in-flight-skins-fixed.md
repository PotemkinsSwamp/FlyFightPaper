# HANDOFF — 2026-12-16 — Race Car and Shark Jet have their shadow back; skins that load in flight sit right; both need one look in Studio

**Labels:** kind=product+docs · lane=skins · branch=main · issues= · areas=src/client/HullMotion.luau, src/client/SkinShapes.luau, docs/workshop/lessons.md, docs/systems/planes-and-hangar.md
**Time:** 2026-12-16 04:03 -05:00

★ START HERE: both fixes are finished and in main. Opening action: the next time main is synced into First Fold for another reason, wear a shape
skin nobody has worn yet in that Play on a plane already flying, and look: body and guns together, whole shadow on a sunlit road. Done when that is seen once.

> Read on demand: `docs/workshop/lessons.md` ("A part made from an EditableMesh throws no shadow", "Ask a flying plane where it is").

## STATE (verify before acting: state drifts between sessions)
- HEAD `8a9a0ec02` on main before this handoff, pushed by the commit hook. Confirm: `git status -sb`.
- Rule tests: 1014 passed, 0 failed, on 6be40bd5c plus the skin fix. Re-run: `python tools/run_tests.py` in `D:\FlyFightSteam`
  (it must use `build/pack-today`; a pack without "today" in its name mixes Update 1 in and 38 tests fail). No test covers this skin code.
- First Fold: in Edit, not saved. It holds the shadow fix (the beta lane synced 25ecb6032), not the in-flight fix.
- Cost: one small web-fetch helper (about 36,000 tokens for its first page). About 55 minutes. Context about 40% at handoff.

## NEXT ACTION + PLAN
1. The one look above. HOLD: putting code into First Fold outside a sync Alan has OK'd, saving and publishing are his.
2. Nothing else is planned in this lane.

## DECISIONS & WHY (this session)
- **The shadow comes from a second, nearly invisible copy of the hull** (`SkinShadow`: black ForceField, transparency .7). Roblox staff say
  an editable mesh casts no shadow by design, so no setting brings it back. From .75 up it casts nothing: do not make it "more hidden".
- **Full size, .06 studs away from the sun, moved every frame.** Shrunk, its wings rise above the real ones and darken the paint.
- **Beside `Appearance`, not in it:** deaths, throws and photos copy every part in there.
- **The shadow keeps a resting spoiler and a straight tail.** Accepted: a moving one would need the mesh that cannot cast.
- **`SkinShapes.wear` asks where the plane is at each attach.** It used to ask once, before waiting for the mesh. Alan: "Yes, fix it".

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories studio-play-is-shared, mute-studio-tests, one-studio-per-cloud-place, flighttest-window-is-codexs.

## CARRY NOTES / GOTCHAS
- **The `ThreeMaps-FlightTest` window is Codex's** (its file is in `C:\Users\gutie\.codex\worktrees\science-lab\FlightTest`). This session learned it late: it
  had already run three muted Plays there and pushed `HullMotion.luau` into the open copy, unsaved. Codex has restarted that window's Play since. Ask first.
- The in-flight fix was proven in the hidden PC version, with the mesh load slowed by one second on purpose: up to 78 studs off before, 0.00 after, on
  Shark Jet, Race Car, Stealth, Ninja, Crane, Dragon and Noob Blade. The Mech's test call reported "not worn" with old and new code alike, so it is not proven; not looked into.
- The loose copy in the launch throw probably has no body shadow on these two skins (read in the code, not seen).
- Up close, a hairline of the shadow copy can be made out by the raised spoiler. Not seen at normal size.
- `git archive` scratch copies are left in this session's temp folder (the clean-up was refused by a safety check); Windows clears it.

## WHAT SHIPPED / OTHER QUEUED
- `b0dfb7869` Race Car and Shark Jet throw their full shadow again
- `8a9a0ec02` A skin that loads while its plane is flying goes on in the right place
- Queued: nothing.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md`: moving hulls carry a hidden shadow copy. `docs/workshop/lessons.md`: the shadow entry rewritten, one new entry. Checker: OK.

## POINTERS
- `src/client/HullMotion.luau` (`shade`, `Hull.step`), `src/client/SkinShapes.luau` (`wear`, `attach`).
