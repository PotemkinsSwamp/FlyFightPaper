# HANDOFF — 2026-12-23 — slow phones: the nine dearest trails are lighter and look the same to Alan; the close fight measured again next

**Labels:** kind=product+docs · lane=beta-lane · branch=light-mode · issues=none · areas=src/client/JoinedPieces.luau, src/client/PlaneTrails.luau, src/client/LegendaryTrailEffects.luau, src/client/MythicalTrailEffects.luau, config/trails.json, tests/unit/Trails.spec.luau, .planning/engine-research, docs/decisions
**Time:** 2026-12-23 04:02 -05:00

★ START HERE: measure **the close fight again** with the nine lighter trails: ask Alan for one Play of about 4 minutes in FFP Test (quiet PC, muted). Done when the new middle frames stand beside the last reading (16.66 ms light mode off, 15.96 on, 6.38 without trails) and the nine trails' old beside new on the decision page, and he has it in plain words.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [the decision page](../../docs/decisions/2026-12-22-weak-devices-may-look-plainer.md) (from "The third Play" on). Skill: roblox-optimization. Memories: busy-pc-breaks-play-tests, studio-play-is-shared, studio-not-drawing, mute-studio-tests, play-runs-to-check-are-authorized, same-kind-changes-in-one-go.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit on main (pushed by the hook). **The code is on the local branch `light-mode`, nine commits from `371ce9d32`, newest `3666cf915`, only on this PC** (GitHub holds a snapshot, so the branch can't be pushed). `git log --oneline main..light-mode`.
- **Live: version 2428, without any of this.** Main's `src` has not moved since the branch began; another session builds [tonight's seven items](../../docs/plan/BETA-ROADMAP.md) for its own publish.
- Tests on the branch: 1,175 passed, 1 failed (Shapecast, the Steam engine's, known). `FFP_GAME=C:/Users/gutie/AppData/Local/Temp/ffp-light python D:/FlyFightSteam/tools/run_tests.py`; the answer is in `D:/FlyFightSteam/build/tests.log` (the `@@` line) after about 15 s.
- Studio: FFP Test is in Edit on main's code, checked script by script (255 of 255); sound on, graphics level 12 / 21, nothing saved.
- Cost: no helper agents, no Play, no uploads, about 45 minutes; this session ended at a little under half of its context.

## NEXT ACTION + PLAN
1. **The close fight again** (above). In the branch's folder: `trail-test-copy.py STUDIO_ID put` (about 15 s: the branch's files, the old trails beside them, mute, lowest level). Look at the processor. His go. Start Play; server: set workspace's `LightFight`, run `light-server.lua`; client: `light-fight.lua` (joins, runs by itself, the answer lands in LocalPlayer's `LightFight`). Then look at the nine trails from his own plane's view, also just after take-off. Stop, then `... back`.
   Studio takes the mouse; he nudges it about once a minute, or the screen sleeps and Studio stops drawing.
2. **If it is still slow,** what is left is the ash clouds (Volcano, Dragon Embers: about 1.1 to 1.3 ms a redraw), then Spirit Wake, Coin Spray's water and Spray Paint (0.8 to 0.9): `trail-redraw-cost.lua`. If not, leave them.
3. **Merge the branch into main** after tonight's publish; ask before it goes near a publish. `docs/systems/performance.md` was changed on both sides: keep main's "Where it stands", the branch's Code row.
4. **The freezes:** see light mode once in the real Roblox app, in FFP Test (his go to publish there).
5. **Then as planned:** sensing slow devices (under 50 frames in the first seconds of flying, or Roblox drawing less far than about 1,250 studs), the frame record with its coin flip, his look, its own publish.
6. **Dated:** 2026-12-23 his footage; 2026-12-25 the ad's count (30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes).

**Holds, his explicit go for each:** a Play while he is at the PC, any recording on his PC, taking his screen or mouse, further uploads, publish (say which game), place saves by hand, account or page changes, spending or an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His:** treat all dear trails in one go, faster ("why cant we just apply the techniques we just used on all the trails"); then, after watching all six fly old beside new, "they look the same to me". So every player gets all nine.
- **Mine: six, not all 34.** The other 25 cost under 0.55 ms a trail, most under 0.3: few loose pieces, so joining gains little, and fewer pieces would show.
- **A mistake put right:** "the three dearest" were not. The first list timed only trails with their own effect code, and not their loose pieces. And the heavy fight of the third Play held only Pixel Burst of the three.
- **Mine: small pieces fly in clumps as a flipbook** (`join` in `config/trails.json`), solid shapes, no flat particles, so everything near the plane stays 3D as he agreed. The leaves of Leaf Flutter stay loose: joined they would stop fluttering one by one.
- **Mine: a small piece that hangs in the air is moved 24 to 30 times a second from 90 studs away,** in every trail.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **None of the nine trails has been in a match,** only in Edit. No phone has run them; the ready-made shapes take memory there, not measured (if there is no room, the loose pieces fly).
- The branch is checked out at `C:/Users/gutie/AppData/Local/Temp/ffp-light`, with only the folders and linked pictures the docs check needs. If Windows cleaned it away: `git worktree prune`, then make it again; everything in it is committed.
- `light-fight.lua`'s new round (the nine, old against new) compiles by its pattern but has not run in a Play.
- The card shuffler session (`D:/SSBoxProto`) can fill the processor; four Studio windows stand open and take a core each: check before measuring. The fight's "no trails" step should read about 6.4 ms again if the PC is as quiet as last time.
- Still not seen: the winners' scene in light mode, the leaderboard's change at 450 studs.
- `docs/plan/MARKETING-PLAN.md` may show as changed: not ours. Commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- On `light-mode`: `3666cf915` the six dearest trails lighter.
- On main (docs, measuring scripts): `a1d1efb40`, `e34d0649e`; this handoff's commit.
- Queued: the roadmap's list; the rest of [the 23:20 handoff](handoff-2026-12-22-2320-beta-lane-frames-on-weak-devices-smoother-flying-next.md)'s plan, minus the nose.

## KNOWLEDGE UPDATED
- Updated: the decision page (all 34 timed, the six, his words), decisions README, performance (where it stands), lessons (seven new), STATE; on the branch planes-and-hangar's Code table. New memory: same-kind-changes-in-one-go. `python tools/check_docs.py`: OK.

## POINTERS
- Picture: [the six, old above new](../six-trails-old-new.jpg).
- `.planning/engine-research/`: `trail-all-cost.lua` (every trail through the game's own code), `trail-redraw-cost.lua` (one redraw), `trail-pairs.lua` (whole trails old beside new, for his eyes or a frozen photo), `trail-test-copy.py` (put, back).
- The method: the branch's `JoinedPieces.luau`; `stepClumps` in its `PlaneTrails.luau`.
