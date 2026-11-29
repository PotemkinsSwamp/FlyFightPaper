# Player psychology research 2026-11-28

Alan found a short video, [20 Psychology Principles for Building Apps](https://www.instagram.com/charles.unemployed/reel/DgK53zbSRlh/)
(Charles Liu, 2026-11-25), listing ideas he had been building into the game by feel. This page holds the real research
behind each one: where it comes from, what was tested, how well it has held up, where the video oversimplifies, and
where it shows up in games. Codes P1 to P20 follow the video's order. The rules built on these findings are in the
`player-psychology` skill (`.claude/skills/player-psychology/SKILL.md`), which cites the codes here.

**Nothing here is filtered for player age**, and no age rule is built on it (Alan, 2026-11-28:
[one set of rules for every player](../decisions/2026-11-28-one-set-of-rules-for-every-player.md)). Age facts met
along the way are kept as plain facts in [the last section](#age-facts).
For what Roblox shops actually do, and Roblox's own rules, see [shop research](SHOP-RESEARCH-2026-11-11.md),
[personal shop research](PERSONAL-SHOP-RESEARCH-2026-11-12.md) and [pricing research](PRICING-RESEARCH-2026-10-18.md).

## How strong this is
- **Strong:** many studies, a meta-analysis (a study that pools many studies) or successful repeats. **Medium:** one
  or a few decent studies. **Weak:** small effect, failed repeats, or thin evidence. **Book idea:** a name from a
  popular book or the press, with no study of its own; the nearest real research is given instead.
- **Almost none of this was tested in games, and nothing on Roblox.** The studies are on adults choosing gambles,
  coffee cards, charity letters and subscriptions. Game evidence is company-reported numbers or player surveys.
- Source marks: a plain link was opened by the researching helper. *(summary)* = seen only in a search summary
  because the page would not load. *(memory)* = a well-known citation that was not re-opened. Figures marked
  *(summary)* or *(memory)* need checking against the paper before a rule quotes them.
- Re-opened and confirmed by a second helper on 2026-11-28: the loot-box and near-miss figures in P1. Tried and
  blocked: the IKEA box prices (P6), the car-wash card rates (P10), the leaderboard class study (P17) and the failed
  voter repeat (P20).

## At a glance
| # | Principle | The video's example | What the research says | Strength |
|---|---|---|---|---|
| P1 | Variable reward | Daily spin wheel, +500 coins | True in animals and gambling; unproven for a once-a-day wheel | Medium |
| P2 | Loss aversion | 46-day streak, "resets in 2:59:58" | About 2x on average for money gambles; disputed as a general law | Strong for money, medium for games |
| P3 | Price anchoring | $119.99 crossed out, $59.99 | Solid for number guesses; for prices it depends on the "was" price being believable | Medium for prices |
| P4 | Reciprocity | Free gift, +50 dice rolls | Real gifts raised giving in the field; a bigger gift worked better | Medium |
| P5 | FOMO (really: deadlines) | Weekend chest, ends in 0:58 | A deadline pulls people to the urgent option even when it is worse | Medium |
| P6 | IKEA effect | Make your avatar | People value what they built, only if they finished it | Medium-strong |
| P7 | Decoy effect | Three plan prices | Works in plain number tables, mostly fails with real-looking choices | Medium-weak |
| P8 | Commitment and consistency | "I'll practice 10 min a day" | Real but small | Weak-medium |
| P9 | Sunk cost | Out of moves, +5 moves for 9 gold | Real; size varies by decision | Medium |
| P10 | Endowed progress | 2 of 10 stars as a welcome gift | One good field study; the head start needs a reason | Medium |
| P11 | Curiosity gap | Blurred "see who likes you" | A respected theory; the app trick itself is untested | Medium (theory) |
| P12 | Framing (per-day price) | $0.11 a day, billed $39.99 a year | Per-day prices help, most for fun things | Medium |
| P13 | Loading the trigger | "Remind me tomorrow at 8:00 PM" | Book idea; a person's own when-and-where plan does work | Medium |
| P14 | Fresh start effect | "Monday, new week" | People start goals at new weeks and months; the bump is short | Medium |
| P15 | Tamagotchi effect | Virtual pet says "Hungry" | Press term; thin published evidence | Weak |
| P16 | Scarcity | 0 rolls left, refill in 59:59 | Real but small, and the kind of scarcity matters | Medium |
| P17 | Status | Moved up to Diamond League | The wish for status is basic; leaderboards are mixed and can put people off | Medium |
| P18 | Social proof | 4.8 stars, 2.1M ratings | Strong: people follow what others do, most when the others are like them | Strong |
| P19 | Social currency | "Top 2% of listeners", share | Book idea; people do share what makes them look good to a crowd | Medium |
| P20 | Identity-based habits | "You're a runner" | Book idea; the key adult study failed its repeat | Weak |

## Rewards and losses
- **P1. Variable reward: unpredictable rewards keep animals going longer than fixed ones.** Pigeons and rats paid
  after a random number of presses work fast and keep going long after the rewards stop (Ferster & Skinner 1957,
  *Schedules of Reinforcement*, *memory*). In monkeys, the brain's reward cells fire most when a reward is a 50/50
  chance (Fiorillo, Tobler & Schultz 2003, Science, [abstract](https://pubmed.ncbi.nlm.nih.gov/12649484/), *summary*).
  No pooled human study was found showing random beats fixed for coming back to an app. **The video stretches it:**
  the animal work is about an action repeated over and over, not one spin a day. **In games:** the evidence is loot
  boxes. In 7,422 gamers, loot-box spending went with problem-gambling scores (effect 0.054, against 0.004 for other
  purchases), and the paper says it cannot tell which causes which (Zendle & Cairns 2018,
  [PLOS ONE](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0206767)). Two pooled studies put the
  link at about r = 0.26 (*summary*). **Near-miss effect:** almost winning felt worse than a clear miss but raised
  the wish to keep playing, only when the player had made the choice; when the computer chose, near-misses lowered it
  (Clark et al. 2009, Neuron, 40 adults, [paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC2658737/)). Medium.
- **P2. Loss aversion: a loss weighs about twice as much as an equal gain, on average, for money.** From Kahneman &
  Tversky 1979, "Prospect Theory", Econometrica ([JSTOR](https://www.jstor.org/stable/1914185), *summary*), using
  made-up gambles. A pooled study of 607 estimates from 150 papers puts the average at 1.955 (range 1.82 to 2.10)
  (Brown, Imai, Vieider & Camerer 2024, [J. Economic Literature](https://www.aeaweb.org/doi/10.1257/jel.20221698)).
  Disputed: Gal & Rucker 2018, "The Loss of Loss Aversion" ([doi](https://doi.org/10.1002/jcpy.1047), *summary*)
  argue losses do not outweigh gains in general. **The video's "2x" is an average for money gambles, not a law for
  streaks**; a streak timer also mixes in a deadline (P5) and a promise (P8). **In games:** Duolingo says learners
  with a 7-day streak are 2.4 times as likely to come back the next day and 3.6 times as likely to finish the course;
  a streak-milestone animation added 1.7% to day-7 returns; a second "streak freeze" added 0.38% daily users
  ([streak research](https://blog.duolingo.com/duolingo-streak-research/),
  [how the streak builds habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit), *summary*). These are
  the company's own numbers, and keen learners build streaks anyway, so the big multiples are not proof. Strong for
  money, medium for games.
- **P9. Sunk cost: people keep going so what they put in isn't wasted.** Classic: people who paid full price for
  theatre season tickets went to more plays (Arkes & Blumer 1985, *memory*). A pooled study of 98 results finds it
  real, with a size that depends on the kind of decision and fades with time (Roth, Robbert & Straus 2015, Business
  Research, *summary*). A repeat with 821 people found it for both money and time
  ([paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC12372683/), *summary*). **The video's example is not sunk cost
  alone:** "one jelly left, +5 moves" is also being close to the goal (P10) and a near-miss (P1). No game studies
  found. Medium.
- **P10. Endowed progress: a head start makes people more likely to finish.** 300 car-wash cards, both needing 8
  washes: a plain 8-stamp card, or a 10-stamp card with 2 already stamped. 34% of the head-start cards were finished
  against 19% (Nunes & Drèze 2006, [J. Consumer Research](https://academic.oup.com/jcr/article/32/4/504/1787425),
  abstract opened; the rates are from a secondary write-up). The paper says the head start needs a stated reason
  (a "welcome gift") or it looks fake. No repeat or pooled study found. **Goal-gradient effect:** café customers
  bought faster the closer they got to the free coffee, and a 12-stamp card with 2 bonus stamps was finished faster
  than a plain 10-stamp one (Kivetz, Urminsky & Zheng 2006, J. Marketing Research,
  [PDF](https://business.columbia.edu/sites/default/files-efs/pubfiles/1200/goalgradient.pdf), *summary*). Progress
  bars and quests are the game version; no controlled game study found. Medium.
- **P16. Scarcity: rare things are wanted more, a little.** Cookies from a jar of 2 were rated more valuable than
  the same cookies from a jar of 10, most of all when they were scarce because other people wanted them (Worchel,
  Lee & Adewole 1975, J. Personality and Social Psychology, *summary*). Pooled studies: 41 studies, about r = 0.12
  (Lynn 1991, [abstract](https://ecommons.cornell.edu/entities/publication/167c0da3-fa55-44ad-be11-f258914ee9a3);
  the number is from a summary); 416 results from 131 studies show the kind matters: "others are buying it" works
  best for useful products, limited supply for experiences, time limits for big considered buys (Barton, Zlatevska &
  Oppewal 2022, J. Retailing, *summary*). **The video's example is a different thing:** "0 rolls left, refill in
  59:59" is an energy limit (a cap on how much you can play), not a rare item. No controlled studies of energy
  timers were found. Medium.

## Prices and offers
- **P3. Price anchoring: a number seen first pulls later judgments toward it.** A wheel rigged to stop at 10 or 65
  moved people's guesses of a percentage to 25 or 45; paying for accuracy didn't stop it (Tversky & Kahneman 1974,
  [Science](https://doi.org/10.1126/science.185.4157.1124)). Repeated across 36 groups (Klein et al. 2014, *summary*).
  **For prices it is shakier.** A pooled study of 20 papers: a "regular price" raises how much people think they
  save on big deals, but very big deals make them doubt the regular price, and maker-suggested prices did nothing
  (Krishna, Briesch, Lehmann & Yuan 2002, J. Retailing). People discount a claimed saving instead of believing all of
  it (Blair & Landon 1981, [doi](https://doi.org/10.1177/002224298104500206)). The famous study where a random number
  set what people would pay came out much smaller on repeat (effect 0.94 down to 0.26; Maniadis, Tufano & List
  2014). **The video's "first price you see" is not the claim:** any noticeable number does it, and it must be
  believable. Related: **compromise effect**, people drift to the middle option (Simonson 1989,
  [doi](https://doi.org/10.1086/209205)). Our own note on bundles as anchors is in
  [pricing research](PRICING-RESEARCH-2026-10-18.md). Strong for number guesses, medium for shop prices.
- **P4. Reciprocity: a gift first makes people give back.** A stranger who brought the participant a Coke then sold
  them 1.73 raffle tickets on average, against 0.92 with no favour; the favour had to come from the asker (Regan
  1971, 81 men, [doi](https://doi.org/10.1016/0022-1031(71)90025-4)). In about 10,000 charity letters, 12% gave with
  no gift, 14% with one postcard and 21% with four (Falk 2007, Econometrica,
  [doi](https://doi.org/10.1111/j.1468-0262.2007.00800.x)). The idea itself is Gouldner 1960 (*memory*). No pooled
  study or failed repeat found. **The video overstates "owing":** the gift must be valued and come from the one who
  asks; a routine daily reward may read as routine. Related: **zero-price effect**, free things are valued more than
  the price cut explains (Shampanier, Mazar & Ariely 2007, [doi](https://doi.org/10.1287/mksc.1060.0254)). No game
  study of free gifts and later buying found. Medium.
- **P5. FOMO: the video means deadlines, not fear of missing out.** Real FOMO is a lasting worry that other people
  are having good times without you, measured as a trait (Przybylski et al. 2013, Computers in Human Behavior); it
  was never tested against a countdown, and a 2019 review found no academic work on how people answer a seller's
  FOMO appeal (Hodkinson 2019). **The research that fits is the mere-urgency effect:** people pick a worse-paying
  task when it has a short deadline (31.3% took 3 chocolates over 5 when only the 3-chocolate task "expired in 10
  minutes", against 13.3% with no deadline), and reminding them of the payoff weakens it (Zhu, Yang & Hsee 2018,
  J. Consumer Research, [doi](https://doi.org/10.1093/jcr/ucy008), abstract; numbers from secondary reports). For
  treats, a longer window meant fewer people ever used it (Shu & Gneezy 2010, *summary*). **In games (surveys, not
  experiments):** in 575 mobile gamers, felt time pressure and in-app offers went with impulse buys (Singh & Biswas
  2025, Internet Research); the same for scarcity in 120 Roblox players in one city
  ([doi](https://doi.org/10.31538/iijse.v9i2.10947)); all 10 gacha games in one review used countdown timers; 1,104
  players named limited-time offers among the things they found unfair (Petrovskaya & Zendle 2021, J. Business
  Ethics). Industry advice: starter bundles run 3 to 7 days, and an offer that is always "limited" stops working
  (PocketGamer.biz 2016). Our timer options are in [personal shop research](PERSONAL-SHOP-RESEARCH-2026-11-12.md).
  Medium for deadlines, weak for FOMO as a reason to buy.
- **P7. Decoy effect: a worse option can lift the one next to it, in number tables.** Adding a clearly worse third
  choice raised the share of the choice it resembled (Huber, Payne & Puto 1982, J. Consumer Research,
  [doi](https://doi.org/10.1086/208899)). **This is the most disputed idea of the twenty.** 19 studies with
  real-looking choices found nothing, sometimes the reverse (Frederick, Lee & Baskin 2014, J. Marketing Research);
  91 tries gave 11 solid effects, and choices shown as words or pictures came out at chance (Yang & Lynn 2014,
  [doi](https://doi.org/10.1509/jmr.14.0020)). Its authors answer that it holds in close repeats, and it shows up
  most when price is one of the things compared (Simonson 2014, [doi](https://doi.org/10.1509/jmr.14.0093)). **The
  video's example is the friendly case** (a plain table of prices), and the lift is a few points of share, not an
  "obvious pick". No game-shop test found. Medium-weak.
- **P12. Framing: the same thing worded differently is chosen differently; a per-day price feels lighter.** Classic:
  72% chose a sure option worded as lives saved, 22% when worded as deaths (Tversky & Kahneman 1981,
  [Science](https://doi.org/10.1126/science.7455683)); repeated at about half the size (*summary*). **Pennies a day:**
  a per-day price makes people compare it with small everyday spending (Gourville 1998, J. Consumer Research,
  [doi](https://doi.org/10.1086/209517)). Eight lab studies and a field test with a meal-delivery service found
  per-day pricing sold more to first-time buyers (77% more meals in the Chicago Booth summary) (Atlas & Bartels 2018,
  [doi](https://doi.org/10.1093/jcr/ucx127)). **Why it works is not "the number is small":** people picture many
  small daily treats instead of one lump, so it works best for fun things. No game study found. Strong for framing,
  medium for per-day prices.

## Habits and attachment
- **P6. IKEA effect: people value what they built themselves, if they finished it.** Four studies with IKEA boxes,
  origami and Lego: builders would pay more for their own than for an identical ready-made one, about 63% more for
  the box ($0.78 against $0.48, *memory*) (Norton, Mochon & Ariely 2012, J. Consumer Psychology,
  [doi](https://doi.org/10.1016/j.jcps.2011.08.002), *summary*). **It vanishes when the build fails, is left
  half-done or is taken apart.** A later study supports it and points to the feeling of ownership (Sarstedt, Neubert
  & Barth 2017, *summary*). **In games:** more avatar customising went with players feeling the character was "them"
  (Turkay & Kinzer 2014, Lord of the Rings Online, *summary*); cosmetics raised that feeling without changing how
  well people played (Böffel et al. 2021, League of Legends, [doi](https://doi.org/10.3389/fpsyg.2021.770139),
  *summary*); in 252 ZEPETO users, control, knowing the avatar well and putting yourself into it raised the feeling
  of owning it, and that spilled over to virtual items (*summary*). Medium-strong.
- **P8. Commitment and consistency: after a small yes, people lean toward acting in line with it. The effect is
  small.** Made popular by Cialdini's *Influence* (1984, *memory*). The founding study is the "foot in the door":
  agree to a small request, and a bigger one is likelier to get a yes (Freedman & Fraser 1966, *summary*). Pooled
  studies put it at about r = 0.09 to 0.17, strongest for requests to help others (Beaman et al. 1983; Burger 1999;
  *summary*). **The video's example is a different thing:** a goal the player sets for themself with a tick is
  closer to a personal plan (P13) than to the classic study, which is a request from another person. Weak-medium.
- **P11. Curiosity gap: knowing a bit and missing the rest nags.** Loewenstein 1994, "The Psychology of Curiosity",
  Psychological Bulletin (*memory*): curiosity is the itch of a gap you can see in what you know. It is a review and
  a theory, not one experiment. One condition found: with no knowledge at all there is no curiosity, so the player
  has to know enough to see the gap. **The app trick (blurred pictures) is untested:** no study found on whether it
  works or annoys. Medium as theory.
- **P13. Loading the trigger: a book idea; the real finding is that a person's own when-and-where plan works.** The
  name is from Nir Eyal's *Hooked* (2014, *memory*). Nearest research: "if it's X, I'll do Y" plans, 94 tests, a
  medium-to-large lift in reaching goals (Gollwitzer & Sheeran 2006,
  [paper](https://kops.uni-konstanz.de/entities/publication/2e749bfb-8533-437c-8203-7e788c910c5f)). In a flu-shot
  drive, 33.1% got the shot; asking people to write the date added 1.5 points (not a clear effect), date and time
  added 4.2 (Milkman et al. 2011, PNAS, [paper](https://www.nber.org/papers/W17183)). **The research is about goals
  the person already has**; "so the app can bring them back" is the business use and wasn't tested. **On Roblox:**
  [Experience Notifications](https://create.roblox.com/docs/production/promotion/experience-notifications) go only
  to players 13 or older who opted in; the game can show Roblox's own opt-in prompt (not again within 30 days, words
  not ours to change); one notification a day per player per game; the game needs 100+ visits; Roblox bans false
  time pressure in them and bans making play depend on them. Medium.
- **P14. Fresh start effect: people start goals at new weeks, months and years.** Searches for "diet", gym visits
  and 40,000+ goal contracts all rose at the start of a week, month, year or term and after birthdays (Dai, Milkman
  & Riis 2014, Management Science, [doi](https://doi.org/10.1287/mnsc.2014.1901), *summary*;
  [Wharton write-up](https://knowledge.wharton.upenn.edu/article/need-fresh-start-heres-begin/)). In 6,082 staff,
  letters tied to a fresh-start date raised savings (Beshears, Dai, Milkman & Benartzi 2021,
  [paper](https://econpapers.repec.org/RePEc:eee:jobhdp:v:167:y:2021:i:c:p:72-87)). **It is a short bump in
  starting, not proof of sticking with it.** No study of game seasons or weekly resets found. Medium.
- **P15. Tamagotchi effect: a press term, not a study.** Nobody is credited with it and its
  [Wikipedia page](https://en.wikipedia.org/wiki/Tamagotchi_effect) marks its main claims as unsourced. Nearest
  research: the feeling of ownership (Pierce, Kostova & Dirks 2003, *memory*) and a few small virtual-pet studies
  (*summary*). **No research found on whether a "hungry, come back" message works or backfires**, and no sourced
  study or case on Adopt Me or other Roblox pets. Weak.

## Other players
- **P17. Status: wanting standing is basic; leaderboards are a mixed tool.** Social comparison is Festinger 1954
  ([doi](https://doi.org/10.1177/001872675400700202), *summary*). A review finds the wish for status holds across
  cultures, ages and personalities (Anderson, Hildreth & Howland 2015, Psychological Bulletin,
  [doi](https://doi.org/10.1037/a0038781), *summary*). Standing in your own small group counted for more than wealth
  ("local ladder", Anderson et al. 2012; the experiment part failed a 2024 repeat). A pooled study of 145 studies:
  people choose to compare upward, and mostly feel worse afterwards (Gerber, Wheeler & Suls 2018,
  [doi](https://doi.org/10.1037/bul0000127), *summary*). **Leaderboards:** a class with a leaderboard and badges lost
  motivation over a term and scored lower (Hanus & Fox 2015, about 70 students, *summary*); another study found low
  ranks tried harder and high ranks coasted (Na & Han 2023, *summary*). **In games:** Duolingo's weekly leagues group
  players with similar habits and can be switched off; its boss says leaderboards raised time spent by 20% (no data
  published). People buy virtual items for use, fun and social reasons, rare-item prestige being the social one
  (Lehdonvirta 2009, [doi](https://doi.org/10.1007/s10660-009-9028-2), *summary*); across 24 studies, showing
  yourself to others, number of friends and enjoyment predict buying (Hamari & Keronen 2017,
  [doi](https://doi.org/10.1016/j.chb.2017.01.042), *summary*). Medium.
- **P18. Social proof: people do what they see others doing, most when the others are like them.** Cialdini's term.
  Conformity across 133 studies in 17 countries (Bond & Smith 1996, *summary*). Telling homes their neighbours'
  energy use made heavy users cut back and **light users use more (the boomerang)**; a smiley face for doing well
  stopped that (Schultz et al. 2007, Psychological Science, *summary*). A hotel sign saying most guests reuse towels
  beat the usual green message (44.1% against 35.1%), and "guests in this room" did best (Goldstein, Cialdini &
  Griskevicius 2008, *summary*). In 14,341 people, showing download counts made hits bigger and harder to predict
  (Salganik, Dodds & Watts 2006, Science, *summary*; repeated 2009). **The video's example is thin:** a star rating
  is a sign of quality more than "people like us". **On Roblox:** the Creator Hub's discovery page says games are
  ranked by play, return visits and spending, not likes (opened by the helper; link not kept); no study found on
  whether player counts sway players. Strong.
- **P19. Social currency: a book idea; people do share what makes them look good to a crowd.** The name is from
  Jonah Berger's *Contagious* (2013, *memory*). Across about 7,000 New York Times articles, strong feelings (awe,
  anger, worry) and usefulness drove sharing; sadness hurt it (Berger & Milkman 2012, J. Marketing Research,
  *summary*). Posting to many, people avoid what makes them look bad; one-to-one, they share what is useful
  (Barasch & Berger 2014, [doi](https://doi.org/10.1509/jmr.13.0238), *summary*). Nobody has measured the lift from
  a "top 2%" card; Spotify publishes how many people open Wrapped, not how many share it. Medium.
- **P20. Identity-based habits: a book idea, and the key adult study failed its repeat.** The name is from James
  Clear's *Atomic Habits* (2018, *memory*). The research behind it: asking people about "being a voter" instead of
  "voting" raised turnout in two small groups (95.5% against 81.8% of 88 people; 89.9% against 79.0% of 214) (Bryan,
  Walton, Rogers & Dweck 2011, [PNAS](https://pmc.ncbi.nlm.nih.gov/articles/PMC3150938/)). A large field repeat
  found no effect at all (Gerber, Huber, Biggers & Hendry 2016, PNAS,
  [doi](https://doi.org/10.1073/pnas.1513727113)). No study found of game titles or badges that name the player as a
  kind of person. Weak.

## Not found
- Any study on Roblox players for these ideas, beyond one small survey (P5).
- Controlled tests of daily spin wheels, energy timers or countdown offers in games.
- A repeat of the car-wash card study (P10), or any test of "come back, it's hungry" messages (P15).

## Age facts
Recorded as found. They are not rules: a Roblox game is not told a player's age, so nothing in the game changes by age.
- Children aged 8 to 16 told Ofcom that time-limited rewards and fake discounts felt like pressure; ages 11 to 13
  were seen as most at risk. A Year 6 pupil called a "was 3000, now 2100" skin price a trick (P3, P5).
- Among 8 to 17 year olds who bought while gaming, 22% named a special offer and 20% limited availability
  (Ofcom and Beano survey, March 2025) (P5, P16).
- In an EU Commission in-app purchase experiment, ages 8 to 9 spent the most (P5).
- 18 children aged 11 to 13 usually spotted FOMO tactics and still went along with them (ACM IDC 2026) (P5).
- In 1,155 people aged 16 to 18, the loot-box and problem-gambling link was moderate to large (Zendle, Meyer & Over
  2019, *summary*) (P1).
- Early starts: the decoy effect from about age 5 (Zhen & Yu 2016,
  [paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC4776153/)); valuing what you hold from age 7, as much as adults
  (Harbaugh, Krause & Vesterlund 2001, *summary*); the IKEA effect at ages 5 to 6 (Marsh, Kanngiesser & Hood 2018,
  *summary*); "being a helper" wording raised helping at ages 3 to 6 (Bryan, Master & Walton 2014,
  [doi](https://doi.org/10.1111/cdev.12244), *summary*; no repeat found) (P7, P2, P6, P20).
- Whether children fall for sunk cost more or less than adults is unsettled: one review says less (Arkes & Ayton
  1999), a 2025 review says more (P9).
- Roblox notifications reach only players 13 or older (P13).
