# First Fold trail integration saved

**Labels:** kind=product · lane=trails · branch=main · issues=none · areas=src/client,config,assets/models/trails
**Time:** 2026-12-09 16:29 -05:00

★ START HERE: First Fold cloud version 1623 contains the trail integration. Leave publishing and sales off. Check ordinary equipment with two players before release.

## STATE
- Main 1fb7d0503 pushed through the snapshot hook. Other lanes are active. Check current changes before editing.
- Studio saved to the existing private cloud place. The local WORKING file was deliberately left alone. Reopening that old file will not show this work.
- Dragon Embers now carries irregular bursts of gold through dark rolling ash. All 116 focused checks passed. See docs/playtests/2026-12-09-trail-cards.md for coverage and limits.

## NEXT ACTION + PLAN
- Compare ordinary equipped effects from the owner and another player. Check performance in a full match, especially editable meshes.
- As each future skin arrives, replace its pending label with the real bundle link and update the bundle tests. Keep card slots fixed.

## DECISIONS & WHY
- docs/decisions/2026-12-09-trail-catalog.md records Alan's choices. Roblox confirmed the eleven product IDs, icons, prices and off-sale status. Do not recreate them.

## CONSTRAINTS / PRINCIPLES
- No desktop takeover. Coordinate Studio Play with Claude. Use the Studio project connection and target First Fold explicitly. Alan requested save only.

## CARRY NOTES / GOTCHAS
- Studio test commands can have a separate module cache. Initialize PlaneTrails in that test context before inspecting previews. Check ImageLabel.IsLoaded after rendering.
- Keep ReplicatedStorage.FlyFightPaper.Assets.TrailCow in both project mappings. Compact previews use larger relative objects than flight.
- No delegated agents. Usage unavailable.

## WHAT SHIPPED / OTHER QUEUED
- The cloud edit includes the hangar, effects, reward art and Fold Cam. No playable release. Previous trail review is handoff-2026-12-09-1601-trails-lane-flight-looks-approved.md.

## KNOWLEDGE UPDATED
- Updated the hangar system page, decision, playtest, indexes and current state. Documentation checks passed.

## POINTERS
- .planning/first-minutes/fold-cards/new-trail-cards.jpg shows all fifteen prints. Product IDs are in .planning/products/roblox-ids.json.
