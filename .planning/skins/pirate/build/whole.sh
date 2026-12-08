#!/bin/sh
# Pirate: a whole round with everything Alan sees.   sh .planning/skins/pirate/build/whole.sh ROUND
# Builds ROUND, renders the game-camera pictures, scores the outline, checks the Roblox limits and writes
# ROUND/pirate-for-alan.jpg.   (run from the repo root)
set -e
B=.planning/skins/pirate/build; H=.planning/skins/hot_rod/build; T=.claude/skills/concept-to-blender; M=.planning/skins/pirate/measure/piece-map.json
S=.planning/skins/model-sheets/legendary/pirate/pirate-sheet.png; R=$B/$1
sh $B/round.sh $1
D:/Blender/blender.exe -b $R/model.blend --python $H/player_view.py -- "D:/FlyFightPaper/$R" > /dev/null 2>&1
python $H/player_view.py $R | tail -1
python $T/sheet_tools.py views $R/mesh.npz $R > /dev/null
echo "--- outline, top:"; python $T/sheet_tools.py score $S $R/sil-top.png $R/score-top.png 96 669 571 1.0 1.0 $M top | head -3
echo "--- outline, side:"; python $T/sheet_tools.py score $S $R/sil-side.png $R/score-side.png 31 358 571 1.0 1.0 $M side | head -3
echo "--- roblox:"; python $H/roblox_check.py $R | tail -3
D:/Blender/blender.exe -b $R/model.blend --python $B/for_alan.py -- "D:/FlyFightPaper/$R" > /dev/null 2>&1
python $B/for_alan.py $R | tail -1
