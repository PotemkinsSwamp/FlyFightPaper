# HANDOFF — 2026-12-22 — hits you can feel and planes that right themselves: talked through, written as a plan, not built

**Labels:** kind=docs+product · lane=growth-lane · branch=main · issues=none · areas=docs/plan, docs/playtests, src/server/MatchRecord.luau
**Time:** 2026-12-22 22:47 -05:00

★ START HERE: Keep talking with Alan until the [hits and upright plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md) is one he agrees to: take its "Still to settle" list one question at a time, with a recommendation each. Done when every line there is ruled on in his words and the page says "agreed". **He said no building in that talk, and not on the backlog;** the first thing to build after his yes is the sample: the starter plane coming apart in FFP Test.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the plan above. Memories: compare-with-the-same-kind-of-game, effect-beats-before-building, audio-picks-links-and-studio, plan-before-building-features, one-skin-across-parts.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed"). Several sessions share this checkout: commit by exact path. `docs/plan/MARKETING-PLAN.md` holds another session's uncommitted edit: leave it.
- **Public game:** 2428 live at 22:46, nothing newer published. Check: `python tools/place_versions.py`.
- **Tests:** 1,165 passed, 1 failed (`FlightService.spec` Shapecast, the Steam engine's own gap, known). Run about 22:20, before the beta lane's `8b3cfd4d4` and `f1b21815c`. Re-run: `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`.
- Nothing of this session is running (its 20-minute record counter was stopped). No Studio, place, account, ad or page was touched.
- Cost last session: no helper agents; one long chat on Opus 5.6, at 40% of its room (about 404,000 tokens) when this was written.

## NEXT ACTION + PLAN
1. **The step above.** Where the talk stopped: he asked for random bites ("multiple spots and whichever ones fall off are random") and said "we're going to keep refining it into a plan". Not answered yet: the half-second upright rule, his own gun louder, the hit sounds, when bites start and how many, the quick return after a crash.
2. **The walls, once about 100 first matches are in on 2428 or later:** set them beside the 119 before (36% still there at 3 minutes; 43 people). A first match is a pilot with `matches` = 0; stay = `left.t`, or the match's `secs`; split by `version`. At 22:46 there were 22: [the numbers so far](../../docs/playtests/2026-12-22-the-first-strangers.md). His paid Earnaldo testers may be mixed in: ask when they ran, or name it.
3. **2026-12-25, the ad's count** (rule on the [ads page](../../docs/research/ROBLOX-ADS-2026-12-22.md)), then the [$2,000 proposal](../../docs/research/GROWING-THE-GAME-2026-12-22.md#the-2000-in-order-a-proposal) as the 3-minute number allows; he has not ruled on it.

**Holds, his explicit go for each:** building any of the plan, uploads (every cut piece is one), publish (say which game), place saves, spending, ads, account, group or page changes, messages or posts, anything with Earnaldo, taking his screen or mouse, recording his PC.

## DECISIONS & WHY (this session)
- **Full loops stay** (his click, asked against "a half loop that ends upright"). So a plain "upside down too long" timer is out: a loop is told apart by one pull that began right side up.
- **Bites, never whole wings or tails; looks only; random spots.** His drawing and words are on the plan page. It replaced Claude's falling wingtips, and with it the idea that 7 big skins are easy because they have loose parts.
- **Real Plane Damage is the example for hit feedback only.** Its crashing was turned down the same evening ([ruling](../../docs/decisions/2026-12-22-crashes-stay-as-they-are.md)); not a contradiction.
- **The quick return after a crash is not agreed and not dropped:** he wants to keep talking about it. It sits as step 6, "proposed", in the [beginner wins plan](../../docs/plan/BEGINNER-WINS-PLAN.md). Why it matters: new players quit seven times as often in the 10 s after going down as before their first crash.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, bad news first), the memories above.

## CARRY NOTES / GOTCHAS
- **Tell him first: the walls look better than Claude told him at 22:20.** "Not cutting crashes" came from 11 players. With 22 it is about a third fewer crashes (0.66 a minute against 1.0), but more get shot down (0.26 against 0.07), mostly planes the walls had already hurt. Next time, wait for the 100.
- `MatchRecord` now keeps where a leaver was (`left.state`; it always said DESTROYED). It counts from the next publish on, so older records can't be compared on it.
- The bites come after the beginner bots: today the middle new player lands 6 hits, too few to see a plane come apart.
- The beta lane is changing `FlightService`, `CombatEffects`, `FlightHUD` and the bots: check with it before touching those.
- `GeometryService:FragmentAsync` on models is a Studio beta feature (Roblox's guide, updated 2026-12-18): check again before cutting by hand.

## WHAT SHIPPED / OTHER QUEUED
- `4959b9dd7` New players quit in the ten seconds after a crash, seven times as often as while flying: a proposal for a shorter wait; the record keeps where a leaver was
- Then this handoff's commit: the hits and upright plan, his drawing, the walls' corrected numbers.
- Queued: the plan above; the one-tap question, group posting and watching five new adults play, all offered and not answered ([handoff before](handoff-2026-12-22-2215-growth-lane-research-done-measure-the-walls-next.md)).

## KNOWLEDGE UPDATED
- New: the hits and upright plan. Updated: the first strangers (when they quit; the walls so far), beginner wins plan (step 6, proposed), HOME, STATE. `tools/check_docs.py`: OK, 548 pages.

## POINTERS
- His drawing: `.planning/hit-feedback/alan-paper-bites-2026-12-22.png`. Hits today: `src/client/CombatEffects.luau` (`marker`, `notify`, the shreds under half health), `src/client/Audio.luau` (`hit`, `Audio.loud`). Pieces in the air: `src/client/PlaneDeaths.luau`. Upright: `src/shared/FlightRules.luau` `levelAim`, `src/client/FlightController.luau` (`lastSteer`). Parts: `config/skin-pieces.json`, `config/skin-shapes.json`.
