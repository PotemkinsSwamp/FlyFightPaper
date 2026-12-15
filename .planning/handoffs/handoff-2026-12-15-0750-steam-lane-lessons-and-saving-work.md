# HANDOFF — 2026-12-15 — Steam: lessons, a whole match and saving work; team matches and the real window next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 07:50 -05:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things (Alan: "keep working. Don't stop"). Next: play a team match and an airspace match to their end with `tests/play/ace.luau`; done when both reach winners and vote with no error and the score on screen agrees with the kills.

> Read on demand: `D:\FlyFightSteam\README.md` (every command), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands). Memories: one-studio-per-cloud-place, studio-not-drawing, work-from-first-fold-place.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only) `56d6b32`. Confirm: `git log --oneline -3` in each.
- Rule tests in the built game: 957 pass, 0 fail (07:20, all changes in). Re-run: `python tools/run_tests.py` (15 s).
- Speed with 12 planes: 9 to 13 ms of work per frame, server beside it 2 to 5 ms, drawing not counted (seeds 2 and 7, this fast PC). Re-run: `MORE="-option seed=2" ./show.sh` with `times` in the steps.
- `build/next` and `build/windows` are the same build.
- Memory about 3.4 GB, not looked at yet.
- Studio: mine are SteamExport (PID 31892) and SteamLook (42068), unsaved scratch windows. 50104 is First Fold. Others' windows: leave.
- Cost since the last handoff: no helpers, no Codex. One Opus session, compacted twice.

## NEXT ACTION + PLAN
1. Team and airspace matches played through; Hangar Tour flown to its end; crash in a lesson, then the guide line again.
2. Window sizes: `ScreenCheck.run()` at several; 640×360 breaks `DeskHangar:114`. Then a real window with real mouse, keys, controller and sound; a loading screen.
3. Take the live place again when First Fold is in Edit (`tools/take_place.py`); `make_place.py` must learn to read `live.jsonl`; its fourteen "FFP" materials.
4. Memory, then more speed for ordinary PCs. 5. Sounds by Alan's ear. 6. Realistic outside and classroom: one picture to Alan first.
- **Holds (his go):** money, accounts, the Roblox place or its saves, publishing, GitHub for the Steam folder, downloads, anything about Windows' protections.

## DECISIONS & WHY
- The two sides exchange only bytes, even on one PC, so an online server can take the server side as it is.
- "Server time" is now one clock both sides share (`host.began`): the player's side ran ahead in test runs and the server refused every shot.
- Closing the game keeps the server side running (at most 10 s, usually under 0.1 s) until progress is written down.
- Test pilots are kept in `tests/play/`: they are the only way to check a whole lesson or match without a person.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; commit by exact path; plain words for Alan; no purchases, accounts or publishing.

## CARRY NOTES / GOTCHAS
- `studio=yes` uses a separate developer profile and saves nothing. Use `STUDIO=no SAVES=name` with `tour.sh` to test an ordinary player.
- Tell Alan when he is here: in Combat School two step notes lose their last words, in the Roblox game too (step 2 "hold left click to shoot it", step 7 "hold left click").
- Seen, not fixed: jeans over the sweater on one student, double glasses ring, half-buried collars, hangar stripes without white, "Look rotation viewing vector is zero" once per launch, three layout differences in `tests/layout.txt`.
- Beta words that make no sense on Steam ("Welcome to First Fold!", time capsule, join our group, invite friends) stay until Alan says otherwise.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `83a7245` server side on its own core, `6232e0d` streaks and sparks as in Roblox, `2ddf990` signs in the room, `0f351b8` one clock, `b58c868` saving on quit, `bca846c` copies don't stay hidden, `56d6b32` test pilots.
- Queued: choosing your own student, desk-player pictures, real recordings for the 79 stand-in sounds.

## KNOWLEDGE UPDATED
- STEAM-PLAN (where the port stands), lessons (four: signs, destroy, copies, one clock). Checker: OK.

## POINTERS
- `.planning/steam-winners.jpg`, `.planning/steam-light-side-by-side.jpg`.
