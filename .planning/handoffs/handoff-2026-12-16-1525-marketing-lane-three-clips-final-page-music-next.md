# HANDOFF — 2026-12-16 — Three clips are final; next, Roblox catalogue music under the landscape ones

**Labels:** kind=docs · lane=marketing-lane · branch=main · issues=none · areas=docs/plan/STORE-PAGE-PLAN.md, docs/plan/CLIP-SCRIPTS.md, docs/decisions
**Time:** 2026-12-16 15:25 -05:00

★ START HERE: Outnumbered, Street Race and Reversal are final, tall and landscape. For the Roblox game page Alan wants those same landscape clips with only the music changed, to songs from Roblox's own catalogue at the same beat. First step: find candidates by beat and shape (table below) and give him links to pick by ear; done when he calls each swapped landscape clip final. Uploading is his.

> Read on demand: CLAUDE.md, LATEST, this; then [the ruling](../../docs/decisions/2026-12-16-page-videos-are-our-clips.md) and [the page's video rules](../../docs/plan/STORE-PAGE-PLAN.md#videos-alan-2026-12-15-well-probably-include-at-least-2). Memories: audio-picks-links-and-studio, edit-pass-rulings, context-hook-means-hand-off.

## STATE (verify before acting)
- Branch main; a hook pushes each commit. Confirm: `git rev-parse --short HEAD`. Docs: `python tools/check_docs.py` (OK, 454 pages before this commit).
- Finals: `D:\FlyFightPaper-footage\clips\<clip>-FINAL-<tall|wide>-approved-2026-12-16.mp4`. Film without music, unedited timing: `clips\clean-film`. All 26 kept videos opened after the clean-up.
- Leftovers erased on Alan's yes (34 GB). So a changed shot means filming again; the plans and tools are kept (`takes`, `shorts`, `sound`, `music`).
- First Fold: left in Edit, DevMute cleared, nothing saved by this lane. Nothing of mine is running.
- Cost: no agents in this stretch.

## NEXT ACTION + PLAN
1. Find out how a Roblox catalogue song can lawfully be put under a page video (get the file, or record it playing in Studio), from Roblox's own pages. Not looked up yet.
2. Two or three candidates a clip, no words, at these beats:

| Clip | Beat | Shape it has to follow (clip seconds) | Length |
|---|---|---|---|
| Outnumbered | 150 a minute | low pulse to 12.8, rising, full beat in at 16.0; hits at 19.2, 24.0, 31.2; loudest from 41.6; last hits 44.0 and 44.8 | 47.4 |
| Street Race | 185 | full speed from the first frame; last hit 14.3 on the kill | 16.5 |
| Reversal | 175 | quiet, kick in at 2.7, hush 6.9, **drop 8.2**, kill 16.5, falls away at 19.2 | 21.5 |

3. His pick by ear, then swap the sound on the landscape final (the picture stays as it is), measure, send, his "final".
- HOLDS, his explicit go each: uploads, posting, money, downloads beyond a song he picked, saving the main place.

## DECISIONS & WHY
- Reversal: "Both final", after the music became build-up, hush, drop and the guns went far down.
- Page videos are our finished clips, landscape, only the music changed; he accepts the review risk and says length is no limit. Do not plan separate cuts again.
- "clean up the folder now", then "Yes, erase it": erased for good.

## CONSTRAINTS / PRINCIPLES
- Clip rulings: edit-pass-rulings, clips-scripts-first. Downloads: the safe-download rule in global CLAUDE.md.

## CARRY NOTES / GOTCHAS
- The game sounds are not saved apart from the songs, except Outnumbered's (`clips\keep\outnumbered-game-sound`). For the others take the old song out of the final by subtracting it: `mixcheck.py` lines it up (leftover about 32 dB down).
- Read a song's drop and bars in its bass (under 120 Hz), not its loudness ([Director](../../docs/systems/director.md)).
- Credit lines when the finals are posted elsewhere: "Closing in" by Mikael Hellman; "Yeah" and "Smash It" by Shane Ivers, silvermansound.com (all CC BY 4.0).
- The Long Shot is written but not made; only if he asks.

## WHAT SHIPPED / OTHER QUEUED
- `cb9509df0` Reversal's second rough · `ea66c43a7` Reversal is finished · `4ab596dec` Reversal is final; clean film kept · `d35d3d82a` three clips final, leftovers erased · and the commit that carries this file.

## KNOWLEDGE UPDATED
- New decision note (page videos are our clips) and its line; STORE-PAGE-PLAN videos; CLIP-SCRIPTS, Director page and STATE (Reversal final). Checker: see the commit.

## POINTERS
- [Clip scripts](../../docs/plan/CLIP-SCRIPTS.md) · [Director](../../docs/systems/director.md) · [Store page plan](../../docs/plan/STORE-PAGE-PLAN.md)
