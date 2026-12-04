# Quick profile card: the "student ID card", built from pieces

**Decided:** 2026-12-04 (Alan)  
**Status:** pieces drawn, cut, checked by three reviewer rounds and Alan; uploaded and approved by Roblox 2026-12-04
(`UIAssets.profile`); built into the main menu 2026-12-04 (`ProfileCard`, [menus and HUD](../systems/menus-and-hud.md)),
waiting on Alan's look

## Decision
- The main menu's stats note (jumbled on a phone) becomes a quick profile card. Alan picked concept 1, the student ID
  card (`.planning/profile-sheet/1-student-id.png`), over a sticker chart and a pilot logbook; it should look almost
  exactly like the concept, and the same on PC and phone. Later a "My profile" page (folds, prestige, every stat).
- Built from 2D pieces (`.planning/profile-sheet/pack.py`, preview `preview.py`, his approved look
  `assembled-vs-concept.png`): blue card (redrawn with an uneven torn edge), photo frame with only a sky in it (the
  player's Roblox head shot goes on the sky), the level panel, the XP bar in three layers (cream inside, green crayon
  uncovered by XP, never squashed; black outline on top), four stat squares, the plane and flag icons, the "My profile"
  strip in the concept's light blue (not orange), soft shadows under every layer.
- Our own pictures where we have them: the rank badge (sticker over the rank's paper), the gold star, the paper stack.
- Names (player and rank) are cut out of cream paper round their letters: thick, blocky, torn edge, no plates; the
  rank's paper runs on behind its badge; badge and rank name centred together. Must work for any name: the game builds
  it from stacked cream outlines plus a band filling the gaps (to prove in Studio against the preview).
- The paper clip: one picture split down the middle of its top bend; the left half sits behind the blue card, the rest
  in front of the photo; its place as in the preview.
- Board layout (his sketch): the card a little lower (room under the alphabet strip, level with the drawing on the
  left); Shop, Missions, Emotes, Rewards narrower, two by two under it. Build first, then judge the empty space.

## Why
His words: the old sheet was "jumbled", "everything is overlapping"; the level and bar part must look exactly like the
concept and update live with nothing spilling out of its layer.
