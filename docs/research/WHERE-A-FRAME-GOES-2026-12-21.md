# Where the time in a frame goes (2026-12-21)

Alan wanted to understand why our frame rate drops, and how Roblox's engine works, before more fixes. This page: what each
thousandth of a second (ms) is spent on, what the words mean, what others found, and the ranked fixes. What one moved or
faded piece costs is on [engine costs](ENGINE-COSTS-2026-12-20.md).

## The short answer
On Alan's very fast PC no ordinary room falls under 60, but the best players' room leaves little to spare: its slow moments
take 13.5 of the 16.7 ms allowed, so a PC half as fast would drop under 60. No single thing is to blame. The biggest avoidable
costs are our own scripts and paper boards that are drawn when nobody can read them; in the worst room, trail pieces.

| 12 planes | Frames a second | Slowest 5% take over |
|---|---:|---:|
| Ordinary bots (Rare skins), 7 s of flying | 152 | 8.4 ms |
| Good player's room (experienced bots, Legendary skins), 24 s | 138 | 10.8 ms |
| Best players' room (ace bots, Mythical skins), 27 s | 112 | 13.5 ms |
| Worst room: all 12 in the Dragon and Pixel Burst (2026-12-20) | 46 | 32 ms |

**Bots dress by skill** (`LooksRules.botLooks`): the better you play, the heavier your room. The "normal room" of 2026-12-20
was a light one. All rows use the faster trails, **which are not live yet**: with the old ones three heavy planes held 55, now 119.

## How it was measured
Roblox's own MicroProfiler (it times every named job the engine does in a frame), read by script in two muted Studio Plays:
12 planes flying, my plane on the test autopilot, top graphics, 2177x871 view, Alan's PC (Ryzen 7 9800X3D, RTX 5080),
nothing else heavy running. 14 to 83 frames a recording. Recording itself slows the heavy rooms (three heavy planes: 81
frames a second while recording, 119 without), so read those columns as shares, not speeds. Scripts and raw recordings:
`.planning/engine-research/`. Roblox's engine code is private: outside it there are only its documents, its staff's posts and
measurements.

## The parts of a frame
The jobs below run one after another on one processor core (the **main thread**), so they add up to the frame. In ms:

| Job | Light room, quiet view | Light room, busy view | Best players' room | Worst room |
|---|---:|---:|---:|---:|
| Our scripts that run every frame | 1.1 | 1.4 | 3.0 | 7.5 |
| Words, signs and boards | 0.4 | 1.1 | 1.2 | 1.4 |
| Telling the engine what moved or changed | 0.4 | 0.5 | 1.2 | 5.2 |
| Working out what is in view, and its order | 0.2 | 0.6 | 1.0 | 1.8 |
| Particles | 0.2 | 0.3 | 0.6 | 3.2 |
| The sun's shadows | 0.5 | 0.6 | 0.7 | 0.7 |
| Giving the draw orders | 0.2 | 0.4 | 0.7 | 1.0 |
| Handing the picture to the graphics card | 0.8 | 0.8 | 0.8 | 0.8 |
| Studio's own windows (not in the real game) | 0.4 | 0.4 | 0.4 | 0.5 |
| Everything else | 0.8 | 0.9 | 1.1 | 1.4 |
| **The whole frame while recording** | **5.1** | **7.0** | **10.7** | **23.4** |

The graphics card needs 2 to 3 ms in an ordinary room and works beside the processor, so it is not what we wait for. Physics and
the rest of our scripts run beside it too, on other cores (about 1 ms).

## What this changes in what we believed
- **"Too many draw calls because nothing in the town is reused" is out of date.** That count was from before the town was
  rebuilt (2026-11-30). Today 18,457 town pieces share 244 looks, and the town alone draws in 118 to 564 calls. Forcing it up
  to 4,500 calls made no difference to the processor's drawing time that we could measure.
- **Two thirds of the draw calls are paper boards**: 2,362 of 3,390 in one view. The 12 hangars' clipboards, the Top
  Pilots chalkboard (649 little boxes) and the tally marks on the desks.
- **A board costs the same wherever it is, as long as it faces you.** Bench, 12 boards with 804 boxes: about 1.1 ms from 60
  studs, the same from 1,500 studs, **and the same behind a solid wall**. Nothing when it faces away, is behind the
  camera, is past its `MaxDistance`, or is switched off. Taking off the rounded corners and gradients, or putting the
  board in a `CanvasGroup` (one kept picture), saved next to nothing.
- **Idle particle makers are free** (577 of them: under 0.1 ms). Not worth touching.
- **Not worth touching either:** outlines round planes, bloom and the other screen effects, the haze, the lamps. Switching
  each off changed less than the measurement's own wobble.

## Our own scripts, a normal room
About 1.9 ms of processor time a frame in all, 1.1 to 1.4 of it in the main line. The biggest: flying shots
(`CombatEffects`) 0.29, the seated kids (`RoomLife`) 0.21, aim markers (`FlightHUD`) 0.16, trails (`PlaneTrails`) 0.13,
moving weapon parts (`WeaponMotion`) 0.12, the hangar chest and the waving mechanic (`HangarWalls`, still running while you
fly) 0.09, speed pick-ups 0.09, fans 0.08, landing rings 0.07. A fifth of it is one habit: moving pieces one at a time instead
of all in one call.

In the worst room our scripts write 2,700 single changes a frame (a normal room: 320 to 340).

## The live game
From the match records, the 14 live matches of 2026-12-20: phones 60 frames a second, worst second 58 to 60 (one phone with a
faster screen 117, worst 89). PCs 53 to 57, worst second 28 to 43, in ten matches. Roblox holds a PC at 60 unless the player
raises it, so a healthy PC would read 60. Nine of the ten are one visit, 22:25 to 23:45, in rooms where ten of the twelve
wore Legendary or Mythical skins, with the old slow trails. The record keeps no names; whose PC it was, and what else ran on it,
is a question for Alan. Either way it is the only sign from a real PC so far, and it is under 60.

## What others found
Two helpers searched Roblox's documents, its staff's posts and other developers' threads. Notes with every link: `.planning/engine-research/how-a-frame-is-made.md` and
`what-others-did.md`.
- **The main thread waits for the drawing thread at the "Prepare" step, by design** (Roblox staff,
  [2024 to 2025](https://devforum.roblox.com/t/waitforrenderthread-wastes-2ms-of-performance/2996404)). So everything done there
  holds up the whole frame: what our scripts change is what costs.
- **Boards have been drawn at any distance unless `MaxDistance` is set**; old ones have it off
  ([Roblox staff, 2023](https://devforum.roblox.com/t/new-surfaceguimaxdistance-property/2574715)). That is our case.
- **Moving many pieces in one call** gave another developer about 70% more frames with 1,000 pieces
  ([2025](https://devforum.roblox.com/t/how-we-are-developing-an-rts-game-with-good-performance-for-more-than-200-units/3281168)).
- **Any moving thing makes the sun's shadows round it be drawn again**, and Roblox gives us no way to steer that
  ([staff, 2026](https://devforum.roblox.com/t/shadow-draw-calls-are-broken/4045934)).
- **Turning a joint by its `C0` rebuilds more than turning it by `Transform`**
  ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)). Several of our moving skins use `C0`.
- **SLIM** (Roblox's cloud makes one light copy of many pieces) is for things that never change, like our town. Roblox itself lists
  shifted textures and flicker as known faults; one developer reported it
  [made his game slower](https://devforum.roblox.com/t/slim-scalable-lightweight-interactive-models-causes-major-performance-degradation-in-large-experience-with-updateinstancedclusters2/4070199).
- **Not found anywhere:** a well-known game's before and after numbers, what each job costs on a phone against a PC, or what
  Roblox turns off first on a slow machine (it says it does not publish that).

## The ranked fixes
**Built the same day: 2 (as a simpler version of the words, never none: [Alan's change](../decisions/2026-12-21-boards-sharpen-as-you-come-closer.md)), 3 and 4. 5 was measured and is not worth building.
Results: [performance](../systems/performance.md).** The table is as it was offered.

Expected gain per frame on Alan's PC; a slower machine gains more ms, in proportion. "Measured" means a bench or this recording
shows the cost that goes away; "guess" means it needs a trial first.

| # | Fix | Best players' room | Worst room | Looks the same? | Touches |
|---|---|---:|---:|---|---|
| 1 | **Publish the faster trails** (built) | 55 to 119 frames a second with three heavy trails (measured) | 11 to 46 | Yes near; far away is for Alan's eyes | nothing new |
| 2 | **Boards write only when readable:** the hangars' clipboards, tally marks and the Top Pilots board switch their writing off past the distance where a letter is smaller than a pixel or two, or behind the room's furniture | 0.5 to 1 ms (measured) | same | Yes: the paper stays, only unreadable writing goes; old and new photographed side by side | `HangarWalls`, `DeskTally`, `ChalkLeaderboard` |
| 3 | **Tidy our every-frame scripts:** move pieces in one call, write only what changed, let far or unseen things rest, stop the hangar's chest and waving mechanic while you fly | 0.5 to 1 ms (part measured) | about the same | Yes | shots, seated kids, weapon parts, pick-ups, fans, rings, hangar |
| 4 | **Second round on the heaviest trails:** fewer changes for pieces that are tiny on screen, fewer particles far away | 0.5 ms (guess) | 5 to 8 ms (guess) | Near: yes. Far: Alan judges in flight | the Mythical and Legendary trails |
| 5 | **Moving skins turn their joints the cheap way** | up to 0.4 ms (guess) | small | Yes | five skin-motion files |
| 6 | **Tiny pieces stop casting shadows nobody can see** | 0.1 to 0.3 ms (guess) | same | Yes if chosen by size; photographed | the town's small parts |
| 7 | **SLIM for the town** | unknown; most likely to help phones | unknown | **Maybe not** | a trial on a copy of the place, needs Alan's go |

1 to 3 together should bring the best players' room's slow moments from 13.5 to about 12 ms. The worst room needs number 4.
**Before or beside them, one slow machine measured:** Alan's phone can make the same recording (Roblox Settings > MicroProfiler).

## Words
- **Frame:** one picture. **Frame budget:** the time one may take, 16.7 ms for 60 a second.
- **CPU-bound:** the processor finishes last, so everything waits for it. We are. (**GPU-bound:** the graphics card does.)
- **Main thread:** the one core that must do its jobs in order. Work moved to other cores (**worker threads**) is nearly free.
- **Draw call:** one order to the graphics card, "draw this with that picture". **Instancing:** many copies of the same shape
  and look in one order.
- **Culling:** skipping what cannot be seen: out of view (**frustum culling**) or behind something (**occlusion culling**).
  Boards are not skipped behind walls.
- **Invalidation:** we change a piece, so the engine must redo its notes about it. "Telling the engine what moved."
- **Overdraw:** see-through things on top of each other, each painted again. Not our problem today.
- **Hitch:** one long frame. An average hides it, so we also read the slowest 5%.
