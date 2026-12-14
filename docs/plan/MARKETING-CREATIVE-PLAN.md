# Creative plan: making the game look like something people want to play

**Status:** written 2026-12-14 after Alan's ask ("this is essentially a dogfighting shooter game ... what can we do
to make it look cool"); waiting on Alan. Nothing filmed, edited or built yet. Main footage: scripted bot scenes filmed by a
director camera (Alan's idea, same day: [below](#scripted-scenes-the-bots-act-a-director-camera-films-alans-idea-2026-12-14));
Alan's own play and Roblox's free camera for the rest; I edit. Where the clips go and the
money: [marketing plan](MARKETING-PLAN.md). Facts and sources: [marketing research](../research/MARKETING-RESEARCH-2026-12-14.md#making-dogfight-clips-exciting-filming-and-editing).

## The pitch in one line
**Paper plane dogfights in a giant classroom.** Every clip shows three things within its first seconds: paper
planes, a fight, and how tiny you are. Those three are what no other game on the store has together.

## What makes a dogfight exciting to watch, and our version of each
| Feeling | What the viewer sees | Ours |
|---|---|---|
| **Tension** | one plane tight on another's tail, weaving through narrow spaces | a chase through the book-stack city, under desks, past the fans |
| **Drama** | the hunted turns the tables on the hunter | "get off my tail": a tight turn, and now you're behind them |
| **Payoff** | the hit lands and the target goes down | the fold: the plane crumples into a paper ball; the gold slip; the combo list climbing |
| **Skill** | near misses, threading a gap | through a gap between books, under a chair, past the train |
| **Wonder** | a world you want to be in | you're tiny: giant kids at their desks, the throw from your own desk, a giant shoe in the shot |
| **Want** | something cool you could own | the Mythicals: the Dragon's fire, the UFO's zap, the Crystal Jet; trails; the refold animation |
| **Funny** | a failure everyone laughs at | flying into a fan, folded by a pencil, hit by the toy train |

War Thunder's own weekly show picks the same four kinds from players' clips: the most epic, the best fail, the
funniest and the most original.

## The shot list (what to film)
Gameplay view (Alan's normal play, the chase camera):
1. **The throw.** Your avatar at its desk throws the plane; the camera follows it out over the room. The trailer's
   first shot.
2. **On their tail.** Behind our plane, the enemy ahead, our shots streaming toward it.
3. **The reversal.** Being chased, a hard turn, and ending up behind them.
4. **Thread the needle.** Through the tightest gap you can find at full speed.
5. **The combo.** Two or three folds inside 6 seconds, the chain list climbing.
6. **The comeback.** Folded, back at the desk, the refold, straight back out and fold the one who got you.
7. **Funny deaths.** Fan, train, pencil, the floor.

Cinematic view (Roblox's free camera, Left Shift + P, no screen writing):
8. **The flyby.** Camera still near a gap; planes rip past close.
9. **The wide.** High near the ceiling: the whole fight below, the giant kids around.
10. **Floor level.** Camera on the floor, planes overhead, a giant shoe or desk leg in the shot.
11. **The look-back.** From just behind a plane being chased, looking back at the chaser.

Showcase (Hangar and a match):
12. **Mythical close-ups.** Each one turning, then firing its own shot, then its trail in flight.
13. **The refold.** The sheet pressing flat and folding into the new plane.
14. **A chest opening** with a good prize.

## The formats (series we repeat)
Each one gets at least three posts before we judge it.
| Series | What it is | Hook line examples |
|---|---|---|
| **Get off my tail** | reversals | "He thought he had me" |
| **Thread the needle** | near misses through gaps | "Paper planes shouldn't fit through here" |
| **Combo** | fast multi-folds | "3 folds in 6 seconds" |
| **POV: you're a paper plane** | the throw, the scale, the room | "POV: you're a paper plane in a giant classroom" |
| **Skin check** | one Mythical shown off | "The Dragon skin breathes fire" |
| **Folded** | funny deaths | "The train always wins" |
| **Which one?** | three skins or planes side by side | "Which one are you flying?" (asks for comments) |

## How every clip is built
- **7 to 20 seconds**, tall (9:16), the plane kept in the middle so the crop never loses it.
- **Second 0 to 1: the hook.** Open in the middle of the action, never on a menu, logo or loading screen.
- **The build-up**, then a speed-up and a **slow-down into the hit**; a whoosh before, an impact sound on the hit.
- **The payoff held**: the crumple in slow motion, or the combo list landing.
- **The last second**: "Fly Fight Paper, on Roblox" (the exact Roblox name, so people can search it), and an ending
  that loops back into the start.
- **One short line of text** at the top in our lettering; nothing over the plane.
- **Sound:** the game's own sounds stay; the game's music is turned to zero while recording (it's licensed for
  Roblox only); music is added in each app from its own library.
- **Screen writing:** fine in gameplay clips (it shows it's a real game); hidden for cinematic shots, the store
  pictures and ads (no crosshair there, by Roblox's rules).

## Scripted scenes: the bots act, a director camera films (Alan's idea, 2026-12-14)
Alan: "different angles of real gameplay that could happen ... script it with bots ... and then we just record the
bots so that nobody has to actually play". It works because the bots already do most of the acting: they fly routes
low through the town and its 20 holes, chase targets through gaps, turn on whoever shoots them with reversing moves,
make street runs when hurt, crash, and get torn into paper shreds when shot down ([bots](../systems/bots.md),
[damage](../systems/damage-and-deaths.md)). Same planes, same weapons, same damage: nothing added that isn't in the game.

**What gets built (a Studio-only dev tool; players never see it):**
1. **Casting.** A bots-only match in my Studio copy: Ace bots, the skins and trails we pick, one bot marked the
   **hero**.
2. **Light directing.** Orders the bots already understand: these two chase the hero; the hero takes the town
   routes; this one comes in late. They still fly and shoot for real, so every take is different.
3. **The director camera.** No screen writing; it cuts between angles when things happen: behind the hero; over
   its shoulder with its shots streaming at the target; looking back at the chaser when the hero is shot at; a still
   camera at the gap the hero is heading for, so it rips past; high and wide over the classroom; and on a fold, the
   shreds, then through them. When the hero goes down it switches to the plane that got it, like our fold cam.
4. **Takes.** Studio records long runs by itself and the game notes the second of every fold, chase, gap and crash.
   A script cuts the best 15 to 30 seconds; I look over them; Alan gets the keepers.

**Honest limits:**
- **Not identical every time.** Bots react and physics varies, so we don't force one perfect take: we run many and
  keep the best. Perfect by picking, which also keeps it real.
- **Slow motion is done in editing** (recorded smooth, slowed after); the game itself can't slow time.
- **Sound:** whether Studio's recorder keeps the game's sound is untested; if it doesn't, the recording is done with
  OBS while Studio plays, at a time Alan isn't using the PC (Play takes the mouse).
- **Staging needs his say:** starting a target already damaged, "as if hit earlier in the match", makes a quick fold
  likelier. It's real damage, but it's a setup.
- This is camera work; Alan has moved me to Fable for camera moments before.

**Time (honest):** director camera 4 to 6 hours; casting and orders 2 to 3; takes, event notes and the cutter 2 to
3; the sound test 1; the first reel 1 to 2. About 10 to 15 hours of mine over two sessions, and Alan's look at the
beats and then at the first reel.

**Alan's first scene, as beats (for his yes before anything is built):**
1. The hero flies over the city; a chaser is on its tail, shooting. Camera: behind the hero, then looking back at
   the chaser.
2. A second plane comes in. *Choice: another enemy joining the chase, or a friend coming to help?*
3. The hero dives into the city and dashes through the streets and a gap. Camera: the still camera at the gap as it
   rips past, then behind it again.
4. The hero turns the tables and gets behind a chaser. Camera: over its shoulder, shots streaming ahead.
5. Folds: the target tears into paper shreds. Camera: hold on the shreds, then the hero flies through them.
6. Maybe a second fold. Angles keep changing.
7. The ending: something goes wrong. *Choice: the hero smacks into a wall, the hero gets shot down, or both as two
   versions.*
8. The camera switches to the other plane (the one that got it) or a wide shot while the hero crumples.
*Choices: length (15, 30 or 60 seconds); which planes star (Mythicals, the plain starter planes, or a mix).*

## Other footage (no new game tools)
- **Gameplay:** Alan plays normal matches and records with a full recorder that keeps sound and has no length limit
  (OBS, free, or Windows Game Bar: Windows + Alt + R; or his F12 if it does both). Music slider at zero. He just
  plays; no need to mark moments.
- **Cinematic:** Roblox's free camera (Left Shift + P, the game's owner only) in a match: the shot list's 8 to 11.
  Its fuller version (follow a player, blur, colours) needs one Roblox setting switched on; test first, because our
  planes fly apart from the avatar and may not be followed.
- **Moments:** Roblox's own Captures button while playing (30 s, no sound), posted inside Moments.
- **Staged shots** (optional): a private server with a friend, to set up chases and reversals.
- **First shoot:** about 30 minutes of matches plus 15 minutes of free camera, the shot list as a checklist.

## How the editing works
1. Alan drops the recordings in one folder outside the project (for example `D:\FlyFightPaper-footage\raw`).
2. I go through them (a picture of every second plus the sound's loud spots), find the moments, and cut the clips
   with free tools: tall crop, speed changes, slow-motion hits, zoom punches, text in our lettering, the end card.
   AI writes the hook lines, captions and hashtags; I pick cover frames.
3. Alan watches the week's batch as videos and keeps or drops each one.
4. Posting follows his tick ([marketing plan](MARKETING-PLAN.md)).
Ready-made AI clip tools find highlights mostly from talking and chat, which plain gameplay doesn't have, so I do
the picking. CapCut (free) is there if Alan ever wants to edit one himself.

## The trailer (store page and ads)
20 to 30 seconds from the same footage, Roblox's rules (real gameplay, no voice, little text): the throw, a chase
through the city, a fold in slow motion, a combo, two Mythicals, the wide of the whole classroom, the title.

## How we learn what works
Each series gets three posts. After three weeks: watch time and views per series (each app shows them) and players
per share link (Roblox). Keep and double the two series that bring players; drop the rest.

## First step: the first scene
1. **Alan:** yes or changes on the first scene's beats and its choices (above).
2. **Me:** the director tool, then a first reel of that scene (three or four of the best takes), cut as tall clips
   and one wide 20-second trailer draft. Shown on a dev button in Studio when he's at the PC, or as videos.
3. **Alan:** picks what works; then more scenes, one per clip series, and a weekly rhythm.
Time: about 10 to 15 hours of mine; no playing needed from Alan.

## What I need from Alan
1. Yes or changes on the first scene's beats, and its choices: friend or enemy in beat 2; the ending; length;
   which planes star.
2. Whether to start a target already damaged (a setup that makes a quick fold likelier).
3. Fable for the camera work, or keep going on this model.
4. Any clips from other games whose feel you want us to match: a link or the game's name.

## Related
[Marketing plan](MARKETING-PLAN.md) · [Marketing research](../research/MARKETING-RESEARCH-2026-12-14.md) ·
[Store page plan](STORE-PAGE-PLAN.md)

Back to [HOME](../HOME.md)
