# Skins load ahead: bundles made ahead, then a slow background trickle, matches included

**Decided:** 2026-11-30 (Alan)  
**Status:** in force; built 2026-11-30 (bundles: all 1,771 already existed; trickle: `Hangar.warmSkins`); Alan: "I think it's fine" (2026-11-30)

## Decision
Alan, after the loading work ("optimization is done, it loads really fast now"): in the hangar a skin takes up to a
minute to show (origami crane, then dragon: ~30 s), because a skin only starts downloading when it is clicked. The game
should load skins progressively in the background, so a later click is one quick switch.
- **First, the bundles made ahead.** The 23 skins use only 157 picture files, but Roblox draws each skin-colour +
  plane-part-bump pairing as its own ready-to-draw bundle (texture pack): ~1,770 of them. Check that every skin's
  bundles exist ahead of time and make any that are missing (a missing one is made when clicked: slow, and limited).
  No change to how any skin looks.
- **Then the slow trickle.** Once a join's loading is done, skins download in the background one at a time, the big
  whole-shape skins first, then the rest in the hangar's order. It does **not** pause in matches (Alan: "so slow that it
  barely affects frame rate ... you wouldn't be able to notice it").
- **Fewer bundles by sharing one bump sheet: not now** (a rebuild of the planes' textures; only if the two above fall
  short).
- **After the skins: friends** (the release picks' "bring friends"; Alan: "it honestly doesn't matter" which comes next).

## Why
First impressions again: a player checking skins should see each one at once, not wait 30 s. Skins were left out of the
join on 2026-11-29 because ~1,800 requests jammed a phone's first load; loading them after the join, slowly, keeps the
join fast and the hangar quick.

## Affects
- [Performance](../systems/performance.md); [load plan](../plan/LOAD-PLAN.md); [planes and hangar](../systems/planes-and-hangar.md)
- [Release picks](2026-11-29-release-picks.md) (friends next)
