# UFO round 8

Alan approved the placement in ../../rear-light-proposal.jpg and kept round 7's metal finish for now. This is a Blender review. No upload, Studio session or place change. The rendered result awaits his verdict.

## Rear lights

Removed both openings from the top surface. The trailing wall now thickens locally around each light and blends back into the thin edge. The short return immediately ahead of it changes on both faces. The silver bands, underside panels, plan outline, cockpit, body, fork and four front positions are retained. The two permanent lights are part of the wing mesh and glow map.

Centres are 125 either side of the middle on the 478 ruler. Each 16-wide metal bevel surrounds a 12-wide green lens. The edge of the glass is 2.35 inside the ring plane. Its curved centre reaches that plane. Both lights face backwards. They show inside the dark lip in the straight rear and chase views. The surrounding lip and twelve-sided rings look more angular than the drawing up close. The painted reference shows more exposed glass. The approved inset keeps the centre flush.

The first close render read too flat. Added a glass reflection and checked the close view again without changing halo strength. The comparison uses the actual dome crop and the rendered rear wall. Reviewed the page in colour and reduced grey. Final glow depends on Roblox.

## Checks

Reopened hull.blend. One mesh, 3998 triangles of 4000, all 49 shells closed, no disconnected parts in the overlap test. The five packed 1024 maps retain the round 7 pixels outside the previously unused lens tile. model.blend is the review scene with the four separate front lenses. Use hull.blend for the skin alone. The mirror omits Blender files.

check.py verified both seat depths, rear-facing surfaces, the unchanged non-wing parts and their mapping, front marker positions and finish. dimensions.py verified the retained bands and lights and all 94 fork end triangles. The projected overlaps against the old sheet are 0.9626 top, 0.9590 bottom, 0.7541 side, 0.6065 rear and 0.6081 front. The old sheet has thicker wings. The three approved cuts still measure 31.23, 24.24 and 11.68. Overall 478 by 415.65 by 70. Silver median 186/189/208 against 185/185/197 in the painting. Green 13/76/48 against 1/104/59. Lighting and materials match the previous review.

Run python -B make.py, then Blender in background with --python-exit-code 1 -P followed by the absolute blender.py path, then -- and the absolute r08 directory. Run python -B check.py, python -B dimensions.py and python -B ../../hot_rod/build/roblox_check.py r08. Keep r07 for the preservation checks.
