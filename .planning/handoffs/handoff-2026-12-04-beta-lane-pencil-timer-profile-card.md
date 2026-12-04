# HANDOFF — 2026-12-04 — Pencil match timer in; quick profile card pieces uploaded, not built

**Labels:** kind=ui · lane=beta-lane · branch=main · issues= · areas=src/client/FlightHUD.luau, src/client/FoldCam.luau, src/client/MatchTips.luau, src/server/CombatService.luau, src/first/UIAssets.luau, assets/ui/hud, assets/ui/profile, .planning/match-strip, .planning/profile-sheet
**Time:** 2026-12-04 18:25 -05:00

★ START HERE: build the approved "student ID" quick profile card into the main menu (`src/client/MenuBoard.luau`, replacing the jumbled stats note) so it looks like `.planning/profile-sheet/assembled-vs-concept.png` (right side) with live stats; first prove in Studio that the torn cut-out names can be made live for any name. Done when Alan has looked at it in Studio on PC and on his phone view.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/decisions/2026-12-04-quick-profile-card.md` (every ruling). Memories: match-the-approved-concept, visual-qa-before-showing, paper-fits-its-content, text-fits-its-box, alan-does-play-checks.

## STATE (verify before acting)
- HEAD after this handoff's commit (`git rev-parse --short HEAD`), main, pushed through the hook mirror ("github: pushed"). Plain `git push` has no upstream; the hook does the mirroring.
- Tests: not run this session. Full suite in Play needs Alan's go.
- Studio (id `952c9d46-d7fb-41de-af3a-5ee58ac92374`, never the Chum-a-Chum one): all of this session's code is pushed in (FlightHUD pencil strip, MatchTips, FoldCam, CombatService, UIAssets). Place NOT saved (needs Alan's go).
- Uploads: `profile-card` 132064289603195 approved, `profile-pieces-2` 132960605131879 approved, `profile-pieces-1` 78466530402451 was "Reviewing" at handoff: check `GET assets/v1/assets/<id>` (Norton cert bundle: lessons.md "CERTIFICATE_VERIFY_FAILED"). Pencil pieces 99148098908822 / 138604207012240 approved.
- Cost this session: Codex picture jobs ~12 (~30-70k tokens each, ChatGPT plan); 4 Opus reviewer subagents ~124k+128k+123k+? tokens; Studio Play ~25 min early on; primary context ~50% at handoff.

## NEXT ACTION + PLAN
1. Studio test (Edit mock is fine) of the name cut-out made the game's way: TextLabels for "Pilotkid"/"Dart" with stacked cream copies (thick UIStroke, small offsets) + a cream band filling the gaps between letters, a soft shadow. Compare side by side with the preview. If it can't match, tell Alan plainly with the picture before building on it.
2. Build the card in MenuBoard from `UIAssets.profile` + `assets/ui/profile/ready/ProfileCardLayout.txt` (piece = sheet x y w h; shadowed pieces carry 18 px room) and the places in `.planning/profile-sheet/preview.py` (2x game size). Avatar: Roblox head shot (`Players:GetUserThumbnailAsync`) on the sky in the frame window. Bar: cream `barEmpty`, `barFill` in a clipping frame by XP share, `barOutline` on top. Our own pictures: rank badge (`ranks`), gold star (`results.goldStar`), paper stack (`shop` iconPaperSmall). Clip: `clipBack` under the card, `clipFront` over the photo, at the preview's spot. Stats/level/next/name update live; no word leaves its paper. Keep the Prestige button (level cap) working.
3. Board layout (Alan's sketch): card a little lower (room under the alphabet strip, level with the left drawing); Shop/Missions/Emotes/Rewards narrower, two by two under it; same on PC and phone. Build, then judge the empty space with Alan.
4. Show Alan in Studio (PC + phone view) with what-to-look-at; one independent reviewer pass against the concept first (brief without the expected answer).
- HOLDS (Alan's explicit go each): uploads (preview first), place save, publish (his), new mechanic/number, any change to an approved look, Studio Play while he works, no screen control, going public.
- Stop rule: when the reviewer finds nothing Alan named or that affects correctness, show Alan; don't loop.

## DECISIONS & WHY (this session; all in decision notes)
- Match timer = lilac paper pencil that stretches to its words (`2026-12-04-match-timer-pencil.md`); words 48, thin dark edge.
- Match tips: dark letters, white edge (white on yellow looked bad).
- Fold cam: cards stay above the name/refold (he tried the swap, reverted); camera 15% farther (`BACK`).
- Weapon card after a hit-then-crash fold: `CombatService` now takes the folder's last weapon for any credited death (Alan confirmed his "chased into the ground" death).
- Quick profile card: everything in `2026-12-04-quick-profile-card.md` (cut-out names, no plates; concept's light blue "My profile"; clip split; torn card edge).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md holds; memories: match-the-approved-concept, look-at-textures-before-upload, no-flat-paper-edges, fix-the-annoyance-only, codex-code-jobs-broken-new-pc (pictures only).

## CARRY NOTES / GOTCHAS
- The preview tool font is Kalam Bold from Google Fonts (`.planning/profile-sheet/fonts/`); the game uses Roblox's Kalam Bold.
- Concept avatar stand-in is gone from previews; the frame shows only sky.
- Open from the morning kickoff, not done: Alan's taps on the phone Menu scrap and Missions X; untaped Missions sheet upload; Paper + Robux buttons side by side in the Hangar; first fold gift and end-of-first-match screens.
- Lag spikes Alan felt in Studio: not looked into (offered a muted bots match recording with his go).

## WHAT SHIPPED / OTHER QUEUED
- Shipped (this session, main): 6727b8869 tips/phone strips · 3a0ebc0c5 white strip, tip words, fold cam, weapon card · 321767228 fold cam revert + zoom · 77f4f015c pencil pick · e7ffe1eb7 pencil pieces · 73efd2da9 pencil timer in game · bfecac114, 5ca3a1b56, 070d6056e, 866e20009, f869da45d, 45a3d9795, 909ab914c, 547f1c942, 614e52719 profile card previews · 8f7e9e870 card edge redraw, uploads, decisions · this handoff.
- Queued: full "My profile" page (folds, prestige, all stats) after the quick card.

## KNOWLEDGE UPDATED
- docs/decisions: match-timer-pencil, quick-profile-card (new), match-tips-slim-in-flight (later same day). docs/systems: menus-and-hud (pencil strip), tutorial (fold cam). docs/workshop/lessons.md: "Building a menu piece from a concept". state/STATE.md top rewritten. Checker: OK (322 pages).

## POINTERS
- `.planning/profile-sheet/` (concept `1-student-id.png`, `pack.py`, `preview.py`, `assembled-vs-concept.png`, `clip-compare.png`, `bar-levels.png`); `.planning/match-strip/` (pencil `build.py`); `src/client/MenuBoard.luau`, `src/client/LevelBar.luau` (old bar to replace).
