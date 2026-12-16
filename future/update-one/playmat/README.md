# Playmat | Free Stage 25

The [Toybox study](../concepts/playmat.png) sets the colors and motifs. This Rare is a print on existing folded paper. The player's builds, fins, folded nose and hitboxes stay as authored. Red and blue car layers travel across the two wing roads. The flight and hangar views use the same sheet. The small printed icon and fold card reuse its vector art. Rush Hour is a separate Premium reward.

## Rebuild

The source is art.cjs. It draws the top, side and front portions of the game's 1024 square paper sheet in the coordinate system in assets/models/planes/skin-sheet/layout.json. Top center is x 365.63 and nose points up. The moving print follows the two cubic paths in sheet pixels. Keep the sheet, transparent cars, route coordinates, icon and card together.

From the Update 1 worktree, install @resvg/resvg-js 2.6.2 and pngjs 7.0.0 in ../Vault/PlaymatTools. Set NODE_PATH to that directory's node_modules and run `node future/update-one/playmat/art.cjs`. With Studio open, run `./future/update-one/playmat/cache.ps1`. Repeat the cache step after Studio updates. Rebuild the existing combined FlightTest from the pinned baseline.

## Checks

Use FitChecks.luau in Studio on the client. It swaps the real templates onto the sheet and off again in an invisible viewport. On a desk with Playmat equipped run FlightChecks.luau. Repeat after a refold. Check the red and blue car motion on the top and underside. A late original SurfaceAppearance can cover the print during a real spawn even when the hangar works.

## Scope

flight_playmat.py connects only the offline trial to the catalog, printed meshes, motion, preview controls and fold card. It adds the item after constructing the ordinary chest and bot pools. FlightPass.luau keeps the Free 25 grant across seasons. The unlocked Studio account previews it without paying. The map does not need the skins folder modified in First Fold.

The local MeshPart print uses the approved sheet meshes with local texture files. A production build needs approved asset uploads and the normal per-piece crease packs. The trial does not create Roblox uploads or alter any online place.
