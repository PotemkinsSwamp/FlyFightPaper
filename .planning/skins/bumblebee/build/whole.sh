#!/bin/sh
# Bumblebee: a whole round with everything Alan sees.   sh .planning/skins/bumblebee/build/whole.sh ROUND
# Builds ROUND and ROUND-bare (no bee wings), renders the game-camera pictures of both, shows the bee wings see-through,
# scores the outline, checks the Roblox limits and writes ROUND/bumblebee-for-alan.jpg.   (run from the repo root)
set -e
B=.planning/skins/bumblebee/build; H=.planning/skins/hot_rod/build; T=.claude/skills/concept-to-blender; M=.planning/skins/bumblebee/measure/piece-map.json
S=.planning/skins/model-sheets/legendary/bumblebee/bumblebee-sheet.png; R=$B/$1
sh $B/round.sh $1
sh $B/round.sh $1-bare 2 3 4 7 8 > /dev/null 2>&1 || true
for r in $R $R-bare; do D:/Blender/blender.exe -b $r/model.blend --python $H/player_view.py -- "D:/FlyFightPaper/$r" > /dev/null 2>&1; done
python $B/see_through.py $R $R-bare
python $H/player_view.py $R | tail -1
python $T/sheet_tools.py views $R/mesh.npz $R > /dev/null
echo "--- outline, top:"; python $T/sheet_tools.py score $S $R/sil-top.png $R/score-top.png 41 662 538 1.0 1.0 $M top | tail -3
echo "--- outline, side:"; python $T/sheet_tools.py score $S $R/sil-side.png $R/score-side.png 41 322 540 1.0 1.0 $M side | tail -3
echo "--- roblox:"; python $H/roblox_check.py $R | tail -3
echo "--- colours:"; python $B/tone.py $R
python $B/for_alan.py $R | tail -1
