"""Use the regular skin texture crops for the reward prints and the square Roblox icons."""
from catalog_data import *
from PIL import Image
import sys
sys.path.insert(0,str(root/'tools/art'))
import product_icons as icons
cards=icons.cards
def paper(kind):
 im=Image.open(here/'layers'/(kind+'-creases.png')).convert('RGBA')
 im.putalpha(Image.open(here/'layers'/(kind+'-edge.png')))
 return im
cards.CARD=paper('wide')
icons.SQUARE=paper('square')
sheet=Image.new('RGBA',(1024,1024))
proof=Image.new('RGB',(1080,800),(66,81,97))
for i,(k,(name,*_)) in enumerate(rows.items()):
 wide=cards.skin_print(k)
 square=icons.skin_print(k)
 baked=cards.bake(wide,(75+i)%2==1)
 sheet.paste(baked.resize((341,187),Image.LANCZOS),(i%3*341,i//3*204))
 card=baked.resize((350,192),Image.LANCZOS)
 original=cards.CARD
 icon=icons.printed(square)
 cards.CARD=original
 icon.save(icons.OUT/('look_'+k+'.png'))
 x=i%2*540;y=i//2*200
 proof.paste(card,(x,y),card);icon.thumbnail((180,180));proof.paste(icon,(x+350,y),icon)
sheet.save(cards.HERE/'pack-6.png')
proof.save(here/'catalog-review.jpg',quality=94)

# Compare against existing cards at their actual display size. Labels remain live in Roblox.
names={s['id']:s['name'] for s in cards.LOOKS['skins']}
keys=['hot_rod','race_car','dragon','origami_crane',*rows]
cards.page([cards.look_card(cards.skin_print(k),'Skin',names[k],i%2==1) for i,k in enumerate(keys,71)],here/'cards-together.jpg')
