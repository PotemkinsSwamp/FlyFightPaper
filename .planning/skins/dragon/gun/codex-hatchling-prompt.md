# Codex job: the Dragon's hatchling, a lightweight copy of the Dragon

You are working with Alan directly. He is not an engineer: plain English, bad news first, pictures not logs.
Everything in `.planning/skins/codex-mythical-prompt.md` sections 0, 5 and 7 applies (prove you can run commands
first; touch nothing outside your folder; commit by exact path; never upload, open Studio or save the place).

## What this is
Each Mythical skin carries one themed "gun", repeated at every spot that holds a weapon. The Dragon's is a
**hatchling**. Alan, 2026-12-09: "take the same dragon and scale it down", under the wings, "slightly hovering
below. So it's like they're flying with them under the wing." Up to four fly under one Dragon, each about a fifth of
its length. Four full copies of the Dragon would be far too heavy, and at that size nobody can see the detail. So:
**"let's get Codex to make a lightweight model."**

## Build from
- The shipped Dragon: `.planning/skins/dragon/roblox/dragon.fbx` (one mesh) and its picture set in
  `.planning/skins/dragon/roblox/` (`uploads.json` names the pictures). Report its triangle count first.
- Do NOT change the shipped Dragon or anything in that folder. Work on a copy.

## What to make, in `.planning/skins/dragon/gun/hatchling/`
1. **The same dragon, not a baby.** Same outline from above, from the side and from behind; same green scales, gold
   horns, gold wing ribs, cream belly, fan tail; wings spread as on the Dragon. No redesign, no cuter proportions.
2. **One rigid closed mesh, 400 to 600 triangles, no bones.** Keep what reads at a fifth of the size: the wing
   outline, the head and its two main horns as simple spikes, the tail fan, the body's taper. Fold the legs and the
   small spines into the body or drop them. No faces inside the mesh.
3. **One small colour picture, 256 pixels,** baked from the full Dragon so the scales, gold ribs and belly are
   painted on, with soft shadow in the creases. A glow mask for the eyes if they still read; no bump, shine or metal
   pictures.
4. **Build one size.** The game scales it for light, medium and heavy weapons. Origin at its middle, same forward
   and up directions as the Dragon. Write its length, width and height into the notes.
5. No fire, no shots, no animation. The hover and the fireball are made in Roblox later.

## Checks
- Closed mesh, triangle count, picture size: paste the numbers into `notes.md`.
- Outline overlap of the hatchling against the full Dragon from above, side and behind: 0.90 or better each.
- Render the full Dragon and the hatchling side by side AT THE SAME SIZE on screen, then the hatchling at its real
  size (a fifth of the Dragon's length) beside it. At real size it must be hard to tell them apart.

## One page for Alan, then stop: `hatchling-for-alan.jpg`
- The two comparisons above.
- **In place:** the full Dragon with four hatchlings, TWO under each wing, side by side across the wing, all facing
  forward, each just below the wing with a small clear gap of air. From the front and below, from the side, and
  from the game's chase camera (`.planning/skins/hot_rod/build/player_view.py`). For this preview put them at about
  35% and 65% of each wing's half span; write those positions into the notes as a proposal (the game sets the final
  spots). The earlier concept picture (`../hatchlings/concept.png`) lined them up in a row: that was a drawing
  mistake.
- In words: the triangle counts of both, what was dropped to get there, and anything that no longer reads.

## When you are done
Commit by exact path. Add one line to `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` saying the
hatchling is built and waits for Alan's look.
