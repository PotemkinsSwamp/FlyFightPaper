# Update 1 vault only

## Since Alan last checked

- [Room clock and parallel trial](../docs/playtests/2026-12-20-room-timing.md) in ThreeMaps. Calm 48.8 FPS, erupting 43.7 FPS. No steady 60 or standalone Player result. Kept the serial path for trail meshes.

- [Player camera pass](../docs/playtests/2026-12-20-chase.md) saved in ThreeMaps. Real 12-second flights averaged 57.9 FPS calm and 41.1 erupting. Still below steady 60.

- [Mythical trails and combat](../docs/playtests/2026-12-19-shredder.md#mythical-trail-and-combat-retest) are saved in ThreeMaps. Eruptions averaged 30.8 FPS in short flight samples and 58.9 from the fixed camera. Chase performance is still the main issue.

- [Eruption CPU check](../docs/playtests/2026-12-19-shredder.md#eruption-cpu-check) saved in ThreeMaps. Fixed view reached 50.8 FPS during eruptions. Short flight check reached 43.6 FPS. Keep the 60 FPS target open.

- [Projectile drawing and retest](../docs/playtests/2026-12-19-shredder.md#projectile-retest) in ThreeMaps. Slow frames were less frequent. Still below steady 60 FPS. Overall Studio memory did not fall.

- [Fresh ThreeMaps benchmark](../docs/playtests/2026-12-19-shredder.md#fresh-studio-and-matched-eruptions) with streaming restored. Edit memory fell from 6.7 to 3.9 GiB after restart. The fixed view averaged 51.4 FPS calm and 36.6 during eruptions. Lab transfers still hitch.

- [Paper Shredder](../docs/playtests/2026-12-19-shredder.md) is saved in ThreeMaps. Dev > Match > Paper Shredder on / off enables the local trial. Try Fold a bot. Review Cut to Pieces and the shredder sound. [Meteor and trail changes](../docs/playtests/2026-12-19-shredder.md#object-isolation) are saved. [Full Mythical tests](../docs/playtests/2026-12-19-shredder.md#full-mythical-eruption) still miss 60 FPS. [Distant effects](../docs/playtests/2026-12-19-shredder.md#distant-trail-comparison) now use cheaper draws. [Runtime research](../future/update-one/performance/RESEARCH.md) covers idle RAM, map storage and the next paired tests.

- [Toybox finale](../docs/playtests/2026-12-19-toybox-polish.md) now uses the measured skin sizes, animated sets and matching mystery silhouettes. Test the final stages in Flight Pass. Foreground and phone performance remain open.

- The [eight signature folds](../docs/playtests/2026-12-19-signature-folds.md) are available to skin owners in ThreeMaps. Equip one under Hangar > Customize > Looks > Fold Effects.

- [Toybox Takeover](../future/update-one/README.md) has all five approved emote icons on Roblox. The classroom spotlight and Flight Lab backgrounds, skin framing and Soul Snare revisions are in the existing ThreeMaps FlightTest.
- [The integration run](../docs/playtests/2026-12-19-update-one-integration.md) covered four votes, a full timed team round, all three maps, Prestige, both tracks and seven mock reconnects.
- [Unspent boost minutes](../docs/decisions/2026-12-19-pass-boosts.md) now belong to the pilot. The fresh client and server passed the checks after reopening.
- [Staged room transfers](../docs/playtests/2026-12-19-update-one-integration.md#full-transfer-retest) reduced stalls. Leaving Science Lab still has a hitch. Foreground performance, real phones and multiple clients still need testing. Mock records cannot prove live cross-server persistence.

## Current step

[Backlog 05](../future/update-one/BACKLOG.md) is in progress. Keep the [release gates](../future/update-one/INTEGRATION.md) open. Use science-lab/FlightTest/ThreeMaps-FlightTest.rbxlx only. Play starts with a disposable account. First Fold is unchanged.

## Waiting on Alan

- Fly through a crowded eruption and across Snow Day with FlightTest in front. Check turns past trails and the busiest views.

- Try the three maps and watch the desk return, winner announcement and handoff into the next room. Compare the lab entrance and the return to Snow Day.
- Check the [five prints](../docs/playtests/2026-12-19-pass-preview.md) in Flight Pass. Hover on Premium 40 for Jack Attack.
- Check title fit on a phone and a wide pilot name before rollout.

## Decisions to review

- The [Prestige pace](../docs/decisions/2026-12-12-prestige-economy.md), level payouts, achievement targets, pass costs and season calendar need beta data and final approval.
- Desk and hangar decoration and launch effects remain in [Update 2](../future/update-two/README.md). The [cosmetic plan](../future/update-one/COSMETICS.md) keeps exterior displays prominent.
