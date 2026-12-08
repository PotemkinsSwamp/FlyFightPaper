# UFO round 4 (Claude, on Codex's recipe)

Alan asked Claude to take the UFO over from round 3 and polish it. Review only: no Studio, no upload. The four domes
stay in the wing's front edge; whether they move under the wing is still his call.

## What changed from round 3
- **Collar:** a slim frame that hugs the gem (61 across instead of 70, tips at 122 and 282 instead of 115 and 292).
- **Gem:** domed, seven stations and seven points across instead of five and five; finer painted facets.
- **Front slots:** nearly parallel to the body (centres 27 to 18 instead of 31 to 18), open from 240 to 344; the slim
  collar no longer covers their front ends.
- **Silver:** two tones a little darker and less patchy. Measured the same way as before: 186/187/200 in the render
  against 185/185/197 in his picture (round 3: 194/195/208).
- Wings, rim, domes, fork, underside: untouched (`dimensions.py` checks the wings and the fork against round 2).

## Checks
3,970 triangles of 4,000, 55 of 55 closed shells, one mesh, one 1024 picture set, nothing disconnected, 16.8 x 14.6 x
2.7 studs on the starter. No independent reviewer ran on this round (Alan is saving usage); Claude's own look only.

## Still short of the picture
The body is boxier from behind than the picture's small rear drawing; the gem's facets are simpler than the painting's;
30 triangles are left.

## Run
`python -B make.py`, Blender in the background with `blender.py -- <absolute r04>`, then `python -B check.py` and
`python -B dimensions.py` (builds the pages).
