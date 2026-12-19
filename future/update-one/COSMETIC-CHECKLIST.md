# Update 1 cosmetic checklist

Apply when adding or revising a skin, trail or fold effect. Keep test-only art and checks in the vault. See the [approved art rule](assets/README.md) and [release checklist](INTEGRATION.md).

## Looks and signature effects

- [ ] For Mythicals and Secrets, add the signature fold to FlightPass.signatureSkin and the expected pairs in [SignatureChecks](looks/SignatureChecks.luau). Test both old and new owners without developer unlocks. Check the [agreed directions](../../docs/decisions/2026-12-18-looks.md) first.
- [ ] Give the fold a legible buildup, a decisive impact and a short aftermath. Coordinate camera, screen effects, motion and sound at the hit. Test from the folded pilot's view with Reduced Shake on and off. Spectators see the action in the world without getting the victim's screen effects.
- [ ] Get the fold motion approved in flight before drawing the icon. Use a recognizable frame, classroom paper, crayon marks and simple shapes. Check it at actual binder size alongside the other prints.
- [ ] Where a card shows a paper plane, use the [menu dart](../../assets/ui/mainmenu/ready/plane.png) as an independent layer. Place props at the nose, center fold or rear attachment and check that the connections read at card size. See the [print layers](looks/README.md#card-art).
- [ ] Confirm the correct section, drag or replay, slot changes, Owned only, re-entry, locked access and cleanup in [Looks](looks/README.md). Never reveal an unearned Secret through a thumbnail.

## Loading and reuse

- [ ] Reuse existing Roblox IDs, materials, sounds and native shapes. Keep large props out of the initial payload. A catalog listing or ownership alone must never build its fold effect.
- [ ] Register a new fold with the [shared manager](fold-effects/FoldEffects.luau). Give it a stable server ID, one lazy factory and a small fallback when art is still arriving. The factory must not wait for an asset on the render thread. Clean up late responses if the last user left during loading.
- [ ] Prepare one copy of a resource per equipped effect after joining. Share it across pilots. Keep assets shared with a skin alive while either consumer uses them. On exit or after the last wearer leaves, finish active animations and dispose of unneeded templates, pooled parts, event connections and references.
- [ ] Keep the skin's normal visual model as the source. For costume effects, record tip, crown, underside mount, rotation and normalized scale in that skin's local coordinates. Reuse a default fit for standard prints. Review each unusual silhouette. Never store a permanent model per skin and effect pairing or clone the whole lobby on join.
- [ ] Only copy the visible plane for a selected presentation. No scripts, hitboxes, collision, touch or query interaction on cosmetic pieces. Preserve normal weapon and damage rules. Check player, bot, attacker credit after a crash, solo crash, simultaneous trades and Classic.

## Rendering and cleanup

- [ ] Deliver full, reduced and excess-load options. Follow the shared priority order and pool limits in the [runtime guide](fold-effects/README.md). Test both close and distant views. Never drop a local presentation to play an unrelated one.
- [ ] For [Jack in the Box](fold-effects/Jack.luau), check the hull after ordinary mounts, copied skin mounts, boosters and themed guns have been removed. Verify anchors in the closed, spring and settled poses. Check bells, wings, lid clearance, HUD occlusion and floor contact.
- [ ] Check the Fold Cam waits for completion, including an early refold and interrupted animation. Do not extend the four-second minimum return. Stop sounds and motion and remove camera ownership on cleanup.
- [ ] Validate equip, unequip, account switch, last wearer leaving, late join, respawn, map change and cancellation during a load. Check the same scene before and after. Zero retained props after release is an application check. It does not prove that Roblox has evicted cached textures.

## Memory test before signing off

- [ ] On a clean local launch check the menu and a 12-plane Classic lobby prepare zero special folds. Test one, many sharing one, mixed IDs and no wearers. Include a separate device and a second player before release.
- [ ] Run the [full-lobby test](fold-effects/README.md#repeat-the-load-test) before approving each effect. Include the heaviest available skin, 12 simultaneous requests and repeated waves. Verify local priority even if it arrives last. Test true low graphics separately. Track active and pooled parts, memory by tag, total memory, frame time and time to start. Check after cleanup and after sustained play. Investigate growth before accepting it.
- [ ] Record the place, map, hardware/client, number of bots and real users, actual versus simulated folds and outstanding device tests. Do not extrapolate an empty test factory to the memory cost of a finished cosmetic. Track other preload costs independently. Never make new cosmetics depend on loading the whole catalog.
