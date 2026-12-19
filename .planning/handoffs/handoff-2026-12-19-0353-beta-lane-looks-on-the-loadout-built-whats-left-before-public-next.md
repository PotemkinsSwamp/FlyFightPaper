# HANDOFF — 2026-12-19 — Beta lane: skins and trails belong to the loadout (built and checked); next, with Alan: what is still needed before the game goes public

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/shared/LooksRules.luau, src/shared/ProfileSchema.luau, src/server, src/client/WearPicker.luau, src/client/HangarStage.luau, src/client/DeskHangar.luau, tests/unit, docs/decisions, docs/playtests, docs/systems
**Time:** 2026-12-19 03:53 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action, Alan's ask: **"Next session, we'll talk
about what we need before beta. Like before launch. Like putting the game public. What's still in our backlog, what
are we missing."** Put the whole list in front of him in plain words, each item with where it comes from and checked
against the code and the git history first. Done when he has the list and has said the order.

> Read on demand: AGENTS.md → this file → `docs/plan/BETA-ROADMAP.md` (its bars and section 1b) → the backlog and
> Update 1 pages it links. Memories: whats-left-includes-deferred-lists, whats-next-list, count-everything-in-beta,
> beta-feels-finished, explain-plans-in-text, plan-before-building-features (its 2026-12-19 line), honest-time-estimates.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `255c13157`; pushed by the hook. `git log --oneline -6`.
- Tests: **1,049 passed, 0 failed**, run inside a Studio Play. The outside runner
  (`FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`) stopped at the Steam lane's `make_pack.py`,
  which was mid-edit (its ShopScreen rule found no line): their file, left alone. Try the outside runner first; if it
  still stops, run the same loop in Studio ([how](../../docs/workshop/testing.md)).
- Studio First Fold: Edit, sound on, phone simulator off, nothing saved, Rojo carries today's code. Only in the editor:
  the 12 hangars 95 long, `Assets.HangarBoards`, `ServerStorage.ClaudePreview` and `ServerStorage.ClaudeShowroomPreview`
  (**remove both before any save**).
- **The save's number is 24** (was 23): a publish needs the servers restarted. Studio Plays use mock saves; no real
  save has been written at 24.
- Cost: one Sonnet helper (the tests, about 90,000 tokens), seven short muted Plays of mine, no uploads, no saves, no
  Astra. Primary context about 60%.

## NEXT ACTION + PLAN
1. **The what's-left talk** (above). Known pieces to check and bring, not a finished list:
   - Roadmap 1b still open: the phone aim guide's hook (off: it would not let go; fix in its decision note), the
     12-plane frame rate at the very end, save + publish + a live test with two real players.
   - His looks owed on built things: the first-buy Paper pack cards (Shop > Paper), the first visit's new order
     (Dev > Account > First visit), the four tips for a lost player.
   - Mine, agreed earlier: every Training lesson played and its stale steps fixed; the desk and match screens at
     1366 x 768; the four small shared hangars; two players at once.
   - The roadmap's bars, Update 1's list and the backlog's Take rows (the memory says where; each with its source).
   - Store page and rating questionnaire (parked until right before release), marketing answers, voice with two mics.
2. Then build in the order he picks.
- **Stop rule:** the showroom and the looks change are closed ("It's pretty good to me"; the phone writing "it's fine.
  Let's move on"). No more checks or passes on them unless he raises something.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking
the screen beyond check Plays, new mechanics or numbers he hasn't asked for. Never press a Robux button. Codex only
for pictures and big visual work unless he asks; Astra not needed for this ("unless you need a concept image").

## DECISIONS & WHY
- **A skin and a trail belong to the loadout, not the account** (his ruling, against my recommendation to keep it):
  "that's how it was always supposed to be. It's just you never asked." Owning stays the account's.
  [Decision](../../docs/decisions/2026-12-19-looks-belong-to-the-loadout.md).
- **Stored beside the builds, not inside them** (`looks.worn[plane]`): saving a build, a prestige and the test account
  all replace the build tables, which would have dropped a skin kept inside one.
- **A chest prize's Wear asks which loadouts**, each as its photo and name (his design, his note mid-build).
- **Two loadouts with the same parts are two planes:** the pit stop swaps between them (`ServiceRules.onDesk`), found
  in the checks.
- My picks, in STATE for his review: the pop-up offers the five loadouts only; the picked one starts ticked; a ticked
  photo tries the skin on; a lesson's training plane wears the picked plane's look.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; who owns a thing is asked before building; honest time estimates; Alan does the Play checks unless he
  hands them to me; mute my Plays; add files to a commit by exact path (the Steam lane commits here too).

## CARRY NOTES / GOTCHAS
- **My misses:** the account-wide skin was never asked of him; I quoted 2 to 3 hours for about one. Both in memory.
- Not looked at: moving skins other than Shark Jet and Dragon on the floating plane; the Tour's steps 6 to 15 (the
  unchanged Customize page); the same-parts pit stop swap after a real landing (rule tested, not flown); a Range
  build wearing its own skin.
- Not built, only if he asks: the picked plane flying down from its pegs; a locked preset's plane darkened.
- A bot's challenge note can pop over the Customize page opened from a desk (seen once; as before, not new).
- Phone taps through the Studio tool: `AbsolutePosition` + 59 across on the iPhone 16; set the device in Edit first.
- A tap right after closing the Gift Calendar is lost: tap the menu button twice in a test.
- From before: `state/STATE.md` is far over its 60-line rule; the weekly goals pay 1,000 where old words said 2,000.

## WHAT SHIPPED / OTHER QUEUED
- `32a59734f` the wheel turns from anywhere you grab it (the drag follows the pointer off it)
- `c68935784` a skin and trail belong to the loadout; a chest prize's Wear asks which loadouts (`WearPicker`,
  `PlanePhoto`, save number 24, tests)
- `255c13157` pit stop swaps between same-parts loadouts; the showroom's owed checks written up
- this handoff's commit: his phone ruling, the test-runner note, STATE, LATEST
- (`b1e61e917`, `3bc39caf8` are the Steam lane's.)
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Systems: planes and hangar (new section "A look belongs to the plane"; Code table: `WearPicker`, `PlanePhoto`).
- Decisions: looks belong to the loadout (new, indexed); the hangar-scene note's open question closed.
- Playtest: the showroom note (his second look, the owed checks, his phone ruling).
- Lessons: a drag is followed from the whole screen, not its button. Testing: the outside runner and the Steam lane.
- STATE: top bullet. Memory: plan-before-building-features and honest-time-estimates (one line each).
- Checker: docs OK (482 pages).

## POINTERS
- Code: `LooksRules.plane` / `worn` / `wear`, `ProfileSchema` (the 23 to 24 step), `FlightService:looksFor`,
  `RoundRuntime` `flight.selectedLooks`, `HangarService` "wearLook", `WearPicker.show`, `HangarStage` (the grabs).
- Pictures: `.planning/looks-per-loadout/` (pegboard, pop-up, Pit stop sheet, the two phone shots).
- The list's sources: `docs/plan/BETA-ROADMAP.md`, `docs/plan/STORE-PAGE-PLAN.md`, `docs/plan/MARKETING-PLAN.md`,
  `docs/plan/CONTENT-RATING-ANSWERS.md`.

## AAR
- Planned: his ruling on skins and his look at round 2, then the owed checks. Actual: he ruled the other way from my
  recommendation and named the wheel's edge; both built in about an hour, the pop-up reshaped on his note (photos),
  the checks run, one real gap found and fixed there.
- Why the detour existed at all: skins were built per account without asking him.
- Same next time: fix the plain fault first, build the ruling at once, check in muted Plays, one helper for a
  fully specified test update. Differently: ask who owns a thing before building it; quote the low, honest time.
- Cost check: fair. The checks paid for themselves (the same-parts swap would have reached players).
