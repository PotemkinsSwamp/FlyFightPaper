# HANDOFF — 2026-12-20 — Beta lane: the game is rated Mild, its page is done, live is 2312; next, telemetry good enough to balance by

**Labels:** kind=product+ui+docs · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarChests.luau, src/client/ShopScreen.luau, docs/plan, docs/decisions, docs/workshop/lessons.md, .planning/store-page/upload, .planning/clicks, state
**Time:** 2026-12-20 04:36 -05:00

★ START HERE: Goal: when strangers play the beta, the numbers can answer "is this weapon, part, system, mechanic or **combination** too strong?" so Alan can adjust them. Opening action: check what the game records today against those questions, from the code, and give Alan a plain list: what we can answer, what we can't, and what to add, for his yes. Done when every balance question has a record that answers it, each one seen in a Play and then (about two days after his publish) read back from the live game.

> Read on demand: AGENTS.md → this file → [telemetry plan](../../docs/plan/TELEMETRY-PLAN.md), `src/server/Telemetry.luau`, [what is sent](../../docs/systems/economy-and-shop.md#measurement). Memories: count-everything-in-beta, plan-before-building-features, bots-are-the-balance-test, honest-time-estimates, explain-plans-in-text.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `136cb8fe7`; the hook pushes. `git log --oneline -3`. The Steam lane commits here too.
- Tests: **1,071 passed, 0 failed** on the current game code. In `D:/FlyFightSteam`: `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- **Live is version 2312 (published 03:54), and First Fold is the same code.** `python tools/place_versions.py`. Never roll back (saves carry number 25). Say "don't publish" when you start changing First Fold.
- **The game has a new name on Roblox: "Fly, Fight, Paper Plane Dogfights [BETA]".** Same First Fold: universe 10771424231, place 132768925825316. Studio's list may show either name; go by the place id.
- The game is private (testers' list only). Rojo ran from this session and stops with it: start `rojo.exe serve serve.project.json`, close its old error, press Connect.
- Cost: no helper agents; six short muted Plays (I told him eight); the icon and five pictures uploaded on his go; context a little under half.

## NEXT ACTION + PLAN
1. **The telemetry review** (START HERE). His words: "Are we sure we have all of the telemetry we need? ... Is this thing too powerful? Is this system overpowered? Is this mechanic overpowered? Is this combination of things overpowered? We need maximum telemetry." Words first, his yes, then build.
2. **The frame rate with 12 planes**, any time he is away from the PC (offered, not answered).
3. **The live test** with a second person of 16 or over, both with mics (he can't right now): his save, getting in together, voice and mute (nobody has ever heard it), folding each other, a bounty, a gift if he wants to spend, the freeze's clock time.
4. From about 2026-12-22: `python tools/read_telemetry.py 10771424231 --all` (Roblox runs two days behind): the `PutBack` record for the tester's freeze, and the events too new to have shown.
5. Then public on his word, and only then the Street Race video (a private game's video is refused and the try is lost).

### A first look at the gaps (from reading `Telemetry.luau` and the plan only; check each before telling him)
- **Combinations:** `BuildFlown` holds body, wings and tail: no nose, no weapons, no booster, and no result beside it. So nothing says a build or a pair of weapons wins more.
- **Against whom:** `WeaponFolds` doesn't split people from bots. A weapon that only beats bots would look strong.
- **Who with:** weapon numbers carry the mode, not the player's level or skill, so a weapon good players like looks like a strong weapon.
- **How:** nothing seen on how far away, how long a fold took, or the health left; nothing on boosters used, prestige or refinements.
- **The tool's own limits:** Roblox gives totals only, three labels a record, 8,000 label mixes in all, 64 of 100 event names already used. Combinations may not fit. One row per player per match in our own data store would answer questions nobody has thought of yet; the Feedback button already works that way and his key can read it. That is an idea to weigh, not a decision (cost, limits, Roblox's rule on players' ids).
- **Few players means weak answers:** say how many matches a number needs before he changes anything by it. The bot matches (`tools/run_bot_matches.py`) can already compare weapons today.

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change, the testers' list, shop prices and any new Robux product, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. **Never press a Robux button, practice buys included.** Codex and Astra only for pictures and visual work unless he asks.

## DECISIONS & WHY
- **A chest's card opens its own chances page**, never the shelf with all chests ([decision](../../docs/decisions/2026-12-20-fewest-steps.md)). The buy button is the Robux symbol and the price, hopping. An earned chest opens from there too ("Open earned"), because the shelf was the only other way to it. The Menu's Chests button still opens the shelf: nobody has picked a chest there yet.
- **The content rating is Mild** ([what was sent, and the judgement calls](../../docs/plan/CONTENT-RATING-ANSWERS.md)). Open to every Roblox age group; a lower one would be untrue and gain nobody. An update that changes an answer means filling it in again: the time capsule's rider does.
- **The approved page pictures are the final ones.** Redoing them from the real game was my idea; he dropped it.
- **Genre Shooter, Deathmatch Shooter,** locked by Roblox until 2027-01-19.
- He checked the starter pack's buy himself ("it's good"). The Paper Skin chest's own buy was not reported back.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. Commits by exact path. The plan's standing rule (Alan 2026-12-05): a record names its use, or it isn't built. "Maximum" now widens that for balance: name the question each record answers.

## CARRY NOTES / GOTCHAS
- **The tester's freeze is not solved** ([all of it](../../docs/playtests/2026-12-19-a-testers-four-notes.md)).
- Roblox keeps two picture lists, Home and the game's own page; both are filled. The dashboard's Thumbnails page ignores files from a browser tool; the official route works ([lesson](../../docs/workshop/lessons.md#store-and-advert-pictures-2026-12-15-the-roblox-pages-icon-and-five-pictures)).
- Under 16s can't find the game until 100 "highly engaged" players of 16 and over have played within 60 days.
- The click check's `shopchests` says the four cards are "gone" after it has pressed Trail chests: the tab remembers trails. False alarm; `chestpage` checks the card itself.
- The description's numbers (24 parts, 10 weapons, 43 skins, 33 trails, 8 goals) were recounted today; recount when any changes.

## WHAT SHIPPED / OTHER QUEUED
- `92c966731` Shop: a chest's card opens its own chances page, and its Robux price hops; an earned chest opens from there
- `5416bd8ea` The content rating is in: Mild, sent by Alan; live is 2312; next, the game's page
- `f70a9681d` Store page: the approved pictures are final, ready at upload size; the description's counts still hold
- `b7789ace4` The game's page has its name, description, genre and icon; the five pictures wait for Alan's click
- `136cb8fe7` The game's page is complete but for its video: the five pictures are on both lists
- this handoff's commit. Queued: the plan above; the marketing plan's open answers.

## KNOWLEDGE UPDATED
- Decisions: the fewest steps. Systems: economy and shop. Plans: the rating answers (with the result), store page, roadmap 28, telemetry (his new goal). Workshop: one lesson. STATE, LATEST. Memory: the First Fold note has the new name. Checker: docs OK.

## POINTERS
- Upload-size pictures: `.planning/store-page/upload/`. The click check: `.planning/clicks/`. The telemetry reader: `tools/read_telemetry.py`. How Feedback keeps its rows: [bug report plan](../../docs/plan/BUG-REPORT-PLAN.md).

## AAR
- Planned: his notes, then the starter pack and the rating form. Actual: one note, the form, and the whole game page; the live test waits for a second person.
- Went wrong: I clicked through the form's self-opening sections too fast and one answer landed on Yes; reading every answer back caught it. The answer sheet said the game had no wheel, and it has one. I offered to remake pictures he had already approved, without reading that they were settled. I said the genre locks for 3 months; it was one.
- Cost check: light. Most of the time went on the browser form and four tries at a picture box that never took a file; two tries would have been enough.
