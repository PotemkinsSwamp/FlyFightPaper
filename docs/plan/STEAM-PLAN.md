# Steam plan: Fly Fight Paper on PC, with real servers

**Status:** third version, 2026-12-15, and the port has started: [the whole game, by running the same game](../decisions/2026-12-15-steam-port-the-whole-game.md).
Alan's rulings: [servers, money, platforms](../decisions/2026-12-14-steam-real-servers-free-cosmetics-unreal.md)
and [Unity](../decisions/2026-12-15-steam-engine-unity.md). Our rules run inside an empty Unity
project (2026-12-15); nothing is bought. Web facts were read on 14 and 15 December 2026. Back to [HOME](../HOME.md).

## The whole plan on one screen
- **The order:** Roblox now. Steam next, as its own game. Then more places for more audience: Epic's store, Fortnite,
  consoles, phones, and [Roblox Everywhere](#roblox-everywhere) for the Roblox version.
- **The engine is Unity** (Alan, 2026-12-15). [Why, and what it needs from you](#3-the-engine-unity).
- **No servers until launch.** Building and testing happen on Alan's PC, with bots, for $0. Renting starts when the game opens
  on Steam ([section 4](#4-real-servers)).
- **No Steam beta.** The Roblox beta tells us whether people like the game. Before launch we only need one weekend with a crowd,
  to see that our own servers hold.
- **Free to play.** Money buys looks, XP boosts and Paper packs. No early weapons ([2026-12-19](../decisions/2026-12-19-steam-sells-looks-boosts-and-paper-only.md)) and no forever passes.
- **One update, every version: yes, for about 40% of the code plus the art.** The numbers and the rules are changed once and go
  everywhere. Screens, controls and the shop are built per version. The trick: the new engine runs our **same** Luau rule files.
- **Time at this project's pace:** flying and fighting bots in the new engine **3 to 5 weeks**; a Steam version people can play
  **5 to 7 months of work days**, spread over as long as you like.
- **Money: $0 until release.** Then Valve's $100, then servers.

**The port is under way** (Alan, 2026-12-15: "just port over the whole game"). Where it stands: [section 11](#where-the-port-stands).

## 1. What the game is made of
Counted from the code on 2026-12-14: **212 files, 77,408 lines.** Not all of that is hand-written:

| Part | Lines | What it means for Steam |
|---|---:|---|
| Data tables made from our settings files | 23,158 | Not rewritten. Unity can read the same 18 files in `config/` |
| A saving library someone else wrote | 2,243 | Dropped. It only works on Roblox |
| Our own code | about 52,000 | Sorted into the three buckets below |
| Tests (65 files, 956 checks at last count) | 13,244 | The rule tests move with the rules and prove the copy is right |

### The three buckets
**Bucket A: pure rules, kept as they are** ([how](#8-one-update-every-version)). These are the 45 files in `src/shared/`, 7,676 lines.
- 23 of them (3,736 lines) never mention Roblox at all: aim help, the economy, missions, the parts catalog, chest and
  look rules, boost timers, bot tactics, what a save may contain.
- The other 22 (3,940 lines) mostly use Roblox's words for positions and directions, for example
  `src/shared/CombatRules.luau` and `src/shared/FlightRules.luau`. Unity has the same ideas and the
  same "up", but its "forward" points the other way and it measures in metres. Size and direction get their own tests.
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
| Servers and messages (102 sends in 26 files) | nearly everywhere | Our own server program, with a ready-made add-on for the messages |
| **Attributes** (labels on objects that every player's game sees by itself): 463 writes, 1,091 reads in 108 files | nearly everywhere | The same add-on can copy chosen values to every player, but each must be chosen. This is the hidden wiring of our game and must be designed on purpose |
| Data stores, shared memory, server messages | saving, matchmaking | Our own small "bank" service, and Epic's free matchmaker |
| Robux checkout and receipts | shop, hangar, fold cam | Steam's purchase window, cosmetics only |
| Moving players between servers | matchmaking, menus | The matchmaker |
| Badges, group, invite box, phone notes | `src/server/ProfileRuntime.luau` and others | Achievements, Steam group, Steam invites; no phone notes |
| Avatars and saved outfits | `src/server/AvatarService.luau` | Our own student character |
| Chat and text filter | `src/client/Bootstrap.client.luau`, hangar names | Preset words are safest; Steam's text filter for names |
| Streaming (sending the world in pieces) | loading | Not needed |

### The good news hiding in the design
On Roblox each player's own PC flies their own plane, and a real server checks it and decides every hit. Unity can be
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
| Our own sounds | 23 | Cut from Gemini videos (Google [doesn't claim them](https://policies.google.com/terms)), made by you in Mirelo (its [terms](https://mirelo.ai/terms): the free plan is not for business, a paid one is and the sounds are yours; you bought credits, **keep the receipt**), or from Pixabay (games allowed, [FAQ](https://pixabay.com/service/faq/)) |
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

### Checked again: may we use everything in the credits? (2026-12-19)
Yes, with two things for a lawyer before release. My reading, not a lawyer's.

| What | May we | What it asks |
|---|---|---|
| Every recording and song (each of the 43 pages or packs read again, 40 are in the game) | Yes, also in a paid game | Nothing: all are CC0, given away by their makers. We thank them anyway |
| The lettering (12 free fonts) | Yes | Their licence text goes with the game: `LICENSES.txt` does that. A few signs in the room are pictures of words in Windows' own letters, which [Microsoft allows](https://learn.microsoft.com/en-us/typography/fonts/font-faq) |
| Unity | Yes, free | Under $200,000 a year. We may write "Unity" in the credits with its trademark line, now in `LICENSES.txt` |
| NuLua, which runs our rules | Yes | Its licence text: in `LICENSES.txt` |
| AMD's sharpening (FSR) | Yes, free | Its licence text: added to `LICENSES.txt` today |
| Nvidia's sharpening (DLSS) | Yes, free, once its steps are done | Logo, approval, notice before release ([section 10](#10-what-steam-gives-us-and-its-rules)) |
| Pictures and models (5,491) | Yes. Each one's owner was asked from Roblox: all are uploads of yours or made for Steam; the 138 that other people had made were already replaced by our own drawings and models | Steam wants to be told what was made with AI. Keep the Meshy, Tripo and Mirelo receipts |

#### The studio's name
**CatNap is also a character** in the horror game Poppy Playtime: a purple cat with a moon on a string. Its maker, Mob Entertainment, asked for the name CATNAP for video games in
2024 and let it go: [given up in the US](https://furm.com/trademarks/catnap-98604187) (October 2025) and [withdrawn in Canada](https://ised-isde.canada.ca/cipo/trademark-search/2364978)
(2026). It still [holds the name](https://ttabvue.uspto.gov/ttabvue/v?pno=98593204&pty=EXA) for other goods, clothing by the one listing I found. An old filing that was given up does not
end every right, and ours is also a cat with a moon. Our cat is drawn in gold and black, our own way, and must never turn purple or wear the moon as a pendant. Ask the lawyer about the name
before the Steam page goes up; a change is cheap until then. Other countries were not checked.

### The town needs one thing from you
The newest town lives only in the place saved on Roblox: 46 buildings rebuilt from 8,361 plain pieces
([town rebuild](TOWN-REBUILD-PLAN.md)). The copy on this PC is from 18 November, before that rebuild. When we start, I
need you to use **File > Save to File** once. A small script then turns the pieces into a format Unity reads.

## 3. The engine: Unity
**Decided (Alan, 2026-12-15).** He asked for an engine that works well with AI, in a language that carries over, that can reach many
places, with Steam first. This is the comparison he chose from.

| What you asked for | Unity | Unreal |
|---|---|---|
| **Claude and Codex can drive it** | Free [official add-on for both](https://docs.unity.com/en-us/ai/unity-plugin/about-unity-plugin) | Built-in link for both, still labelled [experimental](https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-mcp-in-unreal-editor) |
| **Files an AI can read and compare** | Most are text | Many are not |
| **One project, many places** | [PC, web and phones](https://unity.com/products) on the free plan; consoles on the paid one | PC, phones, consoles, and since 5.9 the web |
| **Fortnite later** | The [same game inside Fortnite](https://discussions.unity.com/t/unity-x-fortnite-how-unity-runs-inside-unreal-engine/1731630): early access in 2027. Unity calls delay a top risk, which matters in a dogfight | Through Unreal 6: early version at the end of 2027, and our game must be converted first |
| **Runs our Luau rules** | A free [ready-made add-on](https://github.com/nuskey8/NuLua), still a preview; PC, Mac and Linux so far | We would write that part ourselves |
| **Server program** | [Comes with the normal install](https://docs.unity.com/en-us/engine/6000.7/manual/platform-specific/dedicated-server/build) | Needs Unreal built from its source code: 400 to 500 GB and one night |
| **Online play** | Needs an add-on; [Fish-Net](https://ai-game.dev/blog/unity-multiplayer-networking-comparison) is free, its extra for judging shots fairly about $60 once | The basics are built in and proven in big shooters. **Unreal wins this one** |
| **The next big version** | Unity 7, early 2027: [nothing that forces a rewrite](https://unity.com/releases/unity-7), they say | Unreal 6 [removes today's foundation](https://www.unrealengine.com/news/an-update-on-blueprints-and-the-path-to-ue6) and moves to a new language, Verse. Epic expects AI to convert old games |
| **Price** | Free until $200,000 in 12 months, then [$2,310 a year](https://unity.com/products/pricing-updates) | Free until $1 million, then [5%](https://www.unrealengine.com/license) |
| **Epic's grant** | No | Yes. **Unreal wins this one** |
| **Games on Steam** | [About half](https://newsletter.gamediscover.co/p/hows-pc-game-engine-usage-changing), and about half of those that earned over $500,000. Nuclear Option, the small-team plane fighter, [uses it](https://linkedin.com/company/shockfront-studios) | About 1 in 5; more of the very big ones |

**How well AI builds in each: about a tie, and Unreal costs more.**
- A [test of 1,050 runs](https://arxiv.org/pdf/2610.26098) (October): Claude Opus 5 scored 60 of 90 in Unity and 25 in Unreal; the
  best model scored 70 in both. Each engine had its own games, and the models are older than ours.
- [The same racing game](https://bloomengine.dev/blog/same-prompt-three-more-engines) made by Opus 5.5 (November): 72 minutes in
  Unity, 71 in Unreal. Unreal read about 1.75 times as much, and that is what uses up a plan.
- [One try each](https://divert.stream/watch/-cBKScZFTQs?autoplay=1) with Fable 5.2 (November): Unreal finished in 54 minutes, Unity was
  still testing at 90.

**No language goes everywhere.** Unity uses C#, Unreal uses C++ now and Verse later, Roblox uses Luau. The engine does the porting
to other machines. What travels between *engines* is our Luau rules, and Unity can already run Luau.

**What we gave up:** Epic's grant (only for Unreal and Fortnite games) and Unreal's built-in online play.

**A warning from next door.** The makers of Roblox's BedWars left Roblox with
[BedWars 2](https://bedwarsguide.wiki/guides/bedwars-2-what-happened/), built in Unity on a platform of their own. It opened on
25 February 2026 and closed on 4 May; the reason given was trouble keeping that platform going. The Roblox game still had 36,000
people on in August. Two lessons: don't build a platform, and fans don't follow by themselves.

### What Unity needs from you
**For the first tests (steps 0 and 1).** All free.

| What | Why | Your part |
|---|---|---|
| A Unity account, on the free Personal plan | The engine won't run without one | Done (2026-12-15) |
| Unity 6.7, the long-support version ([out since 4 December](https://discussions.unity.com/t/unity-6-7-lts-is-now-available/1743329), two years of fixes) | The engine, plus the part that makes the server program | The engine is in (2026-12-15, 17 GB on C). The server part (0.5 GB) isn't; add it in Unity Hub when we first build the server program |
| [Unity's add-on for Claude and Codex](https://docs.unity.com/en-us/ai/unity-plugin/about-unity-plugin) | So I can work inside the editor and follow Unity's own advice | Done for Claude (2026-12-15), in the Steam folder only. Codex's is separate |
| [NuLua](https://github.com/nuskey8/NuLua), a free add-on that runs our Luau rules | Saves us building it | Done (2026-12-15) |
| ~~Fish-Net~~ | Not needed: our two halves already talk to each other, and Unity's own network piece comes with it ([online plan](STEAM-ONLINE-PLAN.md#what-we-build-on)) | Nothing |
| **File > Save to File** in Studio, once | The rebuilt town only exists on Roblox | One click |

**Later, before the Steam version:** Visual Studio 2026 Community (free, 1.7 GB to download, more once installed). It makes the final
game faster and harder to take apart. **Consoles** need the paid plan, $2,310 a year.

**What a test feels like.** You press Play in Unity. The server program runs unseen on your own PC, full of bots, and your window
joins it the way any player would. A switch fakes a slow connection, so you feel what somebody far away would feel. $0, and nobody
else is needed.

**What it can't tell us: how many rooms one computer holds.** Bots make a server look much lighter than real people do. In a
[measured test](https://alttester.com/how-many-players-per-aws-game-server-load-testing/) with Epic's sample shooter, bots
suggested 280 players would fit on a small machine; only 80 really did. So before launch I would measure it with pretend players that
truly connect.

**Unity 7** comes in early 2027. We start on 6.7, which Unity calls the smoothest way there, and move when 7 has settled.

## 4. Real servers
**Not needed until launch (Alan, 2026-12-15).** He is right: to build and test, you press Play and everything runs on your own PC,
with bots. Nothing is rented and nobody else is involved.

**One thing starts on day one, and it is free:** we write the game the online way, with a small server program running unseen on
your PC when you press Play. Adding online play to a finished offline game means building much of it again. Roblox already works
like this, so our design does too.

**How a match works.** You press Play. The *matchmaker* (a small program that groups players) picks people near you and
near your skill. A room starts on a rented computer in your part of the world, or you drop into one with bots in the
empty seats. The server flies the bots, judges every hit and gives the rewards. Nobody's PC is in charge.

**Three pieces run on rented computers**
1. **Match rooms.** One per match, started when needed, closed when the last person leaves.
2. **The matchmaker and anti-cheat.** Epic gives both away, for any store, with
   [no fee and no player limit](https://onlineservices.epicgames.com/licensing). The same service can later let Steam,
   Epic and console players meet.
3. **The bank.** A small service that keeps accounts, progress and purchases. It replaces Roblox saving.

**What it costs.** Two ways to rent, and the flat one is cheaper for us.

| | By the minute | One flat machine |
|---|---|---|
| Price | [Edgegap](https://edgegap.com/pricing.md): $0.00115 a minute per processor, $0.10 per GB | [OVH](https://eco.us.ovhcloud.com/rise/): **$90 a month**, plus $90 once. Traffic and game attack protection included |
| Empty game | $0 | still $90 |
| 25 people online on average | about $360 | $90 |
| 100 on average | about $1,430 | about $450 (5 machines) |
| 500 on average | about $7,130 | about $1,900 (21 machines) |
| Good for | A sudden crowd, places far away | Every normal day |

- **How I got the flat numbers.** In that measured test, one processor core ran 4 matches of 20 real players. I assume ours is twice
  as heavy, so 2 rooms a core. This machine has 6 cores: 12 rooms, and I use 8 to leave space. Six real people and six bots a
  room makes about **48 people at the same moment**, or 96 in full rooms. I assume the busiest moment is double the average.
  By the minute I had counted a whole processor for each room, which is probably too much.
- **Measured with our game** (2026-12-20): a room takes 0.35 to 0.4 of a core on our PC and about 1.25 GB of memory, so the 2 rooms a core holds
  for a slower rented processor ([the numbers](STEAM-ONLINE-PLAN.md#what-i-measured-2026-12-19-this-pc)). The machine needs 32 GB for 8 to 12 rooms.
- **A fixed limit on rooms** means the bill can't surprise you. When it is full, people wait in a short line or fly against bots.
- **Launch day is the spike.** Free games on Steam mostly peak on day one and settle at
  [6% to 20% of that](https://newsletter.gamediscover.co/p/how-goose-goose-duck-hit-700k-ccu) (2023). Flat machine for every
  day, by the minute for the spike.
- **Practice and lessons against bots run on the player's own PC.** Nobody else is in them, so nothing is unfair, and they cost
  nothing.
- **Don't marry one server company.** Two stopped renting game servers this year:
  [Hathora](https://blog.hathora.dev/hathora-is-joining-fireworks-ai/) and
  [Unity's Multiplay](https://status.unity.com/info_notices/362941). A plain rented machine can be swapped for another.

### Paying for servers at launch
For later. Alan, 2026-12-14: "I wouldn't pay anything." When the game opens on Steam, these are the real options:

| Option | Your cost | How far it goes | The catch |
|---|---|---|---|
| **1. Oracle's free machine** | [$0 with no end date](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm) | 2 or 3 rooms by my guess: 12 to 18 people plus bots, 36 in full rooms | One place in the world, no help if it breaks, and Oracle [halved it](https://tech-insider.org/oracle-cloud-minecraft-server-setup-2026/) lately. Needs a bank card to sign up. Its kind of processor (Arm) has to be tested with Unity first |
| **2. Free starter credit** | $0 | [Amazon](https://aws.amazon.com/gametech/activate-aws-for-games/) $1,000, up to $5,000. [Microsoft](https://learn.microsoft.com/en-us/startups/microsoft-for-startups/program-faqs) $200, then $4,800. [Google](https://cloud.google.com/startup/benefits) up to $2,000 | Mostly for registered companies, and it runs out: Microsoft's after 180 days. Good for launch month, not for ever |
| **3. Players rent rooms** | $0, and the host [pays the studio a little](https://www.g-portal.com/business/the-cost-of-success/) | Grows with the fans | Real servers, but only fans rent, and ranked play stays on ours. That page is from 2021, so ask again. Battlefield 6 does its own version: [a server of your own](https://www.ea.com/games/battlefield/battlefield-6/news/battlefield-6-redsec-season-3-battle-pass-everything-you-need-to-know) comes with its $24.99 pass |
| **4. The game pays** | $0 from your pocket | $90 a month is about 26 skins at $5 after Valve's share | Only once people buy. Income from the Roblox game could cover it too |

**Epic's grant is out:** it only pays for games made in Unreal or Fortnite, and we chose Unity.

**How I would open with $0:** bot matches on the player's own PC for everyone, always; real rooms on the free machine, with a
hard limit; move to the $90 machine when the shop or the Roblox game can pay for it.

### Will enough people buy?
There is no official figure, but makers of small free games have published theirs:

| Game | How many paid |
|---|---|
| [Bot Land](https://blog.bot.land/) (2019) | 31 purchases from about 20,000 people; that covered one month of servers |
| [Nectar of the Gods](https://bthomas2622.github.io/gamedevblog/2021_04_15_post.html) (Steam, 2021) | 5 of about 1,600: **0.3%** |
| [Paintball NET](https://gamedev.net/forums/topic/64723-discontinuing-products-and-pricing/) (closed 2001) | 2,500 of 180,000: **1.4%** |
| [Battlefield Heroes](https://www.gamedeveloper.com/marketing/gdc-2011-perfecting-the-free-to-play-i-battlefield-heroes-i-) (EA, 2009) | **1.3%** a month, until it sold stronger guns, which we won't do |
| [Puzzle Pirates](https://www.gamedeveloper.com/business/what-are-the-rewards-of-free-to-play-mmos-) (2009) | about **10%** |

**So plan on 1 in 100 at best, and maybe 1 in 300.** Paying $90 a month takes 26 buyers: about 2,600 new players a month at 1 in
100, or 7,800 at 1 in 300. The 30 biggest free launches on Steam in 2023 made a middle value of
[$2.02 per player](https://newsletter.gamediscover.co/p/how-are-new-f2p-games-doing-on-steam) in total, before Valve's share;
ordinary games make far less.

### Who tried this before
| Game | What happened | What it teaches |
|---|---|---|
| [Unturned](https://www.pcgamer.com/what-its-like-creating-one-of-steams-most-popular-games-at-just-20-years-old/) | Made by one teenager who learned on Roblox. Free on Steam since 2014, peaked above 60,000 at once, still running. Sells looks and a $5 upgrade. About [70% of online play](https://www.youtube.com/watch?v=-xAjPdpScjg) is on servers run by fans | The closest story to ours, and it worked |
| [Splitgate](https://thisweekinvideogames.com/news/splitgate-1-cost-1047-games-40-50k-per-month-to-maintain/) | Servers and outside services cost $40,000 to $50,000 a month with a few hundred people left on Steam | Watch the monthly fees, not only the servers |
| [Spectre Divide](https://www.gematsu.com/2025/03/spectre-divide-to-end-service-within-30-days-developer-mountaintop-to-close) | About 400,000 players, about 10,000 at once, closed within months | Many players don't help if income is below cost |
| [Sirocco](https://www.gamespot.com/articles/moba-15-years-in-the-making-shuts-down-before-leaving-early-access/1100-6535052/) | Boat battles. Peaked at 882, fell to about 30, closed after 3 months. Then nobody could play | An online-only game dies completely. Ours must work with bots |
| [Crystalfall](https://crystalfall.com/news/6a313be76d8bfb8435a54c46) | Free. Servers broke in the first seconds of launch, reviews sank, online part closed | Test the crowd before launch day |

**Do people want plane fights on PC?** Yes, but in paid games or very big ones.
[Nuclear Option](https://steamdb.info/app/2168680/charts/) ($19.99, small team) has sold roughly 250,000 to 500,000 copies by
outside estimates and has about 700 to 900 people on at once. War Thunder (free) had 32,100. Pocket Pilots, a free and gentle
flying game out since November, has [about 260](https://www.puregamestats.com/game/5532770/pocket-pilots). I found no small,
free, quick dogfight game doing well. That is either our gap or a warning, and the Roblox beta is the cheap way to find out.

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

Three ideas drawn at the real desk, waiting for Alan (2026-12-16): [picture](../../.planning/steam-who-sits-at-the-desk.jpg).
Everything else Roblox gave us for free: [the list](STEAM-ROBLOX-GAPS.md).

**Each platform fills the same seat its own way:** Roblox avatar on Roblox, your student on Steam, and in Fortnite the
player's own Fortnite outfit.

## 6. Free to play: looks and XP boosts
**The shop itself (Stamps you buy beside Paper you earn, prices, chests, countries):** [the Steam shop plan](STEAM-SHOP-PLAN.md).

**What goes from the Roblox shop:** buying parts or weapons early, level skips and forever 2x passes. (Paper packs, the starter pack and paid chests may stay since [Alan's ruling of 2026-12-18](../decisions/2026-12-18-steam-coin-not-dollars.md).) **What stays earned:** every part and weapon, through levels and Paper.

**What we can sell:** plane skins, trails, student outfits, desk and hangar decorations, emotes for the winners' stand,
launch-throw styles, fold effects (what happens to a plane you fold), and later a season pass with looks in it.

This fits Steam. The makers of King of Crabs, a free Steam game, found players there
["much more sensitive about pay to win"](https://newsletter.gamediscover.co/p/deep-dive-inside-king-of-crabs-steam)
than on phones (2021).

**XP boosts: sold, and also earned** (Alan, 2026-12-15; this replaces the day before). Sold alone and inside bundles, and earned
from things like missions and levels. Probably not for Paper. That is what other shooters do:

| Shooter | Earned by playing | For real money |
|---|---|---|
| Halo Infinite | In the [free pass](https://www.haloinfinitenews.com/consumables/0c011a18-0f27-4ee5-be51-0afe2d0bf803) | **Yes**, double XP for an hour, [in the shop](https://support.halowaypoint.com/hc/en-us/articles/4408180760340-How-to-Use-Challenge-Swaps-and-XP-Boosts-in-Halo-Infinite) |
| Battlefield 6 | [15-minute double XP](https://www.ea.com/games/battlefield/battlefield-6/news/progression-in-battlefield-6) at early ranks | Paid passes add [10% or 15% all season](https://www.ea.com/games/battlefield/battlefield-6/news/battlefield-6-redsec-season-3-battle-pass-everything-you-need-to-know) |
| THE FINALS | [Special events](https://theloadout.com/the-finals/xp-boost-update) | $29.99 pass adds [25% all season](https://www.thefinals.wiki/wiki/Battle_Pass) |
| Call of Duty | [Mostly](https://lfcarry.com/guides/mw4-double-xp): play, events, battle pass | Some paid bundles |

**Watch one thing:** in our game levels unlock weapons, so a paid boost gets someone a weapon sooner. It never makes a weapon
stronger. Plenty of free boosts keep that fair. Prices come later, next to what these games charge.

**How buying works on Steam**
1. Stamp packs, Paper packs and the starter pack show real money, in the player's own currency; everything else costs Stamps or Paper.
2. They click Buy. Steam's own window opens over the game, and they pay with their Steam Wallet or card. We never see a
   card number.
3. Valve tells our bank it is paid, and the bank hands over the item
   ([Valve](https://partner.steamgames.com/doc/features/microtransactions/implementation)).
4. Valve keeps 30% and pays you the rest.

**Three ways to build it** (looked up 2026-12-18 in Valve's own pages)

| Way | What it is | What we need |
|---|---|---|
| **[Steam's own inventory and item shop](https://partner.steamgames.com/doc/features/inventory)** (my pick) | Steam keeps the list of what each player owns, the prices and the [shop page](https://partner.steamgames.com/doc/features/inventory/itemstore). Players could trade later, if we ever want that | No server for the buying itself. Without one the game can't hand out a chosen item for free, only by Steam's own rules |
| [Our own shop](https://partner.steamgames.com/doc/features/microtransactions) | Our shop asks Steam for the money, then we hand over the item. Also the way to give out free coins as a reward | An online server of ours that is always on, and we keep the books |
| [DLC](https://partner.steamgames.com/doc/store/application/dlc) | An add-on on the store page | Nothing, but Valve itself says looks and coins are better sold the other two ways |

**A coin in packs, not dollar prices** (Alan, 2026-12-18). Steam's own inventory can hold and spend it, so it needs no server of ours either. The European Union's 2025
[guidance](https://techinsights.linklaters.com/post/102k6t4/game-changer-eu-introduces-consumer-protection-guidance-for-in-game-virtual-curr) (advice, not law) wants
the real price beside every coin price. Refunds on things bought inside a game are [our choice](https://store.steampowered.com/steam_refunds/). Valve has a pretend mode
for testing purchases.

Paid random chests bring a [16 rating in most of Europe](https://www.reedsmith.com/articles/pegi-launches-interactive-risk-categories-overhauls-age-ratings-for-loot-boxes-in-game-spending-and-communication-features/)
(fine with Alan), and New York [sued Valve](https://ag.ny.gov/press-release/2026/attorney-general-james-sues-game-developer-promoting-illegal-gambling-through)
over its own in February 2026: look at that case again before release.

Things bought on Roblox don't move to Steam: different shops, different companies. Say so plainly from day one.

## 7. Fortnite and other platforms
Alan confirmed he means **Fortnite's** maps, which Epic calls *islands*. It can work for a Roblox game: Steal a Brainrot's
licensed Fortnite version peaked at [over a million players at once](https://www.pcgamesn.com/fortnite/creative-steal-the-brainrot-roblox-clone-1-million-players)
in December 2025. A different team built it as its own game under licence. It is not one update reaching both.

**Today**
- Islands are made in a separate editor, with the Verse language. Our Steam game can't be moved in yet. Our models and
  pictures can; code can't.
- The player is a Fortnite character. Creators have built a
  [flying chair](https://uefncentral.com/library) by reading the player's keys and swinging the camera, and Fortnite has its own
  [biplane with a gun](https://dev.epicgames.com/documentation/fortnite/verse-api/fortnitedotcom/devices/vehicle_spawner_biplane_device).
- **The real problem is delay.** Our own flight code would run on Fortnite's server, so every turn of the stick makes a
  [trip there and back](https://forums.unrealengine.com/t/verse-enhanced-input-250-0ms-delay-before-the-inputevents-are-received/2664482)
  before the plane moves. In a dogfight you would feel that. Two things on
  [Epic's list](https://dev.epicgames.com/community/fortnite/roadmap) could help: ready-made vehicles we may change (early 2027,
  Epic is fairly sure) and code that answers at once on your own PC (spring 2027, Epic is not sure). **Wait for the first one
  before testing.**
- **The money is at the top.** In 2024 Epic paid $352 million to about 70,000 makers, but only about 12,900 got $100 or more and
  418 got $100,000 or more ([figures](https://islandpilot.app/en/blog/fortnite-creator-earnings)).
- [Epic's rules](https://legal.epicgames.com/fortnite/developer-rules) that touch us: no kill replays (so no fold cam), no
  links to our other versions, it must run on phones, and custom outfits can't be sold and lose Epic's playtime payments.
- Islands can sell items for V-Bucks. You get all of their V-Bucks value
  [until 31 January 2027, then half](https://www.fortnite.com/news/fortnite-developers-will-soon-be-able-to-sell-in-game-items).
  Half is about 37 cents of each dollar a player spends.

**Later: the same game inside Fortnite.** Unity and Epic are building a way to run Unity games there
([Unity](https://discussions.unity.com/t/unity-x-fortnite-how-unity-runs-inside-unreal-engine/1731630)). It does not work inside
Fortnite yet; early access is planned for 2027, by [sign-up form](https://create.unity.com/unity-on-fortnite-unreal-interest-form).
The game runs on a server and Fortnite shows it, so the same delay worry applies. It is a promise, not a product.

**So: no separate Fortnite island.** It would be a second game in a second language. When step 1 is done we have something to show,
and you can fill in that form.

| Platform | When | Why |
|---|---|---|
| Steam | First | The main PC shop |
| Epic Games Store | Soon after | Nearly the same PC game; Epic takes [0% of the first $1 million a year](https://store.epicgames.com/news/epic-games-store-updates-revenue-share-keep-100-of-the-first-1m-per-product-per-year), then 12% |
| Fortnite | When Unity's road opens, 2027 at the earliest | More audience, maybe with the same game |
| [Roblox Everywhere](#roblox-everywhere) | Apply when it opens to us | More audience for the Roblox version |
| Xbox, PlayStation | After Steam is steady | Needs Unity's paid plan; each company must approve us |
| Phones | After that | On the free plan; we already have phone controls on Roblox |

### Roblox Everywhere
**Another door into our Roblox game, not a way to make the Steam game** (Alan, 2026-12-15). The Roblox game gets its own app on PC,
phone and console, and Roblox runs everything behind it: "[It's still one
platform](https://allthings.how/roblox-everywhere-offline-play-standalone-apps-and-browser-games-rdc/)." We apply when we can, for more
audience. Roblox's own picks come first, in the
[first half of 2027](https://www.investing.com/news/transcripts/earnings-call-transcript-roblox-beats-q3-2026-estimates-but-shares-sink-93CH-4985340);
everyone else later, with no date. Asked about Steam, Roblox
[declined to comment](https://gamesbeat.com/why-roblox-wants-developers-on-its-platform-to-be-able-to-distribute-everywhere/).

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
time we touch a rule we move it to the left side. File by file, with what ran outside Roblox on 2026-12-15:
[the change-once list](STEAM-CHANGE-ONCE.md).

**The trick that makes it work.** Our rules are written in Luau, and Luau is free and
[made to be built into other programs](https://github.com/luau-lang/luau): Alan Wake 2 and Warframe already do it. So the new game can run the **same files**
Roblox runs. Change a weapon rule once and both games have it. The files already run outside Roblox (2026-12-15).
They run *inside Unity* too, in the editor and in a built Windows game, through a ready-made add-on that is still a preview
([what was tested](STEAM-CHANGE-ONCE.md)). If that add-on ever lets us down, we translate the rules and use an
**answer key**: both versions get the same thousands of questions, and every answer must match.

**What an update looks like**
1. Change the number, rule or model once.
2. The tests run. A wrong answer anywhere stops it.
3. Each version is built by itself.
4. You try it, then each shop releases it. Roblox and Steam are in our hands; Fortnite and consoles do their own checks
   first, so they may land later.

A new weapon or skin could reach every version this way. Same day everywhere is a goal, not a promise.

**Steam now shares far more than the table says.** The port runs the screens, camera and effects from the same files too
([why](../decisions/2026-12-15-steam-port-the-whole-game.md)). The table still holds for Fortnite.

## 9. What Steam lets us do that Roblox doesn't
Ideas to pick from. Nothing here is planned or tested.

| Idea | What the player gets | Size |
|---|---|---|
| **Draw your own plane** (my favourite) | A sheet of paper and crayons in the game. Draw on it, it folds into your plane, others see it. Steam's [Workshop](https://partner.steamgames.com/doc/features/workshop) lets players share them, and we can pick the best. Needs a way to report and block bad drawings | Big |
| **Paper that acts like paper** | Wings that bend in a turn, scorch, go limp when wet, and tear where they were hit | Medium to big |
| **The film room** | Every match saved. Fly the camera around it, slow it down, save a clip. Our server already knows where everyone is, so it can record it | Medium |
| **Bigger fights** | 24 planes, or two classrooms against each other | Medium; costs more server |
| **Ranked seasons** | Real ladders, possible because our own server keeps score | Medium |
| **Towers that come down** | Cardboard buildings that fall as the match goes on | Big |
| **Better light and paper** | Sun through the windows, paper you can see light through | Medium; must stay light for weak PCs |
| **A third weapon** (Alan, 2026-12-19) | Up to three weapons on one plane, each with its own button: the mouse's side buttons, keys, a controller, a Steam Deck. Today a plane takes two kinds. Needs a mount, a place on the HUD, bots that use it, and the balance looked at again | Medium |
| **Advanced flying controls** (Alan, 2026-12-19) | Steering the nose, the turn and the roll each by themselves (pitch, yaw, roll), and extreme maneuvers. A choice in Settings; today's steering stays the usual one | Medium to big |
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

- **DLSS is in the game, so Nvidia's [licence](https://raw.githubusercontent.com/NVIDIA/DLSS/main/LICENSE.txt) counts** (read 2026-12-18). Shipping it inside the
  game is free. Before release it asks for the Nvidia logo on the opening screen and in the credits, its written approval of how we use the
  logo (send samples two weeks ahead), and a [notice](https://developer.nvidia.com/sw-notification) with the game's name and date. Only you can send those.

- **Say what was made with AI.** Steam asks, and players see the answer on the page
  ([rules](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)). Most of our pictures count. It is allowed;
  some players will complain.
- **Steam Deck badge** (Valve's handheld): everything works on a controller, letters at least 9 pixels tall, 30 frames a
  second ([rules](https://partner.steamgames.com/doc/steamdeck/compat)). Our phone screens give us a head start.
- **Controller:** today it only fires on Roblox ([backlog J5](RELEASE-BACKLOG.md)). The phone stick and aim help are the
  starting point. How it would work, for your OK: [playing with a controller](STEAM-CONTROLLER.md).

**Bringing progress over from Roblox (looked up 2026-12-18, not started).** Possible: Roblox has a sign-in for outside apps with a category made for
this, "Account Linking Tools" ([overview](https://create.roblox.com/docs/cloud/auth/oauth2-overview),
[registration](https://create.roblox.com/docs/cloud/auth/oauth2-registration)). The player signs in with Roblox once, our server learns their Roblox
number and reads their save through Open Cloud. It needs: a server of ours (none until Steam is ready), Alan's Roblox account checked by ID, terms and
privacy pages, a one-minute video, Roblox's review. Only players of 13 and up can use it. Still to check before promising it: whether things bought
with Robux may come along (Roblox's Creator Third-Party App Policy).

## 11. The steps
### Where the time guesses come from
From 29 September to 14 December there was work on 70 days in 11 weeks, about 6 a week. The rebuilt flight, combat and bots took
**6 days** to reach your "it is fun". The first town took about **9**, 16 emotes about **8**, the skins about **4 weeks** on
and off. Typing is the small part; looking, playing and changing is what takes days. Unity is new to this project, so I
added room for that. **These are guesses until step 1 is done.**

| Step | What you get | Work days | Your gate ★ |
|---|---|---:|---|
| **0. Groundwork** | Unity on this PC ([what it needs](#what-unity-needs-from-you)); our Luau rules running inside it; one plane and one building in | 6 to 10 | Your go and your sign-in |
| **1. Flying and fighting** | You flying and shooting against bots on your own PC ($0), written the online way | 14 to 20 | ★ **Does it feel like our game?** If not, we can still change engine cheaply here |
| **2. The whole match** | Classroom and town, all weapons and parts, 3 modes, full bots, HUD, menus, hangar | 35 to 50 | ★ An evening of real matches |
| **3. You at the desk, and the shop** | The student, looks, accounts and saving, Steam buying, new sounds and songs, missions, short tutorial | 42 to 65 | ★ The student's concept first; ★ the shop |
| **4. Ready for strangers** | Controller, weak PCs, anti-cheat, rented servers and many rooms at once, store page, then one crowd weekend and its fixes | 28 to 42 | ★ Store page; ★ the crowd weekend |
| **5. Release** | Free on Steam, Early Access or full | your day | ★ You press the button |

Steps 0 and 1: **20 to 30 days** (3 to 5 weeks). All of it: **125 to 187 days,** about 5 to 7 months at full pace. Longer
than the first version, because real servers, accounts and a shop are extra work.

**No Steam beta, one crowd weekend.** The Roblox beta answers "is it fun, do people stay, do they pay". It can't answer "do our own
servers hold", because Roblox runs the ones we use today. Steam's free
[test version](https://partner.steamgames.com/doc/features/playtest) lets strangers in for a weekend.
[Crystalfall](https://crystalfall.com/news/6a313be76d8bfb8435a54c46) shows why: its servers broke in the first seconds of launch.

### Where the port stands
2026-12-15, in `D:\FlyFightSteam` (its README says how to run it). It only reads this project.

| Part | State |
|---|---|
| The game's own files, server and player side | Run. All 957 of our rule tests pass in the built Windows game, with the real place loaded |
| Models and pictures | 1,231 models and about 3,280 pictures taken out of Roblox and repacked. Other people's models and pictures in the room (clock, globe, plants, bags, pencils, planets, mobiles, the things in the ducts) and in trails (hard hat, burger, can, spring, chain, ticket, smoke ring) are replaced by simple ones of our own, made by a script; they can be made nicer later |
| The room and the town | The newest town (12 December, built from bricks) with its own cardboard, cloth, wax and paper materials. Light, colours, shine and blur were measured against the real Roblox game in Play; four views side by side differ by about 7 in 255 ([picture](../../.planning/steam-match-roblox-vs-unity.jpg)) |
| Screens, words, buttons | Drawn and clickable: menu, desk, customize, shop, emotes, missions, treasure map, chests, settings, training, flying, winners, vote, gift chest, gift calendar, pause, standings, report card, level-up backpack, skins, the practice range. Typing works (names, codes). The window can be any size from 960 by 540 up, and the loading screen covers the start. A test that presses buttons by itself pressed over 250 different ones with nothing breaking. Steam's own additions: Quit on the main menu, Full screen in Settings (and F11), a graphics quality that really changes the picture. Gone here, because they belong to Roblox: everything for Robux, the group, the friends' bonus, the beta letter and the time capsule |
| A whole match | Played to its own end as an ordinary new player by a test pilot: first fold, level up, fold camera, winners, vote, welcome gift. Team and airspace matches play through too: scores, zone, winners, report card, vote, next round |
| The lessons | Flight School, Combat School and Hangar Tour flown from start to finish by a test pilot; a crash in a lesson puts you back and the guide line returns |
| Saving | Level, Paper, wins, gift and tips are still there after closing the game and opening it again (a file on this PC) |
| Speed | Opens in about 3 seconds and loads in 4. A steady 60 frames a second through a whole 12-plane match in the new town at full HD (1920 by 1080) on this PC; for a moment 56 to 59 when a new round loads. Each frame takes 7 to 9 thousandths of a second of the 16.7 there are (2026-12-15, evening; it was 12 to 13 that morning, and nothing on screen changed), also when the game may use only four of the processor's cores. So a PC half as fast should just hold 60; nobody has tried one yet. Single slower frames are left, about two in half a minute of flying. A faster script runner exists but is a download that needs Alan's go. Memory 2 to 3.5 GB. <br>**Weaker PCs** (estimates; nobody has tried one, the best check is one session on a real laptop): a GTX 1060 or RX 580 at full HD 50 to 60 on High and 60 on Medium; a newer laptop without a graphics card 55 to 60 on Low at 1280 by 720 and 40 to 60 at full HD; an old Intel laptop 25 to 37 on Low at 1280 by 720, not good enough at full HD; a Steam Deck 30 to 43. High now costs the graphics card two fifths less with the same picture, Medium about half of High, and a new player starts with the level that suits the card. Still bad: the game stands still for 1 to 2 seconds as the first match opens |
| Flying | Launch, fly, shoot, crash, refold. A plane turns and changes speed as it does in Roblox: the same moves were recorded in Roblox and repeated here, and the two stay within half a degree and one stud a second. Since 2026-12-19 the nose follows the cursor [closer than on Roblox](../decisions/2026-12-19-steam-nose-follows-closer.md), his pick. All ten weapons fire, reload and hit; the three boosters work. Keys and mouse work through a pretend mouse and keyboard; Alan flies it by hand since 2026-12-18. No controller yet |
| Puffs, streaks, trails, outlines, name tags, signs | In. All 34 trails looked at. All 44 skins looked at from the side and from below, and eight moving ones laid beside the Roblox picture: their glow, their moving layers and the two that bend (Shark Jet, Race Car) work |
| The special moments | Played one by one and looked at: gift from a friend, welcome chest, gift calendar, kept rewards, rank up, first fold, the x2 to x4 combo count, the camera on who folded you, refold, winners, report card, tally note, voting by flying through a hoop, the hidden targets, the train, landing at the desk and repairing |
| Sound | Plays at the right moments and fades with distance. Our own 23 recordings, and since the evening of 2026-12-15 [real free recordings](STEAM-SOUNDS.md) for 63 sounds and all 14 songs. Two are still made by computer (the "oof" and the cart's roll). Waiting for Alan's ears |
| Left on Roblox | The Noob Blade doesn't exist on Steam (Alan 2026-12-18): no skin, trail, guns, rider or sounds, and since that evening none of its files are in the game either. The time capsule went with it |
| The students, emotes, the launch throw, the winners' scene | In, with sixteen students of our own (Roblox avatars can't leave Roblox). All sixteen winner emotes play, then the report card, the double offer and the next round. You pick yours by clicking the photo on the main menu ([picture](../../.planning/steam-pick-your-student.jpg)); it is kept on this PC. Only the two free emotes can be used: the rest were for Robux only |
| Update 1 | In, as a game of its own beside today's ([decision](../decisions/2026-12-15-steam-port-done-with-update-one.md): the port counts as finished only with it). Science Lab, Snow Day and Classroom City are there, each with its own light, and so are the flights between them, My Profile and the Flight Pass. A tool in the Steam project joins Codex's scripts with today's game and can be run again whenever Codex builds a newer place (last: 2026-12-21, together with everything new in the beta: [decision](../decisions/2026-12-21-steam-catches-up-with-the-beta-and-update-1.md)). That night brought the 3D hangar with its mechanic, the bigger chalkboard with the best pilots, the panelled ceiling, the Boosts and Feedback pages, the skins Paper Shredder, Checkmate and Event Horizon with their trails, the Toybox and Prestige fold effects and the robot emotes. The clown, the chess pieces and the clipboard in them were other people's models: Astra made ours. Played through as a buyer the same evening: breaking meteors and snowballs, the desk vote, the album, Prestige, earned chests and the pass's pages work and are kept. Free pass prizes arrive at each new stage. That found and mended six faults: things bought in the shop never arrived (Codex's test place has buying switched off, and that switch had come along), the album's previews lacked your card, seven new pictures were missing, our "View profile" paper covered a worn title, the fan's paper flew across the lab's winners' stand, and names on the best pilots' board could be translated. In Alan's copy since 2026-12-21 (build 374). Its things for Robux say "not out yet" |
| A better-looking game than on Roblox | Started 2026-12-15, evening ([decision](../decisions/2026-12-15-steam-may-look-better-than-roblox.md)). Done the same evening: soft shading where things meet, light that bounces, sun through the windows, real surfaces (cardboard, wood, plastic, carpet, grass), shiny things that show our own room. Holds 60 at 1920x1080 here; not tried on a weaker card. Off when Graphics is Low. Later that evening: real trees, sky, grass and brick outside the windows, dents and a wavy cut edge in cardboard, wood grain on wooden blocks, moving light in the pool, and the dark lines painted round blocks are gone. Being made: the classroom's furniture, the loose things on the desks, the planes' paper and metal. The AAA pass comes after the port, with [one street corner as the sample](../decisions/2026-12-15-steam-port-done-with-update-one.md) |
| Better models | Since 2026-12-15, evening ([decision](../decisions/2026-12-15-steam-maps-and-models-before-menus.md): maps and models come before menus). Made new so far: the classroom's furniture, trees, the schoolyard one flies through between the maps, the giant snowman, the air ducts, and in the lab the glass, the pipes, the instruments, the skeleton, the gerbil and the crystals. the lab's furniture and paper crafts, and Snow Day's snow in smooth drifts. Same size, same place, same openings. The volcano is a child's science project in papier-mache and poster paint (Alan, 2026-12-15), made in Blender by Astra 6.3 from the picture he picked; it is in and flies, and its lava, strips and rim get one more round, together with the rocks it throws. The list is in the Steam project's own page about better models. Speed with all of them in is not measured yet Fog, chalk dust, powder and the blizzard are real fog that fills the air since 2026-12-16; on Roblox they are painted sheets and puffs. |

**2026-12-18, night, after Alan played it.** Repair pressed in the first two seconds after a landing was thrown away, because the desk was
still refilling Lift, and the desk then said the plane was ready. Now the press counts and the repair comes right after; the same for Fresh
plane and Full refold. **The Roblox game has the same fault**, untouched until he says so. Invites are out
([decision](../decisions/2026-12-18-steam-no-invites.md)), the Flight Pass toys are bigger. `tests/play/crawl.py` there presses every
button of every screen by itself and lists what does nothing; `tests/play/presets.py` flies every preset and fires every gun.
The same night: Escape goes back a screen everywhere (in a flight it opens the menu as before). The shop, the chests and the emotes show
nothing for Robux any more, also not in the testers' mode Alan plays in; until Steam's way of buying is in, the shop has only the chests for
Paper. All six presets fly with the right parts and every gun fires.

**Alan starts it himself since 2026-12-18**, with a button on his desktop and taskbar ("so I don't have to ask you to open it all the
time"). It starts his own copy, which only gets checked versions (how: the README in `D:\FlyFightSteam`), opens full screen like a bought
game and remembers his window. Its icon, the menu's paper plane on blue, is a stand-in.

**After his first start with it (2026-12-18).** No screen may have borders: the hangar's cork and the Emotes wall fill any window now. The
blurry picture at the start was a fault, not loading (the STP setting got lost while the game starts; mended). The shop has parts for Paper
again: without the Robux goods only chests were left. The main menu's classroom is new: the old one was two pictures glued together (two
globes, odd knobs, double numbers on the ruler). Nano Banana 3 painted the goal, Astra drew all 18 things separately and assembled them, so
papers hang behind what stands on the desk. His rule: a picture that needs layers is ordered as pieces, never cut out by script. He may have
the hangar overhauled; until then only its borders were mended.

**The shop is in (2026-12-18, late evening)**, with Stamps, Paper packs and the starter pack, on practice payments: no money is taken
([picture](../../.planning/steam-shop-built.jpg), [what is built and what differs](STEAM-SHOP-PLAN.md#building-it)). Skins, trails, emotes,
boosts and chests show Stamp prices again in the shop, the hangar, the Emotes page and on the fold cam. Weapons and parts stay Paper only.

**After his first play with Update 1 (2026-12-22, [his notes](../playtests/2026-12-22-steam-boost-music-shots-and-the-freeze.md)).** The music was off through a
test's mute switch that came along with Update 1's place; such switches are dropped now. A boost is felt the instant it is pressed: the view
jumps wide and the picture's edges warp, then fade. Every gun's shots can be seen: they are drawn after the upscaling, and their streaks grow
from the gun. A change of rooms no longer freezes: the new room is put up while the film between the rooms runs. The aim stays as it is.

### What still doesn't come over from Roblox
Checked against the packed game and the engine, 2026-12-19, after Alan asked. The newer beta work and Update 1 came over on 2026-12-21, on [his word](../decisions/2026-12-21-steam-catches-up-with-the-beta-and-update-1.md);
what both have built since then waits for the next catching-up.

| Missing | What happens on Steam today | What it needs |
|---|---|---|
| Other players | The whole game runs on one PC, with bots, or online with everything on this PC (the online test) | The online code is [built up to step 8's first part](STEAM-ONLINE-PLAN.md#the-steps) (2026-12-20: rooms, squads, saves, voice, friends, the crowd measured, the players' copy locked); the rest needs the Steam and Epic accounts and a rented machine |
| Controller | Nothing: a controller isn't seen at all | His OK on [how it works](STEAM-CONTROLLER.md) |
| Names, friends, squads, gifts, the group | You are called "Pilot"; invite chests, gifts and the group chest are off. [Squads](STEAM-ONLINE-PLAN.md#squads) are built, with their +10% Paper, and a Friends page of our own (friend codes, requests, who is on, Join) | Steam account, for real names and Steam's friends list |
| Voice and text chat | Voice is built (2026-12-20): push-to-talk or open mic, mute, mute all, report from the profile, the talking sign ([how](STEAM-ONLINE-PLAN.md#voice)) | Text last, if at all |
| Achievements | None. The Roblox game has one badge, for beta testers | Wait for Update 1's achievements on Roblox, then copy them ([Alan, 2026-12-20](../decisions/2026-12-20-steam-numbers-and-languages-next-achievements-wait.md)); the Steam account to upload them |
| Saves | A file on the PC, easy to edit for a cheater | Our bank and its teller are built ([how](STEAM-ONLINE-PLAN.md#saving)); they need a rented machine at launch |
| Our numbers (who plays, where they stop) | **Built 2026-12-20:** the same numbers the Roblox game logs (where new players stop, the shop's steps, Paper in and out, custom events) are kept in our own bank: rooms write them, home games send them through the teller; `bank/numbers.py` in the game's repo prints a day | A privacy note on the store page before release (with the lawyer item); the rented machine |
| Languages | **Built** (2026-12-21): Spanish, Portuguese (Brazil), Simplified Chinese and Russian, picked in Settings (Gameplay page; the PC's own language at first). As on Roblox, a label's English is swapped as it is drawn, about 4,300 lines each, translated by AI; sentences built from parts and the news of who folded whom too. Players' names stay as written. Fonts for Russian and Chinese picked by Alan from a sample | The 43 pictures with painted words have a copy per language, drawn by Codex and shown in place of the English one ([Alan, 2026-12-21](../decisions/2026-12-21-steam-everything-is-translated.md)). Every page and most of the moments a player only sometimes sees were looked at in the four languages. After a new version of the game: the word tools in its repo list what has no words yet. Left before release: a native speaker's check |
| Flight Pass | Can be looked at; buying says "not out yet" | Its price and Update 1's final version |
| Two sounds, and his ears on the rest | The "oof" and the cart's roll are made by computer | Recordings; he listens |
| Weak PCs, laptops, Steam Deck | Only estimates | One try on a real one |

**What PC players expect** (listed 2026-12-19 after Alan asked "What are we missing?"; [his answers](../decisions/2026-12-19-steam-night-scene-and-pc-basics.md)):

| What | Where it stands |
|---|---|
| All keys changeable, also to mouse buttons | Built 2026-12-19: fire 1 and 2, boost, brake, scoreboard, confirm |
| Field of view, inverted mouse, color-blind mode | Built 2026-12-19 |
| Quiet when you switch to another window | Built 2026-12-19, with a setting |
| A credits page, and the licences beside the game | Built 2026-12-19: Settings, Credits; a LICENSES text beside the program. Nvidia's and AMD's own licence texts still to add before release |
| A report when the game crashes | Built 2026-12-19 as a file on the player's PC. Sending it to us needs a place (our server or the Steam account) |
| The company's name on the program, and our notes out of its files | Done 2026-12-19: the file's details say Catnap LLC, our notes and Alan's name are taken out of every pack (the pack maker stops if a name gets in), and the copy that is played leaves our rule tests at home. The folder for saves says CatNap Games. The icon is the menu's paper plane |
| A pause against bots | Not coming: it is an online game. A practice mode (bots' level, match length) comes later |
| A shop that looks like a PC shop | [Built 2026-12-19](STEAM-SHOP-PLAN.md#weekly-deals) |
| Controller | Later, his word |

### The first night
**Alan's go for 1 to 3: 2026-12-15. Done the same day**, in its own folder, `D:\FlyFightSteam`, which only reads the Roblox project.
1. **Done: our rules run outside Roblox.** All 45 rule files and 22 server files open in the free official Luau program;
   820 checks pass and none gives a wrong answer. **This helps the beta too:**
   [a quick check without Studio](../workshop/testing.md#quick-check-without-studio).
2. **Done: a small stand-in for Roblox's positions and objects**, and the list of what can't run yet.
3. **Done: the ["change once" list](STEAM-CHANGE-ONCE.md).**

Still to do, each on its own go:
4. **Three concept pictures for the player at the desk** (ideas A, B and C).
5. **One concept picture of "draw your own plane".**
6. **The exact replacement list** for sounds, songs and free models, file by file.

Unity 6.7 LTS is installed and signed in (Alan, 2026-12-15). The project exists since the same day
(`D:\FlyFightSteam\game`, empty apart from our rules), on this PC only and not linked to Unity's cloud.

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
| Unity turns out wrong for us | Low to medium | Steps 0 and 1 are the test. Rules stay in Luau and art stays in Blender, so little is lost by changing there |
| Flying doesn't feel the same | Medium | Same numbers, films side by side, your gate in step 1 |
| The Luau bridge doesn't work well | Low to medium | Our rules and tests run through it (2026-12-15). It is young: the first run found a fault, which we go around. The answer key is the backup |
| Online play feels worse than flying alone | Medium | It is tried early, with a made-up bad line, and Alan flies it before the rest is built ([online plan](STEAM-ONLINE-PLAN.md)). Our own code already does the hard part, judging shots fairly, and comes along |
| The beta loses attention | High if both run by day | Beta first; Steam gets nights |
| Unity's AI tools are new and change | Medium | Most work stays in text files |
| Bad drawings or names from players | Sure, if we allow drawing | Report button, Steam's text filter, approval first |

## 12. Every cost
Nothing here is approved. Each line is your decision.

| Cost | When | How much |
|---|---|---|
| Unity, its add-ons, Blender, Luau, Epic's online services | now | $0 |
| Visual Studio Community | step 0 | $0 |
| Testing | steps 0 to 3 | $0: the server runs on your PC with bots |
| Steam fee | before release | $100, back after $1,000 of sales |
| Match servers | monthly, only once open on Steam | $0 on the free machine (2 or 3 rooms), then $90 for about 8 rooms |
| The bank (accounts and saves) | monthly | about $25 to $60, my estimate |
| Valve's share | every sale | 30% |
| Unity's paid plan | later | $2,310 a year once the game makes over $200,000 in 12 months, or for consoles. No share of sales |
| 14 songs, 65 sounds | step 3 | $0 with free bundles; paid music not priced |
| A company, tax advice, privacy rules, a trademark | before release | Not priced; ask a professional. We will hold players' accounts, so privacy rules apply to us, not to Roblox |
| Claude and ChatGPT plans | monthly | As today |

## Decisions for Alan
My pick comes first.
0. **The engine: answered.** Unity (Alan, 2026-12-15).
1. **The first night's list:** 1 to 3 done (Alan's go, 2026-12-15). The Unity project is started and runs our rules. Next: one plane and one building in Unity, and the three player-at-the-desk pictures.
2. **XP boosts: answered.** Sold alone and in bundles, and earned through other things; probably not for Paper (Alan, 2026-12-15).
3. **The player at the desk?** Your own student, A. Or wait for the three pictures.
4. **Servers: answered.** None until launch (Alan, 2026-12-15). How to pay for them then is a
   [later question](#paying-for-servers-at-launch).
5. **Fortnite:** no separate island; wait for Unity's road in 2027. My pick.
6. **When does step 0 start?** After the beta is out and steady, at night.
7. **Your name.** Valve needs your legal name privately. European law may require a seller's name and address to be shown;
   I found that only on a [law firm's page](https://blog.promise.legal/eu-digital-services-act-indie-game-studios/), not
   Valve's. You don't want yours public, so **ask before paying.** A company may be the answer.

### Small choices made while porting (Claude, 2026-12-15): say so if you want one different
- **Emotes** can't be earned on Steam yet. On Roblox they cost Robux and their earning route waits for the beta's numbers; here they say "Not out yet".
- **The Noob Blade** skin, its trail, guns and sounds: left out (Alan 2026-12-18). He asked the same evening whether it could come back with a better noob and the
  real sounds. Roblox's own pages say no (read 2026-12-18): its classic blocky figure, and anything based on it, is only for use on Roblox and may not go into
  another product without a licence, which they say they don't give to people who ask
  ([name and logo guidelines](https://en.help.roblox.com/hc/en-us/articles/115001708126-Roblox-Name-and-Logo-Community-Usage-Guidelines)); whatever Roblox itself made
  "may not be used outside of the Services", which covers the sword, the old tools and their sounds
  ([terms](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use), 3.4). The "oof" is also claimed by its maker, Tommy Tallarico. A more
  exact noob makes it worse. **Settled the same evening: "we just remove the new blade in its entirety on the Steam game".** Nothing of ours takes its place.
  **Before release, ask a lawyer** whether our own block students are far enough from Roblox's: Roblox says it decides what counts as based on its figures.
- **The opening** (Alan 2026-12-18: not Roblox's loading screen but "they show the studio, they show like some brief credits", quick, "more like a professional,
  like gamer environment"). He picked [C, straight into the room](../../.planning/steam-opening/C.jpg) (2026-12-18, "go with straight into the room") over
  [A black and clean](../../.planning/steam-opening/A.jpg) and [B a fight picture](../../.planning/steam-opening/B.jpg). Built the same evening: the studio's name
  with three short credits for two seconds (any key or a click ends it early), the sun and then the lamps come on in the classroom, and the menu's papers fly in
  and land on the board with a soft paper sound. No bar; only a PC that needs longer shows a small "Loading". About 6 to 7 s from the click to the finished menu
  on Alan's PC, 2 of them before any game can draw. **Open: the studio's name is his to give** ("STUDIO NAME" stands there; `opening.py "THE NAME"` in the Steam
  project's tools changes it), and Nvidia's real logo before release.
- **One crash, not explained** (2026-12-18): one start ended inside Unity's own grouped drawing (GPU Resident Drawer, while drawing shadows), the only crash in six
  days of testing. That test had squeezed the game onto one processor core while it was starting. It did not come back in 15 more starts like that, nor in 12 on
  two cores, as a weak PC has. If it ever shows on a normal PC: `symbols.py` in the Steam project's tools names the place from the log.
- **Three faults of that evening, all fixed** (Alan 2026-12-18: "everything metallic ... all the textures are broken", and Play stuck at the bottom). The look came
  from the way Unity sets up its drawing as the game starts: it went wrong in about every second start, whatever the graphics settings. Setting it up a second time
  cures it (24 of 24 starts right); why the first one fails is not known, so it is watched. Play: the mouse in its way stopped it in mid-flight, now it cannot. Found on
  the way: motion blur spoiled the Flight Lab, and DLSS and FSR 3 a little. Two new tests watch for all of it, one of them through the choices of the graphics
  settings on all three maps.
- **Pick your student** sits behind the photo on the profile card, with a small pencil on it. Clicking one picks it at once.
- **Quit** is a red X at the top right of the main menu; Escape there does the same. Both ask first. The menu in a match has Back to menu and Quit game.
- **My profile** has no strip of its own on the main menu: the profile card opens it. A small paper on the card says so until you wear a title or a pilot card with a picture: both use that corner, and both are put on in the profile.
- **A faster script runner** would help ordinary PCs most; it is a free download and needs your go.
- **Found in both versions, fixed 2026-12-19:** Enter in the winners' scene started the launch throw on top of it (Roblox had already lost that fault when the desk got its own keys),
  and the tip "Folded! You'll be back at your desk in a moment" could still be up in the next flight (`MatchTips`, both games).
- **Windows may block an unsigned game** on some PCs, so the finished one needs signing (cost not looked up yet). On this PC it sometimes blocks one of the game's own files, a library for fast
  maths; the game then still runs at 60 but uses 12 of the 16.7 thousandths of a second there are for a frame, instead of 7 to 9.

## Things I could not confirm
- When Roblox Everywhere opens to everyone, whether it reaches Steam, whether players need a Roblox account, and what a store's
  own cut does to the split.
- How the game runs in Unity (step 1), and how many rooms one server computer holds (step 4).
- How many players would buy in *our* game. The table above is other people's games, some of them old.
- Whether GPORTAL's offer from 2021 still stands.
- Whether Unity's road into Fortnite will be quick enough for a dogfight.
- Whether the Luau add-on is fast enough in a full match. The first numbers are [good](STEAM-CHANGE-ONCE.md#speed).
- Whether Roblox lets us mention the Steam game inside the Roblox game.
- What Steam shows publicly about a seller in Europe.
- Whether Roblox's non-music library sounds may be used elsewhere (treated as no).
- Whether a lawyer sees a problem with the studio's name ([what was found](#the-studios-name)).
- How the New York case ended, if it has.

## Related
[Beta roadmap](BETA-ROADMAP.md) · [Release backlog](RELEASE-BACKLOG.md) · [Second map](SECOND-MAP-PLAN.md) ·
[Vision](../vision/VISION.md) · [Model catalog](../art/models.md)
