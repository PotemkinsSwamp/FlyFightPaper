# Trail flight reviews complete

**Labels:** kind=product · lane=trails · branch=main · issues=none · areas=src/client,config/trails.json,.planning/skins/trails
**Time:** 2026-12-09 16:01 -05:00

★ START HERE: Alan approved Leaves with visible wind, closing the concept list. Check which approved effects are reachable through ordinary equipment before changing any more art. Start with a fresh private Play and compare the equipped result to the review.

## STATE
- Main through 5786ed216 was copied and pushed by the project hook. Check git log -1 and git status before editing. Other work is concurrent.
- All 18 trail checks passed in the private Studio client with the current modules. With tests synced, run require(game.ServerStorage.FlyFightPaperTests.unit["Trails.spec"]).run() on the Play server. Full suite and full-match performance remain unverified.
- The review session was left on Leaves in manual control. Stopping Play clears its overrides. No place rebuild, release or purchase changes here.

## NEXT ACTION + PLAN
- Compare ordinary equip, hangar and flight with the approved previews. Identify missing connections, particularly the four Mythical studies. Coordinate with the skins owner before integration. Then check a second client and measure a full match.
- Stop appearance iterations unless Alan requests changes or the equipped result differs.

## DECISIONS & WHY
- See docs/decisions/2026-12-09-trail-flight-looks.md. The four Mythicals and ten other looks were reviewed here. Rocket Smoke was handled separately.

## CONSTRAINTS / PRINCIPLES
- Follow AGENTS.md and existing holds. Keep manual controls and review one effect at a time. No review videos requested.

## CARRY NOTES / GOTCHAS
- Preview scripts can supply assets and override equipment. A working solo preview alone does not establish availability. Finish loading preview.py before requiring its modules for tests.
- Check editable mesh fallbacks and frame cost, especially overlapping transparent effects. Keep the existing artwork shared.
- No delegated agents in this review. Total elapsed time and usage unavailable.

## WHAT SHIPPED / OTHER QUEUED
Trail review history in this pass, newest first.

- 5786ed216 Show the gust carrying the approved Leaves trail
- e202aa722 Carry folded leaves, twigs and leafy sprigs on shared gusts
- 18df3c4ab Let green leaves flutter along turns and turn yellow as they drift away
- 4e88fac07 Record approval of the slower Notebook Doodles pencils
- b3b2fdbd2 Steady the pencils and let each sketch drift away after the tip lifts
- 2866aca28 Let two tiny classroom pencils draw each doodle as it joins the spirals
- 4f467254d Rotate both graphite spirals and their doodles around the flight path
- 106ea3070 Slow the doodles along both pencil spirals without thinning the trail
- 52a334f15 Carry notebook doodles on mirrored graphite spirals
- c0d010e25 Bounce the pencil trail through twice as many randomly spaced doodles
- f7490c330 Carry the approved Tie-Dye spirals across the crystal lattice
- fbc2e2d45 Turn nested Tie-Dye crystal lattices in opposite directions and soften the outer layer
- a1dbd4038 Wrap psychedelic Tie-Dye spirals around a continuous 3D flight trail
- b53a7ba16 Spread four shuffled ink colours into overlapping Tie-Dye blooms
- 6c46ea412 Join the approved volcanic clouds into rolling banks of ash
- 298db405b Thicken volcanic ash and spray hot sparks from the exhaust
- ad2e19367 Roll rounded soot clouds around the fire in the Volcano trail
- 31e0f3b9b Send molten rocks through a rolling black ash plume on Lava
- 012328b91 Wind the flat treasure map route around the sand plume
- 6d94a128b Give Treasure Path solid brown dashes and slowly tumbling red X marks
- 68e509f03 Draw Treasure Path in brown ink and red X marks over winding parchment dust
- 215a7c370 Fan Graffiti paint into five mist bands with matching drops
- a9a42c95e Start the approved pink-to-white Cherry Petals trail inside the tail opening
- 5355c9976 Let Cherry Blossom petals flutter through a continuous pink haze
- 5ec8bf41b Ripple Pirate sails and let the flag trail opposite steering
- 6f56da094 Give Pirate a foaming seawater wake and slow glinting coins
- 217aa9224 Show Pirate with the existing Coin Spray in the shared flight preview
- c44ca2ee2 Soften the approved Bumblebee plume and slow its flowers through dense pollen
- 1095d54c4 Slow Bumblebee flowers and spread visible pollen through a wider fading plume
- 307479120 Give Bumblebee one continuous twisting pollen plume that clears the chase camera
- af1f66807 Preview Bumblebee with the game's Pollen Bloom trail
- 9f3068fa3 Preview Mech with twin steam vents, tumbling nuts and bolts, and orange sparks
- 90ef1af0f Record approval of Phantom and all four Mythical trail previews
- 91bde7c8c Animate Phantom's cloth joints and let hovering flames trail through turns
- a936a0cd3 Wrap Phantom's shorter spirit wake in emerald and keep trail tests free of bots
- aab76cca6 Keep the first Phantom wake study and record Crystal Jet approval
- 7497566d7 Double the speed of glitter along the Crystal Jet spiral
- 8ec2b4116 Twist the Crystal Jet colours and glitter together and soften the fragments
- e0fadb2fa Give Shard Dust the jet's painted facets and turn the colours within the visible wake
- 55665e4ca Pull the cow steadily toward the UFO through turns
- 55e35e2a8 Build the cow from Roblox blocks and slow its lift into the UFO
- 49157a47c Keep Alan's approved Pixel Burst and the UFO flight preview

## KNOWLEDGE UPDATED
- System notes cover rendering. Decision and playtest notes record approval. The commit hook checks docs.

## POINTERS
- .planning/skins/trails/mythical-review/live/README.md has the review launcher, images and limitations.
- docs/systems/planes-and-hangar.md and tests/unit/Trails.spec.luau cover shared behavior.
