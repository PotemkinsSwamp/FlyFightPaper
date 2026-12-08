#!/bin/sh
# Copies each job's newest generated picture in as <id>/<id>-sheet.png (Codex cannot save files on this PC).
cd "$(dirname "$0")"
for id in ${*:-ufo crystal-jet pixel-invader phantom boombox}; do
  sess=$(grep -m1 '^session id:' "$id/log.txt" | awk '{print $3}')
  pic=$(ls -t "$HOME/.codex/generated_images/$sess"/*.png 2>/dev/null | head -1)
  if [ -n "$pic" ]; then cp "$pic" "$id/$id-sheet.png" && echo "$id ok"; else echo "$id NO PICTURE"; fi
  tail -1 "$id/log.txt"
done
