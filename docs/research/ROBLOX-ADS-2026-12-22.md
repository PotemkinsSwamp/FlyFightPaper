# Roblox ads, the description and a gameplay video (2026-12-22)

**Status:** researched for the launch. **Alan the same day:** the new description is picked; Street Race stays the page's video for now,
and he records footage on 2026-12-23 for a plain one. The ad is his to pay for and start.
Roblox's own pages were read today (last changed 2026-12-18). Developers' reports are single stories, marked as such.

## What changed since our 2026-12-14 notes
- The goals are now **All plays**, **Only longer plays** (new, 2026-12-16, mostly players over 18), **Earnings** and **Roblox Kids and Select**.
  Only the last is built for our first need: the 100 highly engaged players that open the game to under-16s. Roblox says "Only longer
  plays" doesn't count toward them. ([Ads Manager](https://create.roblox.com/docs/production/promotion/ads-manager))
- The Kids and Select goal takes no targeting (no age, country or device), and **stops by itself at the 100**.
  ([Ads API](https://create.roblox.com/docs/cloud/guides/advertising))
- An ad for a **private game is rejected**. So: public first, then the ad. (same page)
- Up to 25 pictures a campaign, shown evenly; each can be switched off later. Review within 24 hours; the first 24 hours after that are "learning".
- Players from ads don't count for or against our place on Home. ([announcement](https://devforum.roblox.com/t/beta-new-ad-goal-for-longer-play-sessions-playtest-with-real-players/5035700))
- Gameplay videos now **play by themselves on Home** (hover on a PC, a pause in scrolling on a phone): up to 39% more playtime from Home in
  Roblox's tests. ([Home, update of 2026-07-29](https://devforum.roblox.com/t/how-we-are-improving-home-this-year/4502571)) An ad can show the page's video instead of its
  picture, if Roblox offers that to the account (Ads API page).
- Since 2026-12-15 a small share of phone players see a video ad, skippable after 5 seconds, while a free game loads; games can't opt out.
  ([announcement](https://devforum.roblox.com/t/pre-roll-ads-a-new-way-to-earn-on-roblox/5032249)) Not checked: what it does to a beginner whose move to another server starts behind it.

## What 100 engaged players may cost: nobody knows, and stories differ about 40 times
| Developer's story | Spent | Counted players | Each |
|---|---|---|---|
| [NoobsterStudio](https://devforum.roblox.com/t/stuck-at-5-out-of-250-highly-engaged-players-has-anyone-actually-passed-this/4929776) | about 85 credits in 5 days, 16 a day | 250 | about $0.35 |
| [Fe_ct](https://devforum.roblox.com/t/highly-engaged-player-threshold-drops-to-250/4820164?page=7) | about $40 (worked back from "$500 for 250") | 20 | about $2 |
| [Chipato](https://devforum.roblox.com/t/stuck-at-5-out-of-250-highly-engaged-players-has-anyone-actually-passed-this/4929776), a game made for young kids | about $40, 823 players | 3 | about $13 |
| [wravager](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524?page=2) | $1,300, 30,000 plays | under 250 | over $5 |

So the 100 could cost about $35 or far more than our $100. A player counts only after enough time in our game (Roblox doesn't say how much),
so the first minutes decide the price. That is why the plan checks on day 3.

## What $16 a day buys
Roblox shows the ad, charges as it goes and stops for the day at $16. From what developers report for this goal: about $1 for 1,000 views
([Fe_ct](https://devforum.roblox.com/t/highly-engaged-player-threshold-drops-to-250/4820164?page=7)) and 3 to 8 cents a play (three campaigns of $48 to $60 brought 624 to 1,961 plays; collected by an outside guide,
not checked by us). So a day is roughly **16,000 views and 200 to 500 plays**; six days about 100,000 views and 1,200 to 3,200 plays. Views are not
people: one person can see it more than once. Why 16: developers say it is the amount Roblox itself suggests ([1](https://devforum.roblox.com/t/highly-engaged-player-threshold-drops-to-250/4820164?page=2)), and
the ads learn who taps and stays, so several small days beat one big one. The least is $5 a day.

## The ad: one campaign
| Screen | Pick |
|---|---|
| Account | [create.roblox.com/advertise](https://create.roblox.com/advertise), Start creating; time zone Eastern; add a card (a $1 hold, given back; the first $5 is charged up front and used) |
| Experience | our game; name `Launch 16+ A`; leave Advanced options alone |
| Goal | **Roblox Kids and Select**. Not offered? **All plays**, All Players, no targeting |
| Audience | All Players |
| Budget | **Daily, $16** (developers report it is Roblox's own suggestion) |
| Length | start now, **6 days**: $96 at most |
| Pictures | all five page pictures |

**When to look, what to do.** The count: Creator Hub > our game > Publish Settings > Manage Audience (every hour). The rest: Manage Ads.
1. **First day after it starts:** change nothing; plays can take 48 hours to show.
2. **Day 3 (about $48 spent):** 30 or more counted: let it run. 10 to 29: let it run, and expect to need more than $100. **Under 10: pause it**
   and fix the first minutes, from our own match records. More money doesn't fix a game people leave.
3. **Day 3, pictures:** switch off one only if its clicks per view are under half the best one's.
4. **At 100:** it stops by itself. What is left goes to a new **All plays** campaign, all ages.

Why not the others: All plays is cheapest a play but sends anyone; Only longer plays doesn't count toward the 100; Earnings is for games that already
earn. Two campaigns would halve a small budget and teach us less.

## The first day's numbers (read from Ads Manager 2026-12-23, about 01:00; $12.46 spent)
Alan: "our CTR ... was only 2%. That seems so low." CTR is clicks for every 100 times the ad is shown.

| Picture | Shown | Clicks | Rate |
|---|---:|---:|---:|
| Street chase | 26,635 | 557 | 2.1% |
| The giant reaches in | 1,204 | 22 | 1.8% |
| Got one | 416 | 4 | 1% |
| Winners | 328 | 2 | 0.6% |
| Look up | 272 | 0 | 0% |

- **2% is ordinary.** An outside ad company puts normal at 1 to 2% and strong at 3% and up ([1](https://bloxg.com/guides/roblox-ads-guide), [2](https://bloxg.com/statistics/roblox-advertising-benchmarks)); it sells ads, and Roblox publishes no figure.
- **Roblox put about 19 of every 20 showings on Street chase.** The last three were shown too little to judge. So the campaign tests one picture, not five.
- **The larger leak is after the click: 575 clicks, about 150 plays, 1 in 4.** Plays can show up to 48 hours late, so read it again on 2026-12-25. What a clicker meets on our page: 4 likes to 3 dislikes, no video ("Gameplay video not found" in Ads
  Manager), and "Got one" first, not the picture they clicked. That these are the cause is an opinion.

**What the pictures lack (opinion, from the [tile counts](STORE-TILE-RESEARCH-2026-12-15.md)):** all five show the same red and blue starter plane, and none shows what is most surprising here: the Shark Jet, the Dragon, the UFO. The best one is a chase, seen from
the hunted plane's side. Ideas to draw, each true to the game: **1. the Shark Jet, jaws open, right behind a small paper plane** in the same street (will it get away?); **2. the Dragon over the desks,** a tiny paper plane in front of it; **3. from behind your own plane** as the
one ahead tears apart. Roblox's picture rules forbid guns pointed at the viewer, crosshairs, and weapons in or near schools: planes and school supplies only.

**Beside 33 tiles that were on the charts that night (looked at by Claude, 2026-12-23, 01:05; opinion):**
- **Most show one person or thing facing something bigger or stranger:** a figure in a doorway, a giant snow creature, a spider in the headlights. You want to know what happens next. Ours show a scene, not a question.
- **They have a dark or strongly coloured ground with one bright thing on it.** Four of ours are pale beige with small objects all over.
- **Ours look made for small children,** all toy blocks and pastel, while only people of 16 and over can see the game now.
- **The plane games around us are mostly a grey jet in the sky.** A shark or a dragon hunting a paper plane is something none of them has.

So the new pictures: one big threat, one tiny paper plane, low sun and deep shadow, no words. Briefs and drawings: `.planning/store-page/ctr/`.

**Drawn the same night, then dropped by Alan: new players don't meet these skins** ([decision](../decisions/2026-12-23-pictures-show-the-first-match.md)); the redraw is in `.planning/store-page/first-match/`: [the shark right behind you](../../.planning/store-page/ctr/1-shark-chase.png), [the dragon round the corner](../../.planning/store-page/ctr/2-dragon-ahead.png), [that was my plane](../../.planning/store-page/ctr/3-oh-no.png); [at real tile size](../../.planning/store-page/ctr/tile-size-today-and-new.jpg).
A fourth (one plane against three) was too dark to read small and is dropped. **Not like the game in two ways, his call:** the shark and the dragon are drawn several times the small plane's size (in the game they are about the same), and the light is a sunset (the room is always in daylight).

**A new icon (Alan, same night: "I think the icon is also boring"):** three with the shark were dropped for the same reason; new ones come with the redraw.
The ad shows the picture and not the icon, so a new icon helps search and lists, not the ad's own click rate.

**Adding pictures to a running ad** ([Roblox's guide](https://create.roblox.com/docs/production/promotion/ads-manager), read 2026-12-23): allowed while it runs, up to 25, each can be switched on or off;
the check takes 24 to 48 hours. The guide says pictures are shown evenly, but on our first day one of five got 19 of 20 views.

**The ad changed on 2026-12-23, about 01:35** ([what and why](../decisions/2026-12-23-pictures-show-the-first-match.md)): in it now are Street chase, the giant reaches in, My plane!, The throw and Ripped apart; $16 a day as before.
To compare from: Street chase 26,837 views, 560 clicks, 2.1%; the giant 1,204, 22, 1.8%; the whole ad 29,002 views, 588 clicks, 151 plays, $12.74. Read again on 2026-12-25, per picture, clicks **and** plays.

**First reading after the change (2026-12-23, 15:45; early, plays can come 48 hours late):**

| Picture | Shown since | Clicks | Rate |
|---|---:|---:|---:|
| The throw | 4,668 | 164 | **3.5%** |
| Ripped apart | 318 | 11 | 3.5% |
| My plane! | 666 | 16 | 2.4% |
| Street chase | 8,721 | 182 | 2.1% |

The whole ad went from 2.0% to 2.6%. The new three together get 3.4%, far enough above Street chase that it isn't luck; My plane! and Ripped apart were shown too little to judge alone.
**Not cheaper yet:** a click costs 2.7 cents (was 2.2), a play 7.7 cents (was 8.4). In all: $22.69, 43,447 views, 961 clicks, 281 plays. Plays per new picture aren't in yet. Change nothing before 2026-12-25.

**The ad's last numbers (read 2026-12-28; it paused itself; $63.93, 83,465 views, 2,956 clicks, 1,416 plays, 4.5 cents a play):**

| Picture | Shown | Clicks | Rate | Plays | A play |
|---|---:|---:|---:|---:|---:|
| The throw | 43,731 | 2,126 | **4.9%** | 1,183 | **3.8 cents** |
| Street chase | 36,489 | 775 | 2.1% | 228 | 7.8 cents |
| The giant reaches in | 1,229 | 22 | 1.8% | 3 | |
| My plane! | 675 | 16 | 2.4% | 2 | |
| Ripped apart | 325 | 11 | 3.4% | | |

**The throw wins clearly:** over twice the clicks of Street chase, at half the price a play. The rest were shown too little to judge. Yet on 2026-12-28 it is neither the icon nor on the game's own page.

**Can the ad run only at certain hours? No (checked 2026-12-24, Alan's question).** Roblox offers a start time, a length and an on/off switch, nothing by hour
([guide](https://create.roblox.com/docs/production/promotion/ads-manager)). By hand, or with a script through the [Ads API](https://create.roblox.com/docs/cloud/guides/advertising), it can be paused and resumed; nothing
promises that the money saved at night is spent by day. This goal also takes no country targeting. One whole ad day, from Creator Hub > Analytics > Explore, "Sponsored Ads spend" and
"clicks" by hour (our ad day runs 1 AM to 1 AM Eastern), beside the newcomers in our match records:

| 2026-12-23, Eastern | Spent | Clicks | A click | Newcomers | Still there at 3 min |
|---|---:|---:|---:|---:|---:|
| 1 AM to 7 AM | $3.25 | 129 | 2.5 cents | 29 | 17 |
| 7 AM to 1 PM | $4.68 | 156 | 3.0 cents | 58 | 22 |
| 1 PM to 7 PM | $4.42 | 175 | 2.5 cents | 96 | 51 |
| 7 PM to 1 AM | $3.65 | 187 | 2.0 cents | 81 | 48 |

Night takes a fifth of the money, its clicks cost the same and its newcomers stay as long. **Open:** fewer night clicks become newcomers (29 of 129), but the afternoon and evening counts also hold
paid testers and friends, so the gap can't be sized yet. Look again when Roblox's own plays by source are in (about 2026-12-25). Until then: leave it running.

**The game's page** opens with My plane! since the same night. Still to do: the page video (see below).

## The description
The one up now and the proposal are on the [store page plan](../plan/STORE-PAGE-PLAN.md#description-1000-characters-the-first-160-are-what-most-players-and-google-show).
What was weak: the first line ends flat, the only reason to come **now** (the time capsule) sits last, where few open it, and most lines count things
instead of saying what you do. Roblox's [guide](https://create.roblox.com/docs/production/publishing/descriptions): the first 160 characters are all the phone app shows until
opened; name, kind of game, the most unusual thing, the aim. It is marked experimental. **How much it can do:** players on Home see the picture and the title,
not the description, so it helps people already on our page and people searching on Google.

## A gameplay video: yes, one plain one, and it shouldn't hold up the launch
**Alan, 2026-12-22:** "we can use Street Race for now, and then I'll play tomorrow and record a bunch of footage, and we'll snip it up."

- **Why:** Home now plays it by itself, the page shows it first, and an ad may use it. Roblox tested +47% good plays (its hand-picked row) and up to +39% playtime (Home).
- **Why not Street Race as that video:** Roblox now says no "cinematic trailers, dramatized gameplay", nothing that isn't in the game, and music from its
  own catalogue. Street Race has cars twice their size, an ending made for the clip and an outside song. A refusal costs one of three tries a month.
  ([rules](https://create.roblox.com/docs/production/publishing/thumbnails)) This reopens Alan's [2026-12-16 choice](../decisions/2026-12-16-page-videos-are-our-clips.md), so it is his call. Street Race stays right for TikTok and YouTube.
- **Refused, 2026-12-23 (Alan):** the upload "doesn't meet the video quality guidelines". Roblox gives no reason; the points above are the likely ones. Another creator asked about the same message
  and Roblox staff answered that it must be a gameplay preview and not a trailer: real footage of the game as it is now, no "cinematic trailers, dramatized gameplay"
  ([July 2026](https://devforum.roblox.com/t/roblox-game-page-trailer-keeps-getting-rejected/4768090)). So don't appeal and don't upload Outnumbered or Reversal either: same kind of clip. The upload page (read 2026-12-23) says **2 of 3 tries left until 2027-01-21**, one video per game, at most 60 seconds and 100 MB, up to 1920x1080, mp4 or mov; an appeal goes through the support form (Discovery Content Quality > Video quality).
  If a plain recording is refused too, that is worth reporting: staff have undone a wrong refusal ([August 2026](https://devforum.roblox.com/t/promotional-video-never-meets-the-video-quality-guidelines/4805303)).
- **The look to aim for (Alan, 2026-12-23: "not exactly but its a good reference for gameplay video"):** the video on [GO!!!](https://www.roblox.com/games/119560479355125/GO), a kart game; watched frame by frame. 37 seconds:
  4 s of its best moments straight away; one line, "8 karts. 1 winner."; the start countdown; then about ten shots of 1 to 2 s, each in another place with the place's name on a small tag, whip-pans between; choosing a kart; a trick; the final lap;
  5 s of logo and search box. The camera is outside the kart, in front or beside it, and the game's buttons are hidden. So Roblox does pass outside cameras, short words and a logo at the end. Its "Play free on Roblox" goes against the written rule on advertising words: leave that out.
- **Ours in that shape (agreed, Alan, 2026-12-23: "Yes, that plan"), about 34 s:** 0-4 three takedowns straight away; 4-6 "12 planes. 1 winner."; 6-8 the throw off the desk; 8-19 six places, 2 s each, with a name tag (Main Street, book towers,
  under the desks, monorail, vents, chalkboard); 19-22 choosing a plane; 22-28 three takedowns with three different school supplies; 28-31 the winners on their stacks of books; 31-34 our logo. Mostly plain planes, as he ruled for the pictures.
  **How:** he plays two or three matches in Studio's Play (the tool records only there, so the other planes are bots), the [Director](../systems/director.md) replays them exactly and films them from outside with the screen writing off. Nothing staged, nothing resized (unlike Street Race), music from Roblox's catalogue.
  Filmed after the next publish, so it shows the newest version. Two tries are left, so he sees it before any upload.
  **Watch out:** he turned down the first automatic clips for cutting every 2 seconds ("way too choppy", [Director](../systems/director.md#directed-shorts-2026-12-14-alans-redo)). GO!!! cuts as fast, but each cut goes to a new named place; a rough draft shows him the pace first.
  **The script, shot by shot:** [clip scripts, 6](../plan/CLIP-SCRIPTS.md#6-the-page-video-54-seconds-for-the-games-roblox-page-planned-2026-12-23-rough-2-filmed-2026-12-27).
- **First plan, before that reference:** about 25 seconds, real flying with the normal screen on: flick off the desk; chase between the book towers; a kill; one swap in the Hangar;
  a second kill; the results. No voice, no added words; it plays silent until tapped.
- **What it takes:** his go to record one match on his PC (about 5 minutes of his flying), then about 40 minutes of Claude's work; the upload is his, when the game is public.

## Related
[Marketing plan](../plan/MARKETING-PLAN.md) · [Store page plan](../plan/STORE-PAGE-PLAN.md) · [Marketing research 2026-12-14](MARKETING-RESEARCH-2026-12-14.md) ·
[How Roblox picks games](ROBLOX-DISCOVERY-2026-12-01.md)

Back to [HOME](../HOME.md)
