# Clip scripts and the overnight clip run

**Superseded for how clips are made (2026-12-14):** Alan asked for directed, choreographed shorts instead:
[the plan](MARKETING-DIRECTED-SHORTS.md). The first run's clips are unapproved drafts.

**Status:** written 2026-12-14 for Alan's overnight run ("keep building them, keep making scripts, building them,
recording them, use adversary review, base it off of clips you find online ... let's just get some good clips").
His answers (references yes, sound on with the music off, chase first, every script in several skin looks):
[decision](../decisions/2026-12-14-overnight-clip-run.md). Why these clips: [creative plan](MARKETING-CREATIVE-PLAN.md).
The tool: [Director](../systems/director.md) (first Play test passed 2026-12-14). Where they go:
[marketing plan](MARKETING-PLAN.md).

## The rules every clip follows
- **Real gameplay only:** every clip is a replay of a real recorded match (bots), with the game's own planes,
  weapons, skins, trails, shreds and crumples. No effect that isn't in the game. Skins on replay planes may be
  changed (the "dress" option): every skin shown is one the game sells or gives.
- **The recipe** ([creative plan](MARKETING-CREATIVE-PLAN.md#how-every-clip-is-built)): action in the first second,
  7 to 20 s for short clips, the game's exact name at the end, one line of text, nothing over the plane.
- **Two shapes:** tall 9:16 for TikTok, Reels, Shorts and Moments' style; wide 16:9 for the trailer and YouTube.
- **No screen writing** in the footage (the Director switches the game's screens off).
- **Nothing posts.** Clips land in a folder for Alan's morning look; posting is his tick.

## The looks (every script, Alan 2026-12-14)
Same replay, same cameras; only skins and trails change (the Director's `dress`), each skin with its own trail.
- **Look A, basic:** plain planes and Common skins with Common trails (what a new player has or gets soon):
  Flame Decal, Racing Stripe, Tiger Stripes, 8-Bit, Neon Grid, Checkered Flag; Confetti, Gold Stars, Mini Planes,
  Music Notes.
- **Look B, the best:** the hero in a Mythical with its own trail, the others in Legendaries with theirs. My first
  picks for "most receptive" (the review judges them from the chase camera): Dragon + Dragon Embers, UFO + Beam Rings,
  Pixel Invader + Pixel Burst, Crystal Jet + Shard Dust; Shark Jet + Water Spray, Rocket + Rocket Smoke, Mech + Steam
  and Bolts, Ninja + Smoke Bomb, Pirate + Pirate Gold. (Trail pairs to be checked against `config/looks.json`.)
- **Look C, a mix:** Rare and Legendary skins with a Mythical or two in the fight, for the "which one?" clips.
- The chase (S1) gets Look A and two or three Look B versions with different Mythical heroes. Secret items (the Noob
  Blade) stay out.

## The scripts
Each script says what moment to find in the recordings (the "finder"), the shots, and its variants. Times are
seconds into the clip. Hero = the plane the clip is about.

### S1 "The chase" (Alan's scene, 2026-12-14), 30 s and a 15 s cut
Finder: a hero chased (a plane within 80 studs behind it for 3+ s), then a dash low through the town or a hole, then
a fold by the hero within the next 15 s; ending on the hero's own death (shot down or a crash) if one follows soon.
1. 0-3 behind the hero, the chaser's shots streaming past (`chase`), then 3-5 looking back at the chaser (`back`).
2. 5-7 a second plane comes in: **version A** an enemy joins the chase (free-for-all take); **version B** a teammate
   comes to help (team match take). Camera: `wide` or `side` showing both.
3. 7-10 the dash: a still camera at the gap the hero is heading for (`pass`), it rips past.
4. 10-14 the reversal: over the hero's shoulder at its target (`shoulder`).
5. 14-17 the fold: `hold` on the shreds, then `chase` as the hero flies through them.
6. 17-24 a second fold if the take has one; angles keep changing every 2-3 s.
7. 24-28 the ending: the hero smacks into something or is shot down; **two versions** where takes allow.
8. 28-30 cut to the plane that got it (`chase` on the killer) or `wide` while the hero crumples; end card.

### S2 "Get off my tail" (reversal), 10-15 s
Finder: a plane shot at from behind that then gets behind its attacker within 8 s (the bots' fight-back turn).
Shots: `back` (the attacker on its tail) → `side` (the hard turn) → `shoulder` (now it's behind) → the fold.
Hook lines: "He thought he had me" / "Never chase a paper plane".

### S3 "Thread the needle", 8-12 s
Finder: a plane passing through one of the town's 20 holes or a gap between buildings at speed.
Shots: `chase` into the gap → `pass` placed at the gap (it rips past) → `back` coming out the other side.
Hook lines: "Paper planes shouldn't fit through here".

### S4 "Combo", 10-15 s
Finder: two or three folds by the same plane within 6 to 8 s.
Shots: `shoulder` on each target; `hold` on each fold's shreds for half a second; `chase` between them.
Edit: a counter in our lettering (1, 2, 3); slow motion on the last fold. Hook: "3 folds in 6 seconds".

### S5 "POV: you're a paper plane" (scale), 10-15 s
Finder: a plane flying low past the giant desks, kids or furniture (near the room's edge, under 80 studs high).
Shots: `side` low and close, `wide` with a narrow lens so the giant room looms, `pass` near a desk leg.
Hook: "POV: you're a paper plane in a giant classroom". (The launch throw from the desk is the player's own avatar
and isn't in a bots recording: a later script once the Director can record the player's plane.)

### S6 "Skin check" (one per Mythical: Dragon, UFO, Crane, Pixel Invader, Crystal Jet, Phantom), 8-12 s each
Finder: any good flying stretch with shooting and a hit. Dress the hero in the Mythical with its trail.
Shots: `orbit` on it, `side` as it fires its own shot, `pass` with the trail, `chase` to the hit.
Hook: "The [name] skin [verb]s" (the Dragon breathes fire). Check its themed shot shows (it reads the skin).

### S7 "Folded" (funny deaths), 6-10 s
Finder: crashes (cause collision) into a wall, the train, a fan or the floor.
Shots: `pass` or `hold` placed just before the crash point, so the plane flies into frame and crumples.
Hook: "The train always wins".

### S8 "Which one?", 10-12 s
Finder: one good S3 or S6 moment. Replay it three times in three skins; the edit shows them side by side or one
after another. Hook: "Which one are you flying?"

### S9 Wide battle shots (for the trailer), 3-5 s each
Finder: moments with 4+ planes in a fight inside 200 studs. Shots: `wide` from high, `orbit` around the fight.

### S10 The trailer, 20-30 s wide (store page and YouTube)
From the best of S1-S9: a chase through the city, a fold in slow motion, a combo, two Mythicals, the wide of the
whole classroom, the title. Roblox's page rules: real gameplay, no voice, little text.

## The overnight run, step by step
1. **A copy of the place, not the main one** (Alan: "don't take control of main"): build Claude's test copy with
   `tools/save_place.py` (PLACE pointed at the copy), open it, push `src/` in, sound on but the music at zero, Device Simulator off
   ([how](../workshop/studio-and-rojo.md#claudes-test-copy)). Never save or publish the main place.
2. **Finish the Director for batch work:** a moment finder (chases, folds by the same plane, holes and gaps, crashes,
   low flying near the room's edge, fights of 4+) from the recorded positions and messages; shot-list templates per
   script; recording each replay with Studio's video capture; a test of the capture's size, smoothness and sound.
3. **Record takes:** several 3 to 5 minute Ace bots matches, free-for-all and team, kept in the Play session.
4. **Render:** for each script, the best 3 moments × 2 or 3 camera variants × the looks above.
5. **Edit with ffmpeg** (installed): tall crop around the plane, slow motion and speed ramps, the hook line and the
   end card in our lettering; the game's sound effects kept, its music off (Play unmuted, music at zero), no music
   added (each app adds its own, by its licence); a silent version of each too.
6. **Adversarial review:** a fresh reviewer helper that never saw my reasoning gets each batch's frames (contact
   sheets) and this rubric, and tries to fail each clip: hook in the first second? plane readable and kept in frame?
   anything glitchy (popping planes, missing parts, camera inside a wall)? does it show the game's name? would it
   make someone search for the game? matches its script? Kept clips also go against the reference clips' beat
   sheets (below). Fix and re-render what fails, once or twice; drop what still fails.
7. **References:** a short list of strong clips of plane and dogfight games (War Thunder, Roblox plane and combat
   games) with what makes each work, written as beat sheets from their pages; downloaded only with Alan's yes
   (question 1).
8. **Morning:** a folder `D:\FlyFightPaper-footage\clips\<date>\` with every kept clip as MP4, a contact sheet, and a
   review sheet (each clip, its script, its score, the reviewer's notes, my top 5); STATE's "Since Alan last checked"
   says what's there and what didn't work.

## Limits stated now
- Bots-only recordings: the player's launch throw and the player's own avatar aren't in them yet.
- Studio's video capture: size and sound untested; if it can't record sound, the clips are silent and sound is added
  in editing or in each app.
- Takes last one Play session; a Studio crash loses that session's takes (re-record).
- Cost: one long session plus up to about 10 reviewer helpers; reported in the morning.

## Answered (2026-12-14)
References: yes, a few public clips. Sound: on, music off, effects kept. Order: chase first. Looks: above.
([decision](../decisions/2026-12-14-overnight-clip-run.md))

## Related
[Creative plan](MARKETING-CREATIVE-PLAN.md) · [Director](../systems/director.md) · [Marketing plan](MARKETING-PLAN.md) ·
[Marketing research](../research/MARKETING-RESEARCH-2026-12-14.md)

Back to [HOME](../HOME.md)
