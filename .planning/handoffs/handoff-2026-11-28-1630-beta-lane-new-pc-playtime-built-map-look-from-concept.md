# HANDOFF — 2026-11-28 — New PC set up; playtime chart rules + server built; treasure map look to be built from the concept

**Labels:** kind=product+infra · lane=beta · branch=main · issues=none · areas=src/shared/PlaytimeRules.luau, src/server/ProfileService.luau, src/server/RoundRuntime.luau, src/server/HangarService.luau, src/server/ProfileRuntime.luau, src/client/Bootstrap.client.luau, src/client/DevTools.luau, config/economy.json, assets/ui/playtime, docs/plan/PLAYTIME-REWARDS-PLAN.md, docs/decisions, state/STATE.md
**Time:** 2026-11-28 16:30 -05:00

★ START HERE: Alan moved to a new PC. First prove the game is whole there: Rojo serving into the open published place "FlyFightPaper(First Fold)" (placeId 132768925825316), the test suite passing (810/810 before the move), and no Studio-made work missing since 2026-11-18. Then ask Alan the two treasure-map questions (below) and build the map by his concept-to-screen rule. Done when tests pass in the cloud place and Alan has answered both.

> Read on demand: AGENTS.md → this file → `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look") and `docs/decisions/2026-11-25-concept-to-screen.md`. Skills: `player-psychology` (new, any reward/price/offer work), `design-theory` (any screen). Memories: match-the-approved-concept, install-on-d-drive (new-PC facts), assembled-preview-before-upload, look-at-textures-before-upload, mute-studio-tests.

## STATE (verify before acting)
- HEAD `e559514d1` on `main` before this handoff's commit; pushed (the commit hook pushes to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: 810/810 passed on the old PC after the last code change (`8d8cba7aa`). Not run on the new PC. Run in Play on the server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (via `task.spawn` + a workspace attribute; DevMute on first). Docs: `python tools/check_docs.py` OK.
- Studio: the published place is open in Edit and the Studio MCP connects (`list_roblox_studios` shows it). Rojo NOT started yet: `& "$env:LOCALAPPDATA\Rojo\bin\rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872`, then connect from Studio's Rojo plugin (check the plugin is installed on this PC).
- `FlyFightPaper-WORKING.rbxlx` was last saved 2026-11-18: stale. The live work is git + the cloud place. A fresh local save needs Alan's go (place saves are a hold).
- Cost this session (2026-11-25 to 11-28): agents: 1 Codex rules job via codex-rescue (~58k Claude tokens wrapper; Codex on Alan's plan), 3 Opus visual reviews (~135k, ~133k, ~133k), Codex picture jobs x4 (Alan's plan, ~90-125k Codex tokens each), 5 web searches. Primary context ~45%+ at handoff.

## NEXT ACTION + PLAN
1. New-PC check: Rojo into the cloud place; full tests pass; look for Studio-only work since 11-18 in the place (Nap's sit clips are uploaded and referenced by code; anything else made in Studio, not code). Report plainly to Alan if anything is missing.
2. Ask Alan (both still open): (a) may the treasure-map cut-out pieces be uploaded after my by-eye check of each (account-safety contact sheet), so he judges the screen assembled in Studio? (b) title "Treasure Map" and "Pick one!" as pictures cut from the concept; prize labels and countdown in the game's Kalam lettering?
3. Build the map and the chest's choice by his rule: concept → 2D pieces → existing art only if nobody would notice → assembled in Studio at the concept's positions → compared side by side with `.planning/playtime/map-c.png` and `chest-open.png` → reviewer → Alan. Wheel: slices sized by chance, no percentages, "?" list; the chest opens with the same animation as other chests (`ChestOpening.luau`), using the map's brown chest in three poses.
4. Then Play check (counting in a real match not yet watched), tests, docs.
- HOLDS (his explicit go, each): every upload, place saves (including the fresh local copy), publish (he does it), generator calls other than Codex pictures (price first), any new mechanic or number, any change to the approved concept look. Studio Play while he works: menus and tests only.

## DECISIONS & WHY (this session; all in docs/decisions)
- Chest: 3,000 Paper | spin | 1 h 2x Paper + 1 h 2x XP; wheel 30/27/25/10/6/2 (no Paper chest; he called it worth too little).
- Chart takes 2 hours (16 stops, one every 7.5 min, `playtime.box_seconds` 450). Told him: a full chart is now ~80% more Paper than play alone.
- Counting: all time in game except AFK (2 min without input; client sends "here" at most every 20 s). An auto-clicker passes, as in any game.
- Pass owners: 2,000 Paper per hour of an unusable boost (daily gift 500 for 15 min, was 250). His "punishing players for spending robux".
- Concept to screen (his process, after he rejected my shop-art assembly AND my plan to bake the concept into one picture).
- Ranks instead of levels: backlog only (`docs/plan/IDEAS.md`).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (router; read every Codex diff; commit and push small). Real prices only. Memories above; `player-psychology` checklist on any reward/offer plan.

## CARRY NOTES / GOTCHAS
- `assets/ui/playtime/raw/` is a rejected restyle (pieces may still serve where nobody would notice: e.g. the white plate, since the concept layer's plate came out cream). `assets/ui/playtime/concept/` holds Codex's cut-outs; its `map-empty.png`/`pick-empty.png` are position guides, not screen art (Alan wants pieces, not a baked picture). Star, tick and pin cut-outs are soft (upscaled): check at game size.
- Previews: `.planning/playtime/compose.py` (PIL) built the rejected assembly; Alan's rule is assembly in Studio, so don't reuse it as the deliverable.
- New PC: see `docs/workshop/lessons.md` ("New PC"): no `/mcp` in the desktop app; a failed MCP server needs a new session.
- Old carries still open: re-measure the low-hole bot fix (`python tools/run_bot_matches.py 3`, background); monorail pylons most-hit.

## WHAT SHIPPED / OTHER QUEUED
- `d0fc2475e` chest drafts · `b5882c571` chest decided, ranks in backlog · `10d49bc1a` rules and saving (Codex) · `30b0860ec` 2 hours · `bd1d830ac` server counting, taking, spin, dev button · `3e83e122f` STATE · `5c4f0da0f` all time except AFK · `f002e8673` plan fix · `d4389b6fe` look decisions · `8d8cba7aa` pass-owner 2,000/h · `5b3f7a327` raw pieces · `dd9691d0f` look turned down · `b6961f7c3` concept-to-screen decision · `fae9d5770` concept layers · `e559514d1` psychology docs index · plus this handoff's commit.
- Queued: the treasure map screen (above); playtime menu strip and in-match "Sticker earned" note (to design from the concept).

## KNOWLEDGE UPDATED
- `docs/plan/PLAYTIME-REWARDS-PLAN.md` (2 h, chest, counting, look, pass owners). Decisions: playtime-chest, playtime-chart-two-hours, pass-owners-get-paper-for-boost-prizes, concept-to-screen (+README). `docs/systems/economy-and-shop.md` (playtime chart, daily gift cover, code table). `docs/workshop/lessons.md` (new PC). `state/STATE.md` (top lines, waiting on Alan). Memories: match-the-approved-concept (new), install-on-d-drive (new-PC facts). Checker OK.

## POINTERS
- Concepts: `.planning/playtime/map-c.png`, `.planning/playtime/chest-open.png`. Server: `src/server/RoundRuntime.luau` (`countPlaytime`, `flushPlaytime`, "here"), `src/server/HangarService.luau` (`takePlaytime`, `devPlaytime`). Rules: `src/shared/PlaytimeRules.luau`. Player attributes for the screen: on the economy page.
