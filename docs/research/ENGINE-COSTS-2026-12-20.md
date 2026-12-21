# What moving things costs in Roblox's engine (2026-12-20)

Alan: "Why don't we research how the Roblox engine works? Once we understand that, we can then figure out how to optimize
our game the best ... anything under 60 frames severely makes the game unplayable because of how fast the planes move."

Why it was needed: with every plane in a big trail the match fell from 130 frames a second to 11
([performance](../systems/performance.md)).

## How one frame is made
60 frames a second leaves 16.7 thousandths of a second (ms) for everything in a frame. Our scripts run first, one after
the other. Then the engine reads every piece that changed, rebuilds its lists, and hands them to the graphics card.
Whatever we change by script is paid for twice: once in our script, once when the engine redraws its list. Particles skip
both: we describe them once, and the engine and the graphics card do the rest.

## Measured in Studio on Alan's PC
Top graphics, 2177x871 view, empty sky, each row 1 to 1.2 s of frames. The extra time over a still picture:

| Change made every frame | Cost of 1,000 of them |
|---|---:|
| Piece standing still, solid or half see-through | under 0.1 ms |
| Piece moved, all in one `BulkMoveTo` call | 1.3 ms |
| Piece moved one at a time (`.CFrame`) | 3.2 ms |
| Piece resized | 2.1 ms |
| Piece recoloured | 1.4 ms |
| **How see-through a piece is, changed** (`Transparency` or `LocalTransparencyModifier`) | **8 ms** |
| Piece moved while out of view | 1.2 ms (no saving) |
| Picture card (`BillboardGui`) moved / resized / tinted and faded | 1.6 / 3.8 / 2.7 ms |
| Point of a stretchy mesh (`EditableMesh`) reshaped | 0.3 ms |

- **All 12 planes' Pixel Burst particles together: 2.4 ms. Their cubes: 119 ms.**
- **A stretchy mesh is sent again whole** when one point changes: 1,600 points cost 0.45 ms, 400 points 0.1 ms, whether one
  point or all of them moved, in view or not. `SetPosition` one by one against one `BatchSetValues` call: our script's part
  5.7 against 1.8 ms for 40,000 points; the sending costs the same. So: batch the calls, use few points, and skip whole
  updates.
- Turning 650 loose cubes into one mesh is slower than moving them in one call (2.9 against 1.3 ms for 1,000 cubes).

## What Roblox says
- The engine skips drawing what is out of view or hidden, but nothing says it skips our changes, and it does not (above).
  [Improve performance](https://create.roblox.com/docs/performance-optimization/improve) (2026-12-18).
- Same page: size and other property changes make the engine rebuild its groups of pieces, "so in general reduce these
  changes"; keep per-frame scripts for what needs them.
- One-call mesh changes (`BatchSetValues` and friends) work in published games since 2026-09-15, "up to ~8x" faster than
  one by one. Writing from several processor threads at once is not supported.
  [Announcement](https://devforum.roblox.com/t/full-release-editablemesh-batching-apis-parallel-queries/4779401).
- Particles are flat pictures; there are no 3D particles as of today
  ([ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)).
- Forum threads on moving many parts hold no staff numbers, only players' own tests; not used here.

## The rules we build effects by
1. **No work for what nobody can see.** The engine does not do this for us.
2. **Write only what changed.** A piece keeps its own part for life, so its colour and size are set once.
3. **Move everything in one call.**
4. **Fade in steps, not every frame.** Ten steps look the same on a small piece and cost a tenth.
5. **Reshape a mesh with one batch call, and only when it is in view.**
6. **Take turns.** Your own trail and any right beside you are redrawn every frame. The rest share about two redraws a
   frame between them, however many there are, and ride along with their plane in between.
7. **Far away, use fewer pieces:** nothing smaller than half a pixel.
8. **Anything that can be a particle is a particle.** Hundreds of soft pictures in a pattern are one mesh of small squares,
   never hundreds of picture cards.

Rules 1 to 7 live in one place, so a new trail gets them by using it: `src/client/EffectThrift.luau`, and `Effects.due` in
`src/client/LegendaryTrailEffects.luau`.

## What it did for the trails
In the editor, 12 planes in one trail, eight of them in view 40 to 380 studs away, frames a second (empty sky, so only for
comparing old with new):

| Trail | Before | After |
|---|---:|---:|
| Pixel Burst | 10 | 85 |
| Shard Dust | 12 | 112 |
| Rocket Smoke | 20 | 83 |
| Spirit Wake | 25 | 81 |
| Dragon Embers | 33 | 71 |
| Volcano | 35 | 105 |
| Doodle Line | 38 | 139 |
| Spray Paint | 52 | 148 |
| Coin Spray's water | 66 | 175 |
| Tie-Dye | 88 | 233 |

One plane alone, work per frame: Pixel Burst 6 to 1.4 ms, Shard Dust 9.8 to 2.0, Rocket Smoke 3.1 to 0.8, the others by a
quarter to a half less or about the same. Old and new were photographed flying together, side on and close, fourteen trails:
no difference to be seen beyond their random puffs. Stills cannot show how a trail moves 60 studs away, where it now takes
turns: that is for eyes in a match.

Not known: what these cost on a phone. Only a phone can tell.
