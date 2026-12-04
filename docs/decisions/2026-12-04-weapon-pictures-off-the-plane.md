# Weapons off the plane are crayon pictures, not their 3D models

**Decided:** 2026-12-04 (Alan)
**Status:** the ten pictures are OK'd by Alan ("these pictures look good") and uploaded (Roblox was still reviewing
them at upload). The game shows them through `Unlock.view` (`src/client/UnlockMoment.luau`); not yet seen in Play.

## Decision
- **Wherever a weapon is shown on its own, it is a drawn picture:** the fold cam's Weapon card, the level-up backpack's
  card, the shop's gear cards and the fold offer. Alan on the Blender models in those spots: they "look stupid"/"meh".
- **On a plane it stays the 3D model:** in a match, the Hangar's plane and the desk photos ("where it actually shows
  your paper airplane, it shows the models").
- **The pictures copy the real models** (shape, parts, colours), drawn in the game's crayon look, all at one angle and
  light, so a weapon needs no explaining ([weapons](../systems/weapons.md)). Polishing the models themselves is later
  work (maybe rebuilt from Roblox parts).
- **The Rubber Band Repeater is drawn loaded** (Alan, 2026-12-04): each of its eight bars carries its own band,
  stretched from the bar's front tip to the back. The 3D model still has only a small band on top: fix it when the
  models are polished.

## How they were made
Codex drew two sheets of five from renders of the game models (`assets/models/toys/weapon-*/pieces.png`) plus the first
concept pictures for materials and the chest sheet for style; cut out by their see-through background; one reviewer
pass, then two redraws (Repeater, Staple's blade-like sliver). Briefs, sheets and cut-outs: `.planning/weapon-pictures/`;
ready pieces: `assets/ui/weapons/`.
