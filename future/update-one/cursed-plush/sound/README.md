# Cursed Plush sound trial

## Try it in ThreeMaps

Use Dev > Sound > Hear all ten Plush guns for a pass at normal firing rates. The individual Plush button advances one weapon per press. [Listen offline](listen.wav) in order from pellet, popper, staple, thumbtack, spitball and rubber band through paperclip, crayon, eraser and pencil. The heartbeat and chime close the demo. Fly past a shot for the quieter flight sound.

Equip Cursed Plush and Loose Threads. Use Dev > Match > Awaken Plush in flight. See the [combo rule](../../../../docs/systems/planes-and-hangar.md#where-it-stands-2026-12-17) and [test limits](../../../../docs/playtests/2026-12-17-plush-sound.md).

## Rebuild

[render.py](render.py) uses the weapon catalog and synthesizes the clips. Run [cache.ps1](cache.ps1) with ThreeMaps open after a Studio update, then restart Play. This copies the twelve trial clips to the local Studio sound folder. [connect.py](connect.py) inserts the hooks during the vault build. Finish with the [asset binding step](../../assets/README.md#rebuild) to set the ghost textures. Follow the approval rule for the audio before any release. The offline demo stays local.
