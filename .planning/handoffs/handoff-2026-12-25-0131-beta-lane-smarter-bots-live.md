# HANDOFF: 2026-12-25: bots decide by their health whether to ram, built, measured and live (2509)

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server,src/shared,config,tests,docs,state
**Time:** 2026-12-25 01:31 -05:00

★ START HERE: read the first live matches on 2509 (`python tools/read_matches.py`) and compare the rams between people and bots with the numbers from before. Done = no new errors, and one line for Alan on whether bots still ram people as often.

> Read on demand: AGENTS.md; [bots](../../docs/systems/bots.md); [his rule](../../docs/decisions/2026-12-25-bots-ram-by-their-health.md).

## STATE
- main: the commit before this file. Tests: 1,238 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2509** (2026-12-25, about 01:30; go back to **2506** if it misbehaves), read back with `python tools/place_versions.py`. FFP Test **111** is behind.
- The public game's Studio window holds exactly our code (272 files, 0 different after the publish); muting and test switches cleared.
- Servers already running keep their old version until they empty; no restart was asked for or done.
- Cost since the last handoff: no agents, no Codex, no uploads; none since the last checkpoint.

## NEXT ACTION + PLAN
1. Rams on 2509 against the numbers from before (next line).
2. `python tools/read_matches.py`: matches on 2509, frame rates by `light.cpu`; move `WEAK` in `LightMode` to where phones really are slow. Rams before this change, live on 2478 and 2503: people folded bots 523 times, bots folded people 365 times, in 2,747 minutes of people flying.
3. The black plane at the start (1 of 130): only a guess so far. Lag on phones: not worked on.
4. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: publishing, restarting servers, a Play while he is at the PC, uploads, place saves, money, ads, account or page changes, more bot matches.

## DECISIONS & WHY
- The bot with less health always breaks off, 1.3 s ahead; `dodge_chance` is gone (skill still shows in the reaction time and in how early the others swerve).
- Nerve is low at even health (0.5, 0.2, 0.05) because an even ram folds both: with 0.85 and 0.5 the best bots met the player 16 times in 40 instead of 5.
- Two bots still always swerve from each other; the rammer quirk is as it was.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, say-when-a-checkpoint-is-written, play-runs-to-check-are-authorized, no-surprise-desktop-control.

## CARRY NOTES / GOTCHAS
- `ServerScriptService.EarnaldoTracker` lives only in the public place: never "Publish As" over it from FFP Test, never copy it here.
- Four Studio windows can be open; the Ragdoll ones belong to another session. Check the title before any click.
- Not proven: how the bots feel to a person (the test planes were scripted); the backpack on a real phone.
- Seen once in a full match, not looked into, not from this change: a client error, a `SkinShadow` put on a plane already gone (`HullMotion`, shade).
- `standing.py` in `.planning/ram-probe` measures rams by health, old rule beside new.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `f0dbec5d4` the bots; the commit before this one: the pages after the publish. Queued: missions turning over at the player's own midnight (asked, not answered); a smoother stick on phones; the open list's rest.

## KNOWLEDGE UPDATED
- New decision note, bots page, open list, STATE. Checker OK.

## POINTERS
- `Tactics.breakOff`, `BotService:dodges`, `config/gameplay.json` bots (`ram_comment`).
