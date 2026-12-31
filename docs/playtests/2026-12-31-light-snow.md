# Snow Day with 12 Mythical planes | December 31, 2026

## What we tried

Private FFP UPD 1 Studio, Low, 2177 x 871, Airspace Control. Compare version 5 with the [winter changes](../../future/update-one/light-snow/README.md) published in version 10. One pilot and 11 bots. Two each of Dragon, Origami Crane, Pixel Invader, UFO, Crystal Jet and Phantom with their matching trails. All 12 were equipped on every check. Bots could fold, land and relaunch normally.

Five seconds per sample. Wide camera from (690,363,640) toward (-380,121,-390) at 75 degrees. For flight, launch from the desk with the chase camera and require the pilot to stay flying for every sample. Set the Play server's SnowRound clock to 8 seconds into clear weather (5 for launch) or 55 for a blizzard. Let the game calculate weather, cold and hazards.

## Results

| View | FPS before | FPS after | Slow frame before / after (95th percentile, ms) | Studio memory before / after (MB) |
| --- | ---: | ---: | ---: | ---: |
| Wide, clear | 110.3 | 154.6 | 12.32 / 9.36 | 4103 / 4273 |
| Wide, storm | 103.7 | 165.0 | 13.96 / 7.48 | 4032 / 4272 |
| Flying, clear | 84.3 | 103.2 | 15.41 / 13.04 | 4098 / 4297 |
| Flying, storm | 67.5 | 95.5 | 19.98 / 12.82 | 4048 / 4368 |

These are short PC samples. Server activity, bot positions, cached assets, round age, map trips and other programs vary. Storm flight followed a trip back to Snow Day. The later Studio session used more memory. This does not measure incremental mesh cost. Verify on a phone and over several rounds before making sustained performance claims.

Secondary Free-for-All runs gave 117 FPS flying clear and 105 in the storm. The wide storm varied from 94.3 to 127.6 at the desk. Excluded a flight facing a wall, a wide shot with a flying pilot and interrupted flights from the comparison.

## Checks

- Compared wide clear and storm frames, launch views and near and far snowman views. The wide Low view had six sections and 16 flake tiles. The distant snowman went from 538 visible parts to 30 at rest. He returned to 538 up close. Switching to High restored all 514 original snow parts and full ice.
- Fixed an expired shot reaction that kept the distant snowman at full detail. Checked again after a reaction. Retested Snow Day to Classroom City and back with all 94 ice routes.
- The release attribute can arrive one frame before the warning is drawn. In a 20-second check of four routes, all 2,995 highlighted and 1,515 falling point observations used full geometry. The server still owns hazard timing and impacts.
- Removed temporary mode, map and roster overrides. Checked 467 sources in Edit. Roblox confirmed the private publication. Public game unchanged.
