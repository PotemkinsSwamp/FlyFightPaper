#!/bin/bash
# One Codex picture (Alan's ChatGPT plan, about 2 minutes):  bash run.sh NAME ref.jpg ref2.jpg ...
# Reads style.txt + NAME.txt (the brief) beside this file, pictures from refs/; writes NAME.png here.
cd "$(dirname "$0")" || exit 1; n=$1; shift
args=(); for r in "$@"; do args+=(-i "refs/$r"); done
touch .mark
cat style.txt "$n.txt" | codex exec --skip-git-repo-check -s read-only - "${args[@]}" > "$n.log" 2>&1
f=$(find "$HOME/.codex/generated_images" -newer .mark -type f \( -name '*.png' -o -name '*.webp' -o -name '*.jpg' \) -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2-)
rm -f .mark; if [ -n "$f" ]; then cp "$f" "$n.png"; echo "$n ok"; else echo "$n NOTHING"; tail -5 "$n.log"; fi
