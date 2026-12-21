# Fold effects in ThreeMaps

## Singularity

[Singularity](Singularity.luau) borrows the Event Horizon rings and core. It banks the lens toward the viewer, checks the available space, draws the existing victim copy into the centre and snaps the disk down to a point before the shock ring. Camera impact and colour changes belong only to the local victim. The common effect budget, replay, fold ownership and cleanup rules apply. Try TEST > Test Singularity in ThreeMaps.

[Stuffing Burst reference](../concepts/stuffing-burst.png) | [Live checks](../../../docs/playtests/2026-12-17-stuffing-burst.md) | [Ownership and camera choice](../../../docs/decisions/2026-12-17-fold-effects.md)

For the illustrated cards and how to reprint one, see [Looks](../looks/README.md#card-art).

## Try it

For the Mint review, use Dev > Looks to pick a skin at the desk. Use Test Mint Condition in Looks or Match. On the unlocked Studio account, Dev > Match > My folds toggles a session-only Mint override for solo crashes and credited folds. No pass or inventory grant. Dev > Bots > Bot folds cycles the Studio opponents through Mint Condition, Jack in the Box, Stuffing Burst and Classic, including future spawns. This leaves human choices unchanged. A normal enemy fold uses the attacker's setting. For a quick check, use Dev > Match > Fold cam (a bot folds you).

From the desk use Dev > Match > Test Jack in the Box or Test Stuffing Burst. This launches a plane and uses the existing server hit path. When the test is solo with bots disabled, one temporary opponent called Button appears and leaves after 16 seconds. The test button forces the attacking bot's effect for this one hit. Try a normal solo crash too. For an outgoing test use Dev > Bots > Spawn bots and Dev > Match > Fold a bot.

In the main menu, open Free Stage 35 or Premium Stage 45 in Flight Pass to equip an earned effect or go back to Classic. Jack takes priority once earned if the player has never made a selection. Explicit choices always take priority, including Classic. The [Looks binder](../looks/README.md) lets players replay a fold on the current plane.

## Royal Stamp

Checkmate ownership unlocks Royal Stamp in Looks > Fold Effects. Crown Chaser alone grants only the trail. The existing choice stays selected until the pilot equips an effect. Take off returns to Classic. The attacker's chosen effect plays on the defeated plane. A solo crash uses the pilot's own choice. This is independent of the [wake's checkerboard](../checkmate/README.md#captured-pieces).

[RoyalStamp.luau](RoyalStamp.luau) reuses the five Checkmate queen and jewel meshes. The tilted board follows the viewer's angle. The renderer tries alternate banks, shifts and scales against the room, checking the board and upper travel separately. The entire assembly moves in one local frame. It compresses the actual appearance copy, ripples the squares, then clears before Fold Cam. Reduced detail uses fewer impact shards. The binder uses the same motion without sound, camera kick or competition for live slots.

Use Test > Looks > Test Royal Stamp for a one-hit opponent override. For outgoing folds equip Royal Stamp and use Test > Fold a bot. Run [check.py](check.py) with `--royal`, then `--royal --low` at the desk. See the [checks](../../../docs/playtests/2026-12-20-checkmate.md#royal-stamp).

## Cut to Pieces

In ThreeMaps equip Cut to Pieces under Hangar > Customize > Looks > Fold Effects, then use Dev > Match > Fold a bot. Any Paper Shredder owner can equip this with any skin. The [effect](CutToPieces.luau) takes the defeated aircraft into a counter-rotating pair of cutting drums. It reuses the approved roller geometry. Less detailed folds use round drums. The attacker's effect wins a credited fold. A solo crash shows the pilot's own finish. Only a credited fold against another pilot gets the scoring cue. See the [trial instructions](../paper-shredder/README.md#full-flight) and [test results](../../../docs/playtests/2026-12-19-shredder.md#cut-to-pieces).

The game mixes a short section of the free Pro Sound Effects [paper shredder](https://create.roblox.com/store/asset/9125724589) with the existing [paper tear](https://create.roblox.com/store/asset/9125724621). Run `python -B future/update-one/fold-effects/check.py --shredder` at the desk. Repeat with `--low`.

## Oof!

Use Dev > Looks > Test Oof! at the ThreeMaps desk. Customize > Looks > Fold Effects has a silent replay. Selection is for the unlocked test account only. It uses the same attacker rule and solo crash fallback as the other signature effects.

[Oof.luau](Oof.luau) keeps the victim's plane and any actual rider. On the hit at 0.36 seconds the victim hears the official sound through the game's normal volume settings. Nearby observers hear a positional version. The ordinary Noob Blade death cue defers to the signature for this event. The attacker's sword slash remains independent.

Existing panels separate as they are. Wide one-piece skins get temporary cuts across the wings and down the body with the original paint coordinates and shading. Each renderer retains at most two source sets and releases them on retirement. When the source has not loaded or cannot be split, six loose blocks in Noob colors stand in. The full presentation uses the rider's tumble settings and the game's sphere sweep for a dull bounce. Reduced pieces use gravity without collision queries. All copies go before the Fold Cam starts.

Run [check.py](check.py) with `--oof` at the Noob Blade desk. Add `--low` for reduced quality or `--fits` for the starter profiles. [Studio results](../../../docs/playtests/2026-12-18-oof.md).

## Soul Snare

From the ThreeMaps desk, Dev > Looks > Test Soul Snare triggers the real bot fold. Customize > Looks > Fold Effects plays it with any plane. Selection lasts for the local unlocked session only. An attack uses the credited pilot's effect, and a solo crash uses the victim's.

[SoulSnare.luau](SoulSnare.luau) reuses the trail's soul, wisps and ring links. The spirits climb out of a twisting 3D funnel and turn toward the viewer. Four chains shoot up together at 0.53 seconds, wrap over the display copy and lock at 0.71. After the initial jolt the hold stays still. The yank starts at 1.76. The copy passes through the lip before disappearing at 2.01. The portal closes at 2.32, followed by a ripple. Cleanup is at 2.72. Only the victim gets the camera and screen effects. Reduced Shake suppresses the kicks and zoom punches.

The active renderer uses one compact, continuously deforming color surface for all visible openings. The binder has its own lifetime. When mesh memory is unavailable or the first fold beats preparation, descending layers of the existing ring mesh stand in. Keep the lip clear of the floor by raising only the display. No game physics or damage changes.

Run [check.py](check.py) with `--snare` and again with `--snare --low` for the 12-plane check including an artificial desktop one stud below the pilot. [FlightTest results](../../../docs/playtests/2026-12-18-soul-snare.md).

## Crystallized

At the ThreeMaps desk choose Dev > Looks > Test Crystallized for a bot to fold your plane. Use Customize > Looks > Fold Effects to replay the effect on your current aircraft. Equipping it on the unlocked test profile applies it to outgoing folds and solo collisions for that session.

[Crystallized.luau](Crystallized.luau) freezes the victim's actual hull under growing facets from the Shard Dust mesh and texture. Each fold grows from uneven clusters, with a dominant shoulder, lower branches and short broad facets at the roots. The crack paths follow the new clusters. Mint Condition and this effect read the same seventeen width and roof samples for each measured hull. The copied plane keeps its colors, materials and surface art until breakup. Paper kits use the actual center fold and wing heights when available. Crystal Jet and Wind-Up Rex use extra [surface measurements](crystal-surface.json) from their bodies so the floating stones, key and jaw cannot lift the splits above the wings. Run [measure_crystal.py](measure_crystal.py) after changing the R09 jet, the Rex body or their widths. The samples give the two skin heights in percent of hull depth. A missing surface moves the root inward. Unmeasured builds use the paper profile stretched to the visible part bounds. If the shared trail mesh is still loading, simple wedges stand in for one presentation. Each dark split has a faceted core. Its sides rise and roll apart. Overlapping translucent facets spread from the same roots toward the nose, wing edges and tail. The original paint remains under them. Reduced detail keeps one raised side per split and fewer layers. The first tall crystals push through after 0.32 seconds. The fissures flare at 0.96 seconds and break at 1.42 seconds with the Crystal Jet's glass sounds. Only the folded pilot gets the camera impulse and screen tint. Reduced Shake suppresses the lens punch and kick. The binder returns to the frozen pose after playing.

Run [check.py](check.py) with `--crystal`, then add `--low` for the reduced load check or `--fits` to exercise the [shape fixture](MintCheck.luau). [Studio checks](../../../docs/playtests/2026-12-18-crystallized.md).

## MooFO

Use Dev > Looks > Test MooFO at the desk to see a bot abduct your plane. The unlocked test profile can equip the effect in Customize > Looks > Fold Effects. The binder replays the getaway before holding a view of the abduction. No permanent unlock.

[MooFO.luau](MooFO.luau) takes the same TrailCow parts and beam rings as the UFO trail. [cow_face.py](cow_face.py) updates that one model in the local [FlightTest builder](../flight_test.py). The original front and side pupils could give the cow three visible eyes. The two corner eyes now have continuous white borders and highlights with a black patch on one side. Keep this change on the shared asset.

The cow hovers above the copied aircraft and emits a short, green tractor beam. The plane shrinks and twists up into the cow. The beam cuts off, the cow banks, then a short dash and fast shrink create the getaway. The victim gets the camera and color response. Reduced Shake removes the kick and lens punch. Use [check.py](check.py) with `--ufo` and `--ufo --low` to check the cow, beam, ceiling, cleanup and lobby budget. [Studio results](../../../docs/playtests/2026-12-18-moofo.md).

## Pixel Panic

From the existing ThreeMaps desk, use Dev > Looks > Test Pixel Panic to have a bot fold your plane. Customize > Looks > Fold Effects on the unlocked Studio account also offers replay and session equip for outgoing folds and solo crashes.

[PixelPanic.luau](PixelPanic.luau) samples the visible parts in aircraft coordinates. It estimates the wing taper from part bounds and quantizes thin sheets and taller bodies into a grid. A special skin with one large mesh gets a coarse outline. Edge rows convert first. The grid holds briefly and flies apart at 0.57 seconds with a camera impulse, pixel sounds and a cyan flash. Every fourth cube splits into three pieces. Reduced Shake removes the kick and lens change and softens the flash. The binder frames the block spread without applying live screen effects.

The full version allows up to 112 starting cells, reduced up to 44. No new external art or hitboxes. Run the [load test](check.py) with `--pixel` and `--pixel --low` at a full test desk. [Flight and load notes](../../../docs/playtests/2026-12-18-pixel-panic.md).

## Blossom Break

Choose Dev > Looks > Test Blossom Break at the desk to see an enemy use the Crane fold. On the unlocked trial account choose Customize > Looks > Fold Effects to replay or equip it for solo crashes and outgoing folds. No new unlock or purchase.

[BlossomBreak.luau](BlossomBreak.luau) hinges the copied wings, tucks nose and tail into the center, then closes a bud around the last folds. After a pause the flowers open in a burst at 0.69 seconds. Paper snaps, recoil, a pink flash and a shower of loose petals mark the impact. The lens punch and kick respect Reduced Shake. Fold Cam waits for the presentation. [Test results](../../../docs/playtests/2026-12-18-blossom-break.md).

The three heads reuse the [measured Crane weapon](../../../.planning/skins/crane/gun/stem/build.py). [extract.py](crane/extract.py) runs in background Blender and retains the folded fronts, reverse flaps, gold center and UVs up to the stem boundary. The closed [bud](crane/Bud.mesh) has 100 triangles. The [half-open](crane/Half.mesh) and [full](crane/Bloom.mesh) heads each have 230. [stage.py](crane/stage.py) reuses the original paper drawing paths to produce [rose paper](crane/Rose.png) alongside the Crane's indigo paper.

ThreeMaps uses the [approved mesh and paper IDs](../assets/registry.json). The local staging tool is only for future art changes. Exercise the saved build with `check.py --crane` and `check.py --crane --low`.

## Dragonfire

From the desk in ThreeMaps use Dev > Looks > Test Dragonfire to be folded by a bot. For outgoing folds and solo collisions, use the unlocked trial profile and Customize > Looks > Fold Effects > Dragonfire. The bot selector can also cycle to Dragonfire. This is a session preview. No new item or permanent grant.

[Dragon.luau](Dragon.luau) ignites a copy of the victim, then snaps its parts inward before the burst at 0.46 seconds. Hot Rod's flame texture and the Dragon Embers coin mesh are reused. Cold starts can show gold discs while that mesh loads. A light and fire plume accompany the departing pieces. The local camera adds a warm flash, recoil and a change in field of view. Reduced Shake softens the flash and removes the kick and lens punch. The binder uses the same motion and holds a pose for replay. [Studio checks](../../../docs/playtests/2026-12-18-dragonfire.md).

## Mint Condition

[Option C measurements](../concepts/fold-effects/Mint.html) | [Studio results](../../../docs/playtests/2026-12-18-mint.md)

[Mint.luau](Mint.luau) uses a 24 by 15.84 stud printed backing with a real cutout, four raised foil stars and the original aircraft. Keep the silhouette at most 14.40 by 11.04 and cap its height at 5.50. The aircraft winds back and accelerates into the card at 0.48 seconds. It recoils off the backing. The film hits wide at 0.865 seconds and pins the aircraft. Its flange then draws inward from nose to tail over 0.264 seconds, followed by the crown. The stamp lands at 1.62 seconds. The camera uses a longer focal length to keep the nose and fin inside the projected edges. The effect ends at 2.81 seconds.

- [Authoring source](mint/author.py) produces the [card](mint/Card.mesh), [star](mint/Foil.mesh), [sticker](mint/Stamp.mesh), [mold](mint/Shell.mesh), [card stock](mint/Stock.png), [lettering](mint/Label.png) and [reflection texture](mint/Shine.png). ThreeMaps uses the [approved assets](../assets/registry.json). Only the deforming shell needs an editable mesh. The authoring tool uses the vault's PilotCards/Kalam-Bold.ttf.
- One shared mold topology, 2,468 triangles. Each admitted fold borrows a separate instance so simultaneous shapes can differ. Deform the fixed vertices only while forming the plastic. Keep one ready while equipped and grow on demand up to the existing presentation limit. Return instances at completion, then destroy all when the last wearer and effect have left. No server geometry.
- [Widths](mint/widths.json) are normalized outer reaches at 17 pins, taken from the measurement book. [Heights](mint/heights.json) are center and outer clearances in percent along the same axis. These are conservative guides from existing source surfaces with hand adjustments for articulated shapes. The starter paper panels buckle separately. Moving parts of rigid skins freeze with the copy. Unexpected paper kits widen by their part bounds.
- Run the [shape check](MintCheck.luau) with `python -B future/update-one/fold-effects/check.py --fits` from the starter desk in a match. Use `--mint --walls` to test the impact and moving plastic against the [wall fixtures](WallCheck.luau). Use `--mint` in place of `--fits` for the three-wave test. Add `--low` or `--plush` to check reduced slots or Cursed Plush.

## Runtime budget

[FoldEffects.luau](FoldEffects.luau) reads equipped effect IDs after joining. A shared renderer starts once for each effect in use. A three-second grace absorbs respawns. A departing wearer cannot cancel an active animation. Release pooled parts and templates on exit or after the grace period and the last active instance. The Plush can still need its cotton on its own.

The manager batches one frame of fold requests. Local defeat comes first, followed by credited outgoing folds, then nearby events. A normal client gets one detailed slot and two reduced slots. Low quality uses two reduced slots. A background request that misses the budget uses a few shared paper shreds. A non-local event beyond 460 studs skips the special display. The inactive pool holds at most 244 props across effects and at most 72 of any one kind per effect. All limits are FlightTest tuning. Use [the checklist](../COSMETIC-CHECKLIST.md) for new effects.

## Repeat the load test

Use the local ThreeMaps place in Play with one starter plane at the desk and 11 bots. From this worktree run `python -B future/update-one/fold-effects/check.py`. Append `--jack` for Jack in the Box, optionally `--plush` to fit 12 Cursed Plush copies or `--low` to exercise reduced presentation limits without changing device settings. [The runner](check.py) reads the saved presentation code from the place and runs a temporary [client test](LoadCheck.luau) against that code. It never modifies the place, sends game actions or changes scores. The test instances are behind the camera. It exercises creation and movement costs, not screen fill. The 50 catalog stand-ins contain no art. For real gameplay counters, set the client workspace attribute MeasureFolds to true and read the Fx_ attributes on workspace.PlaneDeaths. Turn off the diagnostic flag afterward.

See [the measured results](../../../docs/playtests/2026-12-18-fold-load.md) and the [decision](../../../docs/decisions/2026-12-18-fold-budget.md).

Run `python -B future/update-one/fold-effects/check.py --walls` for [nine clearance fixtures](WallCheck.luau) with a starter plane at the desk. Tests use temporary local walls away from the match. The incoming hull can already be touching the building during its first 0.24 seconds. Loose paper and impact marks can cross a surface.

## Toy box impact timing

The painted panels use a private copy of the room's wood finish at toy scale. Remove it when the last wearer leaves. The base appears first and the flattened panels hold until 0.37 seconds. The side pair connects just before the front and back at 0.65. The lid locks at 0.785. The handle turns once from 0.92 to 1.48. After the bell the lid pops at 1.65 seconds. The box recoil drives the local camera via Deaths.foldKick. Reduced Shake suppresses that camera movement. Box motion, the wood and latch sounds and the short gold impact marks still play.

## Implementation

- [Jack.luau](Jack.luau) uses the [measured toy](../concepts/fold-effects/Jack.html). The folded pilot's visible hull shrinks between four hinged walls. A single crank revolution and bell cue precede the spring. The costume has a separate fit for each whole shape and one shared fit for paper prints. Normalize the larger horizontal dimension to 1.91 box widths. The Y fractions count up from the bottom and Z fractions count back from the tip. The rotating spring end tracks the ship. The hat rotates across the hull. Any new mount naming scheme must also pass the weapon exclusion check. The folded toy banks and drifts around an anchor selected once at impact. Check space for the flat cross, lid, crank and extended plane. Compare the forward angle with turns of about 15 degrees either way. Use the hit surface normals to move clear if rotating alone cannot work. In a tight enclosure the fallback is best effort. Return after 2.80 seconds. [Studio results](../../../docs/playtests/2026-12-18-jack.md).

- [install.py](install.py) adapts the offline build after the Plush and orbit steps. The server uses credited ownership and sends the result in the death event as well as on the defeated model. The normal paper hit is suppressed only for the final impact of a custom fold.
- [StuffingBurst.luau](StuffingBurst.luau) compresses the plane before releasing the approved tufts and Loose Threads buttons, stitched patches, wedge stars and striped cylinder cords. All pieces are solid geometry. Gravity, air resistance and arena sweeps animate the groups. The camera follows their average position until cleanup at 2.53 seconds. Only the contact samples hit the scenery. The loose pieces have no gameplay collisions. The pop and flutter reuse existing sounds. The renderer borrows props from the shared manager.
- [FlightPass.luau](../FlightPass.luau) stores the selection with the profile extensions. The [pass checks](../PassChecks.luau) run in a fresh ThreeMaps server before entering a match or enabling the unlocked account.
- The Fold Cam waits for client completion, with a 3.2-second failsafe. Classic keeps its usual delay. Do not advance the camera using only elapsed server time. Recheck multiple simultaneous folds and walls on a phone before release.
