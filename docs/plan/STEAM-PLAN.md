# Steam plan: remaking Fly Fight Paper for PC

**Status:** plan only, written 2026-12-14, waiting on Alan. Nothing is installed, bought, signed up for or built.
Web facts were read on 2026-12-14 unless a date says otherwise; the links are beside them and listed at the end.
Back to [HOME](../HOME.md).

## The whole plan on one screen
- **Can it go to Steam? Yes, as a remake, not a copy.** Roblox is both the toolbox and the landlord: it gives us
  the servers, the saving, the shop, the avatars and the menus. On Steam we bring our own toolbox.
- **What carries over:** every rule and number, nearly all the art, all your decisions, and the tests that prove the
  rules work. **What doesn't:** the Roblox avatars, 14 songs and about 65 sounds, about 20 free models, the secret
  Noob Blade skin, and everything to do with Robux.
- **Engine: Godot 4.** (An *engine* is the program a game is built in and runs on, as Roblox Studio is now.) It is free
  with no royalties, its Steam plugin is current, and its files are plain text, which is what lets Claude and Codex
  work in it without you clicking things. Its weak spot is online play, so the first job tests exactly that.
- **Online: players host the matches.** One player's PC runs the match and Valve's free network connects the others.
  Monthly server cost: **$0**. The price we pay is that a cheating host can cheat, so nothing worth money may depend
  on a player's PC.
- **Money: my suggestion is a cheap paid game,** every part earned by playing, no paid chests.
- **Time, at the pace this project has really run (nearly every day):**
  - Online dogfight you can fly with a friend: **about 3 weeks**
  - Smaller Early Access version: **about 3 to 5 months**
  - Everything the Roblox game has: **about 4 to 6 months**
  - If the Roblox beta gets most of the days, roughly double these.
- **Cost to find out if it works: $0. Cost to put it on Steam: $100** (Valve's fee). Valve then keeps 30% of sales.
- **When: after the Roblox beta is out and steady.** Its numbers tell us whether people stay. If they don't, a remake
  won't fix that.
- **Biggest risk: empty matches,** not the code. Our bots help a lot, because the game works with one person online.

**The first yes I need:** may I build the 3-week online test once the beta is out? It costs nothing and you can stop
after it. The rest is in [Decisions for Alan](#decisions-for-alan).

## 1. What the game is made of
Counted from the code on 2026-12-14: **212 files, 77,408 lines.** Not all of that is hand-written:

| Part | Lines | What it means for Steam |
|---|---:|---|
| Data tables made from our settings files | 23,158 | Not rewritten. Godot can read the same 18 files in `config/` |
| A saving library someone else wrote | 2,243 | Dropped. It only works on Roblox |
| Our own code | about 52,000 | Sorted into the three buckets below |
| Tests (65 files, 956 checks at last count) | 13,244 | The rule tests move with the rules and prove the copy is right |

### The three buckets
**Bucket A: pure rules, translated almost line for line.** These are the 45 files in `src/shared/`, 7,676 lines.
- 23 of them (3,736 lines) never mention Roblox at all: aim help, the economy, missions, the parts catalog, chest and
  look rules, boost timers, bot tactics, what a save may contain.
- The other 22 (3,940 lines) mostly use Roblox's words for positions and directions, for example
  `src/shared/CombatRules.luau` and `src/shared/FlightRules.luau`. Godot has the same ideas under other names. Two traps:
  Godot measures in metres, not studs, and brought-in models face the other way. Size and direction get their own tests.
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
| [Desks and service](../systems/desks-and-service.md) | 9 / 2,365 | Seated avatars, the launch throw | A + B | Needs the new pilot character |
| [Planes and builds](../systems/planes-and-hangar.md) | 7 / 1,453 | Model pieces | A + B | Same parts and stats |
| Skins and trails | 21 / 6,844 | Shapes changed while playing, particles | B | The biggest looks job; can arrive in waves |
| Hangar screens | 8 / 2,955 | Menus, 3D pictures in menus | B | Rebuilt from the same pictures |
| [Menus, HUD, settings](../systems/menus-and-hud.md) | 13 / 3,405 | Menus | B | Rebuilt; adds controller use everywhere |
| [Shop, chests, gifts, maps](../systems/economy-and-shop.md) | 21 / 5,170 | Robux, random-item rules | A + C | Earning rules stay; the Robux shop goes |
| Missions | 2 / 888 | Menus | A + B | Rules translate |
| [Saving](../systems/saving.md) | 6 / 4,269 | Roblox's data stores | A + C | A save file plus Steam Cloud |
| Winners and emotes | 12 / 4,768 | Roblox's 15-piece body | B + C | Redone on the new pilot; a few first |
| [Tutorial](../systems/tutorial.md), first visit | 14 / 4,006 | Menus, notes | B | A short version first |
| [Ranks](../systems/ranks.md), level-up | 5 / 1,166 | Menus | A + B | Same badges |
| [Escapes](../systems/escapes.md), [train](../systems/monorail.md), room | 8 / 1,251 | Lighting, world parts | A + B | Same |
| [Sound](../systems/sound-and-effects.md) | 1 / 542 | Roblox's sound library | B + C | Same moments, new recordings |
| Avatars | 2 / 168 | Avatars | C | New pilot character |
| Finding a match, friends, invites | 7 / 637 | Server moves, shared memory | C | Steam lobbies and invites |
| Phone controls and phone sizes | 5 / 881 | Touch | drop | The aim help is kept for controllers |
| Loading | 3 / 643 | Roblox downloads | drop | A PC game has its files already |
| Recorded numbers | 2 / 324 | Roblox analytics | C | Steam's own reports first |
| Start-up; films and dev tools | 6 / 2,092 | Studio | B | Dev menu yes, film tool later |

Each file is counted once, under the system it mostly serves.

### Roblox services, and what replaces each
| Roblox gives us | Where | On Steam |
|---|---|---|
| Servers and messages (102 sends in 26 files) | nearly everywhere | Valve's relay plus Godot's own messages |
| **Attributes** (labels on objects that every player's game sees by itself): 463 writes, 1,091 reads in 108 files | nearly everywhere | **Nothing does this for free.** This is the hidden wiring of our game and must be designed on purpose |
| Data stores, shared memory, server messages | saving, matchmaking | Save file, Steam Cloud, Steam lobbies |
| Robux checkout and receipts | shop, hangar, fold cam | Steam Inventory, or no shop |
| Moving players between servers | matchmaking, menus | Steam lobbies |
| Badges, group, invite box, phone notes | `src/server/ProfileRuntime.luau` and others | Achievements, Steam group, Steam invites; no phone notes |
| Avatars and saved outfits | `src/server/AvatarService.luau` | New pilot character |
| Chat and text filter | `src/client/Bootstrap.client.luau`, hangar names | Steam lobby chat and Steam's text filter; preset words are safer |
| Streaming (sending the world in pieces) | loading | Not needed |

### The good news hiding in the design
On Roblox each player's own PC flies their own plane, and the server checks it and decides every hit. That is the
simplest kind of online action game to move. We don't need *rollback* (replaying the last moments each time news
arrives), the hardest part of most online games. We already know the numbers, too: other planes are drawn 0.18 s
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
| Avatars at the desks, bot outfits (12 cast, 157 spare) | every pilot | Our own pilot character ([section 6](#6-what-must-change-for-steam)) | Big |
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
need you to use **File > Save to File** once. A small script then turns the pieces into Godot's format.

## 3. Which engine
Scores are 1 to 5 and are **my judgement**, from the facts beneath. I have not measured our game in any of them.

| What we need | Godot 4.8 | Unity 6 | Unreal 5.8 |
|---|:-:|:-:|:-:|
| Online play that fits "the host decides" | 3 | 4 | **5** |
| Steam plugin | **5** | 4 | 4 |
| Licence and fees | **5** | 4 | 4 |
| Weak PCs and the Steam Deck | 4 | 4 | 3 |
| Translating our rules | **5** | 4 | 2 |
| How well Claude and Codex can work in it | **5** | 4 | 2 |
| Getting our Blender models in | **5** | 4 | 4 |
| **Total of 35** | **32** | **28** | **24** |

**Godot 4** ([4.8 came out 2026-12-10](https://godotengine.org/releases/4.8/))
- Free, open source, no fees or royalties ever.
- Its levels and menus are plain text files. Claude and Codex can read, change and compare them.
- It runs, tests and builds from typed commands with no window open
  ([docs](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html)), so no
  "please click Play" for most work.
- It opens Blender files directly ([docs](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)).
- **GodotSteam** connects it to Steam: free, version 4.24 from November 2026, covers lobbies, the relay and the rest
  ([releases](https://codeberg.org/godotsteam/godotsteam/releases)).
- New: the tools to put Godot games on PlayStation and Xbox are becoming free for approved developers, rolling out in
  2027 ([Godot Foundation](https://godotengine.org/article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games)).
- *Weak spots:* online tools are younger than Unreal's. GodotSteam is kept up by volunteers, and
  [November's update](https://godotsteam.com/blog/2026/11/08/godotsteam-424-and-multiplayerpeer/) closed a hole that
  let someone pretend to be the host. Version 4.8 is four days old: start on 4.8.1, or use 4.7.2.

**Unity 6**
- Free until you make $200,000 a year, then [$2,310 a year](https://unity.com/products/pricing-updates) per person.
- Solid, with more finished 3D online games to learn from. Two Steam plugins exist, Steamworks.NET and
  Facepunch.Steamworks; I could not confirm how current either is.
- It has an official AI connection on the free plan ([plans](https://unity.com/products)). Its level files are text
  but messy.
- **The backup choice** if Godot fails the online test.

**Unreal 5**
- The best online system, built for exactly this kind of game. Its Steam plugins (OnlineSubsystemSteam and Steam
  Sockets) come with it.
- Free up to $1 million for a game, then [5%](https://www.unrealengine.com/license).
- Most of its files can't be read as text, and our rules would become C++, the language furthest from ours. Version
  5.8 added an AI connection, but it goes through the open editor.
- Epic calls [5.8 the last planned big Unreal 5 release](https://www.unrealengine.com/news/unreal-engine-5-8-is-now-available)
  before Unreal 6. Developers also report
  [Steam connection bugs in 5.6 and 5.7](https://forums.unrealengine.com/t/steam-networking-without-relays-is-broken-in-ue5-6/2683846).
- More engine than a paper-and-crayon game needs.

### Could we keep our Luau code as it is?
(*Luau* is Roblox's programming language.) There is a [Luau add-on for Godot](https://store.godotengine.org/asset/fernforestgames/luau-gdextension/).
It is version 0.5, has no reviews and was last updated in April 2026. **I would not ship the game on it.** Only the
pure rules would run anyway.

Other engines that use plain Lua exist (Defold, LÖVR). I did not score them: none is a common pick for a 3D online game
like this, and Roblox's own commands would still be missing.

**A better use of Luau: as the answer key.** Luau also runs on its own, outside Roblox. Give the old rules and the
translated rules the same thousands of questions and compare every answer. A wrong translation shows up at once, and
if a number changes later on one side only, the same check catches it.

**Recommendation: Godot 4,** written in its own language (GDScript), which reads a lot like Luau. If the bots or the
shot checks turn out slow, only those pieces move to a faster language.

## 4. What Steam gives us
| Steam feature | What it does | For us | Cost |
|---|---|---|---|
| [Relay](https://partner.steamgames.com/doc/features/multiplayer/steamdatagramrelay) (Steam Datagram Relay, used through Steam Networking Sockets) | Carries match traffic over Valve's network; hides players' addresses, encrypted | The reason we need no servers. Only for games on Steam | Free |
| [Lobbies](https://partner.steamgames.com/doc/features/multiplayer/matchmaking) | A waiting room Steam keeps; up to 250 people; searched nearest first, with filters | Find a match by mode and skill | Free |
| Friends and invites | "Join game" from the friends list | Replaces our invites | Free |
| [Steam Cloud](https://partner.steamgames.com/doc/features/cloud) | Copies the save file to your other PCs | Replaces our saving. Does **not** stop cheating | Free |
| [Achievements](https://partner.steamgames.com/doc/features/achievements) | Up to 100 for a new game | Replaces badges | Free |
| [Leaderboards](https://partner.steamgames.com/doc/features/leaderboards) | Score tables | A player's PC can send fake scores unless only our own server may write. Friends-only at first | Free |
| Rich presence | "In a dogfight, 8 of 12" beside your name | Small, good for joins | Free |
| [Inventory](https://partner.steamgames.com/doc/features/inventory) | Valve remembers who owns which item; sells items without our own server | The safe home for anything bought | Valve's cut |
| [Microtransactions](https://partner.steamgames.com/doc/features/microtransactions) | Selling inside the game; must go through the Steam Wallet | Only if you choose a free game | Valve's cut |
| [Playtest](https://partner.steamgames.com/doc/features/playtest) | A free separate test version; you choose how many get in; no public reviews | Our beta on Steam | Free |
| [Early Access](https://partner.steamgames.com/doc/store/earlyaccess) | Sell an unfinished game, labelled so | Must be fun now; no promises about dates or features | Nothing extra |

### The store's rules and waiting times
1. **Sign up.** Legal name, bank and tax details, proof of identity. Valve says
   [15 to 30 days](https://partner.steamgames.com/steamdirect). Only you can do this.
2. **Pay $100 per game.** Not refundable, but [paid back](https://partner.steamgames.com/doc/gettingstarted/appfee)
   once the game has made $1,000.
3. **Wait at least 21 days** between paying and releasing.
4. **Store page review:** [3 to 5 working days](https://partner.steamgames.com/doc/store/releasing); send it at least 7
   working days early.
5. **"Coming soon" page up for at least 2 weeks.** Earlier is better: people add the game to their wishlist and Steam
   emails them on release day.
6. **The game itself is reviewed** too, after the page.
7. **You press Release.** It never releases itself.

**Plan on about two months from sign-up to release,** done while we build.

- **Age rating:** answering Valve's content questions makes the ratings for several regions. Valve's page mentions no fee. Ours should be mild: paper planes and no blood. I can't promise the number.
- **Refunds:** anyone can get their money back within 14 days if they played
  [under 2 hours](https://store.steampowered.com/steam_refunds/). The first hour has to be good.
- **Steam Deck** (Valve's handheld) and **Steam Machine:** the
  [Verified badge](https://partner.steamgames.com/doc/steamdeck/compat) needs everything reachable with a controller,
  controller pictures on screen, letters at least 9 pixels tall at 1280x800, and 30 frames a second. Our phone-size
  screens give us a head start on the letters.
- **Valve's share:** 30%, dropping only after [$10 million](https://www.pcgamer.com/uk/valves-new-revenue-sharing-favours-big-budget-games-and-indie-devs-arent-happy)
  (announced 2018; I found no newer change).

## 5. How online play works
**Recommended: player-hosted matches.** You press Play. The game looks for a nearby lobby at your skill. If it finds
none, your PC becomes the *host* (the PC that runs the match), bots fill the seats, and others join as they come.

| | Player-hosted (recommended) | Our own servers |
|---|---|---|
| Monthly cost | $0 | See below |
| Cheating | The host could cheat | Much harder |
| Fairness | The host has no delay: a small edge | Everyone equal |
| If the host quits | The match is interrupted | Nothing happens |
| When we are busy or gone | Keeps working | Stops when we stop paying |

**What servers would cost (my sums).** One rented company, Edgegap, charges
[$0.00115 a minute per processor plus $0.10 a GB](https://edgegap.com/pricing.md). One room running all month is about
$50 of computer and $36 of traffic, so **about $86 a room**. Ten rooms busy day and night is about **$860 a month**,
fifty is about **$4,300**. Renting a whole machine is cheaper: about
[43 euros a month](https://northflank.com/blog/hetzner-cloud-server-price-increases) for a small one in Germany, which
might hold a few rooms (not measured). We can build so that a server runs the same code as a host. Then switching later is a spending
choice, not a rewrite.

- **Is a home connection enough?** My sum: 12 planes sent 30 times a second to 11 players is about 1.1 megabits a
  second of upload. Most home connections manage that. The test measures it.
- **Cheating.** Today's server checks (impossible speed, jumps, fire rate) run on the host and still stop ordinary
  players from cheating. They can't stop the host. So anything bought lives with Valve, not on a player's PC; Paper
  and levels can be faked, but only fool their owner; no prizes or public world rankings; players can leave, block and
  play friends-only.
- **When the host quits.** Steam [picks a new lobby owner by itself](https://partner.steamgames.com/doc/api/ISteamMatchmaking),
  but the match doesn't move on its own. First version: everyone keeps what they earned, the same group lands in a new
  match in about 10 seconds, bots fill the gap. Carrying a live match over is possible later and hard.
- **Regions.** Steam searches nearby first. With few players it widens the search rather than leave you alone.
- **Bots are our best card.** They fly at the players' skill, hold the seats and give way to people. The game even
  works with no internet. Most small online games can't say that.

## 6. What must change for Steam
**A pilot instead of the Roblox avatar.** The giant kid at the desk is a big part of the charm, and the launch throw,
the winners' scene and 16 emotes all use that body. My suggestion: **a paper-craft pilot,** cut and folded like
everything else, with a few heads, hair, hats, colours and stickers to pick from. It fits our look, is one body for
everyone (so every emote works, which Roblox's odd avatars never allowed), and gives us things to unlock. It must not
look like Roblox's blocky figure. Concept pictures come to you first.

**Money.** Robux buying, level skips and paid chests stay on Roblox.

| | Cheap paid game (my suggestion) | Free with paid looks |
|---|---|---|
| Players | Fewer | Many more tries |
| Work | Little | A shop, support, fraud checks, refunds |
| Fairness talk | "Everything is earned by playing" | Must sell looks only |
| Risk | Empty lobbies; bots help | Empty till; Valve warns that stolen cards are a real problem |

What similar games cost on Steam (US prices; players online at one moment, Monday 2026-12-14):

| Game | Price | Online then |
|---|---:|---:|
| Buckshot Roulette | $2.99 | 2,013 |
| WEBFISHING (also made in Godot) | $4.99 | 259 |
| PEAK | $7.99 | 8,503 |
| Tiny Combat Arena (a dogfight game, solo) | $19.99 | 3 |
| HYPERCHARGE: Unboxed (toy shooter) | $24.99 | 2 |
| Crab Game | free | 552 |
| War Thunder | free | 32,100 |

Cheap and easy to bring friends into does well here; costly and small stands empty. I would think in the range of
**$4.99 to $7.99**. At $7.99 you keep about $5.59 before refunds and tax. The final price is yours, near release.

**No paid chests on Steam.** Since June 2026, new games with paid random items get a
[16 rating in most of Europe](https://www.reedsmith.com/articles/pegi-launches-interactive-risk-categories-overhauls-age-ratings-for-loot-boxes-in-game-spending-and-communication-features/), and New York
[sued Valve](https://ag.ny.gov/press-release/2026/attorney-general-james-sues-game-developer-promoting-illegal-gambling-through)
over them in February 2026 (I found no outcome yet). Chests you earn by playing can stay.

**Saves.** One save file per player, copied by Steam Cloud. Our checklist of what a save may contain
(`src/shared/ProfileSchema.luau`) is pure rules and carries over. Roblox progress and Robux purchases do **not** move
to Steam; say so plainly from day one.

**Controls.** Keyboard and mouse as now, with every key changeable. A **controller** must work everywhere, menus too.
Today a controller on Roblox only fires and skips the throw ([backlog row J5](RELEASE-BACKLOG.md)). The phone stick and
aim help already solve "steering with a thumb", so the controller starts from those numbers. What we learn helps the
Roblox console version and the other way round.

**Settings a PC player expects:** screen size and window mode, quality levels, frame limit, sound sliders, reduced
shake, separate mouse and stick sensitivity.

**Coming back.** Daily gifts and 2x boosts are phone and Roblox habits. On a paid game I would keep missions, ranks and
unlocks, and drop the missed-day penalty and everything that sells time.

## 7. The plan, step by step
### Where the time guesses come from
From 29 September to today there was work on 70 different days in 11 weeks, about 6 days a week. Some real examples:
- The rebuilt flight, combat and bots took **6 days** to reach your "it is fun" (6 to 11 October).
- The first town took about **9 days**, then 46 buildings were rebuilt again later.
- 16 emotes took about **8 days**. The shop window and hangar buying took about **3**.
- Skins took about **4 weeks**, on and off.

Writing is the small part. Looking at it, playing it and changing it is what takes days, and that part needs you. The
days below are project days like those. **They are estimates; step 1 will show how wrong they are.**

| Step | What you get | Days | Your gate ★ |
|---|---|---:|---|
| **0. Groundwork** | Godot project in its own folder; the answer-key check working on three rules; one plane, one building and a piece of rug carried over | 3 to 4 | Go to start |
| **1. Online dogfight** | You and a friend on two PCs, real flight feel, 3 weapons, a part of the town, simple bots, through Steam | 12 to 16 | ★ **Does it feel like our game? Stop, switch engine, or go on** |
| **2. The whole match** | Full classroom and town, 10 weapons and all parts, desks and service, 3 modes, full bots, HUD, menus and hangar, saving | 31 to 44 | ★ Play a full evening of matches |
| **3. Looks and rewards** | The paper pilot, new sounds and music, economy and missions, skins and trails, some emotes, a short tutorial | 18 to 28 (everything: 33 to 51) | ★ Pilot concept before building; ★ look and sound |
| **4. Steam-ready** | Controller and Deck, cloud saves, achievements, settings, speed on weak PCs, store page, then fixes from a Playtest with strangers | 24 to 36 | ★ Store page; ★ Playtest start |
| **5. Early Access** | Release, then updates | you decide the day | ★ You press Release |

Added up: step 1 is done after **15 to 20 days**. The smaller Early Access is **88 to 128 days**, 3 to 5 months. With
everything it is **103 to 151 days**, 4 to 6 months. Before, I said "weeks for an online core, longer for everything".
That holds: about 3 weeks, and then months.

**What the smaller version leaves for later:** most emotes, gifts between friends, the treasure map and calendar, half
of the skins, the film tool.

**Step 1 passes only if:** two homes can play 15 minutes without a drop; hits feel fair to the one who isn't hosting; 12
planes run at a steady 60 on your PC, and well on a weaker one; and you say the flying feels right.

### Who does what
| Job | Who | Why it suits them |
|---|---|---|
| Translate pure rules and their tests | Codex, overnight | Clear right answers; the answer key marks the work |
| Blender exports, the 21 small replacement models | Codex, overnight | Exact lists, easy to check in pictures |
| The town converter script | Codex or Claude | Counted pieces in, counted pieces out |
| Pilot and menu concept pictures | Codex | As today |
| Online play, flight feel, fitting it together, checking all work | Claude | Needs judgement |
| Feel, look, sound, price, store page, release | Alan | Yours |

The pure rules and tests are about 17,000 lines: one or two nights, then checking. **One thing to fix first:** Codex
code jobs that I start fail on the new PC ([lessons](../workshop/lessons.md)). Until that is fixed, you start them or
Claude does the job.

### Two games without double work
The Steam version gets **its own folder and repository**, so nothing there can break the beta. `config/` stays the one
home for the numbers; the Steam game takes a copy and the answer-key check runs on every change. Sound and art replaced
for Steam can go back into the Roblox game too.

### Risks
| Risk | How likely | What we do |
|---|---|---|
| Nobody online | High for any small online game | Bots, solo and offline play, easy friend joins, low price, wishlists before release |
| Flying doesn't feel the same | Medium | Same numbers, side-by-side films, your gate in step 1 |
| Godot's online play isn't good enough | Medium | Find out in step 1; Unity is the backup and the translated rules can be reused as a guide |
| The beta loses attention | High if both run at once | Beta first. Steam takes only nights and quiet days until it is steady |
| Menus take longer than planned | High | They are about 10,000 lines and you care about them. Ship fewer screens first |
| The bots are slow in Godot's language | Medium | Measure in step 1, move only the slow part |
| Cheating hosts | Medium | Nothing of value on a player's PC; friends-only matches |
| AI-art complaints | Medium | Honest note on the page; the hand-made look helps |
| A plugin stops being updated | Low | It is open source; keep our own copy |
| The name is taken | Not checked | Search Steam and trademarks before the page goes up |

## 8. Every cost
Nothing here is approved. Each line is your decision.

| Cost | When | How much | Needed? |
|---|---|---|---|
| Godot, GodotSteam, Blender | once | $0 | Yes |
| Online test | once | $0. Uses [Valve's example game number](https://godotsteam.com/tutorials/initializing/) while testing; reports say its lobbies can be unreliable. If so, the $100 comes early | Yes |
| A second PC and Steam account for tests | once | $0 if a friend or family member helps | Yes |
| **Steam fee** | once per game | **$100,** paid back after $1,000 of sales | **Alan decides** |
| Valve's share | every sale | 30% | Comes with Steam |
| Sound effects | once | $0 with free bundles; paid packs not priced | Alan decides |
| 14 songs | once | $0 to unknown: free music, a music licence, or a musician | Alan decides |
| A controller to test with | once | $0 if you have one; not priced | Alan decides |
| A Steam Deck to test on | once | Not priced; a tester with one also works | Alan decides |
| Our own match servers | monthly | $0 now; about $86 a busy room if ever wanted | Alan decides |
| A small helper server (trusted scores, our own numbers) | monthly | roughly $10 to $25, my estimate | Not at first |
| A company, tax advice, a trademark | once or yearly | Not priced; ask a professional | Alan decides |
| Ads | any | Not planned here | Alan decides |
| Claude and ChatGPT plans | monthly | What you pay today; months of heavy use | Alan decides |

**Least to find out: $0. Least to release: $100.**

## Decisions for Alan
My pick is first in each.
1. **When to start?** After the Roblox beta is out and steady. (Or: now, at night only, which slows the beta.)
2. **Godot?** Yes, with Unity as the backup if step 1 fails.
3. **Step 0 and 1, about 3 weeks and $0?** Yes, then decide again. Nothing after it starts without your word.
4. **Paid or free?** Cheap paid game, everything earned. (Or: free with looks for sale.) Can wait until step 2; it
   changes the shop work.
5. **The pilot?** A paper-craft pilot, concept pictures first.
6. **Smaller Early Access, or everything first?** Smaller.
7. **Your name.** Signing up needs your legal name and bank details, privately to Valve. The store page shows the
   developer name you choose. But European law may require a seller's real name and address to be shown; I found that
   only on a [law firm's page](https://blog.promise.legal/eu-digital-services-act-indie-game-studios/), not Valve's.
   You have said you don't want your real name public, so **ask Valve or a lawyer before paying.** A company could be
   the answer, at a cost.
8. **The $100 fee:** not yet. Pay at the end of step 2, or in step 1 if Valve's example game isn't enough for testing.
9. **Music:** free library music, a licence, or someone you pay? Needed by step 3.

## Things I could not confirm
- How well 12 planes, the town and the bots run in Godot: nobody has tried. Step 1 measures it.
- Whether Roblox's free models or non-music library sounds may ever be used elsewhere (treated as no).
- Mirelo's own terms, and what Tripo's say after a subscription ends.
- What Steam shows publicly about a seller in Europe.
- How current Unity's two Steam plugins are.
- The New York case's outcome, and whether Valve changes its rules because of it.
- Whether Roblox allows us to mention the Steam game inside the Roblox game. Check before doing it.

## Sources
All read 2026-12-14.
- **Valve:** [relay](https://partner.steamgames.com/doc/features/multiplayer/steamdatagramrelay),
  [networking](https://partner.steamgames.com/doc/features/multiplayer/networking),
  [lobbies](https://partner.steamgames.com/doc/features/multiplayer/matchmaking),
  [lobby owner](https://partner.steamgames.com/doc/api/ISteamMatchmaking),
  [sign-up](https://partner.steamgames.com/steamdirect), [fee](https://partner.steamgames.com/doc/gettingstarted/appfee),
  [release steps](https://partner.steamgames.com/doc/store/releasing),
  [coming soon](https://partner.steamgames.com/doc/store/coming_soon),
  [review](https://partner.steamgames.com/doc/store/review_process),
  [content survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey),
  [purchases](https://partner.steamgames.com/doc/features/microtransactions),
  [inventory](https://partner.steamgames.com/doc/features/inventory),
  [cloud](https://partner.steamgames.com/doc/features/cloud),
  [playtest](https://partner.steamgames.com/doc/features/playtest),
  [early access](https://partner.steamgames.com/doc/store/earlyaccess),
  [Deck](https://partner.steamgames.com/doc/steamdeck/compat),
  [refunds](https://store.steampowered.com/steam_refunds/). Prices and players online: Steam's own store and player
  count pages.
- **Engines:** [Godot 4.8](https://godotengine.org/releases/4.8/),
  [GodotSteam](https://codeberg.org/godotsteam/godotsteam/releases),
  [its host and join guide](https://godotsteam.com/tutorials/multiplayer_peer/),
  [netfox](https://github.com/foxssake/netfox/releases) (a Godot add-on for smoother online play, if we need it; latest
  release 23 November),
  [Unity prices](https://unity.com/products/pricing-updates), [Unreal licence](https://www.unrealengine.com/license),
  [Unreal and Steam](https://dev.epicgames.com/documentation/en-us/unreal-engine/using-steam-sockets-in-unreal-engine).
- **Rights and ratings:** linked in [section 2](#2-what-we-own-and-what-must-be-replaced); free sounds:
  [Sonniss 2026 bundle](https://bedroomproducersblog.com/2026/03/16/sonniss-gdc-2026-bundle/) (read its own licence
  before use).
- **Servers:** [Edgegap](https://edgegap.com/pricing.md),
  [Hetzner's June 2026 prices](https://northflank.com/blog/hetzner-cloud-server-price-increases) (another company's table).

## Related
[Beta roadmap](BETA-ROADMAP.md) · [Release backlog](RELEASE-BACKLOG.md) · [Vision](../vision/VISION.md) ·
[Performance](../systems/performance.md) · [Model catalog](../art/models.md)
