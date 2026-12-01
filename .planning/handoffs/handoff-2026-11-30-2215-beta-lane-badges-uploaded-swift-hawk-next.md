# HANDOFF — 2026-11-30 — Rank badges: look settled, 8 of 10 uploaded; Swift and Hawk get a 7-point star; matches counted

**Labels:** kind=ui+product · lane=beta · branch=main · issues=none · areas=assets/ui/ranks, .planning/ranks, src/server/RoundRuntime.luau, docs/decisions/2026-11-30-ranks-by-level.md, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-30 22:15 -05:00

★ START HERE: Goal: ranks you can see, as Alan ruled. First: redraw ONLY the back star of Swift and Hawk (blue, now 6 points = reads as a Star of David) with 7 points, same everything else and the cream edge (Alan's pick B); show Alan the two at real size beside the other eight; upload on his go. Done when all ten badge ids are in `assets/ui/ranks/uploads/`. Then build ranks.

> Read on demand: AGENTS.md → this file → [ranks decision](../../docs/decisions/2026-11-30-ranks-by-level.md) (every ruling, the look, the analytics). `design-theory` and `player-psychology` before showing anything. Memories: assembled-preview-before-upload, visual-qa-before-showing, look-at-textures-before-upload, codex-code-jobs-broken-new-pc, alan-does-play-checks, mute-studio-tests.

## STATE (verify before acting)
- HEAD `3dd82a614` + this handoff's commit on `main`; pushed by the commit hook (GitHub copy via `github-snapshot`; `main` has no upstream, that's normal). Confirm: `git rev-parse --short HEAD`.
- Tests: 819/819 last run 2026-11-30 (before this session); NOT re-run since the `RoundRuntime` analytics line (compile-checked in Studio only). Re-run in Play on the Server before Alan publishes: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: FlyFightPaper open in Edit (also Alan's Chum-a-Chum Studio: never touch it), DevMute cleared, device simulator off, preview gui and temp textures deleted, Rojo not running, nothing saved.
- Cost this session: 6 Codex picture jobs ≈ 203k Codex tokens (Alan's plan); 1 Opus reviewer (131k, then 155k on its second look); 1 muted Play run (~4 min); ~65 min; my context ~42% at handoff.

## NEXT ACTION + PLAN
1. **Swift + Hawk redraw** (Codex picture job, no-other-tools brief; sources `.planning/ranks/cutv5/05-swift.png`, `06-hawk.png`; style `sheet5.png`). Then `rim.py` for the cream edge, a real-size check (Studio method in lessons), Alan's look, upload with `tools/ui_pieces.py ranks --keep-size --upload` (256 px sources in `assets/ui/ranks/source/`; Norton CA bundle needed, lessons). Commit the Codex output before processing.
2. **Build ranks** (the decision's list): rank from level (every 5); badge before the name over planes (`FlightService` PilotName billboard, 20 px), kill feed (32 px; slips grow ~450 → ~530 so words keep size 25, never shrink), report card rows, winners' stand; own screens "Dart · Level 12" (stats card: badge beside "Level 12", per the reviewer; corner read as a Paper coin); level-up note "RANK UP!" every 5th level; report card "Next rank: X in N levels"; bots ranked by skill; prestige stars under the badge. A `ranks` block in `UIAssets` with the ids. Play check PC + phone; one review; Alan's look.
3. Then come-back reminders (how-it-works note for Alan's OK first). Still open from friends: an invite to a brand-new account never tried live.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control.
- **Review stop rule:** one independent review per new picture set or screen; when only trade-offs remain, show Alan with that list.

## DECISIONS & WHY (this session)
- Look: round paper discs → Alan sent a small military emblem: "something cool looking like this, layered, multiple points". Now layered cut-paper emblems: star points climb 4/5/6/8/12, laurels from Swift up, gold laurels on a crimson burst for the top two (bronze-gold came out brown: house rule against brown). Alan: "those look good".
- Option B (cream die-cut edge) chosen by Alan after the real-size preview: badges lost their outline over dark plane stripes.
- Falcon redrawn twice (gem, then "thistle" at 32 px), purple shifted pink → violet by a hue shift in code (`.planning/ranks`), not a redraw.
- Swift/Hawk held by me for moderation risk (two past bans); Alan picked the 7-point star.
- Upload size 256: Roblox shrinks it as cleanly as 128 at 20-60 px (tested in Studio).
- Matches per player per day: `MatchFinished` custom event (field "Mode - X") per human present at the end, same rule as the matches statistic, pcall-wrapped. Counts from Alan's next publish. No other analytics added.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; the decision's "Why" (P10, P17, P20).

## CARRY NOTES / GOTCHAS
- `ece43268d` also swept in an edit that was already sitting unsaved in `docs/research/PRICING-RESEARCH-2026-10-18.md` (the booster re-pricing row, correct content) via `git commit -am`: commit by explicit paths only.
- Codex still can't save on this PC: pictures are copied by hand from `~/.codex/generated_images/<session id>/`. Codex said "transparent" each time and it was (light haze is cut away by `cut.py`).
- Kill-feed words are `PaperUI.loud`, `TextScaled`, capped at 26; with plain text in a 450 slip they draw at 25.
- Name tags are GothamMedium 14 in each pilot's colour: hard to read on pale carpet (old style, not the badges; reviewer note).

## WHAT SHIPPED / OTHER QUEUED
- `bb8cf47a8` Rank badges: eight of the ten pictures (cut paper emblems with a cream edge, Alan's pick B)
- `49d806c1d` Rank badges: upload records for the eight uploaded badges
- `8586f5a54` Ranks: badge look settled (layered emblems, cream edge), eight uploaded, Swift and Hawk held for a 7-point star
- `ece43268d` STATE: badges line folded into the friends line (+ the pricing page edit above)
- `84c52f743` Count matches per player per day: a MatchFinished event in Roblox's analytics (before ranks go in)
- `3dd82a614` Ranks: Alan's pick for Swift and Hawk (7-point star)
- This handoff's commit: two lessons, handoff + LATEST.
- Uploaded ids (all "Reviewing" at upload): creased 132574252628800, folded 135208728997569, dart 100798239152223, glider 121045011281392, falcon 73440315665423, eagle 111225741482964, thunderbird 114071302121730, phoenix 93180014113597 (records in `assets/ui/ranks/uploads/`).
- Queued: steps 1-3 above; group button when Alan has a group.

## KNOWLEDGE UPDATED
- docs/decisions/2026-11-30-ranks-by-level.md: the look, Alan's words, option B, upload, Swift/Hawk hold and his 7-point pick, the analytics event.
- docs/workshop/lessons.md: six-point star moderation risk (in "Look at every texture"); real-size preview method (Studio textures folder, hd_1080, black/white capture).
- state/STATE.md: badges and analytics in the friends line; Waiting on Alan: Swift/Hawk. No systems page yet (ranks not built; it gets one with step 2). Checker: OK.

## POINTERS
- `.planning/ranks/`: `badges-final.png` (Alan saw it), `preview-*.png` (real-size), `cutv5/` plain 512s, `rimv5/` edged 512s, `sheet*.png` Codex originals, `prompt*.txt` briefs, `cut.py`/`rim.py`/`sizes.py`/`compose.py`, `alan-emblem.png` (his reference).
- Previous: `handoff-2026-11-30-2105-beta-lane-friends-done-ranks-ruled-badges-next.md`.
