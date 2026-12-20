# FlightTest rendering

[Flight results and limits](../../../docs/playtests/2026-12-19-shredder.md#object-isolation). Use only the existing ThreeMaps local file. The [asset checkpoint](../assets/README.md) applies [tune.py](tune.py) to the place after the Shredder integration. No changes to the beta project or to hit detection.

## Runtime

- [clinker.py](clinker.py) reads the ten rigid panels in the original Eruption kit and packs their outward normals and colors into one shell. The asset registry holds the approved mesh. Recheck its center before replacing the kit. Keep the core separate for light and emitters.
- [Clinker.luau](Clinker.luau) prepares that shell once per lab setup. While unavailable the original model still works. Pooled meteors retain their scale, spin and flight. Move the cores and shells in one call.
- [Visibility.luau](Visibility.luau) keeps recording flight history when the whole previous and current trail are out of sight. Test the last drawn ash separately because distant ash already redraws at 20 Hz. Never cull a visible section or a preview. Keep the transparent boundary row live.
- Ordinary shot and pencil positions are submitted in batches. Themed shots still update immediately. No change to expiry, aim, damage, near misses or physics.

## Repeat the checks

Use the Studio client at the desk in a disposable local Play session. Never install the checks as game scripts.

1. In Science Lab, prepend the bound LabEvents source from the start of prepareShell up to the visuals function to [CheckRocks.luau](CheckRocks.luau). Run as one snippet. It checks every original corner and color against the Roblox asset, then alternates which of two groups moves first for 48 paired frames after warmup. The groups are out of view, so only compare movement time.
2. Run [CheckTrails.luau](CheckTrails.luau) from a stationary camera. Read each row as trail, pass, median and 95th percentile microseconds, skipped poses. The two front passes require zero skips, including the first frame after turning. Both rear passes must skip after the tail clears.
3. Trigger the live eruption and fly through a full lobby. Repeat in Snow Day during a blizzard. Record camera direction, number of active meteors, focus and traffic. Do not combine the podium, desk or background Studio with flight.
