# HANDOFF — 2026-12-15 — Steam: the child-made volcano is in, the server keeps pace again, weaker PCs are measured

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/decisions, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 22:45 -05:00

★ START HERE: finish the maps and models, then prove Update 1 by playing it. Done when the lab, Snow Day and Classroom City look right from a plane and close up, a whole round plays in each map without a fault, and it holds 60 frames a second here. Opening step: take in Astra's third round on the volcano and its new flying rock (below), then read the three whole-round tests.

> Read on demand: `D:\\FlyFightSteam\\docs\\BETTER-MODELS.md`, `docs/SPEED.md` there, [the ruling, with the volcano](../../docs/decisions/2026-12-15-steam-maps-and-models-before-menus.md), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands).

## STATE (verify before acting)
- FlyFightSteam `main` at `33db80f`, clean, this PC only. FlyFightPaper `main`: this handoff's commit. Check: `git log --oneline -3`.
- Rule tests on joined `main`: 976 pass, 0 fail (`python tools/run_tests.py`). Takeoffs in the lab with 12 planes: 25 of 25 hand over in 3 to 5 s, also on an overloaded PC (`sh build/h/launch.sh Lab`, `NOBUILD=1` without a build).
- Update 1's game (`build/u1`, `build/pack-u1`) is built from all of this. Today's game (`build/windows`, `build/pack`) is still the one of 17:11.
- Running: `whole.sh` (a whole round on Lab and Snow at once, then Town; logs `build/whole-MAP.log`, pictures `build/t-wh-MAP.jpg`); Astra's third round in `C:\\FlyFightSteam-volcano` (`log3.txt`, order `NOTES-3.md`, session `01a27c89-0c89-7051-a0c9-501b4acc4957`).
- All helpers are done and merged (`crafts`, `speed`). Their copies in `C:\\FlyFightSteam-*` can go once nothing more is wanted from them; look for links first (`dir /AL /S`).
- Cost since the last handoff: crafts helper 354k tokens, speed helper 187k, a reviewer 90k; Astra rounds one and two 156k and 249k on the ChatGPT plan; one main session, compacted once.

## NEXT ACTION + PLAN
1. Astra's round three: compare `renders/pair.png`, `flyby.png`, `rock.png` with `goal-close.jpg`. Then `build/h/volcano_in.py` (add the rock's files), in `tools/better/volcano.py` `LIGHTER` and `FOLDS` towards 1 and 0 (Astra now paints lighter itself), a small module for the group "Eruption kit" (keep "Core", its scripts clone and scale the whole model), `build/h/vol4.sh NAME`. Then show Alan beside the picture he picked; an independent look first. The reviewer's word on round two: too tidy lava, strips too faint.
2. Read the whole-round tests; fix what they show; then the volcano's tunnel, clear pipes, magnet, hoops and ducts with a plane, the swat, breaking meteors and snowballs, the desk vote, saving after reopening.
3. Codex works on: newest scripts and place since 21:27. Run `tools/take_update1.py` and `make_place.py` again near the end.
4. Stored light again for the lab and the town (`build/h/u1bake.sh`, 30 and 1.3); speed with all models at 1920x1080 and inside the pipes; today's game rebuilt and looked at.
5. Make Update 1's pack the ordinary one; rebuild `build/next`, `build/release`; delete old builds.

HOLDS, his go each: money, accounts, downloads other than sound files, the Roblox game and place, Codex's checkouts, publishing, Windows' protections, new features, a window on his screen.

## DECISIONS & WHY (this session)
- Alan: the volcano looks made by a child (papier-mache, painted lava, a little glow), Astra 6.3 on high builds it, picture A. So everything a pupil made in these maps stays better paper, paint and card, never the real thing.
- "What is near?" goes by the real shape for our own whole models (`Whole` in `Collide.cs`), and a plane's touch is first asked of the plane's box: the lab's server step went from 89 to 6 thousandths of a second. Fixed in the engine, not model by model.
- The server never leaves time out any more (`engine/boot.luau`): a slow moment is caught up in one go. Before, a takeoff could fly on for ever after one.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project and Codex's checkouts; commit by exact path; plain words for Alan; 60 frames a second stays the bar; every test window through `tools/quiet.py`.

## CARRY NOTES / GOTCHAS
- **A picture can go missing without any error** when Codex's place names it differently: posters, blackboard and floor mist were gone for two hours. After each new place, lay a picture beside an older one of the same spot.
- Codex jobs from here work without `-s read-only`; go on in a session with `codex exec ... -i PICTURE resume SESSION - < notes.txt`.
- `LOG=name` gives `window.sh` its own log and saves, so two windows can run at once. `build/h` holds many old scripts and pictures: take new names.
- Smart App Control sometimes refuses Unity's fast library (about 5 thousandths of a second a frame): check before believing a speed number (`docs/SPEED.md`).
- About 17 pictures, sounds and movements are still missing from our pack (`docs/CHECKED.md`); they need Roblox Studio.
- Waiting on Alan, not urgent: the sounds page (`D:\\FlyFightSteam\\build\\sounds-listen\\index.html`), the small choices in STEAM-PLAN, the controller's three questions, up to eight old "Windows Security" questions (Cancel), one session on a real laptop, signing the game (costs money).

## WHAT SHIPPED / OTHER QUEUED
- FlyFightPaper: `edb2baf28` the volcano ruling and the Codex lesson · `83936a50d` plan rows (weaker PCs, models) · this handoff's commit.
- FlyFightSteam: `71e4010` Codex's newest lab rules · `02952df` Snow Day's smooth snow, models with their own pictures · `792ace7` merge of the lab's furniture and crafts, nearness by real shape · `4e0a8a0` the server never leaves time out · `d38b846` merge of the speed work · `6f284c7` the child-made volcano · `33db80f` posters, blackboard and mist back.
- Queued: controller, desk-player pictures, the AAA street corner (after the port), stronger window sun in the town.

## KNOWLEDGE UPDATED
- STEAM-PLAN (Speed, Better models), the maps-and-models decision, `docs/workshop/lessons.md` (Codex). Steam project: `docs/BETTER-MODELS.md`, `docs/SPEED.md`. Memory: Astra makes the models; Codex jobs. Docs checker: OK, 447 pages.

## POINTERS
- `build/h/volview.luau` (six places round the volcano), `snow6.sh`, `whole.sh`, `launch.sh`, `sclock.sh` (what the server's step costs), `poke2.sh EXE` (the same view in any build), `art/volcano/` (Astra's files and orders).
