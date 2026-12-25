# HANDOFF: 2026-12-25: the stuck backpack is mended and live (2506), new players' pop-ups come one at a time

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,docs,state
**Time:** 2026-12-25 00:17 -05:00

★ START HERE: write the short how-it-works note for bots that decide by their health whether to ram or break off (row 21 of [the open list](../../docs/plan/BETA-ROADMAP.md)) for Alan's yes, and read the first live matches on 2506. Done = his yes to the note, and no new errors in the records.

> Read on demand: AGENTS.md; [the backpack: cause and checks](../../docs/playtests/2026-12-24-paid-testers-second-campaign.md); [menus](../../docs/systems/menus-and-hud.md); [bots](../../docs/systems/bots.md).

## STATE
- main: the commit before this file. Tests: 1,238 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2506** (2026-12-25, 00:14; go back to **2503** if it misbehaves), read back with `python tools/place_versions.py`. FFP Test **111** is behind.
- The public game's Studio window held exactly our code before the publish (272 files, 0 different); no test switches left.
- Servers already running keep 2503 until they empty; no restart was asked for or done.
- Cost since the last handoff: no agents, no Codex, no uploads; four muted Studio Plays in the public place (phone and PC size).

## NEXT ACTION + PLAN
1. The note for bots and ramming (weaker breaks off early, stronger may hold, character decides close ones); build after his yes; bot matches need his go.
2. `python tools/read_matches.py`: matches on 2506, frame rates by `light.cpu`; move `WEAK` in `LightMode` to where phones really are slow.
3. The black plane at the start (1 of 130): only a guess so far (paint pictures not arrived on a weak phone). Lag on phones: not worked on.
4. On his word delete `HangarCustomize`, `HangarWidgets`, the photo code in `Hangar` and the Dev switch.
- Alan's go: publishing again (his go was for this one), restarting servers, a Play while he is at the PC, uploads, place saves, money, ads, account or page changes, more bot matches.

## DECISIONS & WHY
- The bag opens past 80% because a natural drag ends between 86% and 96%; the old line was 96%.
- `welcomeDue` in `MenuController` is the one rule that holds back the backpack, the friend's gift and the reward note until the beta welcome is read; it uses the same test that opens the welcome, so the two can't disagree.
- Published by the real mouse (File > Publish) because no Studio tool publishes and the menu refuses background clicks. The running Studio is the copy under AppData, not Program Files: ask for that path.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, say-when-a-checkpoint-is-written, play-runs-to-check-are-authorized, no-surprise-desktop-control.

## CARRY NOTES / GOTCHAS
- `ServerScriptService.EarnaldoTracker` lives only in the public place: never "Publish As" over it from FFP Test, never copy it here.
- Four Studio windows can be open; the Ragdoll ones belong to another session. Check the title before any click.
- Not proven: the backpack on a real phone; why the tester said nothing else worked.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `403c674b8` the backpack; `865c99a22` one pop-up at a time; the commit before this one: the docs after the publish. Queued: missions turning over at the player's own midnight (asked, not answered); a smoother stick on phones; the open list's rest.

## KNOWLEDGE UPDATED
- Playtest note, open list, menus page, lessons, STATE. Checker OK.

## POINTERS
- `UnlockMoment` (pullTo, popOut, NEARLY), `MenuController` (welcomeDue, render), `BetaWelcome`.
