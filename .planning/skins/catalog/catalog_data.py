from pathlib import Path
import json
here=Path(__file__).resolve().parent
root=here.parents[2]
live=here.parent/'trails/mythical-review/live'
# Approved originals, matching trail, art origin and outlet (height, aft).
rows={
 'bumblebee':('Bumblebee','bumblebee/build/whole-08','pollen_bloom',.49814815,(.08333,.498)),
 'mech':('Mech','mech/build/whole-20','steam_bolts',.48971963,(.06,.487)),
 'pirate':('Pirate','pirate/build/r13','coin_spray',.486667,(.064,.440)),
 'rocket':('Rocket','rocket/build/whole-06','rocket_smoke',.49809161,(.04,.498)),
 'pixel_invader':('Pixel Invader','pixel-invader/build/r03','pixel_burst',.5,(.04,.442)),
 'ufo':('UFO','ufo/build/r08','beam_rings',.5,(.006,.49)),
 'crystal_jet':('Crystal Jet','crystal-jet/build/r09','shard_dust',.4028777,(.005,.469)),
 'phantom':('Phantom','phantom/build/r11','spirit_wake',.5,(.005,.46))}
def folder(k):return here.parent/rows[k][1]
def read(p):return json.loads(Path(p).read_text(encoding='utf8'))
def write(p,d):Path(p).write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
def textures():
 for k in rows:
  for key,suffix in [('color','color'),('normal','normal'),('glow','glow'),('roughness','rough'),('metalness','metal')]:
   f=folder(k)/('skin-'+suffix+'.png')
   if f.exists():yield k,key,f
  if k in ('phantom','crystal_jet'):
   for key in ('color','glow'):
    yield k,'float_'+key,folder(k).parents[1]/'floaters'/(('skin-' if k=='phantom' else 'crystal-')+key+'.png')
