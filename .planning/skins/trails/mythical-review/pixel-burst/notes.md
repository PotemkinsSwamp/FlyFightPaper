# Pixel Burst | First concept study

[Comparison and close crop](comparison.jpg) | [Flight views](review.jpg) | [Measurements](measurements.jpg) | [Blender scene](pixel-burst.blend)

The left picture is the [approved concept](../../mythical-concepts/pixel_burst.png). The right picture uses the actual round 3 ship and the new 3D trail. The small side view is a second render of the same instant. The sky is plain so the pieces are easy to compare. No part of the painting is mapped onto the model.

## What matches

The rear study uses an orthographic camera and a gently curving path chosen to match the painting. The path still measures 105 studs, or 6.24 ship lengths. The flight pictures use the preview tool's usual perspective, speed changes and turns. They are the better guide to how much of the effect a player can see.

| At 1672 by 941 | Painting, approximate | Model |
| --- | ---: | ---: |
| Wing span | 936 px | 935 px |
| Tail outlet centre | 938, 315 | 938, 315 |
| Large cube face width | 68 to 77 px | about 64 px |
| Split cube face width | 20 to 30 px | about 25 px |

A large cube leaves every tenth of a second. The colours read magenta, cyan and yellow going back from the tail in the study. That means the order in time is reversed. At one third of a second the parent becomes four cubes. Each becomes four more at two thirds. I checked the counts at ages 0.2, 0.4, 0.7 and 1 second and got 1, 4, 16 and 0.

Smaller groups, loose tumbling cubes and fine glitter fill the gaps. Extra hot fragments near the outlet make the effect visible before the first split. All pieces disappear by one second. The cyan thread fades and narrows. Soft light overlaps less when seen end on, where many layers line up. The faces, edge highlights and glow come from the renderer.

## Differences and limits

The painting packs the cubes closer in its side inset. In flight, consecutive large cubes are 10.5 studs apart at cruise and 15 apart at boost. The pilot camera is only 24 studs behind the middle of the ship. It usually sees the newest one or two large cubes. The rest of the trail extends behind that camera. The split groups are less orderly than in the painting.

The saved scene is a still. Reopening it and rendering frame 1 reproduced every RGB pixel of rear.png. Use F12 for the lit result. The preview uses 3,471 separate trail objects in this frame to judge the look, so it would need a lighter implementation before use in Roblox. No game changes, upload or new video. The earlier MP4 shows the old design.

## Close chase

All [96 measured poses](visibility.csv) passed. The minimum was 84.867% at frame 269 during boost. The lower right picture on the flight page shows that frame.

The camera is 30 studs back and 4.5 above the ship. Two full-resolution masks per pose measure the light left from the ship and the fraction of its outline retaining at least half its light. The lower score must stay at or above 75%. This checks geometry and transparency before bloom. It cannot judge aiming feel.

## Repeat

From the repository root, run Blender in background mode with factory startup and this folder's study.py to rebuild the still and the two camera renders. Run it again with `-- --check` after the script path for the four flight stills and the 96 visibility checks. Run `python -B sheet.py` in this folder to assemble the comparison pages. The emitter lives in tools/art/trail_pixel.py and the settings are in tools/art/trail_drafts.json.
