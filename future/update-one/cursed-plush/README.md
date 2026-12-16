# Cursed Plush | Pattern and material study

Open [the sheet](measure.pdf) for the numbered layout, part sizes, motion limits, drawing conflicts and material comparison. This is a review before building. Neither the trial place nor the pass changed. The 16.83-stud length is a working scale based on Rex. Final coverage must be measured with the actual builds. The elevation drawing is supplementary and includes an impossible side view. Use its height information only.

## Sources and checks

The [original concept](../concepts/cursed-plush.png) supplies all three main projections. [Awakening](../concepts/cursed-plush-awakening.png), [the lick](../concepts/cursed-plush-lick.png) and [the peak of the heartbeat](../concepts/cursed-plush-heartbeat.png) are poses. The supporting elevation and fabric artwork were generated from the original. Map coordinates use the original sheet pixels. The hero camera is an approximation from the two tips, nose and tail. Do not use it to resize individual parts. Fin, tongue, lining and underside allowances are proposals. The count check verifies marks in the reference only. No mesh or fit has passed yet.

## Reproduce

On Windows with Python, Pillow, numpy, OpenCV, reportlab and PyMuPDF, run these in this folder, using the same outside output folder for both.

1. Run `python -B swatch.py OUTPUT` for the three 1024-square maps, small-scale tests, moving light and ZIP. The renderer reads only the saved colour, roughness and tangent normal images. The light rotates around a flat patch. The purple nap is the raw fabric input. The stitch dents, cords, patch relief and tuft shapes come from the material generator.
2. Run `python -B measure.py OUTPUT` to rebuild map.json and measure.pdf. This runs the project's piece count check and writes review pages to OUTPUT. Page 8 embeds the actual renders. The small test assumes a whole square sample, so it cannot prove final atlas resolution, geometry or Roblox shading.

The map numbers describe assemblies. ID 2 shares the main surface. ID 23 is a run of laces, not a count of individual thread segments. The initial shell, closed sections, accessories, visibility from both sides, chase scale and animation clearances still need testing after approval.
