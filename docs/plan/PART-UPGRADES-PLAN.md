# Every part free, then upgraded: the plan

**Status:** Alan's yes, 2026-12-25 ("lets go with your plan we will go with whatever choice that prioritizes fps"). Being built on the branch
`part-upgrades` (working copy `D:/FlyFightPaper-upgrades`), nothing in the public game. His rulings, in his words:
[every part free and upgraded](../decisions/2026-12-25-every-part-free-and-upgraded.md). The three screens:
[Customize](../../.planning/upgrade-screens/1-customize.jpg), [shop](../../.planning/upgrade-screens/2-shop.jpg),
[level-up](../../.planning/upgrade-screens/3-level-up.jpg).

## What the player gets
1. All 24 plane parts from the first minute, Crumpled. Guns and boosters still open by level and cost Paper or Robux.
2. Three small upgrades fill a bar and take a part to its next condition. Each costs 200 Paper on the way to Creased, 400 to Crisp, 600 to Mint. Creased is open from the start, Crisp opens at level 15, Mint at level 30.
   A **token** fills the whole bar on any part and skips both the Paper and the level: five free by level 50, more for Robux.
3. Each upgrade is a choice: **Stronger** (more of what the part is good at) or **Steadier** (less of what it is bad at).
   Classic parts have no weakness, so they have one button, **Better**.
4. Three upgrades a part: Crumpled, Creased, Crisp, Mint. The part's look changes each time.
5. **Unfold** takes every upgrade back at once and returns the tokens and the Paper.

## The numbers
**A plane with no upgrades flies as today's starter plane does.** Every number below is one upgrade, as the Hangar shows it.

| Part | Stronger | Steadier |
|---|---|---|
| Classic Fold, Nose, Wings, Tail (each) | Better: +2 Health, +1 Speed, +1 turning | |
| Swift Fold | +2 Speed, +2 turning | +3 Health, +2 Lift |
| Racing Fold | +3 Speed | +3 Health, +2 Lift |
| Courier Fold | +3 Health, +3 Lift | +2 Speed, +1 turning |
| Toilet Roll Gunship | +6 Health | +2 Speed, +2 turning |
| Cardboard Gunship | +8 Health | +2 Speed, +2 turning |
| Needle Nose | +3 Speed | +4 Health |
| Blunt Nose | +4 Health | +2 Speed, +1 turning |
| Long Point | +3 Speed | +3 Health, +1 turning |
| Compact Nose | +4 turning | +4 Health |
| Tape Nose | +4 Health | +2 Speed, +2 Lift |
| Swept Wings | +3 Speed | +6 Swerve |
| Broad Wings | +4 Swerve, +2 Lift | +2 Speed, +2 Health |
| Delta Wings, Feather Folds | +6 Swerve | +4 Health |
| Cardstock Wings | +4 Health | +2 Speed, +2 Swerve |
| Split Tail, Guide Fin | +6 Climb | +4 Health |
| Ridge Tail | +2 Speed, +2 Health | +6 Climb |
| Wide Tail | +6 Climb | +3 Health, +1 Speed |
| Tape Tail | +4 Health | +2 Speed, +2 Climb |

"Turning" is Climb and Swerve both. The starter plane goes from 120 Health, 102 Speed, 115 turning to 144, 114, 127 at Mint.

**How a part's own numbers are set:** with one of each upgrade it has today's numbers, so Crumpled is today less one Stronger and one
Steadier. Then every body gets the same lift, so that the un-upgraded starter is exactly today's: +16 health, +12 turn, and +8 speed
(+4 Toilet Roll; none on Swift and Racing, which are already near the top speed).
In the catalog's own turn numbers (shown x 0.7): 2 = +1, 3 = +2, 6 = +4, 8 and 9 = +6.

**Checked in the fight simulator (2026-12-25, about 30,000 fights a line; open air, no town, so bot matches must confirm):**

| Who meets who, same guns and same parts | Wins of 100 |
|---|---|
| Whole Mint plane against no upgrades | 54 to 55 |
| Whole Mint plane against half upgraded | 52 |
| The best and worst free body at level 1 (Courier, Racing) against everyone | 55 and 41 |
| Any nose, wings or tail at level 1 against everyone | 48 to 52 |

Our own line for unfair is 60 ([decision](../decisions/2026-12-21-balance-by-simulation-then-bot-matches.md)). Racing Fold's 41 is not
new: thin bodies carry two guns where the others carry three.

**Top speed:** the game has a speed limit. Where an upgrade would change nothing (197 of 5,184 cases, mostly Racing Fold), its button is
grey and says "Top speed reached". A token is never taken for nothing.

## Paper, levels and tokens (Alan 2026-12-26; one free token a level was wrong: it left Paper with nothing to buy)
- **Paper:** 200, 400, 600 a small upgrade (`part_upgrades.paper`; Alan 2026-12-26: "multiple upgrades until you move durability levels"). The first is
  affordable after one average match (330). A Mint part is 9 small upgrades and 3,600 Paper, a Mint plane 14,400, all 24 parts 86,400; the plane parts used to
  cost 94,000 of the game's 167,400.
- **What a small upgrade adds:** a third of the bar, dealt a shown point at a time so each shows something (`pieces` in `PartUpgrades.luau`); three the same way add
  up to exactly the old single upgrade, so Mint is as strong as the simulator measured. Stronger and Steadier can be mixed inside a bar.
- **A token on a part-full bar** fills only the rest; its note says how many boxes.
- **Levels:** Creased 1, Crisp 15, Mint 30 (`part_upgrades.levels`; the two levels are Claude's pick, Alan's idea). An average player
  passes level 12 on day 1 and 22 on day 2 or 3 (`tools/pacing.py`).
- **Free tokens:** one at levels 10, 20, 30, 40 and 50, and nowhere else (`token_levels`).
- **Bought:** 49 Robux, one at a time, no packs, never for Paper. Bought from the part's own button, after the choice.
- **What a button asks for:** Paper when the level is open and you have it, with a yellow "Use a token" row over it (phones: a small "Token" plate beside it) that
  turns the buttons to the token and back (Alan 2026-12-26: "i see no way to use a token in the hangar"); the token plate at the top does the same. Else a token if you hold one, after a note that says why and asks;
  else 49 Robux. A token is never used without that note.
- The buy note says: "Upgrades start over when you prestige." (Prestige comes in Update 1.)

## How fast it goes, measured (2026-12-27)
From the public game's own match records (version 2500 on, 1,539 player rows), with the new flying pay added by its rules; the days are a simulation that always
buys the cheapest thing first. It replaces the guess of 330 Paper a match in `tools/pacing.py`.

| A match that counts | Paper now | Paper, new version | XP now | XP, new version |
|---|---|---|---|---|
| Beginner, 3 minutes | 231 | 298 | 854 | 987 |
| Normal, 6 minutes | 243 | 318 | 910 | 1,074 |

Everybody, also those who hardly flew: 123 to 175 Paper. After a first match half the new players can pay the first upgrade, 65% with the daily gift.

| An hour a day, playing properly | New version | Live now |
|---|---|---|
| First Creased part | 15 minutes | - |
| Whole plane Creased | 28 minutes | - |
| Level 15 | 48 minutes | 55 |
| First bought gun or booster | 2.1 hours | 2.25 |
| Level 30 | 4.3 hours | 5 |
| Whole plane Mint | 4.9 hours | - |
| Level 50 | 15 hours, day 16 | 18, day 18 |

Real players rarely get that far: of 1,884 saves 839 finished a match, 261 five, 10 ten. The first five matches matter most.

## Unfold
Free the first time, then 500 Paper, 1,000, 1,500, up to 5,000, or 100 Robux each time. A small button on the Customize board, there once
an upgrade is made; it asks first and says what comes back. Never in a match. Tokens come back as tokens and Paper as Paper: a token skips
levels, so Paper turned into tokens would be a way round the levels. The Paper that comes back can pay for the Unfold.

## The screens
- **Customize:** as in the picture. Quick build (Speed, Health, Handling, All-round) picks the best body, nose, wings and tail from your
  parts in their condition now, keeps your guns when they fit, spends no tokens, and Undo takes it back.
- **Phones:** four parts to a page, the two green buttons under them, Quick build as one button that opens the four.
- **Shop, Parts:** your plane's four parts on top, guns and boosters under them.
- **Level-up:** the backpack holds the token or the condition a level opens ("Crisp upgrades"), then any new gun or booster. A level with nothing new
  drops the taped note: "You're level 17! Next: 1 upgrade token at level 20".
- **In a match:** at the pit stop on your desk, on the plane you are about to take. Not in the air.
- **First visit:** nothing new before or during the first match. After it, the token plate in the Hangar moves until the first token is used.
- **"Next" lines** (level bar, profile card) name the next gun, booster, condition or token, whichever comes first.

## Who has what already
- **The free tokens your level has passed arrive at once** for everyone who already plays.
- **Parts bought in the old shop are paid back** ([decision](../decisions/2026-12-27-old-buyers-are-paid-back.md)): the Paper spent comes back as Paper; Robux
  spent comes back as tokens worth at least as much (49 each). The parts start Crumpled like everybody's. A note at the main menu tells them once and explains
  how parts work now ([picture](../../.planning/part-upgrades/paid-back-note.jpg)). Levels, skins, guns and chests don't change.
- **Starter pack (99 Robux):** its Swept Wings (49) become one upgrade token (49). The rest stays.
- The 20 Robux products for plane parts go off sale once the new version is out (a late receipt pays tokens). Two new ones, made 2026-12-27 and
  still off sale: a token (49) and an Unfold (100). They go on sale at publishing: the live version doesn't know them.

## Bots and ready-made planes
- Bots never have upgrades. The Fighter flies exactly as today; every other bot plane nearly as today.
- The six ready-made planes use your parts in their condition.
- Rooms stay matched by level as now; upgrades do not count until the records say they should.

## The look
- 24 parts x 3 new conditions = 72 part looks, made in Blender from today's parts; Crisp is today's part untouched. Wrinkles follow
  [the softer version](../../.planning/part-materials/crumpled-softer.png). Bodies that are cardboard or toilet roll crumple as that.
- Same number of pieces and no new pictures, so no extra drawing work beyond a few more triangles.
- **Why bent copies and not pictures:** a skin is already the picture on a part (30 skins x 83 pieces, about 2,500 paint sets today), so wrinkles as
  pictures would need about 7,500 more, each its own download; a clear layer on top draws every part twice. One bent copy works under every skin.
- **The starter plane's four looks, approved by Alan 2026-12-25 ("Yea but is there any way we can get the triangles down?") and published to FFP Test 2026-12-26 (now version 162)** ([in the game](../../.planning/part-upgrades/looks-in-game.jpg)) ([picture](../../.planning/part-upgrades/four-looks.jpg), `tools/art/part_conditions.py`):
  Crumpled is a shaken grid of flat facets, Creased a fan of folds from the wing's front root, Mint has the wingtips folded up and pressed lines along nose, body
  and tail. Triangles for the plane without guns: 730 today, 1,162 Crumpled (1,943 before he asked), 864 Creased, 814 Mint. Twelve Crumpled planes add 1.5% to the triangles in view and no draw calls; no difference in frame time on Alan's PC. Every bend fades out where parts meet, and the
  sticker keeps its own flat mesh and lies on the facet under it.
- **Where looks and frame rate pull apart, frame rate wins** (Alan, same day).
- The 15 skins that replace the whole shape stay clean; the condition then shows on the part's card only.
- **All 24 parts' looks, second version, approved by Alan 2026-12-26 ("the looks are approved. You can upload them."). All 344 pieces went up, then a count found slits where the sky shows through; 278 were fixed and went up again on his go the same day ([fixed picture](../../.planning/part-upgrades/twenty-parts-fixed.jpg)). In FFP Test's Studio, all six planes looked at in all four conditions on a pink wall: no holes. Not published** ([angled, with triangle counts](../../.planning/part-upgrades/twenty-parts.jpg), [from behind](../../.planning/part-upgrades/twenty-parts-behind.jpg)). He liked the first version except Mint's dark lines and the Toilet Roll Gunship's triangles ([his words](../decisions/2026-12-25-every-part-free-and-upgraded.md)).
  - **Mint has no lines:** folded-up wingtips, a longer finer nose, a fin swept back, a crisp spine, by moving corners the part already has. The toilet-roll tube looks the same Mint as Crisp.
  - **Every part is slimmed first** (`slimmed` in `tools/art/part_conditions.py`): triangles nobody can see go, and corners are joined while the shape stays within .03 studs (.05 for the Toilet Roll's four parts). Against today's planes 0.1% of the picture's pixels change, hairlines on edges.
  - Triangles, today to Crumpled / Creased / Crisp / Mint, fixed pieces: Classic 730 to 888 / 708 / 393 / 478; Swift 855 to 960 / 786 / 477 / 532; Racing 965 to 1,410 / 918 / 574 / 649; Courier 1,164 to 1,157 / 954 / 579 / 636; Cardboard Gunship 1,110 to 1,393 / 985 / 643 / 729; Toilet Roll Gunship 2,719 to 1,915 / 1,429 / 1,017 / 1,012.
  - **The slits:** the first upload showed sky through the paper on all six planes (up to 1,397 of a 700-pixel picture's pixels, Mint; today's planes: none). Now the export finds hidden paper with 400,000 lines of sight a part and counts holes itself, joining fewer folds where one would open (`seen`, `holes`, `joining`): at most 102 are left, hairlines on outlines.
  - To build after his OK: `export` writes only Crumpled, Creased and Mint, so add Crisp (step 2) and let `PlaneLooks` use it, on slow devices too; 86 pieces in four conditions is about 340 uploads, replacing the first 36.
- **Gate, settled 2026-12-26:** Alan has no slow phone to measure on, so slow devices simply never fly the bent parts. In light mode (which turns itself on
  for a slow device: [performance](../systems/performance.md)) every flying plane wears today's pieces, and only the menus' planes show their condition
  (`bentName` in `PlaneLooks.luau`; checked in Studio both ways). Built, not published. Every other device: 1.5% more triangles, no difference measured on Alan's PC.

## What we count
Upgrades made (with Paper, a token or free; Stronger, Steadier, which part), bought, Unfolds, and what condition every plane in a match had. Watch: how many use
their first upgrade (nothing to compare with yet), how many play a second match (counted today), and Mint against no upgrades in real fights.
**Undo or shrink it if** a whole Mint plane wins more than 60 of 100, or fewer new players come back for a second match.

## Building it, all in FFP Test
On its own branch, so the public game can still get fixes meanwhile. Each step works before the next starts.
1. **Rules and saving** (built 2026-12-25)**:** the table above, tokens, Unfold, old buyers. With tests: 6,000 random clicks never make or lose Paper or a token. On 2026-12-27 the update ran on a copy of all 1,884 public saves: every one loads, no level changes, and only the 22 old buyers' Paper does.
2. **Flying** (built 2026-12-25, not yet seen in Studio)**:** upgrades change the real plane; bots stay plain. Simulator with the built numbers
   (`py -3.11 .planning/part-upgrades/built_check.py`): Mint 54.6 of 100 against none, 53 against one upgrade a part. Bot matches still to run.
3. **Customize board, Unfold, Quick build** (built and played in Studio 2026-12-25: [picture and game](../../.planning/part-upgrades/customize-picture-vs-game.jpg),
   [phone](../../.planning/part-upgrades/customize-phone.jpg))**,** with today's looks. The pit stop's Customize is the same board.
4. **Shop, level-up, pit stop, starter pack, "Next" lines,** and every sentence in the game that says you buy a part (built and pressed through in Studio
   2026-12-25: [shop](../../.planning/part-upgrades/shop-picture-vs-game.jpg), [level-up](../../.planning/part-upgrades/level-up-picture-vs-game.jpg),
   [the product pictures](../../.planning/part-upgrades/product-pictures.jpg), not uploaded). The level-up card shows Crumpled wings turning Creased, as in his picture (seen on PC and phone, 2026-12-25).
   The lessons teach it too (built 2026-12-26): [tutorial](../systems/tutorial.md).
5. **The looks:** one plane's four parts first, on a real plane in FFP Test, for Alan's yes. Then the rest.
6. **A whole play-through** as a new player and as an old one, PC and phone.
7. Alan plays it in FFP Test. The public game only on his word.

**Needs his go when it comes up:** the two new Robux products, taking the 20 off sale, uploading the 72 looks, bot matches, saving or
publishing FFP Test, and the public game.

Back to [the docs map](../HOME.md)
