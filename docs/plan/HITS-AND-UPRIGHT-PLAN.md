# Hits you can feel, and planes that right themselves

**Status:** talking it through with Alan, 2026-12-22. **Nothing is built, and it is not on the backlog (his words): we keep refining it here first.**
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
**Agreed:** tipping sideways stays free, for flying through gaps; a plane left upside down rights itself "even if you're still moving around"; **full loops stay.**

**The rule (Alan, 2026-12-22: "Yes, half a second"):** a loop is one pull that began right side up, and it is left alone. A plane that has flown upside down for about half a second without
pulling through rolls upright, even while steered. Only the roll changes, never where the nose points. A time limit alone would break loops: they keep a starter
more than sideways for about 1.6 s, the slowest plane over 2 (sums, not measured). On for everybody, with a switch in Settings, so nobody relearns flying later.
Half a second is the starting number; he sets it and the roll's speed by feel in FFP Test.

## Still to settle with Alan
1. The sounds themselves: three licensed picks of the landing and the tear, to hear in a real fight.
2. The quick return to the air after a crash: [beginner wins plan](BEGINNER-WINS-PLAN.md), step 6.
3. What the tester meant by "stable flying", and on what device: upside down is Alan's reading; a choppy phone or the wobble after a scrape would fit too.

## How we'd know
First matches ever (`python tools/read_matches.py --since DAY`): who is still there at 3 minutes, hits landed, a first takedown. It should come after the easier beginner bots are live,
or few new players will land enough hits to see any of it.

Back to [HOME](../HOME.md)
