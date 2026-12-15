# Steam plan: Fly Fight Paper on PC, with real servers

**Status:** second version, 2026-12-14, after Alan's rulings the same day
([decision](../decisions/2026-12-14-steam-real-servers-free-cosmetics-unreal.md)). The first version (Godot, matches
hosted by players, a paid game) is replaced; git keeps it. Nothing is installed, bought, signed up for or built.
Web facts were read on 2026-12-14 unless a date says otherwise. Back to [HOME](../HOME.md).

## The whole plan on one screen
- **What you ruled:** real servers like shooter games have. Free to play. Only cosmetics for money. Something new in
  place of the avatar at the desk. Unreal Engine, with Fortnite and other platforms in mind. One update that reaches
  every version. Release much later, after a few Roblox updates.
- **Unreal is the right engine for those rules.** It is built for matches run on real servers, and Claude and Codex
  now plug straight into its editor ([5.9, out 10 December](https://www.unrealengine.com/news/unreal-engine-5-9-is-now-available)).
- **The catch with Fortnite:** today a game made in Unreal can **not** be dropped into Fortnite. Fortnite has its own
  editor and its own language, Verse. Epic is joining the two in Unreal Engine 6: early version at the end of 2027, full
  version 12 to 18 months after ([Epic](https://web.archive.org/web/20260621132509/https:/www.unrealengine.com/news/the-road-to-ue-6)).
  Your "way later" fits that well.
- **The catch with free plus real servers:** the bill comes every month, before anyone buys anything. About **$360 a
  month** with 25 people online on average, **$1,430** with 100, **$7,100** with 500. Nothing when nobody plays. We set a
  hard limit so it can never run away.
- **One update, every version: yes, for about 40% of the code plus the art.** The numbers and the rules are changed once
  and go everywhere. Screens, controls and the shop are built per version. The trick: run our **same** Luau rule files
  inside the Unreal game, not a translated copy.
- **Time at this project's pace:** flying online on a real server **3 to 5 weeks**; a Steam version people can play
  **5 to 7 months of work days**, spread over as long as you like.
- **Money to start: $0.** To release: Valve's $100, then servers.

**Nothing starts yet** (Alan, 2026-12-14, later the same day): first more talking and more research. He will pay **$0 a
month** for servers, and testing needs none: the server program runs on his own PC with bots, and he joins it like any
player. How a free public game could launch on $0 is [the open problem](#the-0-problem).

## 1. What the game is made of
Counted from the code on 2026-12-14: **212 files, 77,408 lines.** Not all of that is hand-written:

| Part | Lines | What it means for Steam |
|---|---:|---|
| Data tables made from our settings files | 23,158 | Not rewritten. Unreal can read the same 18 files in `config/` |
| A saving library someone else wrote | 2,243 | Dropped. It only works on Roblox |
| Our own code | about 52,000 | Sorted into the three buckets below |
| Tests (65 files, 956 checks at last count) | 13,244 | The rule tests move with the rules and prove the copy is right |

### The three buckets
**Bucket A: pure rules, kept as they are** ([how](#8-one-update-every-version)). These are the 45 files in `src/shared/`, 7,676 lines.
- 23 of them (3,736 lines) never mention Roblox at all: aim help, the economy, missions, the parts catalog, chest and
  look rules, boost timers, bot tactics, what a save may contain.
- The other 22 (3,940 lines) mostly use Roblox's words for positions and directions, for example
  `src/shared/CombatRules.luau` and `src/shared/FlightRules.luau`. Unreal has the same ideas, but it
  measures in centimetres and its "up" is a different axis. Size and direction get their own tests.
- A handful are Roblox-only and stay behind, such as `src/shared/RobuxPrices.luau`.

**Bucket B: parts every engine has its own version of.** The idea stays and the code is written again: flight physics,
the camera, controls, menus, the HUD, effects, sound playing, messages between players.

**Bucket C: Roblox-only, needs a new design.** About 5,000 lines, nearly half of them the saving library: the
player's own avatar, Robux and the shop, finding a server, invites, the group chest, badges, come-back notes, the
numbers we record, and the special loading tricks for phones.

### Every system
| System (its page) | Files / lines | Leans on Roblox for | Bucket | On Steam |
|---|---:|---|:-:|---|
| [Flight](../systems/flight.md) | 13 / 1,934 | Physics; your own PC flying your own plane | A + B | Same design, same numbers; feel checked by you |
| [Weapons](../systems/weapons.md), [damage](../systems/damage-and-deaths.md) | 11 / 3,138 | Shape checks against the world | A + B | Rules translate; effects rebuilt |
| [Bots](../systems/bots.md) | 7 / 1,891 | Seeing through the world, routes | A + B | Carry over. They matter more on Steam |
| [Modes and points](../systems/modes-and-scoring.md) | 10 / 3,460 | Messages, pop-ups | A + B | Rules translate |
| [Desks and service](../systems/desks-and-service.md) | 9 / 2,365 | Seated avatars, the launch throw | A + B | Needs the new character |
| [Planes and builds](../systems/planes-and-hangar.md) | 7 / 1,453 | Model pieces | A + B | Same parts and stats |
| Skins and trails | 21 / 6,844 | Shapes changed while playing, particles | B | The biggest looks job; can arrive in waves |
| Hangar screens | 8 / 2,955 | Menus, 3D pictures in menus | B | Rebuilt from the same pictures |
| [Menus, HUD, settings](../systems/menus-and-hud.md) | 13 / 3,405 | Menus | B | Rebuilt; adds controller use everywhere |
| [Shop, chests, gifts, maps](../systems/economy-and-shop.md) | 21 / 5,170 | Robux, random-item rules | A + C | Earning rules stay; the Robux shop goes, a cosmetics shop comes |
| Missions | 2 / 888 | Menus | A + B | Rules translate |
| [Saving](../systems/saving.md) | 6 / 4,269 | Roblox's data stores | A + C | Our own bank service |
| Winners and emotes | 12 / 4,768 | Roblox's 15-piece body | B + C | Redone on the new body; a few first |
| [Tutorial](../systems/tutorial.md), first visit | 14 / 4,006 | Menus, notes | B | A short version first |
| [Ranks](../systems/ranks.md), level-up | 5 / 1,166 | Menus | A + B | Same badges |
| [Escapes](../systems/escapes.md), [train](../systems/monorail.md), room | 8 / 1,251 | Lighting, world parts | A + B | Same |
| [Sound](../systems/sound-and-effects.md) | 1 / 542 | Roblox's sound library | B + C | Same moments, new recordings |
| Avatars | 2 / 168 | Avatars | C | Our own student |
| Finding a match, friends, invites | 7 / 637 | Server moves, shared memory | C | The matchmaker and Steam invites |
| Phone controls and phone sizes | 5 / 881 | Touch | drop | The aim help is kept for controllers |
| Loading | 3 / 643 | Roblox downloads | drop | A PC game has its files already |
| Recorded numbers | 2 / 324 | Roblox analytics | C | Our own records, plus Steam's reports |
| Start-up; films and dev tools | 6 / 2,092 | Studio | B | Dev menu yes, film tool later |

Each file is counted once, under the system it mostly serves.

### Roblox services, and what replaces each
| Roblox gives us | Where | On Steam |
|---|---|---|
| Servers and messages (102 sends in 26 files) | nearly everywhere | Unreal's own server and messages |
| **Attributes** (labels on objects that every player's game sees by itself): 463 writes, 1,091 reads in 108 files | nearly everywhere | Unreal can copy chosen values to every player, but each must be chosen. This is the hidden wiring of our game and must be designed on purpose |
| Data stores, shared memory, server messages | saving, matchmaking | Our own small "bank" service, and Epic's free matchmaker |
| Robux checkout and receipts | shop, hangar, fold cam | Steam's purchase window, cosmetics only |
| Moving players between servers | matchmaking, menus | The matchmaker |
| Badges, group, invite box, phone notes | `src/server/ProfileRuntime.luau` and others | Achievements, Steam group, Steam invites; no phone notes |
| Avatars and saved outfits | `src/server/AvatarService.luau` | Our own student character |
| Chat and text filter | `src/client/Bootstrap.client.luau`, hangar names | Preset words are safest; Steam's text filter for names |
| Streaming (sending the world in pieces) | loading | Not needed |

### The good news hiding in the design
On Roblox each player's own PC flies their own plane, and a real server checks it and decides every hit. Unreal can be
set up the same way, so the design can move over. We already know the numbers, too: other planes are drawn 0.18 s
late, and the server looks back up to 0.33 s to judge a shot fairly.

## 2. What we own, and what must be replaced
This is my reading of the terms, not a lawyer's.

### Ours
| What | How much | Why it is fine |
|---|---|---|
| Blender models (planes, parts, skins, trails, toys, rebuilt town) | about half of 1,663 model files; the other half are Meshy pieces, mostly the old town | Made here, by Claude, Codex and our scripts |
| Codex pictures (menus, skins, posters) | 890 menu pictures, plus skins and textures | OpenAI's terms give you the output ([terms](https://openai.com/policies/row-terms-of-use/)) |
| Meshy models | 42 jobs, 38 things (old town buildings, 6 weapons) | Paid plans own their models ([Meshy](https://help.meshy.ai/en/articles/10137554-what-is-the-ownership-of-the-generated-models)); our jobs used a key only paid plans can make ([Meshy](https://docs.meshy.ai/en/api/quick-start)). **Keep the receipt** |
| Tripo models (early Dragon shape, second-map references) | a few | Paid users own them and Steam games are named as allowed ([Tripo](https://www.tripo3d.ai/help/privacy-policy/how-to-use-tripo-models-commercially)). **The first tests on the free plan belong to Tripo: never ship those** |
| Our own sounds | 23 | Cut from Gemini videos (Google [doesn't claim them](https://policies.google.com/terms)), made by you in Mirelo, or from Pixabay (games allowed, [FAQ](https://pixabay.com/service/faq/)). I could not find Mirelo's own terms page: **check it** |
| Rules, numbers, names, words, look | all | Roblox's terms leave creators owning what they make, and take a licence to use it ([terms](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use), effective 2026-11-01) |

### Not ours outside Roblox: the replacement list
| What | About how many | Replace with | Size |
|---|---:|---|---|
| Avatars at the desks, bot outfits (12 cast, 157 spare) | every pilot | Our own student ([section 5](#5-the-player-at-the-desk)) | Big |
| Music (8 match, 2 lesson, 4 winners' songs) | 14 songs | Licensed or commissioned music, your ears | Medium |
| Sound effects (54 from Roblox's library, 11 built in) | 65 sounds | Free game bundles such as Sonniss's yearly one, Pixabay, or our own | Medium |
| Free models in the classroom: floor plants, shelf plant, pencil cups, backpacks, globe, Earth, Jupiter, planet and star mobiles, wall clock, paper cranes, paper boat | 12 | Simple Blender models | Small |
| Free models in the ducts: spiders, web, screwdriver, wrench, torch, toy car | 7 | Blender | Small |
| The winners' books, the sonic ring | 2 | Blender | Small |
| **Noob Blade, its guns, rider, trail and sounds; the time capsule** | 1 secret set | **Leave it on Roblox.** It is built from Roblox's own characters and tools | None |
| Roblox's dances, built-in surfaces and menu font | a few | Ours, and free fonts. Our handwriting font (Kalam) is a Google font; check its licence file | Small |

- **Roblox's licensed music is the clearest case:** the European version of its terms allows it
  "solely on the Services", and the Korean version forbids taking it out
  ([EEA terms](https://en.help.roblox.com/hc/en-us/articles/52986395990932-Roblox-Terms-of-Use)).
- **For free models and other library sounds I found no page saying yes or no.** So I treat them as a no. Some could
  be bought separately from their makers; replacing them is simpler.
- **Steam asks about AI.** You must say which art, sound and text was made with AI tools, and players see it on the
  store page ([content survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey),
  [review rules](https://partner.steamgames.com/doc/store/review_process)). Most of our pictures and some models
  count. It is allowed. Some players dislike it and will say so in reviews.

### The town needs one thing from you
The newest town lives only in the place saved on Roblox: 46 buildings rebuilt from 8,361 plain pieces
([town rebuild](TOWN-REBUILD-PLAN.md)). The copy on this PC is from 18 November, before that rebuild. When we start, I
need you to use **File > Save to File** once. A small script then turns the pieces into Unreal's format.

## 3. The engine: Unreal
My first version scored Unreal last. Your rulings change what matters: real servers, Fortnite later, and AI built in.

**Why it fits now**
- **Real servers are its home ground.** One program runs the match with no screen, and every player connects to it
  ([Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/setting-up-dedicated-servers-in-unreal-engine)).
- **AI support is real.** Claude Code and Codex can work inside the editor: place things, build menus and effects, look
  at screenshots, test the game, measure speed
  ([Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-mcp-in-unreal-editor)). Epic still labels
  this part *experimental*: it can change or break.
- **Fees:** free until the game has made $1 million, then [5%](https://www.unrealengine.com/license).
- **Your PC is strong enough:** RTX 5080, 9800X3D, 32 GB of memory and 1,576 GB free on C.

**What is harder than on Roblox**
- **Many Unreal files are not text,** so two sessions can't compare or merge them the way we do now. Our rule: keep
  everything we can as text (Luau rules, settings files, C++, scripts that build the menus), and let only one session
  touch the rest at a time.
- **To make a server we must build Unreal itself from its source code.** Free, but a big download, and it needs you once:
  an Epic account, accepting their terms, and linking a GitHub account
  ([Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/downloading-source-code-in-unreal-engine)).
- **Weak PCs.** Unreal's fancy lighting is heavy. A paper-and-crayon game can turn most of it off. Nobody has measured
  our game in it yet.

**5.9 or wait for 6?** Start on 5.9. Epic says projects get a path from 5 to 6, with tools to convert them. We keep our
rules outside the engine's own code, so less has to be converted.

## 4. Real servers
**How a match works.** You press Play. The *matchmaker* (a small program that groups players) picks people near you and
near your skill. A room starts on a rented computer in your part of the world, or you drop into one with bots in the
empty seats. The server flies the bots, judges every hit and gives the rewards. Nobody's PC is in charge.

**Three pieces run on rented computers**
1. **Match rooms.** One per match, started when needed, closed when the last person leaves.
2. **The matchmaker and anti-cheat.** Epic gives both away, for any store, with
   [no fee and no player limit](https://onlineservices.epicgames.com/licensing). The same service can later let Steam,
   Epic and console players meet.
3. **The bank.** A small service that keeps accounts, progress and purchases. It replaces Roblox saving.

**What it costs.** My sums use one rental company's public price
([Edgegap](https://edgegap.com/pricing.md): $0.00115 a minute per processor, $0.10 per GB), one processor a room, and six
real people in a room of twelve:

| People online, on average, day and night | Rooms | A month, rented by the minute |
|---:|---:|---:|
| 0 | 0 | about $0 |
| 25 | 4 | about $360 |
| 100 | 17 | about $1,430 |
| 500 | 83 | about $7,130 |
| 2,000 | 333 | about $28,500 |

For scale: WEBFISHING, a small hit, had 259 people on at one moment this Monday.

- **That is about 2 cents for each hour one person plays.** Someone who plays 10 hours costs about 20 cents. If you keep
  $3.50 from a $5 skin, **one buyer pays for about 17 such players.** I found no trustworthy figure for how many players
  buy in a game like ours, so treat this as the number to beat, not a forecast.
- **How we bring it down:** fuller rooms; less data per plane; and, once there is steady play, a whole rented machine at
  [$280 to $350 a month](https://edgegap.com/pricing.md), which by my sums holds about 15 rooms. If three such
  machines cover 100 people, that is roughly $1,000 instead of $1,430.
- **How it can never surprise you:** a fixed limit on rooms. When it is reached, players wait in a short line.
- **Launch day is the spike.** Free games on Steam mostly peak on day one and settle at
  [6% to 20% of that](https://newsletter.gamediscover.co/p/how-goose-goose-duck-hit-700k-ccu) (2023). Renting by the
  minute fits that.
- **Practice and lessons against bots can run on the player's own PC.** Nobody else is in them, so no fairness is lost
  and they cost nothing.

None of this is measured. The first online test tells us how many rooms one computer really holds.

### The $0 problem
Alan, 2026-12-14: "I wouldn't pay anything."
- **Building and testing: $0 works.** The real server program runs on his PC, full of bots. A delay can be faked to feel
  like a far-away player.
- **A public launch with real servers: $0 does not work by itself.** Somebody pays for the computers. Ways to look at next:
  starter credits for new studios (Amazon's self-funded path is [$1,000](https://aws.amazon.com/gametech/activate-aws-for-games/);
  needs a company website or profile), Epic's grants (not checked yet), letting the Roblox game's income pay, or a small limit on
  rooms with bot matches on the player's own PC for everyone else.
- **What happens without a plan:** Spectre Divide, a free shooter, had about 400,000 players and a peak near 10,000 at once, and
  still [closed in March 2025](https://www.gematsu.com/2025/03/spectre-divide-to-end-service-within-30-days-developer-mountaintop-to-close)
  because income didn't cover its daily costs. It also had a whole studio to pay; we don't.

**Cheating.** Today's server checks carry over and nobody can tamper with the server. Still possible: programs that aim
for you. The free anti-cheat stops many of those, not all.

## 5. The player at the desk
On Roblox the giant kid at each desk is the player's own avatar. Steam has no avatar, so we make one. It matters more
than before: it is one of the main things people can buy.

| Idea | What it is | Good | Bad |
|---|---|---|---|
| **A. Your student** (my pick) | A stylised kid or teen you dress: hair, face, skin, clothes, hats, backpack | Closest to today; endless clothes to sell; every emote and the launch throw work | The most art work; must not look like Roblox's figure |
| **B. Paper-craft pilot** | A person cut and folded from paper and card | Very much our look; cheap to make many of | Less "that's me" |
| **C. Desk toy** | An eraser animal, a pencil topper, a wind-up robot | Funny, easy to sell, unlike anyone else | Loses the giant kid looming over the town |

A and B can mix: your student sits at the desk, and a small paper pilot rides the plane. All bots and players share one
skeleton, so every emote fits everyone, which Roblox's odd bodies never allowed.

**Each platform fills the same seat its own way:** Roblox avatar on Roblox, your student on Steam, and in Fortnite the
player's own Fortnite outfit.

## 6. Free to play, cosmetics only
**What goes from the Roblox shop:** buying parts or weapons early, level skips, forever 2x passes, Paper packs, the
starter pack with parts in it, and paid chests. **What stays earned:** every part and weapon, through levels and Paper.

**What we can sell:** plane skins, trails, student outfits, desk and hangar decorations, emotes for the winners' stand,
launch-throw styles, fold effects (what happens to a plane you fold), and later a season pass with looks in it.

This fits Steam. The makers of King of Crabs, a free Steam game, found players there
["much more sensitive about pay to win"](https://newsletter.gamediscover.co/p/deep-dive-inside-king-of-crabs-steam)
than on phones (2021).

**XP boosts: earned, never sold for real money.** Alan leans this way (2026-12-14, "maybe, possibly"): win them from missions
and levels, or buy them with Paper you earned. Call of Duty gives its double-XP tokens mostly through play, events and its
battle pass, and some paid bundles hold them too ([guide](https://lfcarry.com/guides/mw4-double-xp)). Other shooters are still to be checked.

**How buying works on Steam**
1. The shop shows prices in real money, in the player's own currency.
2. They click Buy. Steam's own window opens over the game, and they pay with their Steam Wallet or card. We never see a
   card number.
3. Valve tells our bank it is paid, and the bank hands over the item
   ([Valve](https://partner.steamgames.com/doc/features/microtransactions/implementation)).
4. Valve keeps 30% and pays you the rest.

Valve has a pretend mode for testing purchases. I would price in plain dollars, not in a made-up coin: simpler, and
easier to trust. Paid random chests stay out: new games with them get a
[16 rating in most of Europe](https://www.reedsmith.com/articles/pegi-launches-interactive-risk-categories-overhauls-age-ratings-for-loot-boxes-in-game-spending-and-communication-features/),
and New York [sued Valve](https://ag.ny.gov/press-release/2026/attorney-general-james-sues-game-developer-promoting-illegal-gambling-through)
over them in February 2026.

Things bought on Roblox don't move to Steam: different shops, different companies. Say so plainly from day one.

## 7. Fortnite and other platforms
Alan confirmed he means **Fortnite's** maps, which Epic calls *islands*. It can work for a Roblox game: Steal a Brainrot's
licensed Fortnite version peaked at about [400,000 players at once](https://en.wikipedia.org/wiki/Steal_a_Brainrot).

**Today**
- Islands are made in a separate editor, with the Verse language. Our Unreal game can't be moved in. Our models and
  pictures can; code can't.
- The player is a Fortnite character. Creators have built a
  [flying chair](https://uefncentral.com/library) by reading the player's keys and swinging the camera, so a paper plane looks
  possible. **Whether it feels like our game is unknown.**
- [Epic's rules](https://legal.epicgames.com/fortnite/developer-rules) that touch us: no kill replays (so no fold cam), no
  links to our other versions, it must run on phones, and custom outfits can't be sold and lose Epic's playtime payments.
- Islands can sell items for V-Bucks. You get [half their V-Bucks
  value](https://dev.epicgames.com/documentation/en-us/fortnite/account-level-monetization-in-fortnite); all of it only until
  about the new year (Epic's pages give two dates).

**Later, with Unreal Engine 6:** Epic's aim is to build a game once and ship it to the normal stores *and* into Fortnite.
That is exactly what you want, but it is a promise, not a product, until the end of 2027 at the earliest.

**So:** build Steam in Unreal 5.9. Try one small island (one plane, one street, no money) as a cheap test of the feel.
Decide on the real Fortnite version when Unreal 6 can be tried.

| Platform | When | Why |
|---|---|---|
| Steam | First | The main PC shop |
| Epic Games Store | Soon after | Nearly the same PC game; Epic takes [0% of the first $1 million a year](https://store.epicgames.com/news/epic-games-store-updates-revenue-share-keep-100-of-the-first-1m-per-product-per-year), then 12% |
| Fortnite | Test early, real version after Unreal 6 | Huge audience; must be its own smaller game until then |
| Xbox, PlayStation | After Steam is steady | Unreal supports them; each company must approve us |

## 8. One update, every version
Today one change goes to one game. With four versions, doing everything four times would bury us. The answer is to split
the game in two.

| Changed **once**, used everywhere | Built **for each** version |
|---|---|
| All numbers: damage, speeds, prices in Paper, levels (`config/`) | Screens and menus |
| The rules: hits, points, missions, bots' choices, what fits on a plane | Controls |
| Models, pictures, sounds, made once in Blender and exported | Flight physics and effects |
| Words, names, mission texts | The shop, saving and friends |
| The tests that prove the rules | The player at the desk |

By lines, the left side is about **30,800 of 77,400, or 40%** of today's code, plus nearly all the art. It should grow: each
time we touch a rule we move it to the left side.

**The trick that makes it work.** Our rules are written in Luau, and Luau is free and
[made to be built into other programs](https://github.com/luau-lang/luau): Alan Wake 2 and Warframe already do it. So the Unreal game can run the **same files**
Roblox runs. Change a weapon rule once and both games have it. I found Lua add-ons for Unreal but no finished Luau one, so
we would write that bridge ourselves. It is the first thing to prove. If it fails, we translate the rules and use an
**answer key**: both versions get the same thousands of questions, and every answer must match. Fortnite needs the answer
key anyway, because it only runs Verse.

**What an update looks like**
1. Change the number, rule or model once.
2. The tests run. A wrong answer anywhere stops it.
3. Each version is built by itself.
4. You try it, then each shop releases it. Roblox and Steam are in our hands; Fortnite and consoles do their own checks
   first, so they may land later.

A new weapon or skin could reach every version this way. A new *screen* still has to be built for each. Same day
everywhere is a goal, not a promise.

## 9. What Steam lets us do that Roblox doesn't
Ideas to pick from. Nothing here is planned or tested.

| Idea | What the player gets | Size |
|---|---|---|
| **Draw your own plane** (my favourite) | A sheet of paper and crayons in the game. Draw on it, it folds into your plane, others see it. Steam's [Workshop](https://partner.steamgames.com/doc/features/workshop) lets players share them, and we can pick the best. Needs a way to report and block bad drawings | Big |
| **Paper that acts like paper** | Wings that bend in a turn, scorch, go limp when wet, and tear where they were hit | Medium to big |
| **The film room** | Every match saved. Fly the camera around it, slow it down, save a clip. Unreal can record matches | Medium |
| **Bigger fights** | 24 planes, or two classrooms against each other | Medium; costs more server |
| **Ranked seasons** | Real ladders, possible because our own server keeps score | Medium |
| **Towers that come down** | Cardboard buildings that fall as the match goes on | Big |
| **Better light and paper** | Sun through the windows, paper you can see light through | Medium; must stay light for weak PCs |
| **Flight sticks and any controller** | Steam handles most of them | Small |
| **No phone limits** | Sharper pictures, longer sounds, no loading tricks | Comes free |
| **Our own numbers** | Record what we like, with no 100-event limit | Small |

## 10. What Steam gives us, and its rules
**Free with Steam:** friends and "Join game", lobbies, achievements (100 at first), leaderboards only our server can
write to, a safe list of who owns which item ([Inventory](https://partner.steamgames.com/doc/features/inventory)), a free
separate [test version](https://partner.steamgames.com/doc/features/playtest) that takes as many strangers as we choose,
and [protection from network attacks](https://partner.steamgames.com/doc/features/multiplayer/steamdatagramrelay) on our
servers.

**The steps before release**
1. **Sign up:** legal name, bank, tax, proof of identity. Valve says
   [15 to 30 days](https://partner.steamgames.com/steamdirect). Only you can do this.
2. **Pay $100.** Free games pay it too. It [comes back](https://partner.steamgames.com/doc/gettingstarted/appfee) once the
   game has made $1,000, purchases inside the game included.
3. **Wait at least 21 days** between paying and releasing.
4. **Store page review:** [3 to 5 working days](https://partner.steamgames.com/doc/store/releasing). Send it 7 early.
5. **"Coming soon" page for at least 2 weeks,** better for months: people add the game to their wishlist and get an email
   on release day.
6. **The game is reviewed,** then **you** press Release. After that we update whenever we want.

Allow about two months, done while we build.

- **Say what was made with AI.** Steam asks, and players see the answer on the page
  ([rules](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)). Most of our pictures count. It is allowed;
  some players will complain.
- **Steam Deck badge** (Valve's handheld): everything works on a controller, letters at least 9 pixels tall, 30 frames a
  second ([rules](https://partner.steamgames.com/doc/steamdeck/compat)). Our phone screens give us a head start.
- **Controller:** today it only fires on Roblox ([backlog J5](RELEASE-BACKLOG.md)). The phone stick and aim help are the
  starting point.

## 11. The steps
### Where the time guesses come from
From 29 September to 14 December there was work on 70 days in 11 weeks, about 6 a week. The rebuilt flight, combat and bots took
**6 days** to reach your "it is fun". The first town took about **9**, 16 emotes about **8**, the skins about **4 weeks** on
and off. Typing is the small part; looking, playing and changing is what takes days. Unreal is new to this project, so I
added room for that. **These are guesses until step 1 is done.**

| Step | What you get | Work days | Your gate ★ |
|---|---|---:|---|
| **0. Groundwork** | Unreal built on this PC; our Luau rules running inside it; one plane and one building in | 6 to 10 | Go, and your Epic sign-in |
| **1. Online on a real server program** | You flying and shooting against bots, joined to the server program running on your own PC ($0) | 14 to 20 | ★ **Does it feel like our game? Go on or stop** |
| **2. The whole match** | Classroom and town, all weapons and parts, 3 modes, full bots, HUD, menus, hangar | 35 to 50 | ★ An evening of real matches |
| **3. You at the desk, and the shop** | The student, looks, accounts and saving, Steam buying, new sounds and songs, missions, short tutorial | 42 to 65 | ★ The student's concept first; ★ the shop |
| **4. Ready for strangers** | Controller, weak PCs, anti-cheat, many rooms at once, store page, then a Steam Playtest and its fixes | 28 to 42 | ★ Store page; ★ start the Playtest |
| **5. Release** | Free on Steam, Early Access or full | your day | ★ You press the button |

Steps 0 and 1: **20 to 30 days** (3 to 5 weeks). All of it: **125 to 187 days,** about 5 to 7 months at full pace. Longer
than the first version, because real servers, accounts and a shop are extra work.

### The first night
**On hold (Alan, 2026-12-14): talk first.** When it does start, it needs no Unreal, no account and no money, and can't touch the Roblox game. It goes in its own new folder.
1. **Run our rules outside Roblox.** Get the free official Luau program and run the 23 pure rule files and their tests
   with it. **This helps the beta too:** those tests could run without opening Studio.
2. **Make the other 22 run** with a small stand-in for Roblox's positions and directions, and list what can't.
3. **Write the "change once" list:** every file, left side or right side.
4. **Three concept pictures for the player at the desk** (ideas A, B and C).
5. **One concept picture of "draw your own plane".**
6. **The exact replacement list** for sounds, songs and free models, file by file.

Unreal itself starts on a later night, after your sign-in.

### Who does what
| Job | Who |
|---|---|
| Rules, tests, answer key, Blender exports, small replacement models | Codex, overnight. Code jobs that I start fail on the new PC ([lessons](../workshop/lessons.md)), so until that is fixed, you start them or Claude does them |
| Servers, flight feel, the Luau bridge, checking everything | Claude |
| Concept pictures | Codex |
| Sign-ins, money, feel, look, price, release | Alan |

### Risks
| Risk | How likely | What we do |
|---|---|---|
| The server bill is bigger than the shop's income | High at first | Limit on rooms; rent by the minute; looks worth buying before release |
| Few people online | High for any small online game | Bots; a first audience from Roblox and our clips; wishlists |
| Flying doesn't feel the same | Medium | Same numbers, films side by side, your gate in step 1 |
| The Luau bridge doesn't work well | Medium | Proven first; the answer key is the backup |
| Unreal 6 changes a lot | Sure to happen, unsure how much | Rules kept outside the engine |
| The beta loses attention | High if both run by day | Beta first; Steam gets nights |
| AI tools in Unreal are experimental | Medium | Most work stays in text files |
| Bad drawings or names from players | Sure, if we allow drawing | Report button, Steam's text filter, approval first |

## 12. Every cost
Nothing here is approved. Each line is your decision.

| Cost | When | How much |
|---|---|---|
| Unreal, Blender, Luau, Epic's online services | now | $0 |
| Testing | steps 0 to 3 | $0: the server runs on your PC with bots |
| Steam fee | before release | $100, back after $1,000 of sales |
| Match servers | monthly, once open | $0 empty, about $360 with 25 online, about $1,430 with 100 |
| The bank (accounts and saves) | monthly | about $25 to $60, my estimate |
| Valve's share | every sale | 30% |
| Epic's share | after $1 million | 5% |
| 14 songs, 65 sounds | step 3 | $0 with free bundles; paid music not priced |
| A company, tax advice, privacy rules, a trademark | before release | Not priced; ask a professional. We will hold players' accounts, so privacy rules apply to us, not to Roblox |
| Claude and ChatGPT plans | monthly | As today |

## Decisions for Alan
My pick comes first.
1. **The first night's list:** on hold until we have talked (Alan, 2026-12-14).
2. **XP boosts:** earned, or bought with Paper, never real money. Alan leans yes; not final.
3. **The player at the desk?** Your own student, A. Or wait for the three pictures.
4. **Servers: answered, $0 a month** (Alan, 2026-12-14). Open: what pays for them at launch ([the $0 problem](#the-0-problem)).
5. **A small Fortnite test island?** Yes, after step 1, as a free test of the feel.
6. **When does step 0 start?** After the beta is out and steady, at night.
7. **Your name.** Valve needs your legal name privately. European law may require a seller's name and address to be shown;
   I found that only on a [law firm's page](https://blog.promise.legal/eu-digital-services-act-indie-game-studios/), not
   Valve's. You don't want yours public, so **ask before paying.** A company may be the answer.

## Things I could not confirm
- How the game runs in Unreal, and how many rooms one server computer holds. Step 1 measures both.
- How many players buy in a free game like ours.
- Whether plane controls can feel right inside Fortnite.
- Whether Epic keeps its dates for Unreal 6.
- Whether Roblox lets us mention the Steam game inside the Roblox game.
- What Steam shows publicly about a seller in Europe.
- Mirelo's own terms, and whether Roblox's non-music library sounds may be used elsewhere (treated as no).
- How the New York case ended, if it has.

## Related
[Beta roadmap](BETA-ROADMAP.md) · [Release backlog](RELEASE-BACKLOG.md) · [Second map](SECOND-MAP-PLAN.md) ·
[Vision](../vision/VISION.md) · [Model catalog](../art/models.md)
