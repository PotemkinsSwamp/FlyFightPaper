# Backlog trim, and a better-looking game to explore

**Decided:** 2026-12-13 (Alan)
**Status:** decided; the graphics look is being explored

## Decision
- **Done, his word:** the Prestige note before Robux part buys ("I already said the Prestige Note is good"); the
  Noob skin and every weapon on it ("so all the weapons on it are good"); the Play checks left in STATE and in the
  handoffs' carry lists: "If we moved on from it, then it's good. Because if not, we wouldn't have moved on from it."
- **Off the list:** the cheat recording (backlog I2): "we never tried it", and it "wasn't really worth it because
  Roblox already does the cheat detection". The next-unlock checklist (D5), one pop-up layout (G1) and fewer red
  badges (G5): "not doing those".
- **Interesting, not decided:** effects, debris and pickups in the paper look (H1): "I don't know what that would look
  like. So it sounds kind of interesting." It goes with the graphics look below.
- **Explore a much better-looking game:** "good textures, good reflections, shadows, the planes to have almost like a
  AAA game look ... within reason because it's also in a classroom ... the rug ... should look like a rug ... almost
  like a AAA game cinematic look, and I want to explore the possibility of that."

## The graphics look: his answers (same day)
- **Target:** the approved classroom-city picture (`assets/references/classroom-city-approved-v1.png`), pushed
  further ("Yes ... Pushed further"): real cardboard, glossy pencils, shiny LEGO, warm sun, haze, a soft background.
- **Frame rate:** Roblox's automatic quality handles it ("If someone has reduced frame rates, their quality will just
  lower. But for someone like me on a PC, I'll be fine"): the PC gets the full look.
- **Load time is his worry** with new textures: keep them few and shared (one tiling material for all the town's
  cardboard, the rug's own), and measure the join before and after.
- **The menus must not change** ("the menus have to stay the same"): find which menus show the 3D world and keep
  today's look there (the plan: today's lighting back on the player's screen while a menu is up, if Roblox lets a
  running game switch it; else another way) before anything he sees changes.
- **The test, in order:** (1) light only, nothing saved or uploaded: Roblox's "Realistic" lighting style in place of
  today's "Soft" (Roblox's flat, retro look; found 2026-12-13), the other light settings retuned, before-and-after
  pictures from fixed spots beside the reference, frame rates; (2) materials on four pieces: **the Dragon** ("we'll
  test the dragon"), the plain basic plane, the rug and a cardboard building; uploads on his go; (3) he picks what
  stays.

## The full pass (same day)
- After the first test pictures: "there's lights in the classroom ... the whole classroom is lit up ... there should
  still be shadows, but the classroom should still be well-lit", and light inside the desk hangars. Then: "So let's
  just go for it ... remember what it looked like before so that if we don't like it, we can just remove everything.
  And let's just give it the full pass." He decides by flying it, not from pictures.
- Built ([classroom](../world/classroom.md)): Realistic style in the place, `RoomLook`'s match numbers, a lamp in
  each desk hangar, the carpet bump on the rug (asset 81135995961437) and the cardboard bump on both town cardboard
  materials (97739429672052). In Studio, not saved: his Ctrl+S keeps it.
- **His flight (same evening):** flat, not yet like the concept or a AAA game ([playtest](../playtests/2026-12-13-match-look-first-flight.md)).
- **Ruling: all in.** "go full realistic lighting, full realistic effects, full all of that. And then I press the dev
  button and it goes to without any of it ... Make it as realistic as possible ... Make ambient [occlusion]. Make it
  all. Make it look super good, like a AAA game." The Dev switch must give the exact look from before any of this
  (Soft style included). Blur was not ruled on by name; "full realistic effects" is read as allowing a far-only
  depth of field, behind the same switch (October's "no blur in gameplay" stands for near things).
- **Built all in (same night, [classroom](../world/classroom.md)):** the Dev switch is exact for numbers, rug and
  cardboard from the game's own code; the Soft style needs the Studio plugin (tools/studio), because Roblox refuses
  a game script that sets it. Live players have no Look button, so this matters only in Studio.
- **After the second flight (same night):** the overhead version "looks good". Offered two modes (Performance = the
  old look by default, Fancy in Settings), with the catch that one light style must serve everyone: "I don't think
  we should do 2 modes. I think I need to look at the graphics and I need to make a decision." He wants one look
  between the two, on the old Soft style: "We don't have those like sun rays coming out the windows, but we do have
  more shadows, more texture, more realistic lights, more realistic lighting, more like reflections. Reflections are a
  big thing. More quality looking", researched from how other Roblox developers do it. His lag spikes: not
  reproduced on fresh joins (steady 60, no frame over 50 ms); my one bad reading came while Studio made the 280 rug
  copies in the background, which also ran during his flight.
- **Ruling, after the research (lessons.md "What Soft gives up"): "yes go with the realistic style."** One look for
  everyone: Realistic style, the gentle overhead light he flew, no window sun shafts, more shine and reflections
  (Realistic's indoor reflection probes), bigger real lamps (120 studs now). The Dev Look button stays as his
  compare with the old look.
- **Shine, hangars, uploads (2026-12-14):** Roblox reflects only the sky, so the reflections are a picture of the room
  used as the match's sky ([classroom](../world/classroom.md)). The desk hangars: a hard light line at the mouth "looks
  completely unrealistic"; a spill light at the mouth then read as light pouring out ("that's not how light works");
  his fix, built: "have the inside of the hangar be lit up" (the hangar casts no shadow; no hangar lamps). After
  flying both: "It looks good. Upload the 6 [room] pictures ... then save the place." Uploaded; saved to Roblox as
  version 1896 (not published).
- **Brighter, like the old look (2026-12-14):** "when you go to the new look, everything becomes kind of like dim ...
  It looks like a rainy day"; he wants the old look's "well lit, happy" light with the new materials, reflections and
  shadows. Matched by measuring the same camera spots in both looks (`RoomLook` MATCH, EFFECTS, haze 0.14 -> 0.05;
  pictures `.planning/match-look/`). Then "the whites are too bright ... like looking at snow on a sunny day": less
  sun, more soft fill, half the sky shine, glow only on truly bright things. His look after: "Good now"; he saved
  and published it. Known: the shiny desk hides the wood grain, so the runway in the desk hangar reads paler
  than the old orange wood (offered less desk shine; he kept it).
- **Undo, everything:** Lighting.LightingStyle back to Soft; remove `RoomLook`'s line in `Bootstrap.client.luau`;
  MaterialService "FFP Cardboard" NormalMap back to rbxassetid://109458590367756 and "FFP Cardboard Smooth" to empty
  (or delete those two and rename their "... Old" twins); delete MaterialService "FFP Carton Gloss"; every `CityRug` SurfaceAppearance NormalMap back to
  rbxassetid://136120657902737 (5 every 30 s: texture packs); delete `ReplicatedStorage.RoomLookOld`.
  Today's light numbers are the place's own and were never changed.

## Why
The beta's checklist is finished; what is left that is not setting up the beta is how the game looks.

Claude's note on I2, for the record: Roblox's own protection makes the Windows player hard to tamper with; it does
not judge whether a player's aim is human. With no kicks or bans planned ([decision](2026-12-07-cheaters-measure-first.md)),
the recording would only have measured, so dropping it loses little.

Back to [decisions](README.md)
