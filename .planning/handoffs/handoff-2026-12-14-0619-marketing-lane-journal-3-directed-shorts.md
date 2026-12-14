# HANDOFF — 2026-12-14 — Marketing lane journal 3: Alan's go for directed shorts overnight (with music versions)

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=src/client/Director.luau, tools/cut_clip.py, docs/plan/MARKETING-DIRECTED-SHORTS.md, docs/decisions/2026-12-14-clips-redo-directed-shorts.md
**Time:** 2026-12-14 06:19 -05:00

★ START HERE: journal checkpoint, the session goes on (Alan asleep; journal mode; compaction allowed). Goal: by the
time he wakes, "a bunch of clips, different ones, with choreographed cinematography, smooth camera angle
transitions", each also in a version **with music**. Next: build the staged-actor tool and the smooth camera in
`src/client/Director.luau`, a smooth recording method, then Short 1 "The chase" per the approved beats, then more
shorts. Done = reviewed clips in `D:\FlyFightPaper-footage\clips\2026-12-15-directed\` + review sheet + STATE.

> Read on demand: CLAUDE.md → this file → `docs/plan/MARKETING-DIRECTED-SHORTS.md` (rules, beats, the study) →
> `docs/systems/director.md` → [journal 2](handoff-2026-12-14-0527-marketing-lane-journal-2.md) (folders, helpers).
> Memories: sample-first-then-wait, studio-not-drawing, camera-work-on-fable.

## STATE
- HEAD `2087dc796` + this commit (main, pushed). Model: Fable (Alan switched it for the camera work).
- Alan's verdict on the first 21 clips: all redo ("way too choppy", too close, no direction or continuity):
  [decision](../../docs/decisions/2026-12-14-clips-redo-directed-shorts.md). His go (06:1x): "Yes go ahead, make the
  clips ... choreographed cinematography, smooth camera angle transitions ... Also create versions with music, don't
  worry about licensing ... im going to sleep now".
- **Main place** (`FlyFightPaper(First Fold)`, Studio in Edit, free): Alan chose filming there (today's town), never
  saving it. It has HttpEnabled, Rojo live-syncs `src/` into it (my Director edits arrive by themselves), the
  DirectorRelay is there. Its workspace attributes as found: DevAccountLevel=12, ClaudeRugPack=280/280,
  DevAccountPaper=3000 (leave them). Check it is in Edit and nobody's Play before starting mine; never stop a Play
  I did not start; never save.
- Test copy `ClipTest.rbxlx` (my Studio, PID 49636 at the time) still open: old town; fallback only.
- Helpers stopped; restart when needed: `python tools/director_files.py` (takes, port 8766), the keep-awake loop
  (`awake_loop.ps1` + `awake.flag` in the scratchpad; nudges only when idle 30+ s).
- War Thunder references and notes: `D:\FlyFightPaper-footage\references\warthunder\NOTES.md`.

## NEXT ACTION + PLAN (method is mine; these are the decisions already made)
1. **Actors = a staged take, not live bots:** the Director flies each actor along ordered waypoints with the game's
   own `FlightRules.autopilot` (real turn rates, banking), 60 samples a second, and writes a take: planes cast from a
   recorded take's attribute sets (`take3-ffa.json` planes: LoadoutData, YawRate, PitchRate, Speed), shots / hits /
   death written as the same combat messages a match sends (`shot` {id, owner, slot, weapon, position, direction,
   speed, expires, time}, `hit`, `end`, `death`), the fold by `State=DESTROYED` + `DeathCause="weapon"`. Why: exact
   choreography, instant re-runs, no edits to BotService (the beta lane's file). Honest label: staged with the game's
   planes, flight rules and effects, not a recorded match (the store-page video should stay with recorded matches).
   Add a path check (rays against the town) so no actor flies through a building.
2. **Camera:** every shot a move between two framings (offset and look target eased), follow lag, a little roll with
   the bank, orbit, a clear-view check; rules in the plan page (holds 2.5-4 s, fast only at the peak, one travel
   direction, plane about a fifth of the frame). Tall clips: camera rolled 90 degrees so the 2560x1080 screen gives a
   real tall picture; turned back in editing.
3. **Recording:** ffmpeg's own screen capture (`ddagrab` or `gfxcapture`, 60 fps, NVENC; no install) for the
   picture, Studio's `video_capture` alongside for the sound; line them up on the replay's first frame. Prove on a
   10 s test (no dropped frames) before filming. Music is held at 0 by the Director during replays (fixed).
4. **Music versions:** the game's own music mixed under the clip in editing (recorded once from the game);
   trending songs are added inside TikTok / Shorts when posting. No downloads of outside music.
5. Shorts in order: "The chase" (8 approved beats) → "One take" → "Dodge this" → others (rescue, formation of
   Mythicals, crash); each in a Mythical and a basic look; adversarial review against Alan's own faults (smooth?
   distance? continuity? direction?); morning folder + review sheet + STATE + final handoff.
**HOLDS:** saving or publishing the main place, uploads, posting, money, downloads of outside music or more clips.

## DECISIONS & WHY
- Staged actors instead of bot orders (above). Music = the game's own (no outside downloads; his "don't worry about
  licensing" covers apps adding music at posting).
- A sample is a gate (memory `sample-first-then-wait`): tonight's run has his explicit go.

## CARRY NOTES / GOTCHAS
- Studio's recorder dropped 300-600 frames a recording: not for picture any more.
- Each profile update re-applies the saved music volume: the Director zeroes `SoundService.Music.Volume` every frame.
- `execute_luau` returns one value; `DirectorControl:Invoke(action, ...)`.

## WHAT SHIPPED (since journal 2)
- `f1155131b` overnight-done handoff · `771d316f` decision note (redo as directed shorts) · `4fc6e3df` music held at
  zero during replays · `2087dc79` directed shorts plan · this commit

## KNOWLEDGE UPDATED
- `docs/plan/MARKETING-DIRECTED-SHORTS.md` (new), decision note + README, clip scripts marked superseded. Checker OK.

## POINTERS
- `src/shared/FlightRules.luau` (`autopilot`), `src/client/PlaneDeaths.luau` (`DeathCause`), `src/client/CombatEffects.luau` (`Effects.replay`).
