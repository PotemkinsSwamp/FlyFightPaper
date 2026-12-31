# Release backlog (being decided with Alan)

Everything to do before the beta, in one place. Built from the
[Wings Fight teardown](../research/WINGS-FIGHT-TEARDOWN-2026-11-29.md) (every idea in it, not just its summary) and
Alan's [beta direction](../decisions/2026-11-29-beta-release-direction.md). Next, the unchecked pile from
[STATE](../../state/STATE.md) gets added, then everything is grouped so similar work is done together. Nothing here
gets built before Alan's yes, and every new mechanic or number gets a how-it-works note first. Back to
[HOME](../HOME.md).

**How to read it.** "Theirs" is what the recording showed. "Ours" is the game today. "My lean" is Claude's
suggestion: **Take**, **Adapt** (take the idea, change the form), **Skip**, **Ask** (Alan's call, no lean), or
**Decided** (Alan already said).

## A. The first minutes
| # | Theirs | Ours | My lean |
|---|---|---|---|
| A1 | No tutorial question; you learn by flying | "Want a quick tutorial?" on the first join | **Decided:** offer it after the first round |
| A2 | You land on the hangar menu; one big TO BATTLE button; flying 0.5 s later | Main menu with many strips; never timed | **Decided:** keep the main menu (everyone knows what Play means, and it lets players explore) |
| A3 | (how players find the menu) | In-match Menu button; desk strips for Rewards and Missions | Not needed: the menu stays |
| A4 | The daily gift pops up by itself on joining | Rewards strip with a red "!" | **Take:** on a returning visit, the gift opens by itself when one is waiting |
| A5 | Back in the air 1.7-2.6 s after dying | 4 s respawn wait | **Ask:** shorten to about 2.5 s, or keep 4 s for the fold card |
| A6 | Spawn bubble that pops when you fire, or after about 4 s | Spawn protection exists | **Skip** unless your play says otherwise |
| A7 | Loading: almost none (simple Roblox parts, almost no files to download) | Alan's phone 2026-11-29: menu at 97 s, all 2 min 10 s | **Decided (Alan: "do all 3"):** menu first, town never ahead, shapes before Play, real colours before pictures; built, [performance](../systems/performance.md); the bigger town rework only if the next phone join is still slow |
| A8 | — | Nothing counted | **Decided:** Roblox's step counter (join, tutorial, first take-off, first fold, end of round 1) |
| A9 | — | The first fold's FIRST FOLD! stamp (built 2026-12-04, `FirstFold`): Alan found it lacklustre; made bigger with rays, ink burst and wobble, not yet seen by him | **Later (Alan 2026-12-04: "ok for now"):** make it better; first step, watch it with sound on and name what's missing |

## B. Inside the round
| # | Theirs | Ours | My lean |
|---|---|---|---|
| B1 | Combo chain: rewards within about 4 s chain into "xN" and pay a bonus when it ends (5% a step, up to 25%) | "+100 FOLD" pop-ups | **Built 2026-12-08** as folds within 6 s, +25 more a fold up to +150 ([decision](../decisions/2026-12-08-combo-chain-6s-doubling.md)) |
| B2 | Every named hit pays a little (HIT, SET AFIRE...) | Points for folds and assists | **Decided:** skip |
| B3 | Survival bonus about every 30 s | None | **Skip** (goes with B2) |
| B4 | Kill credit is generous: the last pilot who hit you gets it even if you crash | Last hitter gets credit in some cases | **Take:** check a crash after a hit always credits the hitter |
| B5 | Kill feed marks your own rows: gold fold, red death, blue assist; pictures of both planes | Kill feed with words | **Take** (small) |
| B6 | Kill cam swings to who got you, with their distance and health | Fold note says how it happened; fold card | **Decided:** a short moment showing the plane that folded you; goes with F6 |
| B7 | Warnings with live distance ("MISSILE! 347 m") | INCOMING!, LOCKED ON! | **Skip** |
| B8 | Reward words land on top of your own plane (hard to read) | Pop-ups | **Take** the lesson: keep ours beside the plane with a calm patch |
| B9 | Most Wanted bounty | Revenge, streak, first-fold bonuses | **Decided: "definitely" (Alan 2026-12-16),** with more bonus points; how it works to be written ([plan](PLAYER-INTERACTION-PLAN.md)) |
| B10 | Pickups on light beams; power-ups | Speed bolts | **Decided:** backlog, as a power-up mode |
| B11 | Ships and a boss that pay big | — | **Decided:** boss in the backlog as a maybe |
| B12 | — | Change your plane in the Hangar mid-match, go to launch, and the LAUNCH button does nothing while the new plane is still being made; only a small line above the button says so | **Backlog (Alan 2026-12-11):** show the plane itself going through the change, so you can see when it is done and know when LAUNCH will work ("because there's no visual indicator, it's hard to know") |
| B13 | — | Lift by plane type as set in `config/catalog.json` | **Built 2026-12-15 (his OK on the numbers: [planes and hangar](../systems/planes-and-hangar.md)).** The fast, small types get less Lift (smaller, so they "hold less fuel"), the heavy ones less too (their weight brings them down), and the middle, balanced types the most. |
| B14 | — (Alan's own, 2026-12-16) | Refold has its animation (2026-12-13); repair and refill at the hangar only show "Taping..." and "Refilling..." | **Backlog (Alan 2026-12-16):** an animation for the repair and for the refuelling, beside the refold's |

## C. End of the round
| # | Theirs | Ours | My lean |
|---|---|---|---|
| C1 | Results list where every coin came from (kills, streak, hits, combo, rank-up) | Report card with grades and Paper | **Dropped (Alan 2026-12-09)**, with C2-C4 |
| C2 | Rows tick in one by one, numbers count up, coins fly to the wallet | Star slam, confetti | **Take** the count-up and flying Paper |
| C3 | Clicking early jumps to the totals instead of hiding them | — | **Take** (small) |
| C4 | Results name the next unlock and "3 crates to open" | Level bar with next unlock | **Take:** also show what's waiting (chest, mission, map stop) |
| C5 | Roblox's "Notify Me" box covered the rewards | — | **Take** the lesson: nothing pops over a count-up |

## D. Ranks and progress
| # | Theirs | Ours | My lean |
|---|---|---|---|
| D1 | Military ranks; the badge by every name (scoreboard, kill feed, card) | Levels 1-50, seen only by you | **Decided:** ranks you can see |
| D2 | One title covers several ranks ("Lieutenant: ranks 9-11") | — | **Take** with D1; titles are Alan's |
| D3 | PROMOTED! screen: badge, title, +900 coins, next unlock, all at once | Unlock backpack | **Adapt:** our backpack becomes the rank-up moment |
| D4 | Every rank-up pays coins; a free boost pair every 5 ranks | Levels pay nothing, they open parts | **In the [progress every day plan](PROGRESS-EVERY-DAY-PLAN.md)** (Alan 2026-12-05), waiting on his OK |
| D5 | "Next unlock" panel as a checklist with ticks | Level bar with next unlock | **Not doing (Alan 2026-12-13)** |
| D6 | "Compare with yours": green and red pieces on each stat bar | Hangar stats | **Take** if ours lacks it |
| D7 | Camos earned by folds with one plane (25 kills = bronze) | Skins from chests and the shop | **Ask:** kill-count looks, later |
| D8 | XP bar and its number disagree | — | **Take** the lesson only |
| D9 | Many planes, each unlocked by the one before or bought with Robux | 29 paid parts on levels 1-50; most weapons open by the low 20s, then one in the 30s and the Pencil at 48: Alan sees a big gap in pacing (2026-12-05) | **Before launch (Alan 2026-12-05): a full price and pacing test.** Simulate how fast players can earn Paper and level up (slow, typical, fastest with boosts and passes), then line up when each part opens and what it costs. Answers: are the gaps too long or too short; add more parts now, wait for an update, or add special parts; how many more parts the game can take. Numbers to Alan before any change |

## E. Coming back
| # | Theirs | Ours | My lean |
|---|---|---|---|
| E1 | — | — | **Decided:** come-back reminders |
| E2 | Group join reward; "you keep it even if you leave" | Gift a friend | **Decided:** bring friends (group, invite, flying-together bonus) |
| E3 | Reward for liking the game | — | **Skip:** probably against Roblox's rules |
| E4 | A Roblox Events listing with "Notify Me" and "[BOSS]" in the title | — | **Take** at the release / Update 1, once Alan has the beta numbers; we come back to it then. *2026-12-30: Alan wants one now, for the [0.5 update](COME-BACK-TOMORROW-PLAN.md).* Before that: none for the beta ([decision](../decisions/2026-12-15-experience-page-starts-now.md#the-same-day-on-the-event)) |
| E5 | Big update 24 days after launch | No update plan | **Take:** something new every week or two after the beta |
| E6 | Missed day restarts the streak, no rescue | Same | **Decided:** one missed day saved free, then Robux (price to discuss) |
| E7 | Daily row ends on a double-width big-prize card | Chests on days 7, 14, 21, 28 | **Adapt:** draw the day-7 chest bigger |
| E8 | Play-time gifts reset every time you join | Ours keep the day's progress | **Skip** (ours is better) |

**E2's group and Alan's privacy (2026-12-01):** Alan doesn't want the group on his personal account (it shows his
real name). What we found: a game can move from a person to a group for free in Creator Hub (the game > Configure >
Settings; the group's owner accepts; Roblox makes the game private and closes its servers during the move;
[Roblox docs](https://create.roblox.com/docs/projects/experience-ownership-transfer)). Making a group costs 100 Robux.
No privacy setting hides a group's owner or a member's groups (a Feb 2026 forum request asks for one). So the clean
route is a new Roblox account that owns the group, the game moved into it, and the work done from the new account.
To check before moving: animations (and maybe sounds) uploaded by Alan's account may not play in a group's game until
re-uploaded under the group; the upload key in `.env` would be remade for the group. **Alan (2026-12-01): wait until
the end,** once the game stops getting features ([decision](../decisions/2026-12-01-daily-gift-direction.md)).

## F. Money (its own talk with Alan)
| # | Theirs | Ours | My lean |
|---|---|---|---|
| F1 | Season pass, about 400 R$, pays back every level already reached | None | **Decided:** after the beta launch |
| F2 | Pack bonuses climb +15% to +70% | Smallest to biggest pack +32%; first buy doubles | **Ask** in the money talk |
| F3 | Roblox's "Plus" members see 20% lower prices | Not in our price research | **Take:** check before setting prices |
| F4 | Packs are worth 40 s to 2 h of play | Ours 19 min to 8.5 h (very generous) | **Ask** in the money talk |
| F5 | Very cheap first buys (20-25 R$) | 10 R$ boost, 99 R$ starter pack | Fine as is |
| F6 | Nothing sold in a fight or on death, but you die to paid planes and see them (Alan bought a strong plane, about 600 R$, after dying to strong planes again and again) | Fold card sells the part that folded you, only when it's a paid part you don't own | **Decided (idea, needs its how-it-works note):** the fold card shows everything the folder had: weapon, skin (the card's paper drawn like that skin) and trail, each with its buy option |
| F6b | — | Winners' stand shows the winners' emotes | **Decided (idea, needs its how-it-works note):** under each winner's name tag, a small natural-feeling link ("check it out") that opens the Emotes screen on that emote, to watch it and buy it |
| F7 | Selling stronger planes | Never: skill plus trade-offs | **Skip** |
| F8 | Their products have no picture in Roblox's buy box | — | **Take:** every product gets a picture |
| F9 | — | Shop built, switched off, no products on Roblox | **Decided:** needed for the beta |

## G. Screens and look
| # | Theirs | Ours | My lean |
|---|---|---|---|
| G1 | One popup layout everywhere: title, one line of "how it works", X top right, big button bottom right | Several layouts | **Not doing (Alan 2026-12-13)** |
| G2 | One job per colour: gold spend, green free, red fight, blue XP, grey locked | Partly | **Take** into our design rules |
| G3 | Buttons change state with a reason ("Claimed today", "Unlock this plane first") | Partly | **Take** |
| G4 | Popups pop (94% → 101% → 100% in a quarter second) | Varies | **Take** |
| G5 | Red number badges on everything waiting | Red "!" on Rewards | **Not doing (Alan 2026-12-13)** |
| G6 | Something shines every second | Some | **Skip:** two or three moving things a screen |
| G7 | Small faint narrow capitals; dark sheets for good news | Paper and crayon | **Skip:** ours is better |

## H. Art and sound
| # | Theirs | Ours | My lean |
|---|---|---|---|
| H1 | One surface rule on everything, like one LEGO set | Paper and crayon on most things | **Take:** effects, debris and pickups in the paper look too. Alan 2026-12-13: "sounds kind of interesting", unsure what it would look like; goes with the graphics look ([decision](../decisions/2026-12-13-backlog-trim-and-graphics.md)) |
| H2 | Death muffles high sounds until you respawn | — | **Take** (small) |
| H3 | Hit sounds rise in pitch as hits chain | — | **Tried and dropped 2026-12-08:** the rising pitch moved to the combo chain's slams ([decision](../decisions/2026-12-08-combo-chain-6s-doubling.md)) |
| H4 | One short open sound on every reward screen | Varies | **Adapt:** shorter than their 2.6 s, never cut off |
| H5 | No music | Music | **Skip** (keep ours) |
| H6 | Roblox Highlight outline on big targets | — | **Ask** when a big target exists |
| H7 | Studio's AI block builder for models | Blender | **Adapt:** quick rough stand-ins for sizing only |
| H8 | — (Alan's own, 2026-12-03) | The kids at the desks sit still, "lifeless like dolls" | **Done 2026-12-09, two passes, both "looks good" (Alan):** every kid always alive (breathing, shifting, fidgets) with bigger moves on top: looking around, doodling, drawing, watching their own plane, reacting to folds ([decision](../decisions/2026-12-08-room-liveliness.md)) |
| H9 | — | Two Mythical skins (Dragon, Origami Crane), each with its trail | **Before launch (Alan 2026-12-05):** make the Mythicals worth about $15-20: something special beyond the look, including their own guns and how their shots come out. Ideas and numbers to Alan first |
| H10 | — | 8 Common, 8 Rare, 5 Legendary, 2 Mythical skins | **Later (Alan 2026-12-05):** more Common and Rare skins and about 4 more Mythicals, so chests and the shop have enough to give and sell ([progress plan](PROGRESS-EVERY-DAY-PLAN.md)). **Started 2026-12-06:** target 16 / 12 / 9 / 8 ([ladder decision](../decisions/2026-12-06-skin-ladder-and-next-skins.md)); 16 Commons in the game 2026-12-06 |
| H11 | — (Alan's own, 2026-12-14) | The abacus hall's beads have boxes around them | **Fix (later):** the beads should read as round beads, no box around each; look at the model close up first |

## I. Fairness and running the beta
| # | Theirs | Ours | My lean |
|---|---|---|---|
| I1 | Bots tagged BOT on the scoreboard only | No tag (our rule) | **Decided 2026-12-09: no tag** ([decision](../decisions/2026-12-09-no-bot-tag-voice-chat-on.md)) |
| I2 | A cheat video already exists | Server checks flight and hits | **Decided 2026-12-07:** no kicks or bans ([decision](../decisions/2026-12-07-cheaters-measure-first.md)); **the aim recording is dropped (Alan 2026-12-13: "wasn't really worth it", [ruling](../decisions/2026-12-13-backlog-trim-and-graphics.md))** |
| I3 | Voice chat on | — | **Decided 2026-12-09: on**, set on the beta game ([decision](../decisions/2026-12-09-no-bot-tag-voice-chat-on.md)) |
| I4 | — (Alan's own, 2026-12-03) | Bots fill empty seats at the room's level | **Built 2026-12-08:** a pilot rating from every fight; bots spawn a little below the room's average ([decision](../decisions/2026-12-08-bots-at-players-skill.md)); Alan's check next |
| I6 | — (Alan's own, 2026-12-08) | Bots at level 4 felt too easy | **Before the beta launch (or from the playtest):** look at balance again. Alan flew the Cardboard Tank against 8 aces and 3 veterans (checked: real ace brains). Either the Cardboard Tank is too strong (fix the weapon, never the bots) or aces aren't hard enough for a strong player (new bot behaviour, note first). First test: level 4 with a medium build such as the Fighter |
| I5 | — (Alan's own, 2026-12-08) | Bot lobbies | **Idea (future update):** private servers grow a setup menu: alone or with friends, against bots or 1v1 with none, how many bots, their level or the "natural" one (you and your friends' levels together), maybe waves. Shows your bot level (needs its own name) rising as you play, maybe leaderboards. Could also be a Training mode on the main menu. Little or no Paper, far less than a real match, so playing with people comes first. A how-it-works note first |

## J. Beta and the updates after it (Alan 2026-12-05)
| # | What | State |
|---|---|---|
| J1 | **Two games:** the beta goes out as its own Roblox game; the full game is published separately later, so it starts with fresh numbers ([roadmap](BETA-ROADMAP.md)) | **Decided;** Roblox's rules checked 2026-12-07 ([findings](../research/BETA-SECOND-GAME-AND-ERASURE-2026-12-07.md)) |
| J2a | **Every Robux purchase in the beta carries into the full game** (skins, weapon access, all of it); if something changed, equivalent value ([decision](../decisions/2026-12-05-beta-own-game-robux-carry-over.md)) | **Decided;** needs a purchase record readable from outside the game |
| J2 | **Beta tester reward** that carries into the full game, with or without copying beta saves across (Open Cloud can copy them); what earns it (e.g. one played match) to discuss | **Decided (idea);** details later |
| J3 | **Secret skin for beta testers, "old Roblox" (2008-2010):** a rarity above Mythical; changes the whole look and the weapons (rocket launcher, the thrown ball and other classic gear, with their sounds), its own trail. Classic gear may be on the Creator Store as Roblox's own free models (read their scripts first). Not every old sound can come back: the old "oof" death sound was taken out of Roblox in 2022 over its licence | **Idea;** a how-it-works note first |
| J4 | **Changed [2026-12-31](../decisions/2026-12-31-what-each-update-holds.md): the Flight Lab is Update 1, Snow Day Update 2.** Before: **Update 2: weather events and the second map** (science lab, observatory field trip or recess; [second map session](SECOND-MAP-PLAN.md) makes the Tripo references now) | **Decided** |
| J4b | **Update 2: a batch of new game modes** (Alan 2026-12-15). **Tag:** everyone has a sticky hand, whoever is hit is "it"; here it only tags, it doesn't hold. **A Mario Kart inspired mode:** power-ups found around the room, "a bunch of abilities, crazy stuff". **Added 2026-12-29:** Gun Game (every takedown gives the next weapon) and last plane flying (one life a round); since 2026-12-30 they come first as a day's special mode ([plan](COME-BACK-TOMORROW-PLAN.md)) | **Idea,** each needs its how-it-works note |
| J4c | **Update 3 since [2026-12-31](../decisions/2026-12-31-what-each-update-holds.md) (was Update 2): new weapons** (Alan 2026-12-15). **Sticky hand:** very short range; a hit sticks to the plane and it can't fly away. **Support weapons and items:** little or no damage, they help instead, such as healing a teammate. **Added 2026-12-29: Chalk Dust,** two board erasers clap into a cloud that hides you, and missiles lose you | **Idea,** each needs its how-it-works note |
| J4d | **Class against class: clans** (Alan 2026-12-29: "essentially clans"). Every player belongs to a class; every takedown counts for it all week, and the winning class gets a prize ([where it came from](REAL-OPPONENTS-PLAN.md)) | **Idea for an update,** needs its how-it-works note |
| J4e | **Update 3 since [2026-12-31](../decisions/2026-12-31-what-each-update-holds.md): kill streaks** (Alan 2026-12-29: "actual kill streaks", for attack, defense or support, classroom themed). Takedowns without going down earn one: Textbook, Tape, Projector, Paper Ball Barrage, Stapler Turret, Wingmen ([what each does, and what's open](REAL-OPPONENTS-PLAN.md)) | **Liked, not first;** needs its how-it-works note |
| J4f | **Duels** (Alan 2026-12-29: "I still like the duels idea"): two players, first to three, a rematch, on a small copy of the town with 2 desks, the monorail and a lower ceiling ([his words](../decisions/2026-12-29-no-planes-fighting-while-away.md), [how it plays](REAL-OPPONENTS-PLAN.md)) | **Settled 2026-12-30, for the 0.5 update** |
| J4g | **A rare bot that is Alan** (Alan 2026-12-30): appears only sometimes, with Alan's character and name, plays as well as the room does, and never while Alan is in the game ([his words and what is open](../decisions/2026-12-30-the-dev-bot-and-the-dev-rank.md)) | **Update 1 (Alan 2026-12-30), "not that important";** needs its how-it-works note |
| J4h | **The dev rank** (Alan 2026-12-30): a badge only Alan has, it never changes; like the others, but with an orange sign and a white wrench in the middle ([his words and what is open](../decisions/2026-12-30-the-dev-bot-and-the-dev-rank.md)) | **Decided (idea),** with the bot in Update 1 unless Alan wants it sooner; a picture first |
| J5 | **Console (Xbox, PlayStation), after the beta's first release (Alan 2026-12-14):** today a controller only fires (R2/L2) and skips the throw. Needs: flying on a controller (left stick steers; boost, brake, launch; maybe the phone aim guide), every menu reachable with the D-pad, select and back (Roblox's floating cursor as a stopgap), controller button pictures, a TV-size check (text readable from 8-10 feet, TV-safe edges), no chat window on console, content ratings, and Console ticked in the game's settings (his go). Roblox's way: the Input Action System (his one click: `Workspace.PlayerScriptsUseInputActionSystem`). Rough size: flying half a day, menus 2-3 days. Roblox's rules: [console guidelines](https://create.roblox.com/docs/production/publishing/console-guidelines) | **Backlog;** a how-it-works note first |

## K. Speed, from the vault's notes (Alan, 2026-12-31: "put that stuff on the backlog so that that can be built at some point later")
Best first. Not urgent and not in place of the [slow phones plan](SLOW-PHONES-PLAN.md), which comes first. [Where each one comes from](../research/ADAM-VAULT-2026-12-30.md#speed-and-slow-phones-the-34-performance-notes-read-the-same-night).

| # | What | Why, and what we know | How to do it, and how to know it worked |
|---|---|---|---|
| K1 | **Fewer see-through layers near the camera** (puffs, smoke, trails), low mode only | A phone paints the same spot again for each layer. Of 443 slow-phone matches under 45 frames, the graphics chip alone was too slow in 163 | Pictures side by side and Alan's yes first. Then half the slow phones get fewer layers, half stay as today; compare the graphics time in the match records. Alan's PC can't show the difference |
| K2 | **Write down each phone's memory** | The match record holds frame times but no memory, so nobody can say whether cheap phones run out of it | One more number in the match record (`Stats:GetTotalMemoryUsageMb`). It finds a problem, it speeds nothing up |
| K3 | **Check that other players' Popper shots show** (maybe a bug) | 14 leads go out five to a message (`CombatService`, `flush`); Roblox throws away messages over 1,000 bytes on that channel; five leads come to about 980 to 1,090. Worked out, **not measured**. Hits and damage are safe | Fire the Popper in Studio Play and look for the too-big warning in the Output. If it comes: four or three to a message, then look from a second player's side |
| K4 | **Weigh what everybody downloads before the game starts** | Roblox sends all of ReplicatedStorage first: 3,970 pieces, about 2,900 of them skin looks | Studio's "Print Join Size Breakdown" first. Only if it is much: send a skin when it is needed, and check that no skin shows up late |
| K5 | **Phones that get hot** | 27 phones, 9 to 15 minutes into a visit, needed about 10% longer a frame than in their first match. Too few to be sure | Read the records again once more people stay that long; build nothing before that |

## After the launch (Alan, 2026-12-20)
- **The daily look at players' feedback:** a scheduled job each morning, and delete on the Roblox key for the data store `BugReports` only ([plan](BUG-REPORT-PLAN.md)).
- **Bigger words on the emote cards on small phones:** the two boards repainted wider, one picture and one upload ([why](BETA-ROADMAP.md)).
