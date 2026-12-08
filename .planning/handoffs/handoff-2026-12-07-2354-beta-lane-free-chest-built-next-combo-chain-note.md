# HANDOFF — 2026-12-07 — Free chest built and paying (live join untested); next the combo chain's how-it-works note

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/client/MenuBoard.luau, src/client/InviteFriends.luau, src/client/DevTools.luau, src/client/MenuController.luau, src/server/RoundRuntime.luau, src/server/ProfileService.luau, src/server/ProfileRuntime.luau, src/server/HangarService.luau, tests/unit/FriendsSave.spec.luau, docs/systems/economy-and-shop.md, docs/workshop/lessons.md
**Time:** 2026-12-07 23:54 -05:00

★ START HERE: Goal: a public beta that can reach the charts and go well. Next (Alan's pick, 2026-12-07): write the **combo chain** how-it-works note for his OK, before any code: rewards within about 4 s chain into "xN" and pay a bonus when the chain ends (5% a step, up to 25%; backlog B1), and hit sounds rise in pitch as hits chain (H3). Done when Alan has OK'd the note (then build, Studio check, his Play check).

> Read on demand: CLAUDE.md → this file; then [decision: before the beta](../../docs/decisions/2026-12-07-before-the-beta-engagement.md), [backlog B1/H3/C1](../../docs/plan/RELEASE-BACKLOG.md), `player-psychology` and `design-theory` skills before the note/any screen. Memories: plan-before-building-features, audio-picks-links-and-studio, mute-studio-tests, alan-does-play-checks, prices-need-other-games-first (if any number touches buying).

## STATE (verify before acting)
- HEAD `fcd601952`+ this handoff's commit on main, pushed (hook pushes to GitHub). Skins lane commits land on main too. Confirm: `git log --oneline -3`.
- Tests 917/917 in Play (2026-12-07 23:4x). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper, id from `list_roblox_studios`; it changed mid-session after Alan reopened): Edit, scripts match HEAD (pushed with `tools/studio_push.py`, paths need the `game.` prefix), DevMute clear. Alan saved/published at some point this evening; the latest server fixes (f8168dc4d) are pushed to Studio but **not confirmed published**.
- Still Studio-only local pictures: `welcome/banner.png`, `prize/paper.png` (don't publish without them uploaded or the banner/sheet show blank).
- Cost this session: agents 1 web-fetch (~23k tokens, Roblox GroupService docs, resumed once); about 15 short muted Play runs of mine; primary context ~55% at handoff.

## NEXT ACTION + PLAN
1. Combo chain note (moment + feeling, 1-2 principles with strength, numbers flagged as his call, what we measure) → Alan's OK → build → Studio check → his Play check. Sounds: pick from licensed candidates, 3 in the moment with a dev button to cycle (his rule).
2. Then, each with a how-it-works note first: bots at the players' skill, room liveliness; the store page last. Before the beta: a second try at the shelved aim-cheat recording.
3. When Alan can: **live test of the Free chest** on a non-member phone after a publish (leave CatNap Games, open the game, tap Free chest, Join → the prize card should open as a trail within seconds, Free chest gone). If it fails, the server log says `Group chest: ...`.
- HOLDS (Alan's go each): any new mechanic or number; uploads (preview first: banner, cream sheet, a trail chest picture with the rainbow sticker); place saves; switching sales live / renaming products; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted, never stop his Play).
- Stop rule: one design pass per screen on a real screenshot, then it goes to Alan.

## DECISIONS & WHY (this session)
- **Free chest = look C** (Alan): rays + pulsing FREE! burst + green "Join our group" strip + "Ideas · Feedback · News" on a Gift Calendar torn plate. Chest and Chests moved up 95. Rays drawn over the strip (Alan: light from behind the chest). Phone = the same look at 1.15x, friends tag moved under Rewards (Alan wanted the reasons kept on phones; they read at ~10 pt).
- **No gift note for the group** (Alan: "ugly", piled with "You have a chest waiting!"): tap → the chest prize card alone; the group's reward no longer goes to GiftMoment's inbox. A member paid on arrival gets the chest in stock + the normal "chest waiting" note. RewardNotice never opens over a gift moment.
- **Why the sister got nothing:** the reward queue only stepped during a match (from `earnings()`); now every server step. Also `IsInGroupAsync` is cached per server session → falls back to `GroupService:GetGroupsAsync`.
- **Studio test** (Dev > Rewards > Free chest (group)): skips Roblox's join box (Studio can't join; its box hides from screenshots and waits), sends `groupJoined` with `true` → real membership check → `groupReward` with `again` (Studio + Dev only).
- Live join box itself is unverifiable in Studio (Alan owns the group). Alan: "we can't test it, let's move on".

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `design-theory` checklist after every UI piece; `player-psychology` for the combo chain note; memories above.

## CARRY NOTES / GOTCHAS
- The game's trail Paper chest print is a plain grid box (no rainbow sticker the shop picture has): reads weakly on the Free chest. A new print = upload, Alan's go.
- Studio's join box (`PromptJoinAsync`) stays open invisibly in Studio and blocks a second prompt: stop Play to clear it.
- `studio_push.py` needs `game.`-prefixed paths and Edit mode (stop Play first).
- The Gift Calendar opens on Play; close it with its Close button (hiding the ScreenGui leaves the menu thinking it's open, and the board stops updating).

## WHAT SHIPPED / OTHER QUEUED
- 54be14e47 Free chest on the main menu (Alan's pick C): join the group, a Paper chest opens as a trail; chest and Chests move up; phone layout; Studio dev button
- e9faf8ac8 Free chest: same look on phones (friends tag moves under Rewards), rays over the strip, server re-checks membership after a join
- abc0e7cdd Group chest: server checks a fresh group list after a join (Roblox's member answer is cached all visit); a second tap retries
- f8168dc4d Group chest really pays: rewards go out at the main menu too (they waited for a match); Studio test runs the real server check; no gift note over the prize
- fcd601952 Lesson: rewards outside a match need the queue stepped
- (skins lane commits in between are not this lane's: 9fa14641a..c8780d8db.)
- Queued, Alan's go: the two picture uploads; a trail chest print; the `DailyGift` string id; place save; publish; the live Free chest test.

## KNOWLEDGE UPDATED
- economy-and-shop (Group paragraph: Free chest, delivery fix, cache fallback, Studio test); lessons.md (group membership cached per session; rewards outside a match need the queue stepped); STATE beta line. Checker: OK (357 pages).

## POINTERS
- `src/client/MenuBoard.luau` (Free chest block), `src/server/RoundRuntime.luau` (`checkGroup`, `Runtime:step` reward queue), `src/server/ProfileRuntime.luau` (gift inbox), `.planning/free-chest/` (looks and screenshots).
