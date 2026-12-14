# HANDOFF — 2026-12-14 — Phone desk fixed; phone Settings booklet rejected; next: redo Settings from a new concept made of existing art

**Labels:** kind=ui · lane=beta-lane · branch=main · issues=none · areas=src/client/DeskHangar.luau, src/client/SettingsScreen.luau, docs/systems/menus-and-hud.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-14 03:10 -05:00

★ START HERE: Goal: a new Settings screen (PC and phone) that passes the design check and is built only from art already
uploaded (Alan: no new pictures or uploads; "just needs to look new"). Opening action: make a few concept pictures of
Settings, each assembled only from existing uploaded pieces, and show them to Alan to pick one. Done when he has picked
one, it is built in `SettingsScreen.luau`, every setting sits on its paper at PC, iPhone 17 Pro and Galaxy A06 sizes,
it passed the design-theory checklist and a reviewer before he saw it, and he says yes.

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-14-settings-redo-from-existing-art.md` (his words);
> `docs/workshop/lessons.md` (last three lines). Memories: visual-qa-before-showing, load-first-reuse-art,
> match-the-approved-concept, offer-pieces-catch-the-eye, written-on-the-paper, paper-fits-its-content,
> no-cardboard-tab-buttons, avoid-sticky-note-and-tape, transition-sounds-on-every-ui; design-theory skill BEFORE showing.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `acbee8a09`); the commit hook copies to GitHub ("github: pushed").
  Confirm: `git rev-parse --short HEAD`.
- Tests: 949 at `10d473331`, not re-run (client UI only). Re-run on the Server in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Edit, Rojo connected. Alan **saved the place** with the four Creator Store models
  removed. DevMute, DevTouch, DevPhone cleared; Device Simulator stopped. Nothing published this session.
- Cost this session: no agents, no Codex, no uploads; ~10 Play runs, ~150 Studio calls; primary context ~45% at handoff.

## NEXT ACTION + PLAN (Alan's order, 2026-12-14)
1. **Settings redo** (START HERE). Concepts from existing pieces only (candidates seen today: the Mission Planner's ring
   book with its coloured side tabs, the Customize binder with index tabs, the pause clipboard, sticky/index cards,
   paper strips; Settings' own rulers, pencils, stickers, tabs). A named object must read as that object. The current
   phone booklet stays in until the new one replaces it; the PC sheet is unchanged.
2. Then: the **phone aim guide** (build only after Alan's OK on its numbers:
   [plan](../../docs/plan/PHONE-AIM-GUIDE-PLAN.md)); the **Paper Pellet tracers** showing behind the plane (check other
   weapons); **no game sounds at the main menu**.
3. Still owed: 12-plane frame rate with the bright look; the 17 files "being generated" at join; the 1.6 s freeze; the
   `DailyGift` string id (Alan's).
- **HOLDS, Alan's explicit go each:** uploads (he says none needed), place saves, publish, the shop, taking the screen
  while he is at the PC. Open, his: did his phone run today's work (needs a publish)?

## DECISIONS & WHY (this session)
- Desk on phones: names on tape the cork's width (the tape art keeps its shape, so height comes from width; 13 pt on
  iPhone 17 Pro, 11 on Galaxy A06; were 6 and 4); a locked preset's "level 5" on a second tape.
- Desk overlap was on 16:9 phones and the Pro Max (strips over the note and LAUNCH): `DeskHangar` `fit` now centres the
  note and LAUNCH, or slides and shrinks them into the gap; both a little smaller on phones (Alan allowed it). Checked
  on five phones, no overlaps.
- Graphics quality and Reduced shake both do things (answered from code in the decision note); not watched in Play.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md holds and hard limits; mute my Plays; never stop Alan's Play; phone-only changes keep the PC as drawn
  (`PaperUI.phone`) unless the redo covers the PC too (it does: "the whole thing of the settings").

## CARRY NOTES / GOTCHAS
- Touch tablets (iPad) get the PC sheet with the touch settings: "Phone buttons" and "Launch throw" run past the paper.
  The redo should fix this too.
- Alan's Dev button sits over Customize on his phone (his account only).
- Not re-checked on phones this session: main menu, Hangar shelf, Shop, Emotes, Chests, Gift Calendar, results, vote.
  Customize's card names are small ("Cardboard Gunship").
- Clicks don't land in the Device Simulator: click at `average_windows`, then `SetDeviceAsync`; `ActualResolution`
  for captures. Booklet tabs can be clicked at PC size with ReplicatedStorage.FlyFightPaper's `DevPhone` attribute.

## WHAT SHIPPED / OTHER QUEUED
- `cf96a2426` Phone screens: desk names readable, note and LAUNCH fit between the strips, Settings as a booklet
- `acbee8a09` Decision note: Settings to be redone from a new concept using existing art
- (other lane, same time: `2bb81b773`, `dc9ccd907` marketing)
- (this handoff's commit) lessons, STATE, handoff

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md`: phone screens paragraph (desk names, fit rule, booklet and its rejection, open items).
- New decision `2026-12-14-settings-redo-from-existing-art.md` + README line. `docs/workshop/lessons.md`: three lessons
  (backdrop vs sheet scale on phones, tape label height, tool `require` is a separate copy). `state/STATE.md` beta line.
- Memories updated: visual-qa-before-showing (booklet shown without the check), load-first-reuse-art (no new uploads).
- Checker: docs OK.

## POINTERS
- Pictures: `.planning/phone-screens/1..5-*.jpg` (desk and booklet before/after).
- Code: `src/client/SettingsScreen.luau` (blocks per setting; `BOOK` layout; booklet in `cover.Backdrop`),
  `src/client/DeskHangar.luau` (`fit`, `photoBoard`), `src/client/PaperUI.luau` (`screen`, `phone`, `button`).
- Art: `src/first/UIAssets.luau` (every uploaded piece by screen); source files under `assets/ui/<screen>/ready/`.
