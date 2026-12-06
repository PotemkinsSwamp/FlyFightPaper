# HANDOFF — 2026-12-06 — Skins: 8 new Commons uploaded; 4 Rares turned down, redo painted by Codex

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=tools/art/skin_sheets.py, tools/art/rare_sheets.py, config/skin-motion.json, assets/models/planes/skins, docs/decisions, docs/plan/SKINS-PLAN.md
**Time:** 2026-12-06 02:50 -05:00

★ START HERE: Put the 8 approved, uploaded Commons into the game (Checkered Flag, Tiger Stripes, Desert Camo, Digital Camo,
Plaid, Denim, Notebook Doodles, Leopard Spots). Done = all 8 in the Skins tab and in Skin chests, a plane wearing each
seen right in Play, tests green. Their Robux products on Roblox are a HOLD (Alan's go). Then redo the four Rares painted.

> Read on demand: AGENTS.md → state/STATE.md → this file; `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (every
> ruling with Alan's words); `docs/workshop/lessons.md` "Printed-sheet skins" (the five places a skin list change touches).
> Memories: look-at-textures-before-upload, concept-pieces-from-codex-sheets, send-videos-not-gifs, ask-what-his-problem-is,
> plan-before-building-features, play-runs-to-check-are-authorized, mute-studio-tests.

## STATE (verify before acting)
- HEAD `966ae778c` + this handoff's commit (main), pushed through the hook (`github: pushed`). Confirm: `git rev-parse --short HEAD`.
- Tests: NOT run this session (no game code changed). Run them after the install (Play test suite, see `docs/HOME.md`).
- Uploads: `python tools/art/upload_skins.py check` (needs the Norton bundle, below) → 54 of 54 Approved incl. the 8 Commons.
- Studio: not touched this session. Place not saved by this session.
- Cost: 1 reviewer subagent (general-purpose, ~142k tokens, 80 s); ~17 Codex picture jobs (26-34k Codex tokens each, Alan's
  ChatGPT plan); Blender renders local. Primary context at handoff about 60% of the window. Wall clock ~2.5 h.

## NEXT ACTION + PLAN
1. **Install the 8 Commons** (ids above; pictures in `config/skin-pictures.json`). The list change touches `config/looks.json`,
   `config/commerce.json` (one `look_<id>` product each), the counts in `Looks.spec`, `Commerce.spec`, `CommerceService.spec`,
   `ProfileService.spec`, and the Skins tab's room. Check: Play, Skins tab, a chest roll, each skin on a plane. **HOLD:** making
   the 8 new Roblox products (`tools/make_products.py`, beta lane's tool; Robux price 49 per the 2026-12-05 decision) needs
   Alan's go; coordinate with the beta lane, which edits commerce too.
2. **Redo the four Rares painted by Codex** (Treasure Map, Chrome, Cherry Blossom, Graffiti). Keep each one's movement in
   `config/skin-motion.json` (only kinds the game supports: slide, spin, pass, flash, snap, slam, still). New pictures:
   the still surface painted as one square picture (as `page()` in `skin_sheets.py`), the moving pieces painted alone on
   see-through sheets (never script-cut). Alan's notes to meet: Treasure Map busy and hand-drawn, not "SVG"; Graffiti =
   real spray paint (soft mist, sprayed-on look, no letters; he's unsure it reads as graffiti at all); Chrome must look like
   a MIRROR (try real metal shine on the sheet if the look code allows; he still wants some warped colour, unlike
   Holographic); Cherry Blossom: visible branches, richer blossoms. Done = a video each (`tools/art/skin_motion.py <id>`;
   Chrome stacked over Holographic), Alan OKs. Then safety look → upload (his standing go) → install like step 1.
3. Later, NOT before Alan says so: the four Legendaries (sheets fixed, Rocket first) and the six Mythicals (concepts drawn).

## DECISIONS & WHY (this session; full words in the decision note)
- Ladder 16 / 12 / 9 / 8: "more common than rares, more rares than legendaries". Mythical went 6 → 8 when he took all four
  weapon ideas.
- Every Mythical comes with its weapon ("if they had weapons, what would they shoot?"): UFO, Crystal Jet (body growths only,
  none on the wings), Pixel Invader, Phantom, Golden Scarab, Boombox. Manta and Luna Moth out (no weapon).
- "I don't want to build the legendary and mythical skins yet." The Rocket session card was withdrawn.
- Lightning Bolts out ("a little too stupid looking"); Denim in. Chrome: no sky ("we're inside buildings").
- Uploads of OK'd Commons/Rares go ahead after Claude's safety look, without asking again.
- Denim, Doodles and Leopard are Codex-painted surfaces (code-drawn versions failed with Alan); Digital Camo got the
  hooked-cross scan (the first draw had four near-hits).

## CONSTRAINTS / PRINCIPLES
- Safety look before ANY upload (two bans for symbol-like shapes): memory look-at-textures-before-upload; lessons "Uploads".
- Videos, not stills, for anything that moves. Ask what he saw before guessing at a short complaint.
- Codex: picture jobs only, brief forbids every other tool; pictures land in `%USERPROFILE%\.codex\generated_images\<session>\`.

## CARRY NOTES / GOTCHAS
- Uploads/Open Cloud fail with CERTIFICATE_VERIFY_FAILED (Norton): build certifi + `C:\ProgramData\Norton\Antivirus\wscert.pem`
  into one file and set `REQUESTS_CA_BUNDLE` for the command (lessons line ~74). Nothing switched off.
- `config/skin-motion.json` holds the 4 turned-down Rares (movement kept for the redo); harmless while they are not in looks.
- The sheet's unused corners show clipped stripes in painted skins (Denim, Doodles, Leopard): no piece samples there.
- `config/skin-motion.json` is hand-laid-out: add entries as text, never `json.dumps` the whole file.
- Rares' first-try pictures are in `assets/models/planes/skins/{treasure_map,chrome,cherry_blossom,graffiti}*.png` (not
  uploaded); replace them in the redo.

## WHAT SHIPPED / OTHER QUEUED
- 848ee9252 Skins: ladder of 16/12/9/6 and the ideas that fill it
- 457ef2de5 Skins: Mythicals come with their weapons; six new Mythicals, Denim, Chrome as a mirror
- de32dc246 Eight new Common skin sheets drawn (not uploaded)
- 94965d4cd Denim: worn streaks, back pockets with rivets instead of runway-like seams
- 60da65677 Commons fixed after review; Legendaries and Mythicals wait
- cce715332 Four new moving Rares drawn (not uploaded); Denim and Doodles from Codex-painted cloth and page
- a1c5b4621 Denim: lighter wash, thin solid seams, leather patch
- ff8d7e963 Skins plan: the four new Rares' movement
- 466a9cafd Skins decision: uploads go ahead after the safety check
- b146b3e56 Skins decision: Alan's verdicts on the Commons and the four Rares
- 001e2516b Leopard from a painted print; Digital Camo gets the hooked-cross scan
- 025e58c46 Seven new Commons uploaded and Approved
- 966ae778c Leopard uploaded and Approved; Rares to be redone painted by Codex
- (+ this handoff's commit). Other lanes' commits in the same span belong to the beta and second-map lanes.
- Queued: the Commons' Roblox products (hold); Legendary builds and Mythical model sheets (Alan's call, not yet).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (new) + README line; `docs/plan/SKINS-PLAN.md` (status line,
  four Rare rows marked turned down); `docs/plan/RELEASE-BACKLOG.md` H10 (target); `docs/workshop/lessons.md` (painted
  surfaces beat code-drawn; block camo scan; rosette pinwheel check); `state/STATE.md` (one bullet). Checker: docs OK.

## POINTERS
- Pictures for Alan: `.planning/skins/ideas-left/ideas-left.jpg`, `.planning/skins/next-round/` (Mythical concepts
  `mythical-*.png`, `mythicals-weapons.jpg`, Commons `commons-on-planes.jpg`, Legendary sheet fixes `*-before-after*.jpg`),
  `.planning/skins/rares/*.mp4` (first-try Rare videos), `.planning/skins/safety/commons-2026-12-06.jpg`.
- Code: `tools/art/skin_sheets.py` (`page()`), `tools/art/rare_sheets.py`, `tools/art/skin_motion.py`, `tools/art/upload_skins.py`.
- Codex briefs: `.planning/skins/next-round/brief-*.txt`, `make_briefs.py`.
