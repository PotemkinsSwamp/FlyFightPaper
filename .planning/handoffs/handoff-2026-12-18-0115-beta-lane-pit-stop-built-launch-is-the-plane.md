# HANDOFF — 2026-12-18 — Beta lane: the free pit stop and its sheet are built (compiled, not run); Alan's new calls: the plane is the launch, a wrench on Pit stop, bigger words

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, src/shared, tests/unit, docs/decisions, docs/systems, docs/vision, state
**Time:** 2026-12-18 01:15 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: rebuild the desk row to Alan's 2026-12-18 rulings
([decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md), "The launch, the look and the words"): no LAUNCH
button (tap or flick your plane, or Space/Enter/A, all playing today's throw unchanged; a flick draws a crayon swoosh; a plate
under the plane, "Tap or flick your plane to fly", with the safety time), Pit stop in the bottom-left corner, Repair
bottom-right when hurt, every word at least about 18 points on a phone and 30 pixels at 1080p. Done when it compiles, then
(with his go) one Play run shows desk and sheet at PC and phone size passing the design checklist, and he has looked.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [the decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md).
> Code: `src/client/DeskHangar.luau` (row + sheet), `src/client/TornPaper.luau` (paper dressing, now shared with the
> scoreboard), `src/client/LaunchThrow.luau` (the throw a tap/flick starts), `src/client/FirstVisit.luau`. Memories:
> design-theory skill, text-fits-its-box, written-on-the-paper, load-first-reuse-art, codex-prompts-alan-runs,
> assembled-preview-before-upload, plan-before-building-features.

## STATE (verify before acting)
- HEAD `12136547c` on main (code + docs), plus this handoff's commit. Confirm: `git log --oneline -3`. Pushed by the hook.
- **Tests not run this session.** 1,029 passed last on `6cf2e9620`. New: one pit stop test in `tests/unit/Service.spec.luau`.
  The hidden PC copy can't start again ("DllNotFoundException: luau", Windows Smart App Control; Alan's rule: no
  workaround), so tests need a Studio Play on the server side: [testing](../../docs/workshop/testing.md).
- Studio First Fold is in Edit with this session's code synced by Rojo (unsaved). Rojo is stopped now. Every changed file
  compiled there (`loadstring` of each Source, 13 files + the spec). Nothing saved, uploaded or published.
- The other Studio window (ThreeMaps-FlightTest, in Play) is not ours: leave it alone.
- Cost this session: no helper agents, no Codex, no Play; Studio Edit only; chat ended at about 42% of its window.

## NEXT ACTION + PLAN
1. **Rebuild the desk row** as in START HERE. The tap target is the plane's screen box (padded to a 46-point tap); the
   swoosh is a screen-space crayon line, cosmetic only. Keep Space/Enter/A as one-press launches. FirstVisit: its "launch"
   step points at the plane ("Tap or flick your plane"). The tutorial's landing step spotlights `PitStop`/`Repair` already.
2. **Bigger words on the sheet**: the phone sheet was laid out at 13-17 points; relayout to about 18 points minimum (grow
   papers, drop words before shrinking them). PC words up from 24 to 30+ pixels.
3. **The wrench**: Codex draws 2-3 crayon wrenches on see-through sheets (no wrench art exists); show them on the Pit stop
   button beside the words; his pick, then his upload go.
4. **Play check, with his go** (a Play takes his screen while he is at the PC): the 1,029+ tests on the server; desk and
   sheet at PC and phone size (phone simulator, ActualResolution capture, which also proves the game isn't blurry on a
   phone); tap everything; a real pit stop while hurt (share kept, streak kept, LAUNCH waits "Folding..."); a pick before
   the first launch swaps at once; Customize and Fresh plane from the sheet; Menu's red count; friends tag corner on a phone.
5. His look. Then (from the earlier plan) the live checks with RBXHitman17 after his publish; the 12-plane frame rate last.
- **Stop rule:** one fresh-eyes design pass on the built screens; fix only house-rule breaks (overlaps, words off their
  paper, small words) and spec misses.

**Holds, his explicit go each:** uploads (the wrench), place saves, publish, the live testers' list, the shop and prices,
taking the screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **The rule** (his yes, with two changes): health and wear as a share, safety clock runs on, only at your desk, Fresh
  plane stays. **No** to carrying reload waits. Damage credit: "no to that, only if they dont heal possibly": built as the
  swap changing nothing and a repair clearing it (as on any plane). Mine to confirm with him if he meant the swap clears it.
- **Lift and Boost fill on a swap**: landing already fills them, so carrying them would only add rules.
- **The plane is the launch** (tap or flick): he wanted "something more interactive than just pressing a button", no skill
  check, no hold ("inconveniencing" fast players), the other way obvious. A pull-back throw driving the animation was
  turned down as too much work.
- **Wrench on Pit stop** "that's how people intuitively know what pit stop means"; the strips read as flat and older
  than the newer screens.
- **"Low resolution on mobile"** was the mock-up: its phone backdrop is a 1x phone screenshot (852x393) blown up. Prove
  the game is sharp with a real phone capture in the Play check.
- **No overlaps** (his message): only the "Flying" tag may sit over its photo. The title, tabs and X got their own room.
- **Phone stats on plain cream paper**: the notebook's ruled lines sit too close at phone size for rows to stand on them
  (written-on-the-paper rule); the PC sheet stands its rows on the ruled lines.
- **Profile code untouched**: old saved refold intents are still refunded on load (`ProfileService`), so its refold ops stay.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, the global rules, design-theory before any screen, words fit their paper, torn edges never stretched
  (`TornPaper.dress`), load-first-reuse-art (the wrench is the one new picture).

## CARRY NOTES / GOTCHAS
- The row and the sheet use stages of 1920x1080 (PC) and 852x393 (phone) scaled to the safe area (`ScreenInsets`
  DeviceSafeInsets); the dim extends past it (`ClipToDeviceSafeArea` false).
- The sheet is its own ScreenGui `PitStop` (DisplayOrder 11); Root `PitStopOpen` hides the friends tag.
- Fly this sends `selectPreset`/`selectClass` then `service refold` on the same remote (ordered); before the first launch
  the select already swaps, and the refold returns quietly.
- ViewportFrames can't turn: photos tilt, their plane views don't (the camera rolls instead), as the old desk did.
- The weapons line's `LineHeight` on the PC stat sheet is a guess for Kalam: check its two lines sit on the ruled lines.
- `PaperUI.popIn` is reconnected each time the row rebuilds for a phone/PC switch (small leak, rare).

## WHAT SHIPPED / OTHER QUEUED
- `12136547c` The desk becomes a free pit stop (built, compiled, not yet run in Play)
- This handoff's commit (handoff, LATEST, STATE).
- Not committed: the mock-up artifact and `.planning/desk-menu/mockup/` (unchanged this session).

## KNOWLEDGE UPDATED
- Decision: status, "The rule", "The launch, the look and the words". Systems: desks-and-service (what the player sees,
  the pit stop rule, code table), menus-and-hud (where it stands, `TornPaper` row), planes-and-hangar (Save & fly free).
  VISION: the refold lines. STATE: first line. Checker: docs OK (463 pages).

## POINTERS
- Mock-up (layouts and the sheet he picked): `.planning/desk-menu/mockup/site/index.html` (serve it locally), artifact
  https://claude.ai/artifact/FQGQwkcRe5tqPUFFRFc4bP. Throw beats: [launch throw](../../docs/workshop/launch-throw.md).
