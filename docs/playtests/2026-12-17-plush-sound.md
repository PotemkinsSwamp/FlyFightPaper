# Cursed Plush trail and weapons | December 17, 2026

## ThreeMaps FlightTest

- Checked Roblox approval and readback for six Loose Threads images and five mesh parts. Near and distant trails deformed in the turn test. Moving only the camera kept the yarn in place. Checked ordinary wool, buttons, stuffing, the combo signal, preview and return to wool.
- Used Dev > Match > Awaken Plush during flight. The trail showed the uploaded Curse texture while the heartbeat played. The existing server combo and client timer supply the [trigger](../systems/planes-and-hangar.md#where-it-stands-2026-12-17).
- Played Dev > Sound > Hear all ten Plush guns. All ten clips and the chord loaded and produced output. Check the [listening order](../../future/update-one/cursed-plush/sound/README.md).
- Sent staged shot and end events from a temporary test pilot through the real client renderer. All ten weapons kept distinct meshes, rendered both sides, loaded the flyby sound and showed purple light and wisps. The shot visuals had no collision, touch or query. They cleared after the end events. Removed the test pilot.

## Voiced weapon pass

- Replaced the synthetic shots with edited performances and existing emote recordings. Switched to a distinct local Studio folder to avoid playing a cached copy of the first sounds.
- Equipped the Plush and Loose Threads on the unlocked Studio pilot. In flight, the real held trigger drove both pellet guns. All six pitch values appeared. The client rendered 74 frames in 1.23 seconds during this solo check.
- Exercised the client shot function with the equipped plane for all ten weapons at catalog spacing. All 23 shots produced output, including the three staples and eight rubber bands. Checked the flyby and the full 2.75-second awakening too. All players returned to silence.
- Measured each weapon against the UFO recording before weapon weight. The loudest unadjusted clips peaked above three times the reference. Set a per-weapon gain in the vault builder.

## Roblox readback

Alan approved the voiced set while playing. The twelve Roblox IDs all produced nonzero output in a muted test group. Durations matched the edited WAVs to within 0.1 milliseconds, including the 124 ms rubber shot. The first positive samples came between 21 and 43 milliseconds. Gameplay volumes and device settings were unchanged by this check.

- Repeated the catalog check after binding Roblox IDs. All 23 shots, the flyby and the laugh produced output. The held trigger in solo flight produced 13 observed rubber shots with all six pitch values in 1.23 seconds at about 60 frames per second.
- The Guided Eraser waits for a server lock, so the solo launch with no target stayed silent. A staged server shot event on the same plane verified the approved spatial sound and its cleanup. A real lock on a second player still needs a multiplayer check.

## Still to check

Repeat with a second client, earn a real combo, extend it and check the distant sound cutoff. The staged events test the presentation, not hit registration.
