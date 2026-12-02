# HANDOFF — 2026-12-01 — Ranks done; charts research done; Alan's rewards direction set; next: the numbers notes

**Labels:** kind=product+docs · lane=beta · branch=main · issues=none · areas=docs/plan/DAILY-GIFT-PLAN.md, docs/plan/CHARTS-RESEARCH-PLAN.md, docs/research/ROBLOX-DISCOVERY-2026-12-01.md, docs/research/CHARTS-HITS-2026-12-01.md, docs/research/DAILY-AND-PLAYTIME-REWARDS-2026-12-01.md, docs/decisions, tools/chart_snapshot.py, state/STATE.md
**Time:** 2026-12-01 22:01 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there by keeping players playing for hours and coming back daily. First: the how-it-works notes with every number for Alan's OK: (1) the 28-day calendar (table in the [daily gift plan](../../docs/plan/DAILY-GIFT-PLAN.md)), (2) the 1-hour playtime map that starts over (its 7 boxes, smaller treasure, wheel with Golden Star 1 in 200 and Blue Ribbon 2 in 100), (3) tally marks. Done when Alan OKs the numbers; then build them.

> Read on demand: AGENTS.md → this file; the daily gift plan; the [charts research plan + results](../../docs/plan/CHARTS-RESEARCH-PLAN.md); the two decisions of 2026-12-01. `player-psychology` before reward numbers; `design-theory` before any screen. Memories: plan-before-building-features, prices-need-other-games-first, explain-plans-in-text, alan-does-play-checks, ask-what-his-problem-is.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main` (last work commit `6bfebd7af`), pushed by the commit hook (GitHub copy via `github-snapshot`). Confirm: `git rev-parse --short HEAD`.
- Tests: no code changed this session (docs + one tool). Last run 823/823 in Play, 2026-11-30. Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in Play (Server).
- Studio: FlyFightPaper open in Edit (not checked for Rojo this session). Place NOT saved (Alan's go). Never touch Alan's Chum-a-Chum Studio.
- **Chart tracker running:** Claude app scheduled task "FlyFightPaper: save Roblox charts", daily ~6 pm, runs `python tools/chart_snapshot.py` → `.planning/charts/YYYY-MM-DD.json` (first 2026-12-01, stops after 2026-12-15; a missed day runs when the app opens). Check: `ls .planning/charts/`.
- Cost this session: 12 web-reading helpers (~448k tokens total), ~10 web searches, the in-app browser for Roblox's chart lists; no Codex, no Studio Play, no uploads. Primary context ~55% at handoff.

## NEXT ACTION + PLAN
1. The numbers notes above (calendar, 1-hour map, tally marks), in words and tables, for Alan's OK. Then build: server rules as one tested function each (`tests/`), client pieces picture-first.
2. The first three minutes: what top games do in a new player's first 1-3 minutes (Roblox counts leaving inside 60 s and 61-180 s against us), then our plan.
3. The loop pieces as how-it-works notes: plane mastery (a part's mark grows with minutes flown), the weekly live event, the surprise warship event ([ideas](../../docs/plan/IDEAS.md)).
4. Come-back reminders ([note](../../docs/plan/COMEBACK-REMINDERS-PLAN.md): change its words to "play a match for your day N gift"). Group later, on the new account.
5. After 2026-12-15: read the tracker's two weeks (how fast games enter, climb and leave Up-and-Coming, Trending, Revisited) → a launch plan for the 28-day window (day-1 set, weekly updates, ads: Alan's money).
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public (only when the launch version is ready).
- **Stop rule:** one plain note per piece; when Alan OKs it, build; no second research pass on the same question unless he asks.

## DECISIONS & WHY (this session; full words in the decision notes)
- **Private until the launch version is ready:** Up-and-Coming takes only games "published within the last 28 days sorted by user growth" (Roblox's own chart text); ours is still private, and the window looks to start on going public (a February-made game is on it today).
- **Daily gift:** earned by the day's first properly played match (the existing hidden completion check: 120 active s + 3 real fight events); every day climbs (no day pays less than an earlier one; Alan: day 8 < day 5 means "what's the point?"); moves from the Studio-only Shop to Rewards. Saved days 25 R$ each, flat, up to 7 in a row, one free save every ~14 days; one buy box (7 products, 25-175 R$). After day 28 / a long miss: not back to day 1 (week 3, or a prestige perk; open).
- **Playtime map:** a 1-hour chart that starts over after each hour and each join (like Wings Fight and Roblox's own kit), 15-minute grace for dropped connections, smaller prizes; the treasure stays (may shrink); wheel Golden Star 1 in 200, Blue Ribbon 2 in 100 (Alan chose these after the chests-a-day sums; was 2 and 6 in 100). Why: Roblox counts playtime only to 60 min a day for Home; past that only players-online counts.
- **Tally marks** (not flames): a pencil mark per properly played match (two for top 3), 1% Paper each to 20%, then it stays; leaving over 15 min rubs them out; shown on the desk or hangar (skins hide the plane; 20 marks too big by the name); prestige may raise it.
- **No losing things to other players** (no stealing, no dropped Paper): only the principle (a strong pull to keep playing). Progress-while-playing must fit a dogfight shooter, not bend the genre. Weekly live event yes; surprise chance events (paper warship) yes.
- Store page stays last (shows a finished game's features). The new account (group, game moved) waits until the very end; it should be ID-verified (Creator Rewards' 35% share needs it).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; `player-psychology` (one or two principles, the number to watch, Roblox's rules) for every reward note.

## CARRY NOTES / GOTCHAS
- Python HTTPS to Roblox needs Norton's certificate (`tools/chart_snapshot.py` builds the bundle; lessons.md).
- Roblox's chart rules live in each chart's `topicLayoutData.infoText` from `apis.roblox.com/explore-api/v1/get-sorts` (public, no key); Top Trending's page FAQ disagrees (the info text is newer).
- Our game's universe 10771424231 (place 132768925825316) reads "[TITLE UNAVAILABLE]" publicly: private.
- STATE.md is 66 lines (over 60): trim at the next rewrite. Untracked `.claude/skills/player-psychology/` and `.planning/` media aren't this session's.
- The playtime map's open detail: whether earned prizes repeat per hour exactly as now or with new values per hour (part of step 1).

## WHAT SHIPPED / OTHER QUEUED
- `85045dedc` Alan: rank-up note and winners' smudge fixes both look right
- `98c9490b5` Ranks done: Alan's playtest says everything looks good
- `949724a54` STATE: ranks done
- `914f3de51` Daily gift plan for Alan's OK: earned by a played match, bigger, on Rewards; group and privacy facts
- `a77471087` Alan's daily gift direction: earned by a match, one free saved day, numbers after research; new account waits
- `ab7e3bae1` Daily gift and playtime map research next to Wings Fight; second draft of the daily gift plan
- `287dd5b13` How Roblox picks games for Home and the charts (research); daily gift plan third draft
- `ebe43b2e4` Phone loads in 3-4 s (Alan): stale 45 s removed; store page stays last; lesson on stale numbers
- `70b6dd76b` Charts research plan for Alan's go; calendar plan: up to 7 saved days, after-28 ideas
- `1e6336380` Chart tracker: saves Roblox's public chart lists daily for two weeks; Alan's charts-loop direction
- `42edfe8ac` Charts research done: chart rules and Home signals, how the hits climbed, what we'd change
- `fd24021a0` Alan's second round: no stealing, genre-fitting progress, weekly and surprise events, map 3 hours
- `34ff025d5` Alan: private until launch; playtime map stays 2 hours with a 15-minute grace; mastery and streak liked
- `5d24063de` Playtime map: starts over each join, 15-minute grace; smaller prizes, lower big-chest odds
- `2f59095e4` Playtime map: 1 hour that starts over, rarer big chests; tally marks across matches (Alan)
- `6bfebd7af` Alan: map wheel odds Golden Star 1 in 200, Blue Ribbon 2 in 100
- This handoff's commit. Queued: phone sizes of ranks; time the first minutes on a phone; an invite to a brand-new account; skins' phone check after a publish.

## KNOWLEDGE UPDATED
- New: research/ROBLOX-DISCOVERY-2026-12-01.md, research/CHARTS-HITS-2026-12-01.md, research/DAILY-AND-PLAYTIME-REWARDS-2026-12-01.md, plan/DAILY-GIFT-PLAN.md, plan/CHARTS-RESEARCH-PLAN.md, decisions 2026-12-01-daily-gift-direction and 2026-12-01-aim-for-the-charts-loop (indexed); all linked from HOME.
- Updated: systems/ranks.md (playtest done), systems/performance.md (3-4 s now), plan/WINNERS-CIRCLE-PLAN.md, plan/RELEASE-BACKLOG.md (E2 privacy facts, E6 decided), plan/IDEAS.md (surprise events), playtests/2026-11-30-ranks-first-look.md, workshop/lessons.md (stale numbers; Studio-only screens), state/STATE.md. Checker: OK.

## POINTERS
- Previous: `handoff-2026-12-01-beta-lane-ranks-playtest-fixes-reminders-note.md`.
- Roblox docs: discovery, analytics, notifications, events, ads, Standout Games, thumbnails, onboarding, Creator Rewards (links on the research pages).
