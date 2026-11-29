# Release analysis (2026-11-29)

What Fly Fight Paper has and lacks for hooking players, set beside **Wings Fight [BOSS]**, the plane-fighting game
Alan named, with **Tiny Skies** as a second check. It's for Alan to pick what to build next. Nothing here gets built
before he picks. Back to [HOME](../HOME.md).

**Alan's picks (2026-11-29):** ranks, friends and reminders get built; the boss, Most Wanted and power-ups go to the
backlog ([release picks](../decisions/2026-11-29-release-picks.md)).

**How it was made, and its limits.** Neither game was played, because that needs control of the desktop. Their facts
come from their Roblox pages, their live event listing and Roblox's public numbers, read on 2026-11-29. Anything about
how Wings Fight plays beyond its own words is a guess, and says "probably". Our facts come from our docs and code. The
reasons lean on the [player psychology research](PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md) (codes P1 to P20). None of
that research was tested on Roblox. Alan then recorded one visit to Wings Fight; what it showed is on the
[teardown](WINGS-FIGHT-TEARDOWN-2026-11-29.md) page and replaces the guesses here.

## The short answer
- **On rewards we are about level, not ahead** (corrected after Alan's recording; see the
  [teardown](WINGS-FIGHT-TEARDOWN-2026-11-29.md)). Inside the game they have a 7-day calendar ending in a plane,
  play-time gifts ending in a jet, a 100-level season pass with a paid row, earned crates with their odds shown, and
  ranks. We have missions, gifting, building your own plane and the winners' stand, which they don't.
- **We're behind in five places.** We have no store page yet, so nobody can find us. We have no big shared moment
  like their boss. Other players can't see you getting stronger. There's nothing to bring friends in. And there's no
  habit of shipping something new every week or two.
- **Most of Wings Fight's 3.6 million visits came before its boss went live on 28 November.** So the boss didn't draw
  the crowd. The simple core did (jump in, fight, buy better planes), together with a page that says exactly that.

## What was found
### Wings Fight [BOSS]
- **Who and when:** made by a Roblox group called Clickingg. Out since 4 November 2026 (25 days), updated
  28 November. The group's only other game has 700 visits, so this is their first hit, not a tested formula.
- **Numbers:** 3,580,926 visits and about 5,400 playing at once. 24,340 favourites. 93% thumbs up (38,615 up, 2,897
  down). 10 players a server. Listed as Action > Battlegrounds & Fighting.
- **Its pitch, in its own words:** "arcade combat flight game with over 30+ unique airplanes", "Buy better airplanes
  and become strongest fighter!", "Collect repairs and special abilities mid air!". Also free gifts, new camos (plane
  paint) and crates (random prize boxes).
- **Its live event (28 November to 5 December, listed in Roblox's Events):** a Flying Fortress boss roams the map and
  attacks every 30 minutes. Players team up to take it down, and the top 5 get rewards nobody else can get. The same
  update added new skins and a "Most Wanted" bounty that marks the strongest players as targets.
- **Its group** has 153,832 members after 25 days. Games often give a reward for joining their group (a guess for
  this one), and group members see the game's news on Roblox.
- **What it sells:** no game passes. Its one-time buys inside the game aren't shown publicly. It has no badges.
- **Cheaters:** a cheat video (auto-aim, auto-shoot, planes seen through walls) is already on YouTube. Cheaters come
  with popularity.

### Tiny Skies (second check)
- Out since 17 October 2026. 16,046,999 visits in 43 days, about 2,750 playing, 48,397 favourites. 15 players a
  server, same genre.
- Its pitch: "Fly 55 aircraft in fast air combat", "Dogfight players and AI". Teams sink carriers and bomb bases. A
  few planes are free and the best ones (F-22, F-35) are earned.

**What both tell us:** plane fighting is hot on Roblox right now. That's two new games in six weeks with millions of
visits each. Both lead with how many planes you can collect (30+, 55). Both mix AI pilots with players, as we do.

## Side by side
| | Wings Fight (its page) | Fly Fight Paper (today) |
|---|---|---|
| First minutes | Probably straight into the sky ("arcade") | The classroom loads, then "Want a quick tutorial?": lessons in a private room, or the menu and then Play into a running 8-minute round with bots. Nobody has ever timed join to first shot. |
| In the fight | Shoot, and grab repairs and power-ups in the air | Six weapons, fans, speed bolts, fly-throughs and roof targets. Land at your desk to repair. |
| Getting stronger | 30+ planes, each "better" | 24 parts, 6 weapons and 3 boosters, each a trade-off, unlocked by level and Paper. The first new part comes after about 2 good matches. Other pilots never see your level. |
| A big shared moment | A boss every 30 minutes, top 5 rewarded | The winners' stand with its emotes, every 8 minutes |
| A target in the match | The "Most Wanted" bounty | Revenge, streak and first-fold bonuses |
| Come back tomorrow | Free gifts, and a new event within weeks | Daily gift row (chests on days 7, 14, 21, 28), daily and weekly missions, the 2-hour treasure map |
| Random prizes | Crates | Skin and Trail chests with their odds shown, and the Pick one! wheel |
| Show off | Camos | 23 skins in four rarities, 18 trails, the winners' stand and its emotes, report card grades |
| Friends | A group of 153,832 | Gift a friend. No invite button, no group. |
| Something new | A big update 24 days after launch, with "[BOSS]" in the title | Not public yet. No update plan. |
| Its page on Roblox | A tag in the title, emoji, a video, 3 pictures, the event listing | Nothing made yet: no icon, pictures, video or page words |
| Counting players | Can't be seen | Nothing is counted inside the game yet |

## The gaps, ranked by how much they would hook players
Every one of these is a new mechanic or a new number, so each gets a how-it-works note for Alan's OK before any code.
None of the "we'd know by" numbers are counted today: counting comes first (see the next section).

1. **A classroom boss on a timer.** Every so often something huge flies through the room, such as a giant paper
   airship or the teacher's remote-control plane (the art is Alan's call). Everyone fights it together, and the top 5
   by damage get a chest. *Why:* a real timer with the prize in sight pulls players in (P5, medium). Top 5 of the 12
   in your own match is status people feel (P17, medium). A big win is the kind of moment people share (P19, medium).
   A beginner can still help and share the win. It's Wings Fight's headline, run as a week-long Roblox event.
   *Builds on:* our rounds and modes. *Work:* big: a new model, how it flies and attacks, damage shares, rewards and
   tests. It also has to fit our rounds, either as a fourth mode to vote for or as a surprise in the middle of a
   round (Alan's call). *We'd know by:* players who stay until the next boss.
2. **Ranks you can see.** This was Alan's idea on 25 November ("ranks instead of levels"). Levels become ranks, from
   cadet to ace in our own style. Your rank shows on your name tag in the match, in the kill feed and on the stand.
   There's a rank-up moment, and the report card shows the next rank. This is our answer to "buy better planes,
   become strongest": growth others can see, without selling power. *Why:* status counts most among the people around
   you (P17, medium). People speed up as a goal gets close (P10, medium). Titles work as status but are unproven as
   habit builders (P20, weak). *Builds on:* levels, and the prestige star already planned. *Work:* medium: rank
   pictures, the name tag mark and the rank-up moment. The XP numbers stay. *We'd know by:* matches per player per
   day.
3. **Bring friends.** Roblox's own invite window, behind one button on the main menu and at the desk. A small bonus
   for flying in the same match as a friend. A Roblox group with a reward for joining. *Why:* "your friends fly this"
   pulls harder than "everyone does" (P18, strong), and every invite is a new player we didn't have to find.
   *Builds on:* gift a friend. *Work:* small for the button and the bonus. The group is Alan's to create, since it's
   his account. *We'd know by:* invites sent, and players who came from one.
4. **"Most Wanted": a bounty on the leader.** The match leader (or a pilot on a long streak) wears a WANTED tag
   everyone can see, and folding them pays extra. *Why:* everyone gets a target, the leader gets a thrill, and a
   lopsided match turns into a chase. There's no study on bounties, so this is opinion, backed only by Wings Fight
   just adding one. Being Wanted is local status (P17). *Builds on:* the revenge and streak bonuses. *Work:* small to
   medium: the tag, a bonus number, a kill-feed line, and bots that chase it without piling onto one human. *We'd
   know by:* how many players leave a match early.
5. **Power-ups in the air.** A few new pickups in the town next to the speed bolts, such as a short shield or a burst
   of extra fire. No repairs: repairing at your desk is one of the game's locked rules. *Why:* small surprises in the
   fight. Random prizes excite in the moment (P1, medium), but that they bring players back is unproven. The vision
   already lists pickups as an idea waiting for design. *Builds on:* the speed bolts. *Work:* medium, and every pickup
   has to pass the bots balance test. *We'd know by:* pickups grabbed, and early leavers.
6. **Come-back reminders.** Roblox's opt-in notes to players' phones, such as "Your treasure chest is ready" or "Your
   gift streak ends tonight". *Why:* it's the only reminder Roblox allows: opt-in, one a day, ages 13 and up only
   (P13). *Builds on:* the treasure map and the daily gift. *Work:* small to medium, plus a key with permission to
   send notes (Alan's account). *We'd know by:* next-day return of players who opted in.

## Before release, whatever gets picked
These aren't hooks, but without them nobody ever sees the hooks. Roblox first shows a new game to a few people, and
shows it to more only if they click, stay and come back. That's how Roblox's creator guides describe its
recommendations (not re-checked today).
- **The game's page:** an icon, 3 to 5 pictures, a short video, and a title and first line that promise the fun
  ("paper plane dogfights in a giant classroom"). Include the counts: 23 skins, 18 trails, 24 parts, 6 weapons. Both
  rivals lead with their count. Codex can draw the pictures. The video needs a Play recording (Alan's go).
- **Count the first minutes.** Roblox has its own step counter that shows where new players quit: joining, the
  tutorial yes or no, first take-off, first fold, end of the first match. Players see no change. Without it, every
  choice after release is a guess. *Work:* small.
- **Time the first minutes:** from joining to the first shot, on a phone. It has never been measured. If it's long,
  the fix is Alan's call, because it changes what new players see.
- **Cheaters:** our server already checks flying and hits (the October audit). Auto-aim can't be fully blocked in any
  game, so plan a way to remove obvious cheaters after release.
- **An update rhythm:** something small and new every week or two (a skin, an emote, a mode). Name it in the title
  ("[NEW SKINS]") and list it as a Roblox event, which players can follow. New weeks are when people are readiest to
  come back (P14, medium). We already make skins, trails and emotes, so this is a habit, not a feature.

## Not worth copying
- **Selling better planes for Robux.** Both rivals sell "better planes". Ours is skill plus trade-offs, which the
  vision locks, and pay-to-win is the most complained-about part of plane games ([unlock pacing](UNLOCK-PACING-2026-11-08.md)).
  Ranks give the feeling of growth without it.
- **Repairs in the air.** They would undo the desk landings.

## Sources
Roblox public pages and numbers, read 2026-11-29 (games, votes, favourites, badges, events, group):
[Wings Fight](https://www.roblox.com/games/88661816960259), [Tiny Skies](https://www.roblox.com/games/111410533261470),
[Wings of Glory](https://www.roblox.com/games/338574920) (227 playing, for scale). Searches found no guides for Wings
Fight yet (too new). Cheat video: [YouTube](https://www.youtube.com/watch?v=XtUQVIsnADU) (title only, not opened).
Tracker lead for the shortlist: [RoWatcher](https://rowatcher.com/games/10288898033).
