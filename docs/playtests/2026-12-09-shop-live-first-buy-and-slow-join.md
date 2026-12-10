# Shop live: first real buy, and a slow join (2026-12-09)

Back to [playtests](README.md).

## What happened
- Alan published version 1661 with the shop live ([shop live plan](../plan/SHOP-LIVE-PLAN.md)) and made one real test
  buy: **it worked** (Roblox's box, the receipt, the item granted).
- He found "everything is taking a very long time to load", unsure whether his busy PC was the cause.

## The load log for that join (PC, 2560x1057, read through Studio in Edit)
- Menus 9.6 s (earlier joins: about 2-3 s), town shapes **only 120 of 157 in at 56.7 s** (the wait gave up), everything
  done at 71.9 s (earlier: 8-25 s).
- Frame rate held about 60 the whole time, so his PC drew fine; the files waiting to download stayed about 120 from
  10 s on. The slowness is downloading.
- Not yet known: a first join after a big publish (many new skin and trail files, nothing cached) or the game itself.
  A second join tells: fast means it was the first download; still slow means the game needs work
  ([performance](../systems/performance.md)).
- The Open Cloud key can't read data stores (`universe-datastores.objects:read` missing); Studio in Edit can.
