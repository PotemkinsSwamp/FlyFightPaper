# Steam: playing online (how it would work)

2026-12-20. **Steps 1 to 5 are built and tested: rooms, squads of four, a bad line, saves in our own bank. Alan flew it at 80 ms: "yes it still feels like our game". The rest waits for his go, step by step**
([his answers](../decisions/2026-12-19-steam-online-play-squads-and-voice.md)). No money is spent. Renting servers stays where he put it, [at launch](STEAM-PLAN.md#4-real-servers).

## In short
- **The hard part is already there.** Our Steam game runs as two separate halves, a server and a player, that only send each other packed
  messages. When you play alone both still sit inside one program on your PC. For a room the server half runs by itself and players connect to it over a
  real line: that works since 2026-12-19, on one PC.
- **It can all be written and tested on this PC for $0**, with several copies of the game open and a made-up bad connection.
- **Only the last bits wait for money:** real Steam names and invites (Valve's $100), and rented machines (launch).

## What the player gets
1. **You press Play and you are in a room with people.** Beginners land with beginners, as on Roblox
   ([the rule](../decisions/2026-12-03-beginners-rooms-and-friends-first.md)). Bots fill only the empty seats, and one leaves when a person comes in.
2. **No server, no problem.** If ours is full or can't be reached, the match starts at once on your own PC against bots, and one line says so.
   Lessons and the Range always run on your own PC.
3. **If your connection drops**, your plane flies on for a moment, then a bot takes the seat. You get it back, with your points, if you return to the same match (new: Roblox doesn't do this).
4. **Your name** is your Steam name, over your plane and in the standings.

## Squads
**Built 2026-12-20**, with [the one-sheet picture he picked](../decisions/2026-12-20-steam-squad-on-one-sheet.md).
The Roblox invites are gone from the Steam game, and Alan asked for "a squad or party system ... I don't know, something":

1. **On the main menu**, where the old invite note hung, is a sheet with four school photos: yours and three empty ones. Click an empty one and your friends list
   opens. The friend gets a note in their game, "Pilot wants you in their squad", with Yes and No. Until they answer, their place says "Asked...".
   A yes, and their student's photo appears, with their name and level.
2. **Ready, then Play.** The one who started the squad is its leader (a gold star). For the others the Play button says Ready, and a green tick shows on their
   photo. The leader's Play takes everyone who is ready into the same room at once. Somebody still in the hangar isn't pulled out of it: they press Join when they are done
   and come into the same room. Between rounds nobody is split up. Leaving is a click on your own photo; if the leader leaves, the next one gets the star.
3. **Same team** in Team Deathmatch and Airspace Control. In Free for All you are against each other, like everyone.
4. **Friends come before levels**, as on Roblox: a beginner in a squad goes where the squad goes.
5. **A short code** does the same job without the friends list ("join with code"), for someone you only know from Discord. It is also how I test squads
   before we have a Steam account.
6. **The +10% Paper** for flying with a friend comes back, for squad members in your room.
7. **In a match your squad is green** ([decision](../decisions/2026-12-20-steam-squad-mates-are-green.md)): outline, name and a star, an arrow at the screen's edge with how far away
   each one is, and the star on the scoreboard. Under the Menu strip hangs a small slip for each: photo, name, health. Not in Free for All.
8. **Talking:** your squad hears you, also between rounds ([voice](#voice)).

**How it is kept:** the teller, the program that watches over saves at home, also knows every squad and every room. A player's game only says what it wants ("invite Max", "ready"); who is in which
squad, what level somebody has and which room they get is decided there. Nobody can guess a code (five wrong ones a minute, then it waits), and an invite is over after two minutes.

**Where Play takes you:** into the fullest room that has seats for all of you, beginners among themselves. With somebody in the squad who is no beginner, all go to the others' rooms. Going there
takes about a second and a half in the same window. Whoever outgrows the beginners' rooms moves on after the round by itself, unless they fly with a squad. If a room dies you are back in the menu, still in your
squad, with what you earned.

**Until there is a Steam account** your friends are the people you have flown with, and the code works with anybody. Steam's own list takes that place then.

## Voice
Alan: "There should be voice at launch", with the ideas Roblox didn't allow. **He said yes to how it works on 2026-12-20**
([decision](../decisions/2026-12-20-steam-voice-agreed-audio-page-friends-page.md)).

- **Who hears whom** is the table he made for Roblox ([piece 1](PLAYER-INTERACTION-PLAN.md#1-voice-who-hears-whom)): your team in a team round, everyone in Free for All and in the break,
  and for 5 seconds after a fold the two of you hear each other. Those rules are written and tested; only the sound itself was Roblox's.
- **New: last words.** The winner also hears the last seconds *before* the fold, the shout as it happens. Roblox can't play back a microphone, so it was dropped there. Here
  each player's game keeps only the last 5 seconds, in memory, and they are never saved.
- **The game asks once** whether enemies may hear you, and how you want to talk: push to talk or an open microphone. Mute is one click, and reporting somebody must be as easy, before strangers play.
- **An Audio page in Settings:** which microphone, which headset, push to talk (with its key) or open, a button that tests the microphone and shows its level, how loud it is, its sensitivity,
  how loud the others are.
- **A Friends page** goes with it: add people you meet in matches, talk to them. In words first, then a picture.
- **Text chat** comes last, if at all; he finds it "not really necessary".
- **How it is built:** your PC's microphone, squeezed small, over the same line as everything else. At release
  [Steam's own voice](https://partner.steamgames.com/doc/api/ISteamUser) can do the squeezing. I test it with sound files in place of microphones; two real voices need two people.
- **Built so far (2026-12-20):** the sound goes from player to player through the room, by the game's own rules plus the squad's; last words and the open microphone after a fold; push to talk on V (Settings > Controls > Keys); Settings > Audio > Voice (how to talk, microphone, voice output, mic volume, sensitivity, others' volume, a test with a level bar, Enemies hear me); the first time in a room the game asks how you want to talk, and until then the microphone stays shut. Voice output moves only the voices to the headset you pick (our own small Windows part); the game's sounds stay where Windows plays them, since Unity can't be told another device. Who is talking shows as a crayon microphone beside their name ([Alan's design](../decisions/2026-12-20-steam-talking-sign-squad-marks-by-side.md)). Mute and Mute all are on the scoreboard (from Roblox); Report is on a player's profile ([Alan's design](../decisions/2026-12-20-steam-report-a-player.md)). Not yet: squad voice at home before a room (with Steam's own networking), two real voices by ear.

## Saving
**Built 2026-12-20.** A save in a file on your PC can be opened by a cheater, who writes "level 50". So online it lives with us. Two small programs do it:

- **The bank** keeps every player's save under their number, in one database, and does nothing else. Only our own servers may talk to it. It says "saved" only
  when the disk has it, keeps the last ten versions of every save, and makes a checked copy of everything once a day (the last 14 stay).
- **The teller** is for whoever plays at home: the menu, the hangar, the lessons, matches against bots. Those run on the player's own PC, which nobody can trust. So that PC
  only *asks* ("open this chest", "I earned so much"), and the teller, our game's own code on our own machine, checks the price, throws the dice and writes it down. In a room our server does that itself.

What that means for a player:
- **The game's own saving code stays**, with its lock: a save is open in one place at a time. Log in twice and the older one is sent out, and the save goes along.
- **If a server of ours dies**, what was bought, opened, won or finished is safe within a second, points within ten seconds. At home not even those are lost: the game tells the teller again.
  You can be back in your save within about 20 seconds (40 and more on Roblox).
- **If ours can't be reached when you start**, you play on a copy of your last progress. A line says so, and that what you earn won't count. When ours answers, it changes over by itself.
- **Matches against bots at home count, with a limit:** about 650 points a minute, and one finished match every two and a half minutes. A good player makes about 150 a minute (only the test pilot, who never misses,
  makes 1,000), so nobody honest should ever meet it. A cheater who sends a billion points gets one match's worth, and could level about four times as fast as a good player.
- **Stamps, bought things and the Flight Pass's paid side can't be asked for from home at all**, only bought in the shop, which the teller runs.

Update 1's test buttons (straight to the top level, the paid Flight Pass for nothing) are shut wherever real saves are. The pass opens again when it has its price in dollars.

## Cheating
Alan, 2026-12-20: "On Roblox, it's easy because Roblox has a built-in anti-cheat ... But on this, I mean, what do we do?" ([decision](../decisions/2026-12-20-steam-cheating-before-release.md)).
On Roblox two things work together: Roblox's program on the player's PC, which keeps cheat programs out, and our own server, which checks everything. Only the first one is gone.

**What a changed game can't do, because our machines decide:** fake a hit, fire faster, fly too fast, jump through the room, give itself Stamps, levels or things.
**What it still can:** aim by machine, and show planes behind walls, since every player's PC is told where everyone is.

Nothing can fully stop somebody from taking a game apart that runs on their own PC; with an AI it goes faster. So the rule is: **act as if cheaters have read all our code.**
Secrets (the bank's key, everybody's saves) never leave our machines. On top of that, before strangers play:

1. **Our own house.** Today our scripts lie in the game's folder as plain text, and the game still takes my test commands, which can start a pilot that flies and aims by itself. For release: the
   test commands come out, the scripts are turned into machine instructions and locked, the Unity part becomes machine code, the teller's and the bank's own code is left out of what players get, and the game checks at its
   start that nothing was changed. That is slow to get through, not impossible.
2. **An anti-cheat program on the player's PC:** Easy Anti-Cheat. Epic owns it and gives the basic version away [without fees or a limit on players](https://onlineservices.epicgames.com/llms.txt); it works with Unity and on Steam,
   and has nothing to do with Epic's engine or store. It needs an Epic developer account (Alan's hands).
3. **Report and ban.** One click to report somebody. Steam [enforces our bans and shows them on the player's profile](https://partner.steamgames.com/doc/features/anticheat?l=english), but
   [finding the cheater is up to us](https://partner.steamgames.com/doc/features/anticheat/vac_integration?language=english). A person looks at every case first: for Alan a wrong ban is worse than the cheat
   ([2026-12-07](../decisions/2026-12-07-cheaters-measure-first.md)). Our server notes how players aim, to help with that; the first try at it on Roblox could not tell perfect aim from good aim.

Known weak spot: the game is free, so somebody banned can come back with a new account.

## What I measured (2026-12-19, this PC)
| Question | Before | Now |
|---|---|---|
| How much is sent to one player during a match | 110 to 140 KB a second | About 30 KB, plus some 3 KB of addresses on the envelopes. The aim was under 30 |
| How much is sent when you join | 12 MB, the whole room; 2.2 MB squeezed | About a quarter MB: only what differs from the room on your disk. The room appears within a second even at 150 ms (aim: 2) |
| How the others move on a bad line | Not possible yet | At 80 and 150 ms with 2 messages in 100 lost: no stops, almost no jumps |
| Do your shots still count on a bad line | Not possible yet | 80% of the test pilot's shots hit on a clean line, 70 to 77% at 80 and 150 ms |
| How hard the server works | 4 to 5 of the 16.7 thousandths of a second there are | About 5 for a full room of 12 planes, with 1 or 6 robot players and bots for the rest (step 7, 2026-12-20, up to 8 rooms at once on this PC): **0.35 to 0.4 of one processor core a room**, about **1.25 GB of memory** a room, about 22 KB a second sent to each player. On a slower rented processor that is about 2 rooms a core, as the cost plan assumed. Memory is the other limit: 8 to 12 rooms need a machine with 32 GB |
| When somebody joins | - | The server stands still for about a tenth of a second. The others glide through it |

## How it is tested without servers or money
- **One server program without a window, and several copies of the game**, all hidden on this PC. Three full copies at once is the most this PC takes today,
  so the rest of a crowd are small copies that fly but draw nothing.
- **A made-up bad line:** 40, 80 and 150 thousandths of a second of delay, and two messages in a hundred lost.
- **Nasty tests:** pull the plug in the middle of a match, join in the last ten seconds, log in twice, kill the server while it saves.
- **You fly it yourself** with the delay switched on. That is your gate: does it still feel like our game from 80 away?
- **Not possible on one PC:** real Steam invites (one Steam account a PC), and lines from other parts of the world.

## The steps
| Step | Done when | My guess |
|---|---|---|
| **1. Two programs.** The server half runs on its own, the game connects to it over a real line | A whole match through the line, and every test we have today still passes | **Done 2026-12-19** |
| **2. More people.** Joining late, leaving, dropping out, bots giving up their seats | Three copies and nine bots play a match to the end and into the next | **Done 2026-12-19** |
| **3. Bad internet.** Squeezing, delay, lost messages, one clock for all | The numbers above are met. ★ **You fly it at 80 and say yes** | **Done 2026-12-19**, his yes the same night |
| **4. The bank.** Saves, purchases, the limit for matches at home | Every nasty test above, and no save is ever lost | **Done 2026-12-20** |
| **5. Rooms and squads of 4.** Finding a room, beginners' rooms, squads with a code | ★ **You OK the picture first.** Then a squad of three stays together for three matches | **Done 2026-12-20** |
| **6. Voice.** Who hears whom, last words, mute, report, the settings | His yes to how it works: given 2026-12-20. The right copies hear the right sound file, and nobody else; a microphone can be picked and tested | **Done 2026-12-20**, with mute and report |
| **6b. Friends page.** Add people from a match, see who is on, invite, talk | **Done 2026-12-20**, as drawn: a friend code each, requests with a count on the menu's purple Friends strip, who is on and where, Recently played (filled from the rooms), Join a friend's match, Invite to the squad. Tested with two and three copies on this PC | after voice |
| **7. A crowd of robots** | We know how many rooms a machine holds, and so the real bill | **Done 2026-12-20** (`tests/play/load.ps1` in the game's repo): the numbers are in the server row above. Still to try on the rented machine itself, which runs Linux |
| **8. [Cheating](#cheating), before release.** Locked code without test commands, Easy Anti-Cheat, report and ban | The players' version refuses test commands and changed files; a cheat program is kept out; a report reaches us and a ban holds | **First part done 2026-12-20:** the players' copy takes no test commands and refuses to start when its scripts, town layout or engine files were changed (`tests/play/players.ps1` in the game's repo). The big picture and shape folders are left to Steam's file check and Easy Anti-Cheat. Report is built (step 6). The rest needs the Steam and Epic accounts |

**Steps 1 to 5 took three evenings, not the 5 to 9 days I guessed.** So the rest is probably quicker than it says too. Each step leaves
the game playable, and playing alone against bots keeps working the whole time.

## What we build on
- **The line: Unity's own network piece** (Unity Transport). It comes with the Unity we have, so there is nothing to download, and it can fake a
  [bad connection](https://docs.unity3d.com/Packages/com.unity.transport@6.6/manual/pipelines-usage.html) for testing. This replaces Fish-Net in the older plan: that add-on
  is for games that still need their two halves written, and ours are.
- **At release the same messages go over [Steam's own network](https://partner.steamgames.com/doc/features/multiplayer/steamdatagramrelay).** It hides players' and servers'
  addresses, so nobody can be attacked, and it only works for games on Steam. I keep the line behind one small file, so swapping it is one change.
- **Finding a room: our own rules.** The list of open rooms is in the bank; every room says there every two seconds who is in it, and one that falls silent is left out. Epic's
  [free matchmaker](https://onlineservices.epicgames.com/licensing) stays a spare for the day Epic's store or consoles join.
- **Who you are:** [Steam's signed ticket](https://partner.steamgames.com/doc/features/auth), checked by the bank, so nobody can pretend to be you. Until the Steam account exists, a test name.

## What waits, and for what
| Waits for | What |
|---|---|
| An Epic developer account (your hands) | Easy Anti-Cheat |
| The Steam account ($100, your hands) | Proof of who a player is (until then a number is believed), real names, the friends list, invites, achievements, real purchases |
| Launch | A rented machine, its daily backup, the crowd weekend |
| A Linux version of the server | Rented machines mostly run Linux, not Windows. Our script runner needs a Linux version and Unity an extra free piece. Both are downloads, so your go then |

## What can go wrong
- **The feel.** You fly on your own PC, so your plane answers at once. What changes is everyone else: they are drawn a little late, as on Roblox today. Step 3 is early on
  purpose, so we find out before the rest is built. (Built: the others are drawn where they are by now, worked out from their speed and turn, not where they were.)
- **Cheating.** [What we do about it](#cheating), step 8.
- **Beta changes coming over later.** The online work sits under the game, in the layer that stands in for Roblox, so the newer beta can be laid on top afterwards.
  The places where the two could meet are few: rooms, saves and the friends' bonus.

## Decisions for Alan
All four answered 2026-12-19: start steps 1 to 3 now; squads of 4; matches at home against bots count, with the limit; voice at launch
([decision](../decisions/2026-12-19-steam-online-play-squads-and-voice.md)).

## Related
[Steam plan](STEAM-PLAN.md) · [What Roblox gave us and Steam doesn't](STEAM-ROBLOX-GAPS.md) · [Change-once list](STEAM-CHANGE-ONCE.md) ·
[Invites go](../decisions/2026-12-18-steam-no-invites.md)
