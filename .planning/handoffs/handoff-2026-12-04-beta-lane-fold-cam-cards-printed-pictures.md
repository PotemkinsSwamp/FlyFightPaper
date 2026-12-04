# HANDOFF — 2026-12-04 — Fold cam cards: Alan's ruling is in (printed picture, two small plates, Buy under the card); the pictures are not made yet

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/client/ChestOpening.luau, docs/decisions, docs/systems/tutorial.md, docs/workshop/lessons.md, state/STATE.md, .planning/first-minutes/fold-cards
**Time:** 2026-12-04 00:13 -05:00

★ START HERE: Goal: Roblox's charts, starting with a new player's first three minutes. Alan gave his notes on the fold cam box and, after three wrong tries of mine, a firm ruling with a sketch ([decision](../../docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md), [sketch](../first-minutes/fold-cards/alan-sketch.png)): the skin's and trail's cards are a printed picture standing for the look, the words on two small plates, Buy under the card. First action: make the pictures HIS way (below), show him all 41 cards together, upload only on his go. Done = his OK on the cards, then in Play.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file. Previous: [fold cam v2](handoff-2026-12-03-2215-beta-lane-fold-cam-v2-box-and-tap-to-refold.md). Memories: skin-trail-cards-from-the-game (read first), fix-the-annoyance-only, ask-what-his-problem-is, load-first-reuse-art, assembled-preview-before-upload, visual-qa-before-showing, look-at-textures-before-upload, no-flat-paper-edges, concept-pieces-from-codex-sheets.

## STATE (verify before acting)
- HEAD `ddb64db4b` + this handoff's commit on main, pushed by the commit hook's mirror ("github: pushed"). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- **Studio place matches the repo** for `FoldCam` and `ChestOpening` (pushed with `tools/studio_push.py`, compile-checked): the box has Buy under the weapon's card, cards all 192 tall, no 3D pictures. Place **not saved** (Alan's go). Studio in Edit, `DevMute` cleared, no helper left running. A second Studio (Chum-a-Chum) is open: not ours, never touch it.
- Tests: the full suite still **not run in Play** (throw, first visit, hints, fold cam, collision fix). On his go: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` from the Server VM.
- The new box layout was seen in my Play captures only ([capture](../first-minutes/fold-cards/live-3d-cards.png), with the dropped 3D pictures on it); Alan has not looked in Play. The real Buy button showed for the first time ("Buy: 2,300 Paper" under the card); a real tap on it and on "Tap to refold" is still untried.
- Cost this session: 1 reviewer agent (Sonnet, 116k tokens); 3 Codex picture jobs (his ChatGPT plan, small); Studio in Play about 30 minutes in 8 short runs; primary context about 42% at handoff. Alan: "we are just wasting usage". Most of it went on three methods he had not asked for.

## NEXT ACTION + PLAN
1. **The pictures, his way** (decision note, "How the pictures get made"):
   - **Skins:** a rectangle cut from each skin's own flat texture, put on the game's torn paper shape (`.planning/first-minutes/fold-cards/cards.py` `bake` does exactly this; flat sheets in `assets/models/planes/skins/<id>.png`). The 5 Legendaries and 2 Mythicals are whole shapes with their own colour sheets (`config/skin-shapes.json` `pictures.color`); Hazard Stripes has an uploaded picture but no file on disk.
   - **Trails:** Codex draws each from **reference pictures plus words**. References come from a **dev set-up, not a match**: the plane floating still, the trail streaming, seen **from behind and above at 40 to 45 degrees**, zoomed on the trail (the only view that shows Water Spray's jaws and teeth). Each brief also names in words what the trail is made of (`config/trails.json` pieces and `effect`).
2. **The card:** per his sketch, two small plates ("Trail", then the name) centred, most of the picture showing; plain brown plates; Buy under the card. Show all 41 (23 skins, 18 trails) assembled, one reviewer pass, then Alan. **Upload only on his go** (2-3 packed sheets, loaded when the first fold cam shows, not at game start).
3. Build the cards into `FoldCam.luau` from the uploaded sheets; his look in Play (folded by a bot or F8 > Dev: fold cam; tap, click, Space on "Tap to refold"; the Buy; phone size).
4. Then piece 6c the first fold (100 Paper gift, decided) and piece 7 the end of the first match (decided).
- **Holds (Alan's explicit go, each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; mouse nudge only while a picture is taken; no screen control; going public.
- **Stop rule:** do not change the method again. If he says a picture is not close enough, fix that picture (better reference, clearer words). One reviewer pass on the assembled cards, then Alan.

## DECISIONS & WHY (this session)
- All in the decision note: printed picture as an accent, two small plates, Buy under the card, no live 3D ("you can see their trail and their skin" on the plane you are watching), how the pictures get made.
- Mine, his to reverse: the three cards are all 192 tall and the box is 468 tall (was 442) so Buy fits under the weapon's card; the Buy strip is 340 x 85 (its own shape, not stretched); "You have it" / "Yours at level N" use the same spot under the card.
- Rarity colour on the plates: his sketch shows plain brown; plain unless he asks (the Hangar's blue tint came out grey-green on kraft).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories above. He cannot read texture sheets: show cards assembled, with a plain verdict.

## CARRY NOTES / GOTCHAS
- On disk, untracked, useful as models: `.planning/first-minutes/fold-cards/shots/skins/` (every skin on the plane from above: whole plane and both wings) and `shots/trails/` (every trail in flight, side-on, on a dark and a pale sheet: the wrong angle, but real pieces and colours). Delete when the cards are done.
- A still-plane trail view already exists twice: the game's `HangarTrailPreview` (a chest's prize uses it) and Blender's `tools/art/trail_preview.py` (camera set near its line 302; needs no Studio). Check either against the real trail before trusting it; I did not compare them.
- A test screen built from `execute_luau` draws no 3D-piece trails (lesson added); smoky ones only.
- Codex's 18 first trail papers (`fold-cards/trails-1..3.png`): "some were okay, some were not". Stardust has gold stars the trail lacks. Reuse only what matches its reference.
- `ChestOpening.luau` is back to its committed form; no export left behind.
- STATE "Waiting on Alan" still lists the older open looks (chest, bots' cast, emotes, trails).

## WHAT SHIPPED / OTHER QUEUED
- `5dfd7f336` Fold cam box mock-up from Alan's notes: skin and trail cards printed with their look, name on a paper plate, Buy under the weapon card
- `6100d2705` Trail papers for the fold cam cards: Codex's other twelve
- `9f67bf69d` Fold cam cards: all 18 trail cards laid out for Alan's look
- `7f1e0232d` Fold cam box: skin and trail drawn live in 3D on their cards, Buy under the weapon's card
- `7d455b393` Fold cam box: live 3D pictures taken back out (Alan: the cards get printed pictures instead); Buy stays under the weapon's card
- `ddb64db4b` Fold cam cards: Alan's ruling (printed picture, two small plates, Buy under the card), state and lessons
- This handoff's commit: the handoff, LATEST, the decision note's "how the pictures get made", STATE.
- Queued, in Alan's order: plane mastery; weekly and surprise events; come-back reminders. Backlog: direct sale of skins and trails, fold cam emotes, counting box taps and buys, sound, H8 room liveliness, I4 bots around the players' average skill.

## KNOWLEDGE UPDATED
- docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md (new, listed in the README): the ruling, how the pictures get made, what was tried and dropped.
- docs/systems/tutorial.md: the fold cam's box (Buy under the card; printed cards to come; 3D tried and dropped).
- docs/workshop/lessons.md: photographing skins and trails in Play; the separate-VM trap.
- state/STATE.md (60 lines): top line and the waiting line for the cards. Checker: OK (316 pages).
- Memory: skin-trail-cards-from-the-game (new).

## POINTERS
- Code: src/client/FoldCam.luau (`card`, `fill`, `UNDER`), `.planning/first-minutes/fold-cards/cards.py` (`bake`, `sheet`, the mock-up).
- Pictures: fold-cards/alan-sketch.png (the target), preview.jpg and trail-cards.jpg (first try), live-3d-cards.png (dropped).
