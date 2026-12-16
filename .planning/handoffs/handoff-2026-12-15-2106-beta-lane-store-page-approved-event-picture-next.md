# HANDOFF — 2026-12-15 — The Roblox page is approved piece by piece (title, icon, five pictures, words, rating answers); next, talk about the event picture

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=docs/plan/STORE-PAGE-PLAN.md, docs/plan/CONTENT-RATING-ANSWERS.md, docs/research/STORE-TILE-RESEARCH-2026-12-15.md, .planning/store-page, src/client/HangarChests.luau, src/server/ProfileRuntime.luau, src/client/DevTools.luau
**Time:** 2026-12-15 21:06 -05:00

★ START HERE: Goal: everything the Roblox page needs is ready to upload on Alan's go. Opening action: tell Alan in plain words
what a Roblox "event" and its picture are (he asked: "I don't even know what that is"), show him a real game's event so he sees
where players meet it, then talk ideas with him. Done when he has picked an idea, or said no event picture is needed.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file. Then only what the step touches: [store page plan](../../docs/plan/STORE-PAGE-PLAN.md)
> (its "Event listing" part has the approved words), [his rulings](../../docs/decisions/2026-12-15-experience-page-starts-now.md).
> Memories: store-pictures-show-the-fight, body-parts-joined-real-sizes, fix-reviewer-findings-before-showing, no-surprise-desktop-control.

## STATE (verify before acting: state drifts between sessions)
- Code HEAD `3d5db5a8a` on main, pushed (the commit hook pushes; this handoff's commit follows). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 969 passed, 0 failed on `8c2297339`. Since then one code change of mine, `HangarChests.luau` (a number's digits), checked only with
  the Luau program outside Studio. Re-run in a Play, Server side: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- **First Fold (place 132768925825316) was in Play at 21:05, used by the marketing session** ("Pre-beta game marketing research",
  `local_1da7f235-a0d2-47c7-9f87-5ccd4d764850`) to film Outnumbered. It asks to be told before anyone uses the window. Alan: "let it film".
- **Alan has been told not to publish First Fold until Claude has checked the window.** At about 18:50 all 284 scripts in it matched `8c2297339`;
  it has been filmed in since. It is a Team Create place: every change in Edit saves itself to the cloud draft.
- Not in First Fold yet: the new `HangarChests.luau`.
- Cost: four Opus picture reviews (186k, 157k, 171k, 192k tokens), five small web readers (about 200k together), about 45 Codex pictures
  (his ChatGPT plan, about 41k tokens each). No money. This session compacted twice and was at 61% when Alan called the handoff.

## NEXT ACTION + PLAN
1. **The event picture** (START HERE). What it is: Roblox lets a game post an event, like a party invitation: a card with its own picture,
   title, text and start time, with a Join or Notify Me button. Ours is the beta launch; words approved. Claude's idea, not yet
   discussed: the time capsule box on a desk, a player leaning in. The capsule's prize stays a vague "secret" (his ruling).
2. **When the marketing session says First Fold is free:** compare every script with the repo, copy in `HangarChests.luau`
   (`tools/studio_push.py`), look at the chest prize list on PC and a phone size (0.0016667% must fit its column), then tell
   Alan it is safe to publish. He publishes, restarts servers and tries the three test-account Dev buttons.
3. **His playtest notes** then go in `docs/playtests/`: LAUNCH after joining, the aim switch, Swift Fold's Lift, the standings strip, the
   Paper count in Customize, the chance bar, the Robux buttons, the test account.
4. **Final page pictures** from the real game, matching the five approved ones and the icon (needs First Fold free).
5. **Two page videos** from the clips session, cut to Roblox's page rules (it has been told).
6. [Roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 18 (phone aim guide, design needs his OK), 19 (abacus boxes), 20 (frame rate), 21 (chest digits, step 2 here).

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or
numbers he hasn't asked for. Never press a Robux button. He fills in the rating form and the account pages himself.

## DECISIONS & WHY (this session; his words are in the decision note)
- **Title:** `Fly, Fight, Paper Plane Dogfights [BETA]`, his own wording: search for "paper plane" finds it, no word twice. The game, logo,
  description and event stay "Fly Fight Paper".
- **Pictures show how the game is played**, in our real room, nothing untrue; skins only as planes in a fight; each one different.
  In: got one (B), look up, the giant reaches in, winners, street chase; icon: the giant face. Out: plane into Dragon, launch, pencil.
- **No main picture:** Roblox tests up to five on Home by itself; the icon has no such test. The page holds 10 pictures and videos.
- **No emojis, no beta dates**, the capsule's prize only hinted at.
- **Rating:** answers written; one question is enough to open at 16+, the whole form is needed for younger players. The "sneezed on" line
  stays ("i think it will be fine"). Redo the form when the Noob Blade comes out.
- **His account meets every rule for all ages** (ID, 2-step, Premium over 2 months). Left: the rating and 100 engaged players of 16+.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (one writer per file, push after every commit, look at the game) and the global rules (plain words, safe downloads).
- Any picture: reviewer first, faults fixed, then Alan. Check arms join shoulders and sizes match the game before he sees it.

## CARRY NOTES / GOTCHAS
- **The context reminder missed this session, partly.** It fired at 40% (16:52) and Claude kept working; after the two compactions it
  did not start over, because its "already said" marks are kept for the whole session. Proposed fix, waiting on Alan's OK, one line in
  `~/.claude/hooks/context-reminder.mjs` before `let tier;`: `if (fraction < SOFT) { state.soft = state.mid = false; state.firmCalls = 0; }`
- Making pictures: `.planning/store-page/make/` (`run.sh`, the shared brief `style.txt`, `plane_pose.py`, real-plane sheets). Blender is at
  `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`. Lessons: [store and advert pictures](../../docs/workshop/lessons.md#store-and-advert-pictures-2026-12-15-the-roblox-pages-icon-and-five-pictures).
- Roblox may refuse a picture with planes being shot down in a classroom ("weapons in or near schools"); Alan knows.
- The 657 comparison pictures of other games are in this session's scratch folder only; Defender found them clean.
- Other lanes leave uncommitted files in the checkout: commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- Code: `8c2297339` a test account on Alan's live account (unlock everything, +100,000 Paper, real profile back) · `3d5db5a8a` tiny chest chances with enough digits.
- Store page: `6f1b61774` research and plan · `8485ab214` description and event words · `119870eef` words without emojis · `a74ada7f1` pictures show the
  fight · `32728b9a4` B picked, four more · `39f5a76c4` three approved, two refused · `fb687dc0a` winners, chase, icon · `fa729581e` all approved,
  video rules · `14e807268`, `40514c52c`, `bf354f071` the title · `5f8198db2` rating answers.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New: `CONTENT-RATING-ANSWERS.md`, `STORE-TILE-RESEARCH-2026-12-15.md`, the decision note. Updated: store page plan, roadmap, HOME, STATE, economy and
  shop (chest digits), lessons (store and advert pictures). Playtests: none this session. Checker: docs OK, 445 pages.
- Memories added: store-pictures-show-the-fight, body-parts-joined-real-sizes.

## POINTERS
- Approved pictures: `.planning/store-page/` (got-one-B-town, look-up, the-giant-reaches-in, winners, street-chase, icon-giant-face, whole-set-among-real-tiles).
- [Rating answers](../../docs/plan/CONTENT-RATING-ANSWERS.md) · [What gets a tile clicked](../../docs/research/STORE-TILE-RESEARCH-2026-12-15.md) · [saving](../../docs/systems/saving.md) (test account).
