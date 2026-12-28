# HANDOFF: 2026-12-28: the game's page has a new icon, eight new pictures and a new description; the creators' unlock is live

**Labels:** kind=product+docs · lane=beta · branch=main · issues=none · areas=docs, .planning/store-page
**Time:** 2026-12-28 18:13 -05:00

★ START HERE: on or after 2026-12-30, with Alan's yes, put The throw and some of the new pictures in the Home tile's set of five. Done = the active set read back, and the old set's numbers written down first.

> Read on demand: AGENTS.md; `docs/plan/STORE-PAGE-PLAN.md`; `docs/research/ROBLOX-ADS-2026-12-22.md` (the ad's last numbers); `docs/decisions/2026-12-27-creators-get-everything-unlocked.md`.

## STATE
- Public game: version **2516** (`python tools/place_versions.py`), with the creators' unlock; three creators on the live list since 2026-12-27 22:41. Not seen: one of them joining.
- The game's page, seen as a player 2026-12-28 about 18:05: icon A, eight new pictures (all passed Roblox's check), new description. Image numbers: `.planning/store-page/new/live-image-ids.json`.
- The page video (53 s) is still "under review"; it stays first in the page's list. 1 of 3 tries left until 2027-01-21. Rough 6 (45 s) is final, not uploaded.
- The ad paused itself: $63.93, 1,416 plays. The throw 4.9% clicks, Street chase 2.1%.
- Cost: 24 Codex pictures on Alan's ChatGPT plan, no agents.

## NEXT ACTION + PLAN
1. The Home tile, from 2026-12-30, his yes. 2. The video's verdict, then his go for the last upload. 3. Problems the creators report; the fourth creator's Roblox name. 4. As in the 2026-12-27 15:40 checkpoint: 2515/2516's records, the 20 old plane-part items off sale, `ms.ours` on his iPhone 12.
- Alan's go, each: the Home tile, uploads, publishing, live settings, money or ads, bot matches, a Play while he is at the PC, recordings.

## DECISIONS & WHY
- Alan refused touched-up old pictures: "i wanted new thumbnails from scratch". His thumbnail prompts are the brief from now on, plus what is true in our game (`.planning/store-page/new/make.py`).
- He picked the description with emojis (his template), over his older "no emojis".
- The new pictures' planes and buildings are simpler than the game's; told him, he said go ahead.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. No creator names or numbers on GitHub. Pictures show the first match, nothing untrue.

## CARRY NOTES / GOTCHAS
- `ROBLOX_API` may set the icon (`updateMask=icon`) and the page's pictures (`updateMask=previews`, which replaces the whole list, so keep the video's entry), but not the description: that is Creator Hub, Basic Settings.
- `.planning/store-page/refine/master-prompt.txt` is somebody's paid prompt: keep it on this PC, never commit it.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `1b0473c2a` creators live; `951b42a71` pictures redone, first try; `2b87c7eac` eight new thumbnails. Queued: as above.

## KNOWLEDGE UPDATED
- Store page plan, ads research, STATE; docs check run by the commit.

## POINTERS
- [The checkpoint before](handoff-2026-12-27-1742-beta-lane-creators-ready-to-publish.md).
