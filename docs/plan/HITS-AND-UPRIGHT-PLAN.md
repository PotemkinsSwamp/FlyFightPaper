# Hits you can feel, and planes that right themselves

**Status:** talked through with Alan and put on the [backlog](BETA-ROADMAP.md) (item 36) at his word, 2026-12-22. **Built 2026-12-23, not published:** staying upright (2), the two buttons, the new preset guns and the how-to-fly lines (3). The presets pop-up and the painted presets too (2026-12-23, after live version 2441). **The hit (1): built 2026-12-24, his [rulings](../decisions/2026-12-24-hits-drift-and-the-mended-plane.md) of that day built in; not published,** waits for his try in a real fight.
**Where it came from:** a paid tester wrote "add more strong sound effects of firing and a little bit of stable flying". Alan had also played
Real Plane Damage: "you could feel the plane breaking apart as you were shooting it ... I think that's what we're missing, a little bit of that."
Only its hit feedback is the example; its crashing is not ([ruling](../decisions/2026-12-22-crashes-stay-as-they-are.md)).

## What a new player meets today
- **A hit** is a small white X for a fifth of a second, a few paper scraps, and Roblox's `volume_slider` click (`Audio.luau` `hit`). The plane shows
  nothing until it is under half health (sheds scraps), then smoke under a quarter (`CombatEffects.luau`).
- **They almost never see it.** 133 first matches: the middle player lands 6 hits, about a tenth of a starter-size bot's health; 49 land none. Over 9 in 10
  shots miss, so the gun's own sound is most of what they hear.
- **Their gun is one of the quietest:** light guns play at 0.4 of their old loudness, set by Alan's ear on 2026-12-09.
- **Upside down:** the plane rolls upright only after 0.35 s without steering (`aim_level_delay_s`, `aim_auto_level_per_s`, `Rules.levelAim`). While someone steers, never:
  a phone's thumb seldom lets go. How often it happens is not recorded.

## 1. Hits
**Built 2026-12-24** (Alan: "make it more like those destroying games that people like"; [how it works](../systems/damage-and-deaths.md#paper-bites), [the sound](../systems/sound-and-effects.md)). Different from the proposal below:
- **No uploads and no jigsaw:** the game cuts each plane's own pieces while it runs, so all 10 bodies, noses, wings and tails and all 28 painted skins tear already, not only the starter.
- **The 16 big skins tear too** (the same day, on his word), and the desk's repair puts the pieces back.
- **The sound goes by the build of the plane that is hit** and by the damage (his ruling), not one landing for each weapon.
- **[What it looks like](../../.planning/hit-feedback/torn-planes-2026-12-24.jpg)** (front row: a starter with 3, 6 and 9 bites, a Fighter with 9; behind: 7 to 9 on the bigger ones).

**Agreed**
- **Every hit sounds like that weapon's own shot landing, then paper tearing** (Alan: "what we should be hearing is the projectile and then the tearing of the paper every time they hit ...
  like they're getting closer to destroying it"; "it didn't sound like some made up sound ... a random beep. It sounded like the object"). It replaces the click, and with it the ping that climbs with the combo.
- **Paper bites, as in [his drawing](../../.planning/hit-feedback/alan-paper-bites-2026-12-22.png)** (white is the missing paper): out of the front and back edges of the wings, the tips,
  the tail, the side of the nose, and a hole in the middle. Never a whole wing or tail: "it still looks like it can fly." More go as health drops.
- **One bite for every tenth of health lost,** 9 by the end (Alan: "Every tenth", picked over 4 or 5 bigger ones). So a new player's 6 hits, about a tenth of a plane, can already tear one off.
- **Never the same twice:** "multiple spots and whichever ones fall off are random."
- **Physical, not louder** (Alan, minutes after a yes to a louder gun of his own, which this replaces): "It doesn't need to be louder. It almost needs to feel physical."
  In Real Plane Damage the cursor, a small white X, flashed red on every hit, and the sounds "were kind of crunchy ... It was the sound of the plane getting damaged that I was
  hearing." So the hit sound is the enemy's paper being crushed and torn, not a ping that says "hit". The guns' loudness stays as he set it.
- **Phones buzz:** a light tap on a hit, a stronger one when a bite comes off, with a switch in Settings (Alan: "Yeah, it should", with "a setting to turn it off").
- **Looks only.** Missing paper changes nothing about flying: "it's still supposed to be kind of arcadey."

**How (Claude's proposal)**
- **One hit, everything on the same moment:** the shot landing, the tear, the red X, scraps, and a bite when one is due.
- **Two halves to the sound:** a landing for each weapon (a staple snicks in, a rubber band slaps, a spitball splats, a pencil stabs through) and a small set of tears shared by all, taken in turn so a fast
  gun doesn't sound like a machine. Tears are short at first and get longer as the plane weakens; the longest comes with a bite. The sample needs only the Pellet's landing and the tears.
- **The X turns red** and snaps in round the nose dot, thicker than today's. The dot already goes red when a shot would land (his rule, 2026-10-19), so the two read as one: red dot, lined up; red X, hit.
  Today's takedown mark is a bigger red X, so a takedown needs its own look.
- **The buzz** is `HapticEffect`, already used in `UnlockMoment.luau`. Roblox lists phones and PlayStation pads, not tablets; 57 of the first 130 new players were on a phone.
- Cut each plane part once, like a jigsaw: what stays, and the bites. The game hides a bite and lets that same scrap flutter off. The skin is printed on the part, so the
  scrap carries it. The torn edge is white paper.
- **More spots than are used.** With 12 spots on a plane and 9 gone at the end there are 220 different end looks, before counting the order. Picked by chance each life, the
  side being hit first, and never two that meet and would cut a wing off. Everyone in the room should see the same bites.
- Big bites, not nibbles: players' takedowns happen about 120 studs away (middle of 76), where small holes don't show.
- Shots count as if the plane were whole, or a hurt plane would be harder to finish. The desk's repair makes it whole.
- A cut plane has more pieces to draw, so a part is swapped for its cut version only once it is hurt. To be measured on a phone.
- Being shot down already throws a plane's own pieces about (`PlaneDeaths.luau` `pieces`, `tear`): reuse it.

**What it costs**

| Step | Parts to cut |
|---|---|
| Sample: the starter plane, in FFP Test, for Alan to judge beside his drawing | 4 |
| Every bot seen in beginner rooms so far (plain or painted, never a big skin) | 10: 3 bodies, 2 noses, 3 wings, 2 tails |
| The plain plane and all 28 painted skins | 24 (all) |
| The 16 big skins | each its own cuts; solid ones also need paper filled in where a bite opens them |

The painted skins use their own printed copies of the same parts (`config/skin-pieces.json`), so the same cut runs on both sets. The cut pieces are new uploads: Alan's OK first.
Roblox's own shatter tool (`GeometryService:FragmentAsync`) is a beta feature on models, needs sealed ones, and breaks like glass: not counted on.

**Dropped:** whole wingtips or wings coming off (his drawing replaced it); small holes only; a jolt of the plane on each hit (he picked the sound and the pieces; "physical" may bring it back: try it on and off in the sample).

## 2. Staying upright
**Built 2026-12-23, not published** ([how it works](../systems/flight.md)). Its numbers to set by feel: half a second, and a roll of 200 degrees a second.

**Agreed:** tipping sideways stays free, for flying through gaps; a plane left upside down rights itself "even if you're still moving around"; **full loops stay.**

**The rule (Alan, 2026-12-22: "Yes, half a second"):** a loop is one pull that began right side up, and it is left alone. A plane that has flown upside down for about half a second without
pulling through rolls upright, even while steered. Only the roll changes, never where the nose points. A time limit alone would break loops: they keep a starter
more than sideways for about 1.6 s, the slowest plane over 2 (sums, not measured). On for everybody, with a switch in Settings, so nobody relearns flying later.
Half a second is the starting number; he sets it and the roll's speed by feel in FFP Test.

## 3. Quick launch after going down
**The two buttons ([how it works](../systems/tutorial.md)), the new preset guns and the how-to-fly lines ([how it works](../systems/planes-and-hangar.md)) are built (2026-12-23) and live since version 2441.** The presets pop-up ([how it works](../systems/tutorial.md)) and the painted presets are built the same day, not published.

**Agreed (Alan, 2026-12-22):** "there needs to be a quick launch ... You were in and out in seconds." Two buttons once you are down: **Launch** (Space), which sends you straight off, and
**one that takes you back to the hangar.** "If you didn't actually want to launch, you can just fly back into the hangar." **In every room** ("Every room").

**Why:** new players quit about seven times as often in the 10 s after going down as before their first crash, and take 16 s to fly again (18 s the first time)
([the records](../playtests/2026-12-22-the-first-strangers.md)). It replaces Claude's idea of a plane that takes off by itself.

**How (Claude's proposal)**
- **After every way of going down, not only on the fold cam.** The fold cam shows only when somebody still flying gets the credit (a crash soon after a hit counts too). In 232 of
  people's 447 downs nobody did, and that screen is empty today.
- The buttons come about 1 s after you go down, long enough to see your plane crumple or tear. Launch puts your same plane at the end of its runway, already flying, about a second later: no desk, no throw,
  no 4 s takeoff. The first launch of a match keeps the throw.
- Nothing pressed: your desk, as today (4 s after a crash, 10 s on the fold cam), so somebody who walked away doesn't keep crashing.
- Space is also the brake: only a new press after the buttons show counts. "Tap anywhere to refold" goes, now that there are two choices.
- The mechanic's call waits until they come to the hangar themselves. **The catch, found 2026-12-22:** that call is where nearly every new player finds the presets (93 of 94), so a quick launch alone would hide them
  ([the count](../playtests/2026-12-22-the-first-strangers.md)). The answer is the presets pop-up, below.
  *Also proposed:* the Fighter gets its own look, because today it looks exactly like the starter.
- It changes his rule of 2026-12-03 that nobody is back before 4 s ([fold cam](../decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md)). Its price: fewer will watch the skin, weapon and trail that beat them. Bots stay at 4 s.

**The presets pop-up (Alan, 2026-12-22, instead of three plane cards on the fold cam):** "we don't want to take up too much of the view of the plane that just folded them. What if there was just a pop-up ... Something
more clean that kind of just made them aware that the presets exist, where to find the presets, and what the presets can do for them, like showing them that they are different and they can give a different play."

*How (agreed: "Yes, that's it"):*
- **The fold cam keeps its picture:** nothing new over the plane that beat you, only the two buttons in place of "Tap to refold" (Bounty, Challenge and React move out for them: check at phone size). In the first three
  matches Hangar wears a small tag, "More planes".
- **The pop-up comes once, the first time you go down with nobody to watch** (nobody gets the credit, so the screen is empty today). 91 of the 128 first-timers who went down had such a moment in their first match, 64 of
  them on their very first down; 44 of the 128 went down only once, so waiting for a second time would miss them.
- **One sheet of paper:** "Try a different plane!"; the three photos (`PlanePhoto.luau`, drawn live, no upload) with a name and one line each; at the foot "Find them any time: Hangar, then Presets."
  Fighter "One more gun, hits harder" · Striker "Fastest, but tears easily" · Scout "Toughest, stays up longest". True today: Striker about 155 speed and 79 health, Scout 102 and 140, the starter and Fighter 110 and
  120; Striker and Scout also have Boost, which the starter lacks.
- **Tap a plane and you fly it.** Launch (Space) and Hangar stay under the sheet and work at once, an X closes it: it never holds anybody up. Taps in the first moment don't count (a thumb is still on the stick).
- It does the job of the mechanic's call: a player gets one or the other, whichever comes first, never both.

**The presets look new:** all six come painted in a Common skin we already have, one "that kind of maybe represents them a little bit" (Alan, 2026-12-23). Today the Fighter looks exactly like the starter, while 72% of the bots
in beginner rooms wear a skin. It only paints the preset: the player doesn't own the skin (2,800 Paper or 49 Robux) and can't put it on their own builds; a skin of theirs still goes over it (`looks.worn`, `class:fighter`).
No upload. Its price: six of the 16 Commons feel a little less special.

| Preset | Opens | What it is | Skin (Alan: "Yes, use those") | Why |
|---|---|---|---|---|
| Fighter | level 1 | the all-rounder, one more gun | Flame Decal (navy, orange flames) | the classic hot plane |
| Striker | level 1 | fastest, tears easily | Racing Stripe (red, cream stripes) | built for speed |
| Scout | level 1 | tough, stays up longest | Jungle Camo (green) | a scout out in the field |
| Marksman | level 5 | few shots, must aim | Carbon Fiber (black, one thin red line) | the line reads like a sight |
| Bomber | level 8 | big slow hits | Hazard Stripes (yellow and black) | danger, heavy load |
| Carrier | level 10 | huge health, many guns | Digital Camo (blue and grey) | navy colours |

Six different colours, so they can be told apart at a glance. Seen on all six in the hangar 2026-12-23: each reads at once.

**Stronger presets (Alan, 2026-12-23, agreed):** "we just need to make them fun. They need to be kind of powerful for what they have. So we need to think about the most powerful builds and then how we build them
according to that. And those are the presets." The Marksman first: two Paperclips alone "would be kind of bad"; add a Thumbtack, "if not, then a paper pellet".
- **Marksman, agreed (2026-12-23): 2 Paperclips and a Pellet.** "It still needs to remain a marksman ... It's supposed to be far away." The Thumbtack can't go on: it is a medium gun like the Paperclip, and the Classic Fold has
  two spots for those. With the Pellet the plane is exactly full (6 of 6).
- **Striker: it has to live off its speed** (Alan: "it's a really hard plane to catch because of how fast it is, and so it needs to work off of that"). The live records agree: flown by rookie bots it takes 22 damage a minute, the
  Fighter 46 and the Scout 60, but it takes down half as many. **Agreed:** a Point Popper and a Pellet in place of the 2 Staples (5 of 5): a quick, heavy hit up close, then away, instead of staying behind somebody.
  His own two-Popper plane did 4 takedowns to 1 on 2026-12-22; bots do badly with it.
- **How strong:** his rule of 2026-12-22 is that a plane wins about 50 to 60% of its fights ([six guns](../decisions/2026-12-22-paperclip-bolt-action-pellet-weaker.md)): the presets should sit at the top of that, not over it, or nobody needs a build of their own.
- **Tested 2026-12-23** in `tools/balance_sim.py`'s matches: 40 matches a build at level 10 with people's aim (give or take 2 points), then 30 as a first-timer among beginner bots (give or take 4). Share of fights won:

| Preset | Now | Now, people | Now, first-timers | Best that keeps its character | People | First-timers |
|---|---|---:|---:|---|---:|---:|
| Fighter | 2 Pellets, Thumbtack | 59% | 40% | as it is | 59% | 40% |
| Striker | 2 Staples | 44% | 36% | **Point Popper and Pellet** | 54% | 49% |
| Scout | 2 Rubber Bands | 42% | 33% | **3 Rubber Bands** | 51% | 44% |
| Marksman | 2 Paperclips | 49% | 16% | **2 Paperclips and a Pellet** (agreed) | 60% | 32% |
| Bomber | Crayon, 2 Pellets | 60% | 31% | as it is | 60% | 31% |
| Carrier | 3 Pellets | 59% | 25% | as it is | 59% | 25% |

  The free starter plane: 51% and 27%. So all six land between 51 and 60%, inside his rule. **Agreed, all three changes** (Alan: "Yes, both", for the Striker and the Scout).
- **Tried and not better:** a longer or stronger Boost, or sharper wings, on the Striker (53 to 54%); Spitballs on the Scout (52%, but 38% for first-timers); Boost on the Fighter; a Thumbtack with 2 Paperclips on the Toilet Roll (52%, and 16%
  for first-timers); 1 Paperclip and 2 Pellets (60%, as good, but less of a marksman).
- **Bots keep today's guns** (*proposed; built that way*): beginner and regular bots fly these presets (`BotBuilds.luau`), and a stronger Scout would make beginner rooms harder.
- **The simulation can't see** the town or a wall crash, and the Striker is the easiest to crash: check the live records after it goes out. Fighter stays the one we suggest first.

**Each preset says how to fly it (Alan, 2026-12-23):** "descriptions that kind of explain how they should be used", "more done up, more on style, more on theme". The words below have his OK ("Yes, like that"); they fit the agreed builds.

| Preset | On its page |
|---|---|
| Fighter | The all-rounder. Spray them with Pellets, then finish up close with the Thumbtack. A good first plane. |
| Striker | Too fast to catch. Dive in, pop them up close and be gone before they turn. It tears easily, so never sit and trade shots. |
| Scout | Tough, and stays up longest. Get in close and hold the trigger: Rubber Bands shred up close and scatter far away. |
| Marksman | Keep your distance: Paperclips hit harder the farther they fly. If someone gets close, switch to the Pellets. |
| Bomber | Slow and heavy. Aim the Crayon ahead of them, then chew up what's left with the Pellets. |
| Carrier | A flying cardboard fortress. You won't catch anybody, so let them come to you and hold the trigger. |

*Where (proposed):* the paper note at the foot of the clipboard on the Hangar's Presets page (`HangarShowroom.luau`, "Note"), in place of "Presets have fixed parts. You can wear skins and trails on them." Presets can't be rebuilt, so
their Weight row can go and the note gets about four lines. The same words on the desk's Pit stop sheet if they fit there; the pop-up keeps its short line.

## Order to build
On the [roadmap's list, least effort first](BETA-ROADMAP.md#the-open-list-least-effort-first-agreed-2026-12-23).

## Still to settle with Alan
1. The sounds themselves: three licensed picks of the landing and the tear, to hear in a real fight.

"Stable flying" is taken as answered by section 2 (Alan, 2026-12-22: "everything else we kind of addressed already"), unless the tester says otherwise: a choppy phone or the wobble after a scrape would fit too.

## How we'd know
First matches ever (`python tools/read_matches.py --since DAY`): who is still there at 3 minutes, hits landed, a first takedown, and who quits in the 20 s after going down (63 of 130). If those only quit a little later,
the wait was not the reason. It should come after the easier beginner bots are live,
or few new players will land enough hits to see any of it.

Back to [HOME](../HOME.md)
