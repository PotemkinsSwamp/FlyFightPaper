# Getting players to the beta: marketing research (2026-12-14)

Alan (2026-12-14): research ways to market the game before and at the beta launch: low-cost influencers, AI
workflows that make clips and pictures of the game with little human work, our own Instagram and TikTok, Roblox
Moments, Roblox creator accounts. What we do about it is the [marketing plan](../plan/MARKETING-PLAN.md).
Each fact carries its source. **Roblox** = Roblox's own docs or posts; **outside** = a third party, often a company
selling the thing it describes, so treat its numbers as rough. Read 2026-12-14 unless dated.
Builds on [how Roblox picks games](ROBLOX-DISCOVERY-2026-12-01.md) and the [store page plan](../plan/STORE-PAGE-PLAN.md).

## The short answer
- **The first audience is 16 and over, by Roblox's rule.** A new game opens only to age-checked players 16+ until
  100 "highly engaged" age-checked 16+ players have played it within 60 days (plus ID check, 2-step and a
  subscription or fee). Marketing aimed at younger kids before then sends people who can't get in. **Roblox.**
- **Roblox Moments is the best free door for that first audience.** It is Roblox's own short-video feed, now a tab
  in the app; its viewers are age-checked 16+; every clip has a Join button straight into the game. Clips must be
  recorded in the game with Roblox's Captures tool (30 s, no game sound, 10 posts a day). **Roblox.**
- **Roblox Ads are the cheapest paid players**: under 1 to 2 cents a play on Roblox's benchmarks, $10 minimum
  campaign, and an "Engagement" objective aimed at exactly the highly engaged 16+ players the all-ages unlock needs.
  **Roblox** (developers report mixed quality: **outside**).
- **Small creators cost about $50 to $450 a video**; pay-per-view "clipping" campaigns pay about $1 per 1,000 views
  and only for clips you approve. Every paid post must be marked as paid. **Outside** (prices), **FTC/TikTok** (labels).
- **Track every channel with its own Roblox share link**: Roblox reports new players, day-7 returns, playtime and
  Robux per link. **Roblox.**
- **Automating posts:** posting through TikTok's own API needs an app audit (unaudited apps can only post private
  videos); a scheduler such as Buffer is already approved and costs about $5 to $6 a channel a month. Roblox Moments
  can't be posted to by a program at all. **TikTok, outside.**
- **AI is best at the boring parts**, not at faking gameplay: Roblox's store media must be real gameplay, TikTok
  requires labels on realistic AI content and bans AI likenesses of anyone under 18. **Roblox, TikTok.**

## What was found
### Roblox's 16+ start (Roblox Kids and Select)
- Accounts: Kids (5-8), Select (9-15), Roblox (age-checked 16+). Self-declared ages count as Select until checked.
- Reaching under-16s needs: ID-verified owner, 2-step on, the full content questionnaire with a Minimal, Mild or
  Moderate rating, **either** a Roblox Plus or Premium subscription held 2 months in a row **or** a one-time
  refundable fee, **and** the evaluation: "100 unique plays by highly engaged age-checked users within a 60-day
  window". Progress shows hourly in Creator Hub > the game > Publish Settings > Manage Audience.
- "Highly engaged" today: account age, playtime in our game, and a purchase "anywhere on Roblox in the last 60 days"
  (not in our game).
- Expedited review: 50,000 Robux, refundable.
- Without the subscription or fee the game still reaches 16+ only; the column is titled "Ages 16+ and Trusted
  Friends", so younger Trusted Friends of those players may be able to join them (not spelled out).
- **Roblox Plus** (launched 2026-04-30): $4.99 a month, replaced Premium for new sign-ups; counts for the publishing
  rule. Roblox paid for Plus for "about one hundred thousand" existing creators for 6 months, so Alan's account may
  already have it.
- Sources: [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select),
  [Roblox Plus newsroom](https://about.roblox.com/newsroom/2026/04/introducing-roblox-plus-subscription),
  [DevForum: Introducing Roblox Plus](https://devforum.roblox.com/t/introducing-roblox-plus/4567894).

### Roblox Moments (Roblox's own TikTok)
- 2026-07-28: Moments became a tab in Roblox's new app home (first Canada, New Zealand, Singapore; "globally over
  the next several months"). "Age-checked players 16 or older" watch clips from friends, other players and "select
  content creators"; a **Join** button under every clip starts the game in one tap.
- Posting (help page): record in the game with the Captures button (top-left menu > Captures), up to 30 seconds;
  open Moments, tap +, trim, add music from Roblox's catalogue (DistroKid), write a description, Post. **Up to 10 a
  day.** Moderated before it goes live. Game sound and voices are not recorded; on-screen UI and name tags are
  removed automatically. **No outside files**: a video edited on a PC can't be posted.
- Games without a content maturity label can't be posted from. A game can switch Captures off (we haven't).
- For game makers (`CaptureService`): the game can start a video capture at a chosen moment
  (`StartVideoCaptureAsync`, 30 s max) and offer the player Save or Share; Share sends the clip with an invite link
  carrying our own launch data, so we can see who brought whom. An Upload API (beta) lets players post clips to a
  feed inside our own game (needs the questionnaire's "Media Sharing" answer and `PolicyService.IsContentSharingAllowed`).
- A June 2026 Roblox recap line mentions uploading "externally edited Roblox gameplay videos to Moments"; the help
  page (checked by an outside guide on 2026-10-14) still says no outside files. Check again on the day.
- Sources: [newsroom 2026-07-28](https://about.roblox.com/newsroom/2026/07/moments-new-homepage-unlocks-gaming-for-all),
  [help: Moments](https://en.help.roblox.com/hc/en-us/articles/40021970073236-Roblox-Moments-How-to-Capture-Share-and-Discover),
  [DevForum: Moments launch](https://devforum.roblox.com/t/roblox-moments-a-new-era-of-user-generated-discovery-for-experiences-and-gameplay-is-here/3919813),
  [DevForum: Upload and Recommendations APIs](https://devforum.roblox.com/t/beta-content-sharing-apis-use-upload-api-and-recommendations-api-to-drive-discovery-and-engagement/4065417),
  [CaptureService](https://create.roblox.com/docs/reference/engine/classes/CaptureService),
  [outside guide, 2026-10-14](https://clip.dor.gg/en/blog/roblox-moments-guide).

### Roblox Ads Manager
- Ads show on Home and in Search in one campaign. Paid in Ad Credits; **10-credit campaign minimum**, top-ups from 1.
- Roblox's cost-per-play benchmarks (2025-11-11): Maximize Plays $0.0073, Drive Retention $0.0113, Reactivate Users
  $0.011, Acquire New Users $0.0187. Roblox's advice for a new game: Maximize Plays.
- The **Engagement** objective "reaches age-checked highly engaged players whose sessions count toward your highly
  engaged player threshold for Roblox Kids and Select" (Roblox docs, as quoted by the search; to re-read on the day).
- **Goals renamed, read again 2026-12-16** ([docs](https://create.roblox.com/docs/production/promotion/ads-manager)): "Engagement" is now
  **Roblox Kids and Select** (only highly engaged 16+ players who count toward the 100; costs more a play, no price given; stops by
  itself at the threshold; "If you don't see progress after 3 to 5 days, improve your game's onboarding"). "Plays" is now **All
  plays**. New: **Only longer plays** (beta; mostly 18+, dearer than All plays, doesn't count toward the 100), meant for testing a new game.
- Developers on the same thread: some report far worse results than the old system, some profit on Drive
  Retention; one: ads from Maximize Plays brought "horrific retention". **Outside opinions.**
- Ad players don't count for Home's ranking (Roblox, [discovery research](ROBLOX-DISCOVERY-2026-12-01.md)).
- Sources: [DevForum 2025-11-20 benchmarks](https://devforum.roblox.com/t/ads-manager-updates-home-search-combined-new-benchmarks-and-sunsetting-the-classic-flow/4084863),
  [Ads Manager docs](https://create.roblox.com/docs/production/promotion/ads-manager).

### Share links and invites
- Share links: unlimited per game, made in Creator Hub > Share Links, one per channel or creator. Per link: visits to
  the game page, new players, D7 returns, playtime, 30-day Robux per player (from 5 new players). Links can carry
  launch data (for a creator's welcome perk). Traffic without a link lands in "Other".
- Friend Invite Reward System: Roblox records who invited whom (`ReferredByPlayerId`), so a game can reward inviters.
- Sources: [share links](https://create.roblox.com/docs/production/promotion/share-links),
  [friend invite rewards](https://create.roblox.com/docs/production/promotion/referral-system).

### Creators and influencers
- Flat fees: Roblox creators on Collabstr listed **$50 (two short videos) to $450 (one TikTok)** in October 2026;
  big YouTubers quote privately and much higher. **Outside** ([MetaClip](https://metaclip.app/guides/roblox-influencer-marketing),
  [Collabstr Roblox list](https://collabstr.com/top-influencers/roblox)).
- Pay per view ("clipping"): a budget and a rate per 1,000 views; many creators clip the game on their own accounts;
  you approve each clip; only approved views are paid. Typical rate about **$1 to $1.30 per 1,000 views**, about 10%
  platform fee, campaigns from about $500. Platforms: Whop Content Rewards, MetaClip. **Outside, vendors** ([Whop
  rates](https://clipdocker.com/blog/whop-clipping-rates-2026), [MetaClip TikTok guide](https://metaclip.app/guides/promote-roblox-game-on-tiktok)).
- Where Roblox clips get watched (one vendor's own campaigns, 2026-12-13, 19.4M views): Instagram Reels 39%,
  YouTube Shorts 37%, TikTok 24%. Views, not plays. **Outside.**
- Roblox's own docs say "YouTube can also attract a lot of attention, as users want to try out whatever their
  favorite YouTuber is playing" (quoted by MetaClip).
- Labels: TikTok's paid-content setting ("Paid partnership"); the FTC wants the disclosure in the video itself; for
  child audiences the US watchdog (CARU, 2023) asked Roblox's creators to say "paid", not "commission"
  ([PC Gamer](https://www.pcgamer.com/advertising-watchdog-slams-roblox-because-of-paid-for-influencers-shilling-robux-without-disclosure-children-can-understand)).
  TikTok also requires the product be named in the clip itself.
- A starter list of real small creators: [creator list](#starter-list-of-creators) below.

### Our own accounts (TikTok, Instagram, YouTube Shorts)
- Roblox's own advice: "Create social accounts and post regularly"; social sharing "can accelerate your
  consideration" for Home, but social players' behaviour doesn't count for Home's ranking. **Roblox, quoted by MetaClip.**
- Expect small numbers most of the time: one outside guide says most videos of new accounts get 200 to 1,000 views;
  indie game case studies (Sledding Game, Dead as Disco, Tiny Glade) grew on plain gameplay clips posted for weeks,
  and "for every [hit] there are hundreds of indie devs posting consistently with minimal results". **Outside**
  ([RoLearn](https://rolearn.dev/insights/roblox-content-creator-growth-youtube-tiktok/),
  [everything-pr](https://everything-pr.com/indie-games-viral-tiktok), [Trapster](https://www.trapster.gg/blog/tiktok-for-game-developers)).
- What a clip needs (outside, repeated by several guides): the action in the first second (no logo, menu or loading
  screen), one thing a new player would do, and the game's exact Roblox name on screen and in the caption, since
  most viewers search the name.
- US teens (Pew 2025, via Zebracat): 92% use YouTube, 68% TikTok, 63% Instagram.
- Paid social ads: TikTok Ads Manager campaigns need a daily budget over $50; Meta shows teens ads by age and
  location only; TikTok limits targeting under-18s. **TikTok, Meta, via search.**

### Automating the work
- **TikTok's posting API:** apps not yet audited by TikTok can post only private videos, for at most 5 users a day.
  ([TikTok developers](https://developers.tiktok.com/doc/content-sharing-guidelines)).
- **YouTube's upload API:** a free daily quota; more needs an audit ([Google](https://developers.google.com/youtube/v3/guides/quota_and_compliance_audits)).
- **Schedulers that are already approved** post to TikTok, Reels and Shorts for us: Buffer about $5-6 a channel a
  month (small free plan), Metricool $25 a month for 5 brands, Postiz $29 a month or free if self-hosted. **Outside.**
- **Clip tools:** Eklipse, Submagic, Vizard and others cut long recordings into captioned vertical clips; they find
  highlights mostly from voice and chat, so silent gameplay is their weak spot. DOR (free, Windows) records Roblox
  automatically and saves the last 30-60 s on a key. **Outside.**
- **Our own tools:** Roblox Studio's video capture records a Play run to a video file (our Studio tools); our
  telemetry already marks every fold and combo, so the best moments can be found without AI; ffmpeg (free) cuts and
  crops. Codex pictures run on Alan's ChatGPT plan. Higgsfield is connected but on its free plan with 0 credits.

### Making dogfight clips exciting (filming and editing)
- **Roblox's free camera** (Roblox docs): Left Shift + P in the live game, for the game's owner or editors; it
  hides the screen writing; WASD moves, E/Q up and down, right mouse turns, scroll zooms, Shift for slow precise
  moves, Z/C tilts the picture. Its fuller version (a settings menu, "Player Lock" that keeps the camera on a
  player, blur behind the subject, colour grading, Screen GUI toggles) needs `Workspace.PlayerScriptsUseInputActionSystem`
  set to Enabled; ours is at its default (0). Player Lock follows a player's character, and our planes fly apart from
  the avatar at the desk, so it may not follow a plane (untested).
  [Free camera docs](https://create.roblox.com/docs/workspace/camera/free-camera).
- **Roblox's built-in recorder** (Captures, from the top-left menu): 30 s at most, no game sound or voice; the
  right tool for Moments only. Full recordings with sound: OBS (free) or Windows Game Bar (Windows + Alt + R).
  **Outside** ([guide](https://clip.dor.gg/en/blog/record-roblox-gameplay), [Microsoft](https://support.microsoft.com/en-us/help/4026387)).
- **Music off Roblox:** tracks from Roblox's library (our game's music is free APM tracks from it) are licensed for
  use on Roblox; putting them in a TikTok or YouTube video is not covered, and Epidemic Sound says the same of its
  Roblox tracks. **Outside** ([DevForum](https://devforum.roblox.com/t/can-you-use-music-posted-by-roblox-for-game-trailers/2669922),
  [Mubert on Epidemic](https://mubert.com/blog/roblox-epidemic-sound-music-creator-store-moments)). So: music
  slider to zero when recording, music added in each app from its own library.
- **Shots that make air combat read** (flight-game developers and modders, **outside**): over the attacker's
  shoulder with its shots streaming toward the target, and the reverse view from the hunted plane looking back at
  its pursuer ([Warbirds.io dev log](https://warbirds.io/blog/the-sinking-the-camera-never-watched)); a camera that
  follows a shot to its hit (Heatseeker's "ImpactCam"); planes passing a still camera at a distance; a whoosh and a
  little shake on near misses ([Ace Combat 8 camera mod](https://www.nexusmods.com/acecombat8wingsoftheve/mods/253)).
- **What a flight-combat studio celebrates:** War Thunder's weekly community show picks "The Most Epic Video, The
  Best Fail, The Funniest Video and ... The Most Original Video" ([War Thunder](https://warthunder.com/en/news/4489-video-thunder-show-one-versus-dozen-en)).
- **Editing habits** (practitioner advice, **outside**, no measured data): open on the peak moment, not the build-up;
  slow down just before the payoff and snap back after; a whoosh before a punch-in and an impact sound on its first
  frame; sound matters as much as picture ([domer.io](https://domer.io/blog/viral-video-editing-workflow),
  [clipspeed](https://www.clipspeed.ai/gta6/go-viral-with-gta-6.html)). Roblox trailers: 15-20 s suggested on the
  DevForum ([thread](https://devforum.roblox.com/t/how-to-design-a-game-trailer/292543)).

### Rules that touch marketing
- Store pictures and the page video: real gameplay only, no claims; no "weapons in or near schools" in icons and
  thumbnails ([store page plan](../plan/STORE-PAGE-PLAN.md)).
- TikTok: label realistic AI-made content; TikTok may label it itself; AI likenesses of anyone under 18 are banned
  ([TikTok help](https://support.tiktok.com/en/using-tiktok/creating-videos/ai-generated-content)).
- Paid posts are ads everywhere: platform label plus a spoken or written "paid"/"ad" in the video.
- Roblox's Advertising Standards apply to ads inside games; showing our social handles in the game goes through
  `PolicyService` (only to players allowed to see outside links); the game page's social links are the plain route.
- A pretend "independent fan" account that is really ours would be hidden advertising; our accounts say they are
  the game's.

## Starter list of creators
Found on public pages 2026-12-14 by a helper; three rows re-checked by me the same day (whoisnikkx, Fleenbery,
LordBlox: all real and current). Follower counts come from stat sites or the creator's page; **audience age is a
guess from the content** (no page shows it); marketplace stats are often the creator's own claim. Nobody was contacted.
Prices are public asking prices only; everyone else quotes on request.
**The TikTok rows were checked again on 2026-12-16 by real views: seven are dropped and a better list stands on
[TikTok and Moments](TIKTOK-AND-MOMENTS-2026-12-16.md#creators-worth-asking).**

**Plane, war and shooter fans** (closest to a dogfight game)

| Creator | Where | Size | What they make | Audience (guess) | Listed price |
|---|---|---|---|---|---|
| LordBlox | [YouTube](https://channeldb.com/c/@lordbloxxxxxx) | 62K | War Tycoon jets and updates, several a week | teens and up | — |
| Ironcan08 | [YouTube](https://channeldb.com/c/@ironcan08) | 49K | War Tycoon, ~17 videos a month | teens and up | — |
| MrHamez | [YouTube](https://www.youtube.com/channel/UCiavqVvFsKMj8_c8TOrLXrw) | 5K | War Tycoon guides, F-35 videos | mixed | — |
| Fleenbery | [YouTube](https://www.youtube.com/channel/UC4l4MK50oLcRxjzaw_v61qQ) | 14K | Roblox aviation (Project Flight) challenges | older (flight fans) | — |
| Azry | [YouTube](https://tubeai.app/youtube/channels/azryfi) | 27K | Rivals tips | mixed | — |
| Trooper | [YouTube](https://channeldb.com/c/@trooperrivals) | 14K | Rivals plus Overwatch and Valorant | older-leaning | — |
| TomPlayz | [YouTube](https://www.youtube.com/channel/UC9LZeKY4ScJi2B-3R3dErzA) | 3K | Rivals montages | older-leaning | — |
| Galaxy_Rblx | YouTube Shorts (vidIQ) | 58K | daily Rivals Shorts | younger | — (later wave) |
| PrimeHani | [BLOXG](https://bloxg.com/marketplace/@primehaniyt) | 18K | Roblox FPS Shorts | mixed | from $125 |
| BigheadBanana | BLOXG | 21K | general Roblox and FPS, 13 reviews 5.0 | mixed | from $40 |
| Bloxy Aloxy | BLOXG | 7K | FPS and fighting | mixed | from $25 |
| Philhood | [BLOXG](https://bloxg.com/marketplace/@philhood-f41ae4) | 294K | Rivals, PvP | younger | $850 Short, $1,450 video |
| 8sty Plays | YouTube | 44K | Arsenal | mixed | says no sponsorships |

**New and underrated game reviewers** (made for launches)

| Creator | Where | Size | What they make | Audience (guess) | Listed price |
|---|---|---|---|---|---|
| whoisnikkx "UPCOMING ROBLOX GAMES" | [TikTok](https://tokranks.com/all/creator/whoisnikkx) | 220K | weekly upcoming-game round-ups; bio invites games | mixed | ask (link in bio) |
| Dleck | [BLOXG](https://bloxg.com/marketplace/@dleck) | 35K | "honest reviews of new Roblox games" | mixed | from $50 |
| Saynt | [TikTok](https://tokgauge.com/@saynt2x) | 23K | "grown man playing roblox", new-game news | older | ask (email in bio) |
| SpxdeyPlays | [BLOXG](https://bloxg.com/marketplace/@spxdeyplays-196435) | 101K TikTok | new-game gameplay, UK | mixed | from $49 |
| Actually_Nefarious | [TikTok](https://www.tiktok.com/@actually_naferious) | 22K | underrated game reviews | mixed | ask |
| nikoreview_ | [TikTok](https://ttanon.com/@nikoreview_) | 111K | "best Roblox games this week" | mixed | ask (email in bio); last post seen Sept |
| gimmefinn | [TikTok](https://tokgauge.com/@gimmefinn) | 112K | a Roblox game review a day | mixed | ask; recent activity unchecked |
| biffyroblox | [TikTok](https://tokgauge.com/@biffyroblox) | 144K | "finding fun Roblox games" | younger | ask |
| Tuba | [TikTok](https://tokranks.com/all/creator/zentuba) | 227K | "king of underrated games" | mixed | likely high |
| RobloxFinds | [BloxLobby](https://bloxlobby.com/c/robloxfinds) | 45K | game-pick slideshows | mixed | $50 a Short, not taking offers now |
| Roblox Underrated Games | [YouTube](https://www.youtube.com/channel/UC13l0Fh8wQ-qeLSSfOCz7bQ) | 7K | underrated lists | mixed | — ; posts rarely |
| iiTommix | [TikTok](https://www.tiktok.com/@iitommix) | 2K | rates games 1-10 | unknown | — |

**Older audiences and streamers**

| Creator | Where | Size | What they make | Audience (guess) | Listed price |
|---|---|---|---|---|---|
| SuperZydan | [own site](https://superzydanofficial.com/about) | 108K TikTok, 20K YouTube | adult streamer, Roblox and other games | older | ask |
| Minister of Games | Collabstr | 138K YouTube | Roblox news Shorts; Collabstr's modelled ages: 79% 18-34 | older | $150 Short, $300 video |
| revolveragz | [Twitch](https://castaccord.com/stats/twitch/revolveragz) | 14K | streams new Roblox games on release day | older-leaning | ask |
| dol9hin_ | [Twitch](https://streamerradar.com/streamers/twitch/dol9hin_) | 18K, ~400 live | Roblox and Minecraft with friends | mixed | ask |
| BlackPumpkeh | [YouTube](https://www.youtube.com/channel/UCCJ7r-yiORcJGZQbcYNrABg) | 29K | PvP-style horror games | mixed | ask |
| Maingo | [YouTube](https://www.youtube.com/channel/UC89Ob2mXC0TpBKwmgh91PRA) | 4K | Roblox horror lore | older | ask (Discord) |

**Kid audiences, for after the all-ages unlock:** Nessa (235K YouTube, $65 a Short, not taking offers now),
KreativelyKyle (Twitch, Murder Mystery 2), Cholin (Spanish, "appealing primarily to children").

Marketplaces seen: [BLOXG](https://bloxg.com/marketplace) (creator-entered stats, "from" prices),
[BloxLobby](https://bloxlobby.com) (stats pulled from the platforms, buyer pays +10%), Collabstr (most prices behind
sign-up). Small creators there ask about $10 to $125 a video; bigger ones $450 to $1,450.

## Sources
Listed under each section above.

Back to [HOME](../HOME.md)
