# HANDOFF — 2026-12-10 — beta lane: Noob Blade built in Blender, shape OK'd; recolour to the real 2008 sword next

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues= · areas=.planning/secret-skins/build, docs/plan, docs/decisions, docs/workshop/lessons.md, .claude/skills/concept-to-blender
**Time:** 2026-12-10 22:11 -05:00

★ START HERE: Goal: the beta tester reward skin, the "Noob Blade". Alan OK'd the Blender model's shape and said
"only the color needs to change to look like the classic 2008 roblox sword". Recolour the model to the real sword's
colours (`.planning/secret-skins/refs/ref-4-sword.jpg`, a Studio render of it) and show it beside that render. Done
when Alan OKs the colours.

> Read on demand: AGENTS.md → this file → `docs/plan/BETA-TESTER-REWARD-PLAN.md`,
> `docs/decisions/2026-12-10-beta-tester-reward-noob-blade.md`. Memories: latest-approved-reference-first,
> preview-colours-match-reference, visual-qa-before-showing, soft-edges-not-outlines, look-at-textures-before-upload,
> check-other-lanes-before-uploading, codex-prompts-alan-runs.

## STATE (verify before acting)
- HEAD `15a8637f4` (main) + this handoff's commit, pushed (the commit hook pushes to GitHub). Confirm: `git log -1 --oneline`.
- Tests: 931/931 at the shop switch (2026-12-09); **not re-run this session** (no game code changed). Re-run in Play
  before any code change: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: not touched this session (First Fold, Edit, as left). No place save, no upload.
- Blender: the MCP did not start; everything ran with Blender 5.3 in the background (no window), which works:
  `"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --python .planning/secret-skins/build/build.py -- <round folder> --noob --views three_quarter,rear,chase,under`,
  then `python .planning/secret-skins/build/show.py <round folder> [out.jpg]`. About 2.5 minutes a round.
- Cost: 12 Blender rounds; 3 reviewer agents (Opus, about 125k tokens each); no Codex. Primary context about 42% at handoff.

## NEXT ACTION + PLAN
1. **Recolour to the real 2008 sword** (Alan's ruling). Colours are the `COL` table and the metal/rough line in
   `build.py`; the reference is ref-4-sword.jpg (dull dark blade, plain yellow guard, grey ringed grip), not the
   concept's shiny gold. Check: measured colours against the reference, then Alan's OK on a sheet that shows the
   model **beside ref-4**. Open question for him only if the picture can't settle it: whether the glowing edges and
   pommel stay (the real sword has none; the concept and the plan have them).
2. Fix the small dark sliver underneath near the handle (the blade's root wedge shows by the collar).
3. Make it Roblox-ready: one mesh (about 2,200 triangles now; budget 4,000), one 1024 picture, the glow pieces
   separate; look at the texture sheet before any upload. **Upload is Alan's go.**
4. The noob: Roblox's own blocky body in the game (6 parts, classic head, `rbxasset://textures/face.png`), poses
   from `noob-blade-poses.png`. The Blender noob is a stand-in and is never exported.
5. Size rows (`tools/skin_sizes.lua`) and the `config/skin-shapes.json` entry (skins lane owns that file: check `git log`).
6. Gun per weapon, click on fire, oof on a fold: **how-it-works note to Alan first** (new mechanic).
7. Later, from the plan's Open list: goals, the capsule's arrival, the cheeky line, the badge.

Holds (Alan's explicit go, each): uploads, place saves, publish, any new mechanic or number, the shop, taking the
screen while he is at the PC.

Stop rule for reviews: the shape is settled by Alan; do not review it again. For the recolour, one reviewer pass on
the sheet at most, then show him.

## DECISIONS & WHY (this session)
- **Underside: "just mirror the top"** (Alan): the same two rows of eight studs under each wing.
- **Shape OK; colours follow the real 2008 sword** (Alan, after seeing `.planning/secret-skins/noob-blade-model-for-alan.jpg`).
- **Sizes come from a perspective camera fitted to the picture**, not the first flat reading (which made the blade a
  third too long and the wings twice too deep). The blade is 0.8 of the wingspan; the plan picture I sent Alan said
  "as long as the wings are wide", and I told him it was wrong.
- **Handle and pommel are sized between the picture's two views** (they disagree by perspective), and the handle is
  straight though the picture bends it.
- **Horns curl up only**; "mirror the top" was read as the studs, not a second pair of horns underneath.
- **From behind, the blade shows past the noob**; the picture's small rear view hides it, which can't be true.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md model router and hard limits; the memories listed above; `concept-to-blender` for model work.
- The skins lane works in parallel: check `git log` before touching `config/skin-shapes.json`, `FireShot.luau` or
  `MythicalMotion.luau`.

## CARRY NOTES / GOTCHAS
- Four of the twelve rounds chased the concept's gold, and Alan wanted the real sword's colours. For a skin of a real
  thing, show the colours beside the real thing early.
- The three reviewers disagreed with each other on the horns (too flat, then fine, then too hooked) and asked for
  spikes "2 to 3 times longer" where the overlay shows they end where the picture's do. Check a reviewer's size
  claims against the overlay.
- `map.json`'s card sizes were re-written from the build after the camera fit, so `numbers.txt`'s "ok/OFF" column is
  not an independent check; the overlay through the fitted camera is.
- Only round 12 is kept (`.planning/secret-skins/build/r12/`, not committed: renders and `model.blend`; rebuild with
  the command above).
- Still open from before: Alan's second join time after v1661 (the first took 72 s; not asked this session), the
  `DailyGift` string id, the aim-cheat recording's second try, balance look (I6), the store page (parked).
- Alan had no playtest notes.

## WHAT SHIPPED / OTHER QUEUED
- Shipped: f9c2fb7d6 measured, first build · 3d41d9a2c rounds 8-10 · 07db0bb4c round 11 · bd7930c7b round 12, the
  sheet for Alan, the lesson · 15a8637f4 shape OK'd, colours ruling · this handoff's commit.
- Queued (roadmap list 1b, untouched): Mythicals worth $15-20, Legendaries' uploads, the Missions screen redo, the
  gift opening by itself, muffled sound while folded, the reward-screen open sound, greyed-out button reasons, the
  bigger day-7 chest.

## KNOWLEDGE UPDATED
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: the build's status, the underside ruling, Alan's look and the colour target.
- `docs/decisions/2026-12-10-beta-tester-reward-noob-blade.md`: underside; shape OK, colours follow the real sword.
- `docs/workshop/lessons.md` ("Making 3D models"): a one-angle concept is a close wide-angle shot; fit a real camera first.
- `.claude/skills/concept-to-blender/SKILL.md`: one pointer line to that lesson.
- Checker: `docs OK: 382 pages reachable`.

## POINTERS
- `.planning/secret-skins/build/`: `build.py` (every size and colour), `show.py` (the sheet), `map.json` (pieces and
  the picture's impossible bits), `measure/camera_fit.py` and `camera.json` (the fitted camera).
- Pictures: `.planning/secret-skins/noob-blade-model-for-alan.jpg` (what Alan saw), `idea-4-noob-blade.png` (shape),
  `refs/ref-4-sword.jpg` (colour), `noob-blade-poses.png` (the noob's poses).
