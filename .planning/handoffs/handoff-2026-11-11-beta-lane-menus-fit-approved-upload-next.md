# HANDOFF — 2026-11-11 — menus fit (try 3) on the side branch; Alan approved; upload the 7 pictures next

**Labels:** kind=ui · lane=beta-lane · branch=wip/stretch-fix-2026-11-09 · issues= · areas=src/client (PaperUI, Hangar, HangarCustomize, DeskHangar, Tutorial, RangeNotes, MatchTips, ShopScreen, SettingsScreen, BuildShelf, FlightController, FlightHUD, MenuController, TouchControls), src/first/UIAssets.luau, assets/ui (hangarshelf, mainmenu, ingame), tools/art, docs
**Time:** 2026-11-11 15:40 -05:00

★ START HERE: Goal (Alan): the beta feels finished; menus where nothing is stretched and every word and paper fits.
Try 3 is done and Alan approved the last two screens ("they're good"). Opening action: ask Alan for his go to upload the
7 new pictures (contact sheet `.planning/menu-fit/9-new-pictures-to-upload.jpg`); on his go upload, swap the 7
`rbxasset://textures/ffp-preview/...` paths in `src/first/UIAssets.luau` for the new ids, check the menus in Play, merge
the branch into main, push. Done when main has it with real ids and Alan has checked it. Then: the unlock moment.

> Read on demand: AGENTS.md → this file → `docs/playtests/2026-11-09-menu-stretch-examples.md` (Second and Third look)
> → `docs/systems/menus-and-hud.md` "Where it stands". Memories: paper-fits-its-content, text-fits-its-box,
> tacks-and-tape-fixed-size, assembled-preview-before-upload, look-at-textures-before-upload, alan-does-play-checks.

## STATE (verify before acting)
- Branch `wip/stretch-fix-2026-11-09` checked out, HEAD = this handoff's commit (local only; main merged into it at
  d0025027, so it also holds main's 15a7b682 notes). `main` = 15a7b682, unchanged. Confirm: `git log --oneline -8`.
- The branch must not be published: 7 pictures load from Alan's Studio content folder
  `%LOCALAPPDATA%\Roblox\Versions\version-63eb6055af4e4688\content\textures\ffp-preview\` (Studio updated 2026-11-10;
  an update moves the folder: copy the 7 `ready/` PNGs again, names in UIAssets).
- Tests: not re-run (476/0 at 77fdb859; this session changed only UI code). Docs checker OK (`python tools/check_docs.py`).
- Studio: Rojo serve runs on my side (`rojo serve serve.project.json`), but Studio's Rojo plugin is NOT connected since
  Studio restarted; the last two code changes went in by hand-patching the open place (not saved). Ask Alan to click
  Connect (no desktop control: he said it wasn't needed), then confirm a module's Source matches disk.
- Published v495; nothing saved to file, published or uploaded. Cost: Opus main only, no subagents, no Codex, nothing
  paid; three sittings 2026-11-09 to 2026-11-11; context ~70% at handoff.

## NEXT ACTION + PLAN
1. Upload go (Alan). Pieces: hangar `card-square`, `card-selected-square`, `card-wide`, `card-selected-wide`;
   hangarshelf `stats-wide`; ingame `sticky-wide`; mainmenu `box-red` (all in `assets/ui/<screen>/ready/`). Use
   `tools/ui_pieces.py <screen> --upload` per screen (reuses existing records; check it only uploads the new ones).
   Swap ids into UIAssets, check main menu, Hangar, Presets, Customize (body and Gear tabs), Shop, Settings, desk.
2. Merge the branch into main (squash or merge; never rewrite history), push (`tools/push_github.py` runs on commit).
3. Alan's in-flight checks (his list in STATE "Waiting on Alan"): Range notes and the Range Menu strip click, leaving
   the Range, FFA strip at a match desk, a Match tip. My Play grabs his mouse when flying: give him the list.
4. Then the unlock moment (`.planning/unlock-concept2/`).
- HOLDS (Alan's go, each): any upload, publish (he does it), Save to File, desktop control, Studio Play while he plays,
  a bot match, anything paid, any new mechanic or number.
- Stop rule: one before/after per changed screen, measured against the words-and-papers rule, then show Alan.

## DECISIONS & WHY (this session)
- Pictures keep their shape everywhere (`PaperUI.button` Fit); long button words shrink only when too long
  (`PaperUI.fitWords`), so nothing that fit changed size.
- A paper fits what's on it (Alan 2026-11-10, decision note): content keeps its size, the paper grows only as needed,
  rows on the ruled lines, tape centred. Hangar paper: original widened on both sides of the tape
  (`tools/art/widen_paper.py 0.034 210:103 620:103`). Customize: original paper at 540, rows between its lines, binder 95%.
- Match tips use the wide sticky note (the strip-shaped note piece was dropped: one upload fewer).
- The welcome card sits over the Play strip (a pop-up question; it no longer covers the title). Listed in STATE to review.
- Lesson goal note on phones keeps the old square note until its phone shapes are redone (no regression vs main).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md "Words and papers fit"; decision `docs/decisions/2026-11-08-text-style-crayon.md`; memories above.

## CARRY NOTES / GOTCHAS
- Crayon words draw three copies: caps and clones need care (lessons.md, 2026-11-09). Fixed in `PaperUI.crayon`.
- Customize label words are ~32-41 sheet px at the label's true shape (smaller than the old squashed ones); Alan OK'd.
- Measuring script (stretch, words off paper, papers off paper) lives only in this session's scratchpad; the method is in
  lessons ("Measure stretch"). Rewrite it if needed; don't commit probes.
- `tools/art/hero.py.old` is an untracked leftover on disk (not mine; left alone).

## WHAT SHIPPED / OTHER QUEUED
- aedad4df WIP (not for main): menus fit, try 3; every paper at its own shape, words and papers inside
- f78ed048 WIP (not for main): stats papers sized to their rows (Alan's notes)
- 67bd26fa WIP (not for main): stats papers per Alan's second notes
- 31b2e81e Untrack a stray leftover file (tools/art/hero.py.old stays on disk)
- (docs) Docs: menus-fit status, Alan's third-look notes · d0025027 Merge branch 'main' into wip/stretch-fix-2026-11-09
- (this commit) decision bullet, STATE, this handoff, LATEST.
- Queued: Save to File + publish (Alan); report card; winners' circle, skins, shop step; balance pass.

## KNOWLEDGE UPDATED
- docs/systems/menus-and-hud.md: "Where it stands (2026-11-11)", PaperUI line, art tools. docs/workshop/tools.md:
  `square_from_strip.py`, `widen_paper.py`. docs/workshop/lessons.md: crayon copies/caps, Fit boxes. Playtest note:
  Third look. Decision note: paper fits what's on it. Memory: paper-fits-its-content. Checker: OK.

## POINTERS
- Before/after pictures: `.planning/menu-fit/` (1-9). Code: `src/client/Hangar.luau` (`PAPERS`, `statSheet`),
  `HangarCustomize.luau` (`BINDER_SCALE`, `STATS_*`), `Tutorial.luau` (`CARD`), `PaperUI.luau` (`fitWords`, `crayon`).
