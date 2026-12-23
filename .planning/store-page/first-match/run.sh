#!/bin/bash
# Codex pictures side by side (Alan's ChatGPT plan):  bash run.sh "NAME ref ref ..." "NAME ref ..."  -> NAME.png here
cd "$(dirname "$0")" || exit 1
for job in "$@"; do ( set -- $job; n=$1; shift; a=(); for r in "$@"; do a+=(-i "refs/$r"); done
  st=style.txt; case $n in i*) st=style-icon.txt;; esac; cat $st "$n.txt" | codex exec --skip-git-repo-check -s read-only - "${a[@]}" > "$n.log" 2>&1
  s=$(grep -m1 '^session id:' "$n.log" | awk '{print $3}'); p=$(ls -t "$HOME/.codex/generated_images/$s"/*.png 2>/dev/null | head -1)
  if [ -n "$p" ]; then cp "$p" "$n.png"; echo "$n ok"; else echo "$n NOTHING"; tail -5 "$n.log"; fi ) & done; wait
