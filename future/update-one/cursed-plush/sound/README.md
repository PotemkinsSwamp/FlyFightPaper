# Cursed Plush sounds

## Try it in ThreeMaps

Use Dev > Sound > Hear all ten Plush guns for a pass at normal firing rates. The individual Plush button advances one weapon per press. [Listen offline](listen.wav) in order from pellet, popper, staple, thumbtack, spitball and rubber band through paperclip, crayon, eraser and pencil. The heartbeat and layered laugh close the demo. The four fastest weapons vary their pitch as you hold fire. Fly past a shot for the quieter flight sound.

Equip Cursed Plush and Loose Threads. Use Dev > Match > Awaken Plush in flight. See the [combo rule](../../../../docs/systems/planes-and-hangar.md#where-it-stands-2026-12-17) and [test limits](../../../../docs/playtests/2026-12-17-plush-sound.md).

## Rebuild

[render.py](render.py) edits recorded voice and Foley using FFmpeg, NumPy and SciPy. It also makes a spaced demo based on the weapon catalog. The demo omits the live class volume multipliers so you can hear the details. [connect.py](connect.py) checks each of the twelve recordings against the [registry](../../assets/registry.json) during the vault build and inserts its approved Roblox ID. A changed recording needs a fresh review. No local Studio sound cache is required. Finish with the [asset binding step](../../assets/README.md#rebuild) to set the ghost textures. Only the twelve finished recordings go to Roblox.

## Recorded sources

The takes folder contains four Type 1 recordings from Cici Fyre's [Female RPG Voice Starter Pack](https://opengameart.org/content/female-rpg-voice-starter-pack) and the laugh from fvcalderan's [Tiny creatures sounds](https://opengameart.org/content/tiny-creatures-sounds). Both packs list CC0. The mix trims, repitches and layers those performances with the game's existing emote sounds. Keep the raw takes out of Studio.
