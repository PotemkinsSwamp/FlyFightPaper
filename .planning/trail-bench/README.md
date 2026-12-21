Studio Edit benches used on 2026-12-20 (docs/research/ENGINE-COSTS-2026-12-20.md). They never start Play and clean up after themselves.
Run a made file with: T=80 FULL=1 python tools/studio_cli.py execute_luau '{"studio_id":"<id>","datamodel_type":"Edit","timeout":70,"code":"<file>.lua"}'
- engine.lua, engine2.lua: what one kind of change costs the engine (5,040 pieces, meshes, picture cards). Under a minute each.
- mk3.py DIR OUT.lua kind,kind match|one: old trail code (commit 917d3e7d3) against today's files, 12 planes in a close dogfight or one alone, with the longest frame while starting. mk2.py is the same without that; mk.py spreads the planes wide.
- mklook.py DIR OUT.lua kind,kind LANE SECONDS: old above new, flying together, for a photograph (make DIR/b0.lua with `mk.py DIR DIR/b0.lua x match` first; take the picture with studio_cli.py screen_capture while it flies).
Kinds are the `effect` names in config/trails.json. At most about 7 kinds a run, or it goes past a minute.
- mk4.py OUT.lua kind,kind COMMIT: the same bench, old = any commit against the files on disk, each flown twice in turn, and what is posed, resized, faded and tinted a frame.
- mklook4.py B4.lua OUT.lua kind DISTANCE SECONDS: after mk4.py, the old trail above the new, the same flight, seen from DISTANCE studs.
