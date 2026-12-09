# Editing the skin pictures

Open the skin's layers/*.ora in Krita or GIMP. Each file starts with the actual flat colour sheet separated into named editable layers. They are colour selections, so check the mask before moving an individual detail. Keep the canvas size. Save as OpenRaster with the visible composite. Do not regenerate the starting layers over edits.

Adjust the rectangle in layers/crops.json (left, top, right, bottom). The shop takes its square from the middle. The two edge masks and two paper crease pictures are independent. Labels stay live in the game.

Run python .planning/skins/catalog/prints.py from the project root. It builds pack-6.png, the eight square product icons and both comparison sheets. Check cards-together.jpg with labels on. Upload replacements separately and change the sixth sheet in UIAssets when ready. Editing a print never changes the plane. The earlier fold_cards_6 upload is unused. Use fold_cards_6_prints.

The fitted models are in assets/models/planes/fold-hulls.fbx. export.py runs in Blender with the review extractors' NPZ and cloth outputs in its final directory argument. catalog_data.py lists the approved originals. upload.py records free asset receipts. tools/art/skin_looks.py packages the maps and cloth data. screen-shares.json records the chase measurements from tools/skin_sizes.lua.
