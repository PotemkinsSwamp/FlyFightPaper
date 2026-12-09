#!/bin/sh
# Boombox concept C in two steps so both views show one craft: the front quarter first, then the view from behind
# drawn FROM that picture. Pictures are collected from ~/.codex/generated_images/<session id>/.
cd "$(dirname "$0")"
grab() { # $1 = job folder, $2 = output file
  sess=$(grep -m1 '^session id:' "$1/log.txt" | awk '{print $3}')
  pic=$(ls -t "$HOME/.codex/generated_images/$sess"/*.png 2>/dev/null | head -1)
  [ -n "$pic" ] && cp "$pic" "$2" && echo "$1 ok" || { echo "$1 NO PICTURE"; return 1; }
}
(cd front && codex exec -s workspace-write - -i our-plane.png -i old-design.png -i idea.png < prompt.txt > log.txt 2>&1)
grab front front.png || exit 1
cp front.png rear/front.png
(cd rear && codex exec -s workspace-write - -i front.png -i our-plane.png < prompt.txt > log.txt 2>&1)
grab rear rear.png || exit 1
python -c "
from PIL import Image
a=Image.open('front.png').convert('RGB'); b=Image.open('rear.png').convert('RGB')
h=900; a=a.resize((int(a.width*h/a.height),h)); b=b.resize((int(b.width*h/b.height),h))
o=Image.new('RGB',(a.width+b.width+20,h),'white'); o.paste(a,(0,0)); o.paste(b,(a.width+20,0)); o.save('concept-c.jpg',quality=90); print(o.size)
"
tail -1 front/log.txt; tail -1 rear/log.txt
