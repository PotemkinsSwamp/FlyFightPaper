# Steam plan: Fly Fight Paper on PC, with real servers

**Status:** third version, 2026-12-15, after Alan's answers
([decision](../decisions/2026-12-14-steam-real-servers-free-cosmetics-unreal.md)). Nothing is installed, bought, signed up for
or built. Web facts were read on 14 and 15 December 2026. Back to [HOME](../HOME.md).

## The whole plan on one screen
- **The order:** Roblox now. Steam next, as its own game. Then more places for more audience: Epic's store, Fortnite,
  consoles, phones, and [Roblox Everywhere](#roblox-everywhere) for the Roblox version.
- **The engine is the one big open choice.** Alan leans to Unreal and asked whether something fits better. **My pick is now
  Unity, with Unreal a good second** ([section 3](#3-the-engine-unity-or-unreal)). What changed my mind: on 20 November Epic
  said Unreal 6 drops the foundation that games made in today's Unreal stand on.
- **No servers until launch.** Building and testing happen on Alan's PC, with bots, for $0. Renting starts when the game opens
  on Steam ([section 4](#4-real-servers)).
- **No Steam beta.** The Roblox beta tells us whether people like the game. Before launch we only need one weekend with a crowd,
  to see that our own servers hold.
- **Free to play.** Money buys looks and XP boosts. No early weapons and no forever passes.
- **One update, every version: yes, for about 40% of the code plus the art.** The numbers and the rules are changed once and go
  everywhere. Screens, controls and the shop are built per version. The trick: the new engine runs our **same** Luau rule files.
- **Time at this project's pace:** flying and fighting bots in the new engine **3 to 5 weeks**; a Steam version people can play
  **5 to 7 months of work days**, spread over as long as you like.
- **Money: $0 until release.** Then Valve's $100, then servers.

**Nothing starts yet** (Alan, 2026-12-14): first more talking and more research.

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

## 3. The engine: Unity or Unreal
Alan's test (2026-12-15): works well with AI, written in a language that carries over, and one engine that can reach many
places, with Steam first. Godot is out (his ruling).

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

**Why Unity is my pick.** It fits "one engine that reaches many places" better today: text files, a ready server program, our Luau
rules, and no known rewrite ahead. **What you give up:** Epic's grant, and Unreal's built-in online play.
**Pick Unreal instead if** the grant or being closest to Fortnite matters most to you.

**A warning from next door.** The makers of Roblox's BedWars left Roblox with
[BedWars 2](https://bedwarsguide.wiki/guides/bedwars-2-what-happened/), built in Unity on a platform of their own. It opened on
25 February 2026 and closed on 4 May; the reason given was trouble keeping that platform going. The Roblox game still had 36,000
people on in August. Two lessons: don't build a platform, and fans don't follow by themselves.

**Where the rest of this page says Unreal,** it was written before this comparison. The steps and the sizes hold for both. I
rewrite the details once you pick.

### What Unity would need from you
All free: a Unity account and its terms, your go for the download (Unity 6.7, the long-support version; I have not checked the
size), and **File > Save to File** in Studio once, because the rebuilt town only exists on Roblox. No GitHub link and no
source code.

### What Unreal needs from you
**For the first tests (steps 0 and 1).** All free. The clicks are yours; each download still needs your go.

| What | Why | Your part |
|---|---|---|
| An Epic Games account | Unreal comes through Epic's launcher | Make it, read and accept the terms |
| Unreal 5.9, the normal version | The engine | Say go. Roughly 50 GB or more on C, by other people's reports |
| [Visual Studio 2026 Community](https://visualstudio.microsoft.com/vs/community/) | Microsoft's program that turns C++ code into a game. Free for one person, even for a paid game. Version 2026 is the one [Epic recommends](https://dev.epicgames.com/documentation/unreal-engine/hardware-and-software-specifications-for-unreal-engine) for 5.9 | Say go |
| Unreal's AI link switched on | So Claude can work inside the editor | Nothing, I do it |
| File > Save to File in Studio, once | The rebuilt town only exists on Roblox | One click |

**Your PC passes.** Epic recommends 32 GB of memory and a graphics card with 8 GB; you have 32 and 16.

**What a test feels like.** You press Play in Unreal. A server with no screen starts in the background on your own PC, full of
bots, and your window joins it the way any player would. One switch fakes a slow connection
([Epic](https://dev.epicgames.com/documentation/unreal-engine/using-network-emulation-in-unreal-engine)), so you feel what
somebody far away would feel. No account for anyone else, no rented computer, $0.

**What it can't tell us: how many rooms one computer holds.** Bots make a server look much lighter than real people do. In a
[measured test](https://alttester.com/how-many-players-per-aws-game-server-load-testing/) with Epic's own sample shooter, bots
suggested 280 players would fit on a small machine; only 80 really did. So I would measure it with pretend players that truly
connect.

**Only later, to put a server on a rented computer:** link a GitHub account to the Epic one, so we may download the source
code; keep [400 to 500 GB](https://forums.unrealengine.com/t/required-disk-space-to-install-ue5-from-source/2742506) free (C
has 1,576); and leave the PC one night. An older 8-core PC took
[about 3.5 hours](https://github.com/jpvelasco/ludus/tree/v0.1.15).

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
- **Still not measured with our game.** Step 4 does that.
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
| **1. Oracle's free machine** | [$0 with no end date](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm) | 2 or 3 rooms by my guess: 12 to 18 people plus bots, 36 in full rooms | One place in the world, no help if it breaks, and Oracle [halved it](https://tech-insider.org/oracle-cloud-minecraft-server-setup-2026/) lately. Needs a bank card to sign up. Its kind of processor (Arm) is less tested with Unreal |
| **2. A grant from Epic** | $0, a grant and not a loan; you keep the game | [$5,000 to $75,000 is usual](https://www.unrealengine.com/en-US/faq) | Only for games made in Unreal or Fortnite. They choose. Needs a working prototype on video, so after step 1 |
| **3. Free starter credit** | $0 | [Amazon](https://aws.amazon.com/gametech/activate-aws-for-games/) $1,000, up to $5,000. [Microsoft](https://learn.microsoft.com/en-us/startups/microsoft-for-startups/program-faqs) $200, then $4,800. [Google](https://cloud.google.com/startup/benefits) up to $2,000 | Mostly for registered companies, and it runs out: Microsoft's after 180 days. Good for launch month, not for ever |
| **4. Players rent rooms** | $0, and the host [pays the studio a little](https://www.g-portal.com/business/the-cost-of-success/) | Grows with the fans | Real servers, but only fans rent, and ranked play stays on ours. That page is from 2021, so ask again. Battlefield 6 does its own version: [a server of your own](https://www.ea.com/games/battlefield/battlefield-6/news/battlefield-6-redsec-season-3-battle-pass-everything-you-need-to-know) comes with its $24.99 pass |
| **5. The game pays** | $0 from your pocket | $90 a month is about 26 skins at $5 after Valve's share | Only once people buy. Income from the Roblox game could cover it too |

**About the grant.** Epic says one person can apply, and that it keeps
[part of the money for games moving over from another engine](https://www.unrealengine.com/en-US/megagrants). That is exactly
us. **Is it still running?** Yes, but closed right now. This year's two windows were 12 January to 20 March and 29 June to 4 September,
and on 10 December there were [no dates for 2027](https://aijobsdesk.com/funding/epic-megagrants). Alan wants to apply when we are
ready (2026-12-15). That only works if we pick Unreal.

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

**Each platform fills the same seat its own way:** Roblox avatar on Roblox, your student on Steam, and in Fortnite the
player's own Fortnite outfit.

## 6. Free to play: looks and XP boosts
**What goes from the Roblox shop:** buying parts or weapons early, level skips, forever 2x passes, Paper packs, the
starter pack with parts in it, and paid chests. **What stays earned:** every part and weapon, through levels and Paper.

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
licensed Fortnite version peaked at [over a million players at once](https://www.pcgamesn.com/fortnite/creative-steal-the-brainrot-roblox-clone-1-million-players)
in December 2025. A different team built it as its own game under licence. It is not one update reaching both.

**Today**
- Islands are made in a separate editor, with the Verse language. Our Steam game can't be moved in yet, from either engine. Our models and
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

**Later, two roads:**
- **Unreal 6:** Epic's aim is to build a game once and ship it to the normal stores *and* into Fortnite. Early version at the end of
  2027, full version 12 to 18 months after
  ([Epic](https://web.archive.org/web/20260621132509/https:/www.unrealengine.com/news/the-road-to-ue-6)). A game made in today's
  Unreal must first be converted to the new foundation.
- **Unity in Fortnite:** Unity and Epic are building a way to run Unity games inside Fortnite. Not working inside Fortnite yet, early
  access in 2027. The game runs on a server and Fortnite shows it, so the same delay worry applies.

Both are promises, not products.

**So:** try one small island (one plane, one street, no money) once Epic's ready-made vehicles are out, as a cheap test of the
feel. Decide on the real Fortnite version when one of the two roads can be tried.

| Platform | When | Why |
|---|---|---|
| Steam | First | The main PC shop |
| Epic Games Store | Soon after | Nearly the same PC game; Epic takes [0% of the first $1 million a year](https://store.epicgames.com/news/epic-games-store-updates-revenue-share-keep-100-of-the-first-1m-per-product-per-year), then 12% |
| Fortnite | Test early, real version when one of the two roads opens | More audience; must be its own smaller game until then |
| [Roblox Everywhere](#roblox-everywhere) | Apply when it opens to us | More audience for the Roblox version |
| Xbox, PlayStation | After Steam is steady | Both engines support them; each company must approve us |
| Phones | After that | Both engines support them; we already have phone controls on Roblox |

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
time we touch a rule we move it to the left side.

**The trick that makes it work.** Our rules are written in Luau, and Luau is free and
[made to be built into other programs](https://github.com/luau-lang/luau): Alan Wake 2 and Warframe already do it. So the new game can run the **same files**
Roblox runs. Change a weapon rule once and both games have it. Unity has a ready-made add-on for this, still a preview. For Unreal
I found none, so we would write it. It is the first thing to prove. If it fails, we translate the rules and use an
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
| **0. Groundwork** | The engine on this PC ([Unity's needs](#what-unity-would-need-from-you), [Unreal's needs](#what-unreal-needs-from-you)); our Luau rules running inside it; one plane and one building in | 6 to 10 | The engine, your go, and your sign-in |
| **1. Flying and fighting** | You flying and shooting against bots on your own PC ($0), written the online way; with Unreal, also the video for Epic's grant | 14 to 20 | ★ **Does it feel like our game?** If not, we can still change engine cheaply here |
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

### The first night
**On hold (Alan, 2026-12-14): talk first.** When it does start, it needs no new engine, no account and no money, and can't touch the Roblox game. It goes in its own new folder.
1. **Run our rules outside Roblox.** Get the free official Luau program and run the 23 pure rule files and their tests
   with it. **This helps the beta too:** those tests could run without opening Studio.
2. **Make the other 22 run** with a small stand-in for Roblox's positions and directions, and list what can't.
3. **Write the "change once" list:** every file, left side or right side.
4. **Three concept pictures for the player at the desk** (ideas A, B and C).
5. **One concept picture of "draw your own plane".**
6. **The exact replacement list** for sounds, songs and free models, file by file.

The engine itself starts on a later night, after your pick and your sign-in.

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
| We pick the wrong engine | Low to medium | Steps 0 and 1 are the test. Rules stay in Luau and art stays in Blender, so little is lost by changing there |
| Flying doesn't feel the same | Medium | Same numbers, films side by side, your gate in step 1 |
| The Luau bridge doesn't work well | Medium | Proven first; the answer key is the backup |
| With Unreal: the move to Unreal 6 | Certain if we want Fortnite that way | Stay on 5.9 for Steam; convert later with Epic's tools; rules kept outside the engine |
| The beta loses attention | High if both run by day | Beta first; Steam gets nights |
| AI tools in both engines are new and change | Medium | Most work stays in text files |
| Bad drawings or names from players | Sure, if we allow drawing | Report button, Steam's text filter, approval first |

## 12. Every cost
Nothing here is approved. Each line is your decision.

| Cost | When | How much |
|---|---|---|
| Unity or Unreal, Blender, Luau, Epic's online services | now | $0 |
| Visual Studio Community | step 0 | $0 |
| Testing | steps 0 to 3 | $0: the server runs on your PC with bots |
| Steam fee | before release | $100, back after $1,000 of sales |
| Match servers | monthly, only once open on Steam | $0 on the free machine (2 or 3 rooms), then $90 for about 8 rooms |
| The bank (accounts and saves) | monthly | about $25 to $60, my estimate |
| Valve's share | every sale | 30% |
| The engine's share | later | Unity: $2,310 a year once you make over $200,000 in 12 months, or for consoles. Unreal: 5% after $1 million |
| 14 songs, 65 sounds | step 3 | $0 with free bundles; paid music not priced |
| A company, tax advice, privacy rules, a trademark | before release | Not priced; ask a professional. We will hold players' accounts, so privacy rules apply to us, not to Roblox |
| Claude and ChatGPT plans | monthly | As today |

## Decisions for Alan
My pick comes first.
0. **Unity or Unreal?** My pick: Unity. Unreal if Epic's grant or being closest to Fortnite matters most
   ([section 3](#3-the-engine-unity-or-unreal)).
1. **The first night's list:** on hold until we have talked (Alan, 2026-12-14).
2. **XP boosts: answered.** Sold alone and in bundles, and earned through other things; probably not for Paper (Alan, 2026-12-15).
3. **The player at the desk?** Your own student, A. Or wait for the three pictures.
4. **Servers: answered.** None until launch (Alan, 2026-12-15). How to pay for them then is a
   [later question](#paying-for-servers-at-launch).
5. **A small Fortnite test island?** Yes, once Epic's ready-made vehicles are out (early 2027).
6. **When does step 0 start?** After the beta is out and steady, at night.
7. **Your name.** Valve needs your legal name privately. European law may require a seller's name and address to be shown;
   I found that only on a [law firm's page](https://blog.promise.legal/eu-digital-services-act-indie-game-studios/), not
   Valve's. You don't want yours public, so **ask before paying.** A company may be the answer.

## Things I could not confirm
- When Roblox Everywhere opens to everyone, whether it reaches Steam, whether players need a Roblox account, and what a store's
  own cut does to the split.
- How the game runs in either engine (step 1), and how many rooms one server computer holds (step 4).
- How many players would buy in *our* game. The table above is other people's games, some of them old.
- Whether plane controls can feel right inside Fortnite, and how much of our town fits on an island.
- Whether GPORTAL's offer from 2021 still stands, and when Epic's 2027 grant windows open.
- The exact download sizes of Unreal 5.9 and Visual Studio 2026.
- Whether Epic keeps its dates for Unreal 6, and whether Unity's road into Fortnite will be quick enough for a dogfight.
- Unity's download size, and whether its Luau add-on is fast enough for our rules. Step 0 shows both.
- Whether Roblox lets us mention the Steam game inside the Roblox game.
- What Steam shows publicly about a seller in Europe.
- Mirelo's own terms, and whether Roblox's non-music library sounds may be used elsewhere (treated as no).
- How the New York case ended, if it has.

## Related
[Beta roadmap](BETA-ROADMAP.md) · [Release backlog](RELEASE-BACKLOG.md) · [Second map](SECOND-MAP-PLAN.md) ·
[Vision](../vision/VISION.md) · [Model catalog](../art/models.md)
