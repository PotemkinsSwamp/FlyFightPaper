from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import sys,numpy as np
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D.parent/'r04'))
import review as base
base.D=D
def sky(name):
 a=Image.open(D/(name+'.png')).convert('RGBA')
 b=Image.new('RGB',a.size,base.sky);b.paste(a,mask=a.getchannel('A'));return b
def pair(title,a,title2,b,name,w=980,h=725):
 page=base.pair(title,a,title2,b,w,h)
 page.save(D/(name+'.jpg'),quality=97,subsampling=0)
 return page
ref=Image.open(D.parents[1]/'eyes-reference.png').convert('RGB').crop((12,179,273,395)).resize((1044,864),Image.Resampling.LANCZOS)
nose=pair('Approved reference',ref,'Round 5   /   same camera as round 4',base.full('nose'),'nose-comparison')
pair('Round 4',base.full('../r04/nose'),'Round 5',base.full('nose'),'nose-progress')
front=pair('Straight ahead   /   nose isolated',sky('front').crop((215,235,1225,895)),'Slightly above   /   nose isolated',sky('front-raised'),'front-comparison',980,610)
chase=pair('Round 4   /   chase camera',base.full('../r04/chase'),'Round 5   /   chase camera',base.full('chase'),'chase-comparison',980,554)
base.panel('Round 5   /   full chase view',base.full('chase'),1640,930).save(D/'chase-camera.jpg',quality=97)
blocks=[nose,front,chase]
page=Image.new('RGB',(2034,140+sum(p.height+32 for p in blocks)),base.bg)
base.label(page,40,37,'PHANTOM     /     ROUND 5     /     NOSE',46,(230,247,249))
y=140
for p in blocks:page.paste(p,(30,y));y+=p.height+32
page.save(D/'phantom-for-alan.jpg',quality=97,subsampling=0)
